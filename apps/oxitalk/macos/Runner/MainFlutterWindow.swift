import Cocoa
import FlutterMacOS

class MainFlutterWindow: NSWindow {
  override func awakeFromNib() {
    let flutterViewController = FlutterViewController()
    let windowFrame = self.frame
    self.contentViewController = flutterViewController
    self.setFrame(windowFrame, display: true)

    RegisterGeneratedPlugins(registry: flutterViewController)

    // The dock icon's badge: the notifying total, set by the Dart side.
    let badge = FlutterMethodChannel(
      name: "io.oxisoft.oxitalk/badge",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    badge.setMethodCallHandler { call, result in
      guard call.method == "setBadge", let count = call.arguments as? Int else {
        result(FlutterMethodNotImplemented)
        return
      }
      NSApp.dockTile.badgeLabel = count > 0 ? String(count) : nil
      result(nil)
    }

    // Files opened with OxiTalk (Finder's Open With, dropped on the Dock icon), for
    // "Send to…": kept until Dart takes them; sharedArrived tells it they came.
    let share = FlutterMethodChannel(
      name: "io.oxisoft.oxitalk/share",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    openedFiles.channel = share
    share.setMethodCallHandler { [openedFiles] call, result in
      guard call.method == "takeShared" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(openedFiles.take())
    }
    flutterViewController.registrar(forPlugin: "OxiTalkShare")
      .addApplicationDelegate(openedFiles)

    // matrix: links opened with OxiTalk: kept until Dart takes them; linkArrived tells it
    // one came.
    let links = FlutterMethodChannel(
      name: "io.oxisoft.oxitalk/links",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    openedFiles.links = links
    links.setMethodCallHandler { [openedFiles] call, result in
      guard call.method == "takeLink" else {
        result(FlutterMethodNotImplemented)
        return
      }
      result(openedFiles.takeLink())
    }

    // Chat files the user saved: a security-scoped bookmark of each (the sandbox reaches a
    // picked file again after a restart only through one), Show in Finder and Open.
    let files = FlutterMethodChannel(
      name: "io.oxisoft.oxitalk/files",
      binaryMessenger: flutterViewController.engine.binaryMessenger)
    files.setMethodCallHandler { call, result in
      let args = call.arguments as? [String: Any] ?? [:]
      switch call.method {
      case "bookmark":
        guard let path = args["path"] as? String else {
          result(FlutterError(code: "args", message: "path is needed", details: nil))
          return
        }
        do {
          let data = try URL(fileURLWithPath: path).bookmarkData(
            options: .withSecurityScope, includingResourceValuesForKeys: nil,
            relativeTo: nil)
          result(data.base64EncodedString())
        } catch {
          result(FlutterError(code: "bookmark", message: "\(error)", details: nil))
        }
      case "exists":
        result(SavedFiles.withAccess(args) { url in
          FileManager.default.fileExists(atPath: url.path)
        } ?? false)
      case "reveal":
        result(SavedFiles.withAccess(args) { url in
          NSWorkspace.shared.activateFileViewerSelecting([url])
          return true
        } ?? false)
      case "open":
        result(SavedFiles.withAccess(args) { url in
          NSWorkspace.shared.open(url)
        } ?? false)
      default:
        result(FlutterMethodNotImplemented)
      }
    }

    super.awakeFromNib()
  }

  /// Kept here: the registrar holds its application delegates weakly.
  private let openedFiles = OpenedFiles()
}

/// Receives the files and matrix: links macOS opens the app with (FlutterAppDelegate hands
/// application(_:open:) to its plugins' application delegates, until one takes them).
final class OpenedFiles: NSObject, FlutterAppLifecycleDelegate {
  var channel: FlutterMethodChannel?
  var links: FlutterMethodChannel?
  private var paths: [String] = []
  private var link: String?

  @objc(handleOpenURLs:)
  func handleOpen(_ urls: [URL]) -> Bool {
    var handled = false
    if let url = urls.first(where: { $0.scheme?.lowercased() == "matrix" }) {
      link = url.absoluteString
      links?.invokeMethod("linkArrived", arguments: nil)
      handled = true
    }
    let files = urls.filter(\.isFileURL).map(\.path)
    if files.isEmpty { return handled }
    for path in files where !paths.contains(path) { paths.append(path) }
    channel?.invokeMethod("sharedArrived", arguments: nil)
    return true
  }

  func takeLink() -> String? {
    defer { link = nil }
    return link
  }

  func take() -> [String: Any]? {
    if paths.isEmpty { return nil }
    defer { paths.removeAll() }
    return ["paths": paths, "text": ""]
  }
}

/// Reaching a saved file through its bookmark, or its path while the app still runs.
enum SavedFiles {
  /// Runs [body] with the file's URL while the sandbox lets the app reach it; `nil` if the
  /// arguments name no file.
  static func withAccess<T>(_ args: [String: Any], _ body: (URL) -> T) -> T? {
    if let encoded = args["bookmark"] as? String, let data = Data(base64Encoded: encoded) {
      var stale = false
      if let url = try? URL(
        resolvingBookmarkData: data, options: .withSecurityScope, relativeTo: nil,
        bookmarkDataIsStale: &stale)
      {
        let reached = url.startAccessingSecurityScopedResource()
        defer { if reached { url.stopAccessingSecurityScopedResource() } }
        return body(url)
      }
    }
    guard let path = args["path"] as? String else { return nil }
    return body(URL(fileURLWithPath: path))
  }
}
