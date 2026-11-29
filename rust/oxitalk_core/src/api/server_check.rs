//! What the sign-in checks of a server before it asks for the user name and password: where
//! its homeserver is (`.well-known`), whether that answers as a Matrix homeserver, and how one
//! signs in to it.
//!
//! Nothing here needs an account, so it runs with an HTTP client of its own, configured as
//! the SDK configures its clients.

use futures_util::future::join;
use matrix_sdk::{reqwest, ruma::ServerName};
use serde_json::Value;

use super::{
    error::CoreError,
    server_info::{
        Answer, Auth, Availability, Prober, detect_oauth, parse_login, parse_well_known_client,
    },
};

/// Whether a server can be signed in to at all.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ServerReach {
    /// It answers as a Matrix homeserver.
    Matrix,
    /// No answer: the name doesn't resolve, or nothing answers there.
    Unreachable,
    /// Something answers there, but not as a Matrix homeserver.
    NotMatrix,
    /// The address is neither a server name (`matrix.org`, `example.com:8448`) nor an
    /// `http(s)` URL.
    InvalidAddress,
}

/// What [`check_server`] found out.
#[derive(Debug, Clone, PartialEq, Eq)]
#[allow(
    clippy::struct_excessive_bools,
    reason = "each is one way of signing in, as the server lists them"
)]
pub struct ServerCheck {
    pub reach: ServerReach,
    /// The homeserver's base URL, without a trailing `/`, when it is a Matrix server: what
    /// the server name's `.well-known` names, else the address itself.
    pub homeserver_url: Option<String>,
    /// The server lists `m.login.password`.
    pub password_login: bool,
    /// The server lists `m.login.sso`.
    pub sso_login: bool,
    /// The server signs in through OAuth 2.0 / OIDC (e.g. Matrix Authentication Service).
    pub oauth_login: bool,
}

impl ServerCheck {
    fn failed(reach: ServerReach) -> Self {
        Self {
            reach,
            homeserver_url: None,
            password_login: false,
            sso_login: false,
            oauth_login: false,
        }
    }
}

/// Checks `server`, a server name (`matrix.org`, looked up through its `.well-known`) or a
/// homeserver URL, as [`super::session::login`] will use it. A server that doesn't answer or
/// isn't a Matrix server is told in [`ServerCheck::reach`], not as an error.
///
/// # Errors
///
/// [`CoreError::Internal`] if the HTTP client can't be made.
pub async fn check_server(server: String) -> Result<ServerCheck, CoreError> {
    let http = reqwest::Client::builder()
        // As the SDK's own clients (BCP 195).
        .min_tls_version(reqwest::tls::Version::TLS_1_2)
        .build()
        .map_err(|error| CoreError::internal(&error))?;
    Ok(check_with(http, &server, |name| format!("https://{name}")).await)
}

/// A server name or a URL, as the user typed it.
#[derive(Debug, PartialEq, Eq)]
enum Address {
    Name(String),
    Url(String),
}

fn parse_address(input: &str) -> Option<Address> {
    let input = input.trim().trim_end_matches('/');
    if input.is_empty() {
        return None;
    }
    let lower = input.to_ascii_lowercase();
    if lower.starts_with("http://") || lower.starts_with("https://") {
        let url = reqwest::Url::parse(input).ok()?;
        url.host_str().filter(|host| !host.is_empty())?;
        return Some(Address::Url(input.to_owned()));
    }
    <&ServerName>::try_from(input).ok()?;
    Some(Address::Name(input.to_owned()))
}

/// [`check_server`] with the client and the origin a server name's `.well-known` and
/// fallback base URL are at (`https://<name>`), so tests can point both at a mock server.
async fn check_with(
    http: reqwest::Client,
    server: &str,
    origin: impl Fn(&str) -> String,
) -> ServerCheck {
    let Some(address) = parse_address(server) else {
        return ServerCheck::failed(ServerReach::InvalidAddress);
    };
    let base = match address {
        Address::Url(url) => url,
        Address::Name(name) => {
            let origin = origin(&name);
            let well_known = Prober {
                http: http.clone(),
                base: origin.clone(),
                token: None,
            };
            well_known
                .get("/.well-known/matrix/client", Auth::No)
                .await
                .as_ref()
                .and_then(Answer::ok_json)
                .and_then(parse_well_known_client)
                .map_or(origin, |url| url.trim_end_matches('/').to_owned())
        }
    };
    let probe = Prober {
        http,
        base: base.clone(),
        token: None,
    };
    let Some(versions) = probe.get("/_matrix/client/versions", Auth::No).await else {
        return ServerCheck::failed(ServerReach::Unreachable);
    };
    if !is_versions(&versions) {
        return ServerCheck::failed(ServerReach::NotMatrix);
    }
    let (login, (oauth, _issuer)) = join(
        probe.get("/_matrix/client/v3/login", Auth::No),
        detect_oauth(&probe),
    )
    .await;
    let flows = login
        .as_ref()
        .and_then(Answer::ok_json)
        .map(parse_login)
        .map(|login| login.flows)
        .unwrap_or_default();
    let lists = |kind: &str| flows.iter().any(|flow| flow == kind);
    ServerCheck {
        reach: ServerReach::Matrix,
        homeserver_url: Some(base),
        password_login: lists("m.login.password"),
        sso_login: lists("m.login.sso"),
        oauth_login: oauth == Availability::Yes,
    }
}

/// The answer of `/_matrix/client/versions` a Matrix homeserver gives.
fn is_versions(answer: &Answer) -> bool {
    answer
        .ok_json()
        .and_then(|body| body.get("versions"))
        .is_some_and(Value::is_array)
}

#[cfg(test)]
mod tests {
    use serde_json::json;
    use wiremock::{
        Mock, MockServer, ResponseTemplate,
        matchers::{method, path},
    };

    use super::*;

    type TestResult = Result<(), Box<dyn std::error::Error>>;

    fn http() -> reqwest::Client {
        let _ = rustls::crypto::ring::default_provider().install_default();
        reqwest::Client::new()
    }

    async fn answer(server: &MockServer, at: &str, status: u16, body: Value) {
        Mock::given(method("GET"))
            .and(path(at))
            .respond_with(ResponseTemplate::new(status).set_body_json(body))
            .mount(server)
            .await;
    }

    async fn homeserver(flows: &[&str]) -> MockServer {
        let server = MockServer::start().await;
        answer(
            &server,
            "/_matrix/client/versions",
            200,
            json!({"versions": ["v1.11", "v1.12"]}),
        )
        .await;
        let flows: Vec<Value> = flows.iter().map(|kind| json!({"type": kind})).collect();
        answer(
            &server,
            "/_matrix/client/v3/login",
            200,
            json!({"flows": flows}),
        )
        .await;
        server
    }

    #[test]
    fn addresses_are_server_names_or_urls() {
        assert_eq!(
            parse_address(" matrix.org "),
            Some(Address::Name("matrix.org".to_owned()))
        );
        assert_eq!(
            parse_address("example.com:8448/"),
            Some(Address::Name("example.com:8448".to_owned()))
        );
        assert_eq!(
            parse_address("http://localhost:8008/"),
            Some(Address::Url("http://localhost:8008".to_owned()))
        );
        assert_eq!(
            parse_address("HTTPS://Chat.Example.com"),
            Some(Address::Url("HTTPS://Chat.Example.com".to_owned()))
        );
        for invalid in ["", "  ", "foo bar", "ftp://example.com", "@a:b c"] {
            assert_eq!(parse_address(invalid), None, "{invalid}");
        }
    }

    #[tokio::test]
    async fn a_server_name_is_found_through_its_well_known() {
        let homeserver = homeserver(&["m.login.password", "m.login.sso"]).await;
        let well_known = MockServer::start().await;
        answer(
            &well_known,
            "/.well-known/matrix/client",
            200,
            json!({"m.homeserver": {"base_url": format!("{}/", homeserver.uri())}}),
        )
        .await;
        let origin = well_known.uri();

        let check = check_with(http(), "example.org", |name| {
            assert_eq!(name, "example.org");
            origin.clone()
        })
        .await;

        assert_eq!(
            check,
            ServerCheck {
                reach: ServerReach::Matrix,
                homeserver_url: Some(homeserver.uri()),
                password_login: true,
                sso_login: true,
                oauth_login: false,
            }
        );
    }

    #[tokio::test]
    async fn without_a_well_known_the_server_name_is_the_homeserver() {
        let homeserver = homeserver(&["m.login.sso", "m.login.token"]).await;
        let origin = homeserver.uri();

        let check = check_with(http(), "example.org", |_| origin.clone()).await;

        assert_eq!(check.reach, ServerReach::Matrix);
        assert_eq!(check.homeserver_url, Some(homeserver.uri()));
        assert!(!check.password_login);
        assert!(check.sso_login);
    }

    #[tokio::test]
    async fn an_oauth_server_is_told() {
        let homeserver = homeserver(&["m.login.sso"]).await;
        answer(
            &homeserver,
            "/_matrix/client/v1/auth_metadata",
            200,
            json!({"issuer": "https://auth.example.org/"}),
        )
        .await;

        let check = check_with(http(), &homeserver.uri(), |_| String::new()).await;

        assert!(check.oauth_login);
        assert!(!check.password_login);
    }

    #[tokio::test]
    async fn a_url_is_checked_without_a_well_known() {
        let homeserver = homeserver(&["m.login.password"]).await;

        let check = check_with(http(), &format!("{}/", homeserver.uri()), |name| {
            panic!("looked up {name}")
        })
        .await;

        assert_eq!(check.reach, ServerReach::Matrix);
        assert_eq!(check.homeserver_url, Some(homeserver.uri()));
        assert!(check.password_login);
    }

    #[tokio::test]
    async fn a_web_server_is_not_a_matrix_server() {
        let web = MockServer::start().await;
        answer(&web, "/_matrix/client/versions", 200, json!({"hello": 1})).await;
        let origin = web.uri();
        let check = check_with(http(), "example.org", |_| origin.clone()).await;
        assert_eq!(check, ServerCheck::failed(ServerReach::NotMatrix));

        // Nothing at all at the path (wiremock answers 404).
        let empty = MockServer::start().await;
        let check = check_with(http(), &empty.uri(), |_| String::new()).await;
        assert_eq!(check.reach, ServerReach::NotMatrix);
    }

    #[tokio::test]
    async fn a_closed_port_is_unreachable() -> TestResult {
        let port = std::net::TcpListener::bind("127.0.0.1:0")?
            .local_addr()?
            .port();
        let origin = format!("http://127.0.0.1:{port}");

        let check = check_with(http(), "example.org", |_| origin.clone()).await;

        assert_eq!(check, ServerCheck::failed(ServerReach::Unreachable));
        Ok(())
    }

    #[tokio::test]
    async fn an_invalid_address_is_not_looked_up() {
        let check = check_with(http(), "not a server", |name| panic!("looked up {name}")).await;
        assert_eq!(check, ServerCheck::failed(ServerReach::InvalidAddress));
    }
}
