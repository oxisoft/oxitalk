import 'dart:io';
import 'dart:math';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:pasteboard/pasteboard.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import 'saved_files.dart';

/// A file the user is about to send.
final class PendingFile {
  const PendingFile(this.name, this.mimeType, this.bytes);

  final String name;
  final String mimeType;
  final Uint8List bytes;

  bool get isImage => mimeType.startsWith('image/');
}

const _mimeTypes = {
  'png': 'image/png',
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'gif': 'image/gif',
  'webp': 'image/webp',
  'mp4': 'video/mp4',
  'webm': 'video/webm',
  'mov': 'video/quicktime',
  'mp3': 'audio/mpeg',
  'ogg': 'audio/ogg',
  'm4a': 'audio/mp4',
  'wav': 'audio/wav',
  'pdf': 'application/pdf',
  'txt': 'text/plain',
  'zip': 'application/zip',
};

/// A file's type from its name's extension.
String mimeTypeOf(String filename) =>
    _mimeTypes[filename.split('.').last.toLowerCase()] ??
    'application/octet-stream';

/// What the app does with files outside itself: where to put one for another app, asking
/// where to save one, picking files to send, the clipboard, and opening files and links in
/// the system's apps.
abstract interface class FileActions {
  /// Asks the user for files to send; empty if they cancel.
  Future<List<PendingFile>> pickFiles();

  /// Asks the user for photos and videos from the gallery (the system photo picker on
  /// Android and iOS); empty if they cancel.
  Future<List<PendingFile>> pickMedia();

  /// Opens the camera for one photo; empty if the user cancels.
  Future<List<PendingFile>> takePhoto();

  /// Opens the camera for one video; empty if the user cancels.
  Future<List<PendingFile>> recordVideo();

  /// The files at [paths] (dropped on the window, or copied in a file manager).
  Future<List<PendingFile>> readFiles(List<String> paths);

  /// An image on the clipboard, as a PNG; `null` if there is none.
  Future<Uint8List?> clipboardImage();

  /// Files copied in a file manager, by path.
  Future<List<String>> clipboardFiles();

  /// Puts the image [png] on the clipboard, for pasting in another app.
  Future<void> copyImage(Uint8List png);

  /// A fresh path for [filename] in a temporary folder, to hand to another app.
  Future<String> tempPathFor(String filename);

  /// Asks the user where to save [filename]; `null` if they cancel.
  Future<String?> askSavePath(String filename);

  /// Whether [askSavePath] works here: the file picker has no save dialog on Android and
  /// iOS.
  bool get canAskSavePath;

  /// Writes [text] to the file at [path], which the user picked.
  Future<void> writeText(String path, String text);

  /// Opens a file or a link in the system's app for it. Returns `false` if none could.
  Future<bool> launch(Uri uri);

  /// Keeps a chat file on this device: where the user picks on desktop, in
  /// Downloads/OxiTalk on Android, in the app's folder in the Files app on iOS. [write]
  /// puts the file at the path it is given. `null` if the user cancels.
  Future<SavedFile?> keepFile(
    String filename,
    String? mimeType,
    Future<void> Function(String path) write,
  );

  /// Whether a kept copy is still there.
  Future<bool> savedFileExists(SavedFile file);

  /// Shows a kept copy in the system's file manager; `false` if it couldn't.
  Future<bool> showInFolder(SavedFile file);

  /// Opens a kept copy in the system's app for it; `false` if none could.
  Future<bool> openSavedFile(SavedFile file, String? mimeType);

  /// What [showInFolder] is called here: "Show in Finder", "Show in Explorer"…
  String get showInFolderLabel;
}

final class SystemFileActions implements FileActions {
  const SystemFileActions();

  @override
  Future<List<PendingFile>> pickFiles() async => _read(await openFiles());

  /// The gallery and the camera. On Android, the system photo picker rather than the
  /// documents app: it needs no permission and shows photos, not "Recent files".
  static ImagePicker get _picker {
    final platform = ImagePickerPlatform.instance;
    if (platform is ImagePickerAndroid) platform.useAndroidPhotoPicker = true;
    return ImagePicker();
  }

  /// The picked [files], read. One that can't be read is left out rather than losing every
  /// file of a multiple pick, and so is an empty one with [media] (image_picker on iOS hands
  /// back a missing or empty file when it fails to save a photo); only when none can be read
  /// is that an error.
  static Future<List<PendingFile>> _read(
    Iterable<XFile> files, {
    bool media = false,
  }) async {
    final read = <PendingFile>[];
    FileSystemException? failure;
    for (final file in files) {
      try {
        final bytes = await file.readAsBytes();
        if (media && bytes.isEmpty) {
          failure ??= FileSystemException('Empty file', file.path);
          continue;
        }
        read.add(
          PendingFile(file.name, file.mimeType ?? mimeTypeOf(file.name), bytes),
        );
      } on FileSystemException catch (error) {
        failure ??= error;
      }
    }
    if (read.isEmpty && failure != null) throw failure;
    return read;
  }

  @override
  Future<List<PendingFile>> pickMedia() async => _read(
    await _picker.pickMultipleMedia(requestFullMetadata: false),
    media: true,
  );

  @override
  Future<List<PendingFile>> takePhoto() async => _read([
    ?await _picker.pickImage(
      source: ImageSource.camera,
      requestFullMetadata: false,
    ),
  ], media: true);

  @override
  Future<List<PendingFile>> recordVideo() async =>
      _read([?await _picker.pickVideo(source: ImageSource.camera)]);

  @override
  Future<List<PendingFile>> readFiles(List<String> paths) async => [
    for (final path in paths)
      if (File(path).statSync().type == FileSystemEntityType.file)
        PendingFile(
          path.split(Platform.pathSeparator).last,
          mimeTypeOf(path),
          await File(path).readAsBytes(),
        ),
  ];

  @override
  Future<Uint8List?> clipboardImage() => Pasteboard.image;

  @override
  Future<List<String>> clipboardFiles() => Pasteboard.files();

  /// The Linux runner's own clipboard channel: pasteboard can't write images there.
  static const _linuxClipboard = MethodChannel('io.oxisoft.oxitalk/clipboard');

  @override
  Future<void> copyImage(Uint8List png) => Platform.isLinux
      ? _linuxClipboard.invokeMethod<void>('writeImage', png)
      : Pasteboard.writeImage(png);

  @override
  Future<String> tempPathFor(String filename) async {
    final id = Random.secure().nextInt(1 << 32).toRadixString(16);
    final dir = Directory(
      '${(await getTemporaryDirectory()).path}/oxitalk-open/$id',
    );
    await dir.create(recursive: true);
    return '${dir.path}/${safeFilename(filename)}';
  }

  @override
  Future<String?> askSavePath(String filename) async =>
      (await getSaveLocation(suggestedName: safeFilename(filename)))?.path;

  @override
  bool get canAskSavePath => !(Platform.isAndroid || Platform.isIOS);

  @override
  Future<void> writeText(String path, String text) =>
      File(path).writeAsString(text, flush: true);

  @override
  Future<bool> launch(Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  /// Android's Downloads and macOS's bookmarks: MainActivity.kt, MainFlutterWindow.swift.
  static const _files = MethodChannel('io.oxisoft.oxitalk/files');

  @override
  Future<SavedFile?> keepFile(
    String filename,
    String? mimeType,
    Future<void> Function(String path) write,
  ) async {
    final name = safeFilename(filename);
    if (Platform.isAndroid) {
      // Written privately first, then copied into Downloads/OxiTalk through the
      // MediaStore, which needs no storage permission for the app's own files.
      final temp = await tempPathFor(name);
      try {
        await write(temp);
        final saved = await _files.invokeMapMethod<String, Object?>(
          'saveToDownloads',
          {'path': temp, 'name': name},
        );
        if (saved == null) return null;
        return SavedFile(
          location: saved['uri']! as String,
          name: saved['name']! as String,
          place: 'Downloads/OxiTalk',
        );
      } finally {
        await _deleteQuietly(File(temp).parent);
      }
    }
    if (Platform.isIOS) {
      // The app's Documents folder, which the Files app shows under On My iPhone ›
      // OxiTalk (UIFileSharingEnabled). The app's own data is in Application Support.
      final dir = await getApplicationDocumentsDirectory();
      final path = await _freePath(dir.path, name);
      await write(path);
      return SavedFile(
        location: path,
        name: _basename(path),
        place: 'Files › OxiTalk',
      );
    }
    final path = await askSavePath(filename);
    if (path == null) return null;
    await write(path);
    String? bookmark;
    if (Platform.isMacOS) {
      try {
        bookmark = await _files.invokeMethod<String>('bookmark', {
          'path': path,
        });
      } on PlatformException {
        // Without one the buttons work until the app quits.
      }
    }
    return SavedFile(
      location: path,
      name: _basename(path),
      place: path,
      bookmark: bookmark,
    );
  }

  @override
  Future<bool> savedFileExists(SavedFile file) async {
    try {
      if (Platform.isAndroid) {
        return await _files.invokeMethod<bool>('exists', {
              'uri': file.location,
            }) ??
            false;
      }
      if (Platform.isMacOS && file.bookmark != null) {
        return await _files.invokeMethod<bool>('exists', {
              'bookmark': file.bookmark,
            }) ??
            false;
      }
      return await File(file.location).exists();
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> showInFolder(SavedFile file) async {
    try {
      if (Platform.isAndroid) {
        return await _files.invokeMethod<bool>('showDownloads') ?? false;
      }
      if (Platform.isMacOS) {
        return await _files.invokeMethod<bool>('reveal', {
              'path': file.location,
              'bookmark': file.bookmark,
            }) ??
            false;
      }
      if (Platform.isIOS) return await _openInFilesApp(file.location);
      if (Platform.isWindows) {
        // Explorer answers 1 even when it opened the window.
        await Process.run('explorer.exe', ['/select,', file.location]);
        return true;
      }
      return await _showOnLinux(file.location);
    } on Object {
      return false;
    }
  }

  /// The file manager's FileManager1 D-Bus call selects the file (Nautilus, Dolphin,
  /// Nemo, Thunar…); without one the folder opens.
  static Future<bool> _showOnLinux(String path) async {
    try {
      final shown = await Process.run('dbus-send', [
        '--session',
        '--print-reply',
        '--dest=org.freedesktop.FileManager1',
        '--type=method_call',
        '/org/freedesktop/FileManager1',
        'org.freedesktop.FileManager1.ShowItems',
        'array:string:${Uri.file(path)}',
        'string:',
      ]);
      if (shown.exitCode == 0) return true;
    } on ProcessException {
      // No dbus-send: open the folder instead.
    }
    return launchUrl(
      Uri.directory(File(path).parent.path),
      mode: LaunchMode.externalApplication,
    );
  }

  /// The Files app at [path], which must be in the app's Documents folder.
  static Future<bool> _openInFilesApp(String path) => launchUrl(
    Uri.parse('shareddocuments://${Uri.file(path).path}'),
    mode: LaunchMode.externalApplication,
  );

  @override
  Future<bool> openSavedFile(SavedFile file, String? mimeType) async {
    try {
      if (Platform.isAndroid) {
        return await _files.invokeMethod<bool>('open', {
              'uri': file.location,
              'mime': mimeType ?? _mimeOf(file.name),
            }) ??
            false;
      }
      if (Platform.isMacOS) {
        return await _files.invokeMethod<bool>('open', {
              'path': file.location,
              'bookmark': file.bookmark,
            }) ??
            false;
      }
      // iOS has no "open in the default app": the Files app shows the file and offers
      // the apps that can open it.
      if (Platform.isIOS) return await _openInFilesApp(file.location);
      return await launch(Uri.file(file.location));
    } on Object {
      return false;
    }
  }

  @override
  String get showInFolderLabel =>
      showInFolderLabelFor(Platform.operatingSystem);
}

/// What "show in folder" is called on [os] (`Platform.operatingSystem`).
String showInFolderLabelFor(String os) => switch (os) {
  'macos' => 'Show in Finder',
  'windows' => 'Show in Explorer',
  'ios' => 'Show in Files',
  'android' => 'Show in Downloads',
  _ => 'Show in folder',
};

/// A path in [dir] for [name] that no file has yet: `name`, `name (1)`, `name (2)`…
Future<String> _freePath(String dir, String name) async {
  final dot = name.lastIndexOf('.');
  final (stem, ext) = dot > 0
      ? (name.substring(0, dot), name.substring(dot))
      : (name, '');
  var path = '$dir/$name';
  for (var n = 1; await File(path).exists(); n++) {
    path = '$dir/$stem ($n)$ext';
  }
  return path;
}

String _basename(String path) =>
    path.split(RegExp(r'[/\\]')).lastWhere((part) => part.isNotEmpty);

Future<void> _deleteQuietly(Directory dir) async {
  try {
    await dir.delete(recursive: true);
  } on FileSystemException {
    // The cache is cleaned up anyway.
  }
}

/// A type for a file the server gave none for, so Android can pick an app.
String _mimeOf(String name) => switch (name.toLowerCase().split('.').last) {
  'pdf' => 'application/pdf',
  'png' => 'image/png',
  'jpg' || 'jpeg' => 'image/jpeg',
  'gif' => 'image/gif',
  'webp' => 'image/webp',
  'svg' => 'image/svg+xml',
  'mp4' => 'video/mp4',
  'mov' => 'video/quicktime',
  'mp3' => 'audio/mpeg',
  'ogg' || 'oga' => 'audio/ogg',
  'm4a' => 'audio/mp4',
  'txt' || 'log' => 'text/plain',
  'md' => 'text/markdown',
  'html' || 'htm' => 'text/html',
  'csv' => 'text/csv',
  'json' => 'application/json',
  'zip' => 'application/zip',
  'doc' => 'application/msword',
  'docx' =>
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xls' => 'application/vnd.ms-excel',
  'xlsx' => 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'ppt' => 'application/vnd.ms-powerpoint',
  'pptx' =>
    'application/vnd.openxmlformats-officedocument.presentationml.presentation',
  'apk' => 'application/vnd.android.package-archive',
  _ => 'application/octet-stream',
};

/// [name] without path separators or other characters a file system may refuse.
String safeFilename(String name) {
  final safe = name.replaceAll(RegExp(r'[/\\:*?"<>|\x00-\x1f]'), '_').trim();
  return safe.isEmpty || safe == '.' || safe == '..' ? 'file' : safe;
}

/// For tests: remembers what was asked.
final class FakeFileActions implements FileActions {
  /// What [askSavePath] answers.
  String? savePath = '/saved/file';
  final launched = <Uri>[];

  /// What [pickFiles] answers.
  List<PendingFile> picked = const [];

  /// What [readFiles] gives for each path.
  final files = <String, PendingFile>{};

  /// What is on the clipboard.
  Uint8List? clipboard;

  /// What [pickFiles] and [pickMedia] throw instead, if set: a pick that fails.
  Exception? pickError;

  @override
  Future<List<PendingFile>> pickFiles() async => _picked(picked);

  List<PendingFile> _picked(List<PendingFile> files) {
    if (pickError case final error?) throw error;
    return files;
  }

  /// What [pickMedia], [takePhoto] and [recordVideo] answer.
  List<PendingFile> pickedMedia = const [];
  List<PendingFile> photo = const [];
  List<PendingFile> video = const [];

  @override
  Future<List<PendingFile>> pickMedia() async => _picked(pickedMedia);

  @override
  Future<List<PendingFile>> takePhoto() async => photo;

  @override
  Future<List<PendingFile>> recordVideo() async => video;

  @override
  Future<List<PendingFile>> readFiles(List<String> paths) async => [
    for (final path in paths) ?files[path],
  ];

  @override
  Future<Uint8List?> clipboardImage() async => clipboard;

  @override
  Future<List<String>> clipboardFiles() async => const [];

  /// What [copyImage] put on the clipboard.
  Uint8List? copiedImage;

  @override
  Future<void> copyImage(Uint8List png) async => copiedImage = png;

  @override
  Future<String> tempPathFor(String filename) async =>
      '/tmp/open/${safeFilename(filename)}';

  @override
  Future<String?> askSavePath(String filename) async => savePath;

  /// What [canAskSavePath] answers.
  var canSave = true;

  @override
  bool get canAskSavePath => canSave;

  /// What [writeText] wrote, by path.
  final written = <String, String>{};

  @override
  Future<void> writeText(String path, String text) async =>
      written[path] = text;

  @override
  Future<bool> launch(Uri uri) async {
    launched.add(uri);
    return true;
  }

  /// Kept copies that are gone, by location.
  final gone = <String>{};

  /// What [showInFolder] and [openSavedFile] were asked for.
  final shownInFolder = <SavedFile>[];
  final openedSaved = <SavedFile>[];

  @override
  Future<SavedFile?> keepFile(
    String filename,
    String? mimeType,
    Future<void> Function(String path) write,
  ) async {
    final path = savePath;
    if (path == null) return null;
    await write(path);
    return SavedFile(location: path, name: path.split('/').last, place: path);
  }

  @override
  Future<bool> savedFileExists(SavedFile file) async =>
      !gone.contains(file.location);

  @override
  Future<bool> showInFolder(SavedFile file) async {
    shownInFolder.add(file);
    return true;
  }

  @override
  Future<bool> openSavedFile(SavedFile file, String? mimeType) async {
    openedSaved.add(file);
    return true;
  }

  @override
  String get showInFolderLabel => 'Show in folder';
}
