import 'dart:convert';
import 'dart:io';

/// A chat file the user saved on this device, so the app can show it in the system's file
/// manager or open the copy without downloading it again.
final class SavedFile {
  const SavedFile({
    required this.location,
    required this.name,
    required this.place,
    this.bookmark,
  });

  /// Where the copy is: a path, or on Android a `content://` address in Downloads.
  final String location;

  /// The copy's file name, which the system may have changed (`report (1).pdf`).
  final String name;

  /// Where it is, for people: the path, `Downloads/OxiTalk`, or `Files › OxiTalk`.
  final String place;

  /// On macOS, a security-scoped bookmark (base64): the sandbox lets the app reach a
  /// file the user picked again after a restart only through it.
  final String? bookmark;

  Map<String, Object?> toJson() => {
    'location': location,
    'name': name,
    'place': place,
    'bookmark': ?bookmark,
  };

  static SavedFile? fromJson(Object? json) => switch (json) {
    {
      'location': final String location,
      'name': final String name,
      'place': final String place,
    } =>
      SavedFile(
        location: location,
        name: name,
        place: place,
        bookmark: json['bookmark'] as String?,
      ),
    _ => null,
  };

  @override
  bool operator ==(Object other) =>
      other is SavedFile &&
      other.location == location &&
      other.name == name &&
      other.place == place &&
      other.bookmark == bookmark;

  @override
  int get hashCode => Object.hash(location, name, place, bookmark);
}

/// Which chat files were saved where, per account and file (its `mxc://` source); on this
/// device only.
abstract interface class SavedFiles {
  Future<SavedFile?> read(String account, String source);

  Future<void> remember(String account, String source, SavedFile file);

  Future<void> forget(String account, String source);
}

/// The most files remembered per account; the oldest go first.
const savedFilesKept = 500;

/// Keeps them in `<dataDir>/saved_files.json`.
final class FileSavedFiles implements SavedFiles {
  FileSavedFiles(Directory dataDir)
    : _file = File('${dataDir.path}/saved_files.json');

  final File _file;

  /// Serializes the read-modify-write of the file.
  Future<void> _lock = Future.value();

  Future<Map<String, Object?>> _readAll() async {
    try {
      return jsonDecode(await _file.readAsString()) as Map<String, Object?>;
    } on Object {
      return {};
    }
  }

  @override
  Future<SavedFile?> read(String account, String source) async {
    await _lock;
    return switch ((await _readAll())[account]) {
      final Map<String, Object?> files => SavedFile.fromJson(files[source]),
      _ => null,
    };
  }

  Future<void> _change(
    String account,
    void Function(Map<String, Object?> files) change,
  ) {
    final done = _lock.then((_) async {
      final all = await _readAll();
      final files = {...?(all[account] as Map<String, Object?>?)};
      change(files);
      // A map keeps its order: the first ones are the oldest.
      while (files.length > savedFilesKept) {
        files.remove(files.keys.first);
      }
      if (files.isEmpty) {
        all.remove(account);
      } else {
        all[account] = files;
      }
      await _file.writeAsString(jsonEncode(all), flush: true);
    });
    _lock = done.catchError((Object _) {});
    return done;
  }

  @override
  Future<void> remember(String account, String source, SavedFile file) =>
      _change(account, (files) {
        files
          ..remove(source)
          ..[source] = file.toJson();
      });

  @override
  Future<void> forget(String account, String source) =>
      _change(account, (files) => files.remove(source));
}

/// For tests.
final class MemorySavedFiles implements SavedFiles {
  final values = <(String, String), SavedFile>{};

  @override
  Future<SavedFile?> read(String account, String source) async =>
      values[(account, source)];

  @override
  Future<void> remember(String account, String source, SavedFile file) async =>
      values[(account, source)] = file;

  @override
  Future<void> forget(String account, String source) async =>
      values.remove((account, source));
}
