//! Text, Markdown and HTML files shown inside the app instead of in another one.
//!
//! A file in a chat comes from someone else, so it is only read, never run: the text is
//! decoded here, Markdown is turned into HTML, and HTML goes through the same cleaning as a
//! message's formatting ([`rich_text`]): no scripts, no styles, no frames, no forms, and
//! images only as their alt text, so nothing is loaded from the network and the sender
//! can't learn the file was opened. Only the first [`PREVIEW_LIMIT`] bytes are shown.

use pulldown_cmark::{Options, Parser, html::push_html};

use super::rich_text::{RichBlock, rich_text};

/// How much of a file is shown: a long log or book stays quick to open and to scroll.
pub const PREVIEW_LIMIT: usize = 1024 * 1024;

/// How much of the start is looked at to tell text from a binary file.
const SNIFF_LENGTH: usize = 8 * 1024;

/// How a file is read for showing.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum DocumentFormat {
    Text,
    Markdown,
    Html,
}

/// A file as the app shows it.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum DocumentPreview {
    /// Plain text, as it is.
    Text { text: String, truncated: bool },
    /// Formatted, drawn like a message's formatting. `source` is the text it was made
    /// from, for showing the source instead.
    Rich {
        blocks: Vec<RichBlock>,
        source: String,
        truncated: bool,
    },
    /// Not text (a binary file with a text name): only another app can show it.
    Binary,
}

/// `data`, a file's content, read as `format`; see the module.
#[must_use]
#[allow(
    clippy::needless_pass_by_value,
    reason = "the bridge hands Dart's bytes over as an owned Vec"
)]
pub fn preview_document(data: Vec<u8>, format: DocumentFormat) -> DocumentPreview {
    let Some((text, truncated)) = decode(&data) else {
        return DocumentPreview::Binary;
    };
    match format {
        DocumentFormat::Text => DocumentPreview::Text { text, truncated },
        DocumentFormat::Markdown => DocumentPreview::Rich {
            blocks: rich_text(&markdown_html(&text)),
            source: text,
            truncated,
        },
        DocumentFormat::Html => DocumentPreview::Rich {
            blocks: rich_text(&text),
            source: text,
            truncated,
        },
    }
}

/// The text in `data`, at most [`PREVIEW_LIMIT`] bytes of it, and whether it was cut;
/// `None` if it isn't text. UTF-8 (with or without a BOM) and UTF-16 with a BOM are read;
/// bytes that aren't valid UTF-8 become `�` unless there are many of them.
fn decode(data: &[u8]) -> Option<(String, bool)> {
    if let Some(units) = utf16_units(data) {
        let mut text = String::new();
        let mut truncated = false;
        for c in char::decode_utf16(units) {
            let c = c.unwrap_or(char::REPLACEMENT_CHARACTER);
            if text.len() + c.len_utf8() > PREVIEW_LIMIT {
                truncated = true;
                break;
            }
            if c == '\0' {
                return None;
            }
            text.push(c);
        }
        return Some((text, truncated));
    }
    let data = data.strip_prefix(b"\xEF\xBB\xBF").unwrap_or(data);
    let sniff = &data[..data.len().min(SNIFF_LENGTH)];
    if sniff.contains(&0) {
        return None;
    }
    let truncated = data.len() > PREVIEW_LIMIT;
    let mut end = data.len().min(PREVIEW_LIMIT);
    // Not in the middle of a character: back up over at most 3 continuation bytes.
    if truncated {
        while end > 0 && data[end] & 0b1100_0000 == 0b1000_0000 {
            end -= 1;
        }
    }
    let text = String::from_utf8_lossy(&data[..end]);
    // Mostly not UTF-8: a binary file, or an encoding this doesn't read.
    let bad = text
        .chars()
        .filter(|&c| c == char::REPLACEMENT_CHARACTER)
        .count();
    if bad > 16 && bad * 20 > text.chars().count() {
        return None;
    }
    Some((text.into_owned(), truncated))
}

/// `data` as UTF-16 code units, if it starts with a UTF-16 BOM.
fn utf16_units(data: &[u8]) -> Option<impl Iterator<Item = u16> + '_> {
    let little = match data.get(..2)? {
        [0xFF, 0xFE] => true,
        [0xFE, 0xFF] => false,
        _ => return None,
    };
    let (pairs, _) = data[2..].as_chunks::<2>();
    Some(pairs.iter().map(move |&pair| {
        if little {
            u16::from_le_bytes(pair)
        } else {
            u16::from_be_bytes(pair)
        }
    }))
}

/// `text` as Markdown (`CommonMark` with tables, strikethrough and task lists), as HTML.
/// HTML written in the Markdown passes through; [`rich_text`] cleans it.
fn markdown_html(text: &str) -> String {
    let options = Options::ENABLE_TABLES
        | Options::ENABLE_STRIKETHROUGH
        | Options::ENABLE_TASKLISTS
        | Options::ENABLE_FOOTNOTES;
    let mut html = String::with_capacity(text.len() * 3 / 2);
    push_html(&mut html, Parser::new_ext(text, options));
    html
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::api::rich_text::BlockKind;

    fn rich(data: &str, format: DocumentFormat) -> Vec<RichBlock> {
        match preview_document(data.as_bytes().to_vec(), format) {
            DocumentPreview::Rich { blocks, .. } => blocks,
            other => panic!("not rich: {other:?}"),
        }
    }

    fn all_text(blocks: &[RichBlock]) -> String {
        blocks
            .iter()
            .flat_map(|b| &b.spans)
            .map(|s| s.text.as_str())
            .collect()
    }

    #[test]
    fn plain_text_is_kept_as_it_is() {
        let preview = preview_document(b"line 1\n  line 2\n".to_vec(), DocumentFormat::Text);
        assert_eq!(
            preview,
            DocumentPreview::Text {
                text: "line 1\n  line 2\n".to_owned(),
                truncated: false
            }
        );
    }

    #[test]
    fn markdown_becomes_headings_lists_code_and_links() {
        let blocks = rich(
            "# Title\n\nSome **bold** text and a [link](https://oxisoft.io).\n\n\
             - one\n- two\n\n```rust\nfn main() {}\n```\n",
            DocumentFormat::Markdown,
        );
        assert_eq!(blocks[0].kind, BlockKind::Heading { level: 1 });
        assert!(blocks[1].spans.iter().any(|s| s.bold && s.text == "bold"));
        assert!(
            blocks[1]
                .spans
                .iter()
                .any(|s| s.link.as_deref() == Some("https://oxisoft.io"))
        );
        assert!(
            blocks
                .iter()
                .any(|b| matches!(b.kind, BlockKind::ListItem { number: None, .. }))
        );
        assert!(
            blocks
                .iter()
                .any(|b| matches!(&b.kind, BlockKind::Code { .. })
                    && all_text(std::slice::from_ref(b)).contains("fn main"))
        );
    }

    #[test]
    fn html_loses_scripts_styles_and_remote_images() {
        let blocks = rich(
            r#"<!doctype html><html><head><title>T</title>
            <style>body{color:red}</style><script>alert(1)</script></head>
            <body><h2 onclick="alert(2)">Hello</h2>
            <p>Text <img src="https://tracker.example/pixel.gif" alt="logo"></p>
            <iframe src="https://evil.example"></iframe>
            <a href="javascript:alert(3)">bad</a> <a href="https://ok.example">ok</a>
            </body></html>"#,
            DocumentFormat::Html,
        );
        let text = all_text(&blocks);
        assert!(text.contains("Hello"));
        assert!(
            text.contains("logo"),
            "an image shows as its alt text: {text}"
        );
        assert!(!text.contains("alert"), "{text}");
        assert!(!text.contains("color:red"), "{text}");
        let links: Vec<_> = blocks
            .iter()
            .flat_map(|b| &b.spans)
            .filter_map(|s| s.link.clone())
            .collect();
        assert_eq!(links, ["https://ok.example"]);
    }

    #[test]
    fn markdown_with_raw_html_is_cleaned_too() {
        let blocks = rich(
            "Hi <script>alert(1)</script><img src=\"https://t.example/x.gif\">",
            DocumentFormat::Markdown,
        );
        assert!(!all_text(&blocks).contains("alert"));
        assert!(
            blocks
                .iter()
                .flat_map(|b| &b.spans)
                .all(|s| s.link.is_none())
        );
    }

    #[test]
    fn a_binary_file_is_not_shown() {
        let mut data = b"\x89PNG\r\n\x1a\n".to_vec();
        data.extend([0u8; 32]);
        assert_eq!(
            preview_document(data, DocumentFormat::Text),
            DocumentPreview::Binary
        );
        let noise: Vec<u8> = (0u8..128).cycle().take(4000).map(|i| i + 128).collect();
        assert_eq!(
            preview_document(noise, DocumentFormat::Text),
            DocumentPreview::Binary
        );
    }

    #[test]
    fn utf16_and_a_bom_are_read() {
        let mut data = vec![0xFF, 0xFE];
        for unit in "Zażółć".encode_utf16() {
            data.extend(unit.to_le_bytes());
        }
        assert_eq!(
            preview_document(data, DocumentFormat::Text),
            DocumentPreview::Text {
                text: "Zażółć".to_owned(),
                truncated: false
            }
        );
        let preview = preview_document(b"\xEF\xBB\xBFhi".to_vec(), DocumentFormat::Text);
        assert_eq!(
            preview,
            DocumentPreview::Text {
                text: "hi".to_owned(),
                truncated: false
            }
        );
    }

    #[test]
    fn a_long_file_is_cut_on_a_character() {
        // 'ż' is two bytes: the cut would fall inside one.
        let data = "ż".repeat(PREVIEW_LIMIT / 2 + 10).into_bytes();
        let DocumentPreview::Text { text, truncated } =
            preview_document(data, DocumentFormat::Text)
        else {
            panic!("not text");
        };
        assert!(truncated);
        assert!(text.len() <= PREVIEW_LIMIT);
        assert!(text.chars().all(|c| c == 'ż'));
    }
}
