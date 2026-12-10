// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Tests override this (no keyring in CI).

@ProviderFor(secretStore)
final secretStoreProvider = SecretStoreProvider._();

/// Tests override this (no keyring in CI).

final class SecretStoreProvider
    extends $FunctionalProvider<SecretStore, SecretStore, SecretStore>
    with $Provider<SecretStore> {
  /// Tests override this (no keyring in CI).
  SecretStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'secretStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$secretStoreHash();

  @$internal
  @override
  $ProviderElement<SecretStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SecretStore create(Ref ref) {
    return secretStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SecretStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SecretStore>(value),
    );
  }
}

String _$secretStoreHash() => r'f6ba1ced2e985c77ee9b83ea18f3bf60168186cd';

/// Tests override this with fakes.

@ProviderFor(clientFactory)
final clientFactoryProvider = ClientFactoryProvider._();

/// Tests override this with fakes.

final class ClientFactoryProvider
    extends
        $FunctionalProvider<
          MatrixClientFactory,
          MatrixClientFactory,
          MatrixClientFactory
        >
    with $Provider<MatrixClientFactory> {
  /// Tests override this with fakes.
  ClientFactoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'clientFactoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$clientFactoryHash();

  @$internal
  @override
  $ProviderElement<MatrixClientFactory> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MatrixClientFactory create(Ref ref) {
    return clientFactory(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MatrixClientFactory value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MatrixClientFactory>(value),
    );
  }
}

String _$clientFactoryHash() => r'faa6039222f420e578c1d1d8b6803a0a4ac54181';

/// Set by `main` (and by tests): it is started before the app.

@ProviderFor(diagnostics)
final diagnosticsProvider = DiagnosticsProvider._();

/// Set by `main` (and by tests): it is started before the app.

final class DiagnosticsProvider
    extends $FunctionalProvider<Diagnostics, Diagnostics, Diagnostics>
    with $Provider<Diagnostics> {
  /// Set by `main` (and by tests): it is started before the app.
  DiagnosticsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'diagnosticsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$diagnosticsHash();

  @$internal
  @override
  $ProviderElement<Diagnostics> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Diagnostics create(Ref ref) {
    return diagnostics(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Diagnostics value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Diagnostics>(value),
    );
  }
}

String _$diagnosticsHash() => r'748c8d8e39bccb5f5a046f3816c861999580ef47';

/// Set by `main` (and by tests), next to the app's other data.

@ProviderFor(accountPictures)
final accountPicturesProvider = AccountPicturesProvider._();

/// Set by `main` (and by tests), next to the app's other data.

final class AccountPicturesProvider
    extends
        $FunctionalProvider<AccountPictures, AccountPictures, AccountPictures>
    with $Provider<AccountPictures> {
  /// Set by `main` (and by tests), next to the app's other data.
  AccountPicturesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountPicturesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountPicturesHash();

  @$internal
  @override
  $ProviderElement<AccountPictures> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AccountPictures create(Ref ref) {
    return accountPictures(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AccountPictures value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AccountPictures>(value),
    );
  }
}

String _$accountPicturesHash() => r'dabfd006d018417ea32ec566486eb4b70dec098e';

/// Set by `main` (and by tests), next to the app's other data.

@ProviderFor(collapsedSectionsStore)
final collapsedSectionsStoreProvider = CollapsedSectionsStoreProvider._();

/// Set by `main` (and by tests), next to the app's other data.

final class CollapsedSectionsStoreProvider
    extends
        $FunctionalProvider<
          CollapsedSections,
          CollapsedSections,
          CollapsedSections
        >
    with $Provider<CollapsedSections> {
  /// Set by `main` (and by tests), next to the app's other data.
  CollapsedSectionsStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'collapsedSectionsStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$collapsedSectionsStoreHash();

  @$internal
  @override
  $ProviderElement<CollapsedSections> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CollapsedSections create(Ref ref) {
    return collapsedSectionsStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CollapsedSections value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CollapsedSections>(value),
    );
  }
}

String _$collapsedSectionsStoreHash() =>
    r'0dfdf980ba74e5b8a7587e9092e8d69bc6a05120';

/// Set by `main` (and by tests), next to the app's other data.

@ProviderFor(savedFilesStore)
final savedFilesStoreProvider = SavedFilesStoreProvider._();

/// Set by `main` (and by tests), next to the app's other data.

final class SavedFilesStoreProvider
    extends $FunctionalProvider<SavedFiles, SavedFiles, SavedFiles>
    with $Provider<SavedFiles> {
  /// Set by `main` (and by tests), next to the app's other data.
  SavedFilesStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'savedFilesStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$savedFilesStoreHash();

  @$internal
  @override
  $ProviderElement<SavedFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SavedFiles create(Ref ref) {
    return savedFilesStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SavedFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SavedFiles>(value),
    );
  }
}

String _$savedFilesStoreHash() => r'b3cbc2008db5130f989070f453bab1adc27a3c84';

/// Where [account]'s chat file [source] was saved on this device, if it still is there;
/// one that is gone is forgotten.

@ProviderFor(savedFile)
final savedFileProvider = SavedFileFamily._();

/// Where [account]'s chat file [source] was saved on this device, if it still is there;
/// one that is gone is forgotten.

final class SavedFileProvider
    extends
        $FunctionalProvider<
          AsyncValue<SavedFile?>,
          SavedFile?,
          FutureOr<SavedFile?>
        >
    with $FutureModifier<SavedFile?>, $FutureProvider<SavedFile?> {
  /// Where [account]'s chat file [source] was saved on this device, if it still is there;
  /// one that is gone is forgotten.
  SavedFileProvider._({
    required SavedFileFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'savedFileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$savedFileHash();

  @override
  String toString() {
    return r'savedFileProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<SavedFile?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<SavedFile?> create(Ref ref) {
    final argument = this.argument as (String, String);
    return savedFile(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is SavedFileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$savedFileHash() => r'aa760a01d8bbced6b0a0e752e67ed73c04c5cbca';

/// Where [account]'s chat file [source] was saved on this device, if it still is there;
/// one that is gone is forgotten.

final class SavedFileFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<SavedFile?>, (String, String)> {
  SavedFileFamily._()
    : super(
        retry: null,
        name: r'savedFileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Where [account]'s chat file [source] was saved on this device, if it still is there;
  /// one that is gone is forgotten.

  SavedFileProvider call(String account, String source) =>
      SavedFileProvider._(argument: (account, source), from: this);

  @override
  String toString() => r'savedFileProvider';
}

/// Tests override this; there is no file dialog in a test.

@ProviderFor(pickImage)
final pickImageProvider = PickImageProvider._();

/// Tests override this; there is no file dialog in a test.

final class PickImageProvider
    extends $FunctionalProvider<PickImage, PickImage, PickImage>
    with $Provider<PickImage> {
  /// Tests override this; there is no file dialog in a test.
  PickImageProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pickImageProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pickImageHash();

  @$internal
  @override
  $ProviderElement<PickImage> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PickImage create(Ref ref) {
    return pickImage(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PickImage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PickImage>(value),
    );
  }
}

String _$pickImageHash() => r'd8c8d529428e93da90f3903ecdcc1306cc3492fe';

/// Set by `main` (and by tests), next to the app's other data.

@ProviderFor(uiPrefs)
final uiPrefsProvider = UiPrefsProvider._();

/// Set by `main` (and by tests), next to the app's other data.

final class UiPrefsProvider
    extends $FunctionalProvider<UiPrefs, UiPrefs, UiPrefs>
    with $Provider<UiPrefs> {
  /// Set by `main` (and by tests), next to the app's other data.
  UiPrefsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'uiPrefsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$uiPrefsHash();

  @$internal
  @override
  $ProviderElement<UiPrefs> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UiPrefs create(Ref ref) {
    return uiPrefs(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UiPrefs value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UiPrefs>(value),
    );
  }
}

String _$uiPrefsHash() => r'e6b1ef2897799025e1ddca5fa35cfee69d3eb77c';

/// Whether the chat list is narrowed to pictures and short names.

@ProviderFor(NarrowList)
final narrowListProvider = NarrowListProvider._();

/// Whether the chat list is narrowed to pictures and short names.
final class NarrowListProvider extends $NotifierProvider<NarrowList, bool> {
  /// Whether the chat list is narrowed to pictures and short names.
  NarrowListProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'narrowListProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$narrowListHash();

  @$internal
  @override
  NarrowList create() => NarrowList();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$narrowListHash() => r'a845f7a9f19625e5fe2bb3a4eab8832838cd736c';

/// Whether the chat list is narrowed to pictures and short names.

abstract class _$NarrowList extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the account rail is hidden.

@ProviderFor(RailHidden)
final railHiddenProvider = RailHiddenProvider._();

/// Whether the account rail is hidden.
final class RailHiddenProvider extends $NotifierProvider<RailHidden, bool> {
  /// Whether the account rail is hidden.
  RailHiddenProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'railHiddenProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$railHiddenHash();

  @$internal
  @override
  RailHidden create() => RailHidden();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$railHiddenHash() => r'afde9cef7393203d2a851e7379701218314a6223';

/// Whether the account rail is hidden.

abstract class _$RailHidden extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The width the chat list was dragged to on a wide window; null for the default.

@ProviderFor(ListWidth)
final listWidthProvider = ListWidthProvider._();

/// The width the chat list was dragged to on a wide window; null for the default.
final class ListWidthProvider extends $NotifierProvider<ListWidth, double?> {
  /// The width the chat list was dragged to on a wide window; null for the default.
  ListWidthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'listWidthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$listWidthHash();

  @$internal
  @override
  ListWidth create() => ListWidth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double?>(value),
    );
  }
}

String _$listWidthHash() => r'400311501c353924d27c41215a73ea9841536561';

/// The width the chat list was dragged to on a wide window; null for the default.

abstract class _$ListWidth extends $Notifier<double?> {
  double? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double?, double?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double?, double?>,
              double?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The width the thread pane was dragged to on a wide window; null for the default.

@ProviderFor(ThreadWidth)
final threadWidthProvider = ThreadWidthProvider._();

/// The width the thread pane was dragged to on a wide window; null for the default.
final class ThreadWidthProvider
    extends $NotifierProvider<ThreadWidth, double?> {
  /// The width the thread pane was dragged to on a wide window; null for the default.
  ThreadWidthProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'threadWidthProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$threadWidthHash();

  @$internal
  @override
  ThreadWidth create() => ThreadWidth();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double?>(value),
    );
  }
}

String _$threadWidthHash() => r'4fec1af659b0704295ed68e17c709969c4a79e09';

/// The width the thread pane was dragged to on a wide window; null for the default.

abstract class _$ThreadWidth extends $Notifier<double?> {
  double? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double?, double?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double?, double?>,
              double?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether messages are sent formatted from their markdown, as Element sends them.

@ProviderFor(UseMarkdown)
final useMarkdownProvider = UseMarkdownProvider._();

/// Whether messages are sent formatted from their markdown, as Element sends them.
final class UseMarkdownProvider extends $NotifierProvider<UseMarkdown, bool> {
  /// Whether messages are sent formatted from their markdown, as Element sends them.
  UseMarkdownProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'useMarkdownProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$useMarkdownHash();

  @$internal
  @override
  UseMarkdown create() => UseMarkdown();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$useMarkdownHash() => r'4ba820f57ca3b191e9f1394b28d67d500c5e3b59';

/// Whether messages are sent formatted from their markdown, as Element sends them.

abstract class _$UseMarkdown extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the user's typing is shown to the others in the chat.

@ProviderFor(SendTyping)
final sendTypingProvider = SendTypingProvider._();

/// Whether the user's typing is shown to the others in the chat.
final class SendTypingProvider extends $NotifierProvider<SendTyping, bool> {
  /// Whether the user's typing is shown to the others in the chat.
  SendTypingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'sendTypingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$sendTypingHash();

  @$internal
  @override
  SendTyping create() => SendTyping();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$sendTypingHash() => r'e510795c448f95c910f869647daf6ffe7b4171ce';

/// Whether the user's typing is shown to the others in the chat.

abstract class _$SendTyping extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Light, dark, or as the system has it (the default).

@ProviderFor(AppTheme)
final appThemeProvider = AppThemeProvider._();

/// Light, dark, or as the system has it (the default).
final class AppThemeProvider extends $NotifierProvider<AppTheme, ThemeMode> {
  /// Light, dark, or as the system has it (the default).
  AppThemeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appThemeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appThemeHash();

  @$internal
  @override
  AppTheme create() => AppTheme();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ThemeMode value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ThemeMode>(value),
    );
  }
}

String _$appThemeHash() => r'2eb3f71ed96246679fb4f16132ddc71245053064';

/// Light, dark, or as the system has it (the default).

abstract class _$AppTheme extends $Notifier<ThemeMode> {
  ThemeMode build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ThemeMode, ThemeMode>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ThemeMode, ThemeMode>,
              ThemeMode,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether typed emoticons like `:)` become emoji.

@ProviderFor(ReplaceEmoticons)
final replaceEmoticonsProvider = ReplaceEmoticonsProvider._();

/// Whether typed emoticons like `:)` become emoji.
final class ReplaceEmoticonsProvider
    extends $NotifierProvider<ReplaceEmoticons, bool> {
  /// Whether typed emoticons like `:)` become emoji.
  ReplaceEmoticonsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'replaceEmoticonsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$replaceEmoticonsHash();

  @$internal
  @override
  ReplaceEmoticons create() => ReplaceEmoticons();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$replaceEmoticonsHash() => r'dea53c9fc385e1ef096955b5466cd631a2a7e665';

/// Whether typed emoticons like `:)` become emoji.

abstract class _$ReplaceEmoticons extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Whether the timeline shows who joined, left or changed their profile.

@ProviderFor(ShowMembershipEvents)
final showMembershipEventsProvider = ShowMembershipEventsProvider._();

/// Whether the timeline shows who joined, left or changed their profile.
final class ShowMembershipEventsProvider
    extends $NotifierProvider<ShowMembershipEvents, bool> {
  /// Whether the timeline shows who joined, left or changed their profile.
  ShowMembershipEventsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'showMembershipEventsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$showMembershipEventsHash();

  @$internal
  @override
  ShowMembershipEvents create() => ShowMembershipEvents();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$showMembershipEventsHash() =>
    r'5d5d55c49b781d741c0ed38c7d2e0d137348d082';

/// Whether the timeline shows who joined, left or changed their profile.

abstract class _$ShowMembershipEvents extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// Who is typing in [account]'s rooms: room ID → names.

@ProviderFor(typing)
final typingProvider = TypingFamily._();

/// Who is typing in [account]'s rooms: room ID → names.

final class TypingProvider
    extends
        $FunctionalProvider<
          AsyncValue<Map<String, List<String>>>,
          Map<String, List<String>>,
          Stream<Map<String, List<String>>>
        >
    with
        $FutureModifier<Map<String, List<String>>>,
        $StreamProvider<Map<String, List<String>>> {
  /// Who is typing in [account]'s rooms: room ID → names.
  TypingProvider._({
    required TypingFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'typingProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$typingHash();

  @override
  String toString() {
    return r'typingProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Map<String, List<String>>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<Map<String, List<String>>> create(Ref ref) {
    final argument = this.argument as String;
    return typing(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is TypingProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$typingHash() => r'b4efffffc411d66ffcaab482e89233a7c18c14dc';

/// Who is typing in [account]'s rooms: room ID → names.

final class TypingFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Map<String, List<String>>>, String> {
  TypingFamily._()
    : super(
        retry: null,
        name: r'typingProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Who is typing in [account]'s rooms: room ID → names.

  TypingProvider call(String account) =>
      TypingProvider._(argument: account, from: this);

  @override
  String toString() => r'typingProvider';
}

/// `main` sets the real window; tests and phones have none of the app's own.

@ProviderFor(windowControls)
final windowControlsProvider = WindowControlsProvider._();

/// `main` sets the real window; tests and phones have none of the app's own.

final class WindowControlsProvider
    extends $FunctionalProvider<WindowControls, WindowControls, WindowControls>
    with $Provider<WindowControls> {
  /// `main` sets the real window; tests and phones have none of the app's own.
  WindowControlsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'windowControlsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$windowControlsHash();

  @$internal
  @override
  $ProviderElement<WindowControls> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  WindowControls create(Ref ref) {
    return windowControls(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(WindowControls value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<WindowControls>(value),
    );
  }
}

String _$windowControlsHash() => r'246db448059665fbaf7cde179475521ceecc96bb';

/// Set by `main` (and by tests), next to the app's other data.

@ProviderFor(mediaPrefs)
final mediaPrefsProvider = MediaPrefsProvider._();

/// Set by `main` (and by tests), next to the app's other data.

final class MediaPrefsProvider
    extends $FunctionalProvider<MediaPrefs, MediaPrefs, MediaPrefs>
    with $Provider<MediaPrefs> {
  /// Set by `main` (and by tests), next to the app's other data.
  MediaPrefsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaPrefsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaPrefsHash();

  @$internal
  @override
  $ProviderElement<MediaPrefs> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  MediaPrefs create(Ref ref) {
    return mediaPrefs(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MediaPrefs value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MediaPrefs>(value),
    );
  }
}

String _$mediaPrefsHash() => r'65d023d886efd66c1f355c76e7dd14f74cb273cc';

/// Tests override this: no file dialogs or other apps in a test.

@ProviderFor(fileActions)
final fileActionsProvider = FileActionsProvider._();

/// Tests override this: no file dialogs or other apps in a test.

final class FileActionsProvider
    extends $FunctionalProvider<FileActions, FileActions, FileActions>
    with $Provider<FileActions> {
  /// Tests override this: no file dialogs or other apps in a test.
  FileActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'fileActionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$fileActionsHash();

  @$internal
  @override
  $ProviderElement<FileActions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  FileActions create(Ref ref) {
    return fileActions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(FileActions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<FileActions>(value),
    );
  }
}

String _$fileActionsHash() => r'c270e8ecbb8d9ba4aa491959a66157880cb73109';

/// How long cached media is kept, in days (`null`: forever); applied to every account.

@ProviderFor(MediaRetention)
final mediaRetentionProvider = MediaRetentionProvider._();

/// How long cached media is kept, in days (`null`: forever); applied to every account.
final class MediaRetentionProvider
    extends $NotifierProvider<MediaRetention, int?> {
  /// How long cached media is kept, in days (`null`: forever); applied to every account.
  MediaRetentionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'mediaRetentionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$mediaRetentionHash();

  @$internal
  @override
  MediaRetention create() => MediaRetention();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int?>(value),
    );
  }
}

String _$mediaRetentionHash() => r'a6e1416f61816c9faa032399e51df718c3c199c8';

/// How long cached media is kept, in days (`null`: forever); applied to every account.

abstract class _$MediaRetention extends $Notifier<int?> {
  int? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int?, int?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int?, int?>,
              int?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// What the login form suggests.

@ProviderFor(defaultServer)
final defaultServerProvider = DefaultServerProvider._();

/// What the login form suggests.

final class DefaultServerProvider
    extends $FunctionalProvider<String, String, String>
    with $Provider<String> {
  /// What the login form suggests.
  DefaultServerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'defaultServerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$defaultServerHash();

  @$internal
  @override
  $ProviderElement<String> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String create(Ref ref) {
    return defaultServer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$defaultServerHash() => r'87c06ddbf7a0996cbee9c7cdafaf646fde203c47';

/// The accounts. Starts by restoring the saved ones; all of them sync all the time.

@ProviderFor(Accounts)
final accountsProvider = AccountsProvider._();

/// The accounts. Starts by restoring the saved ones; all of them sync all the time.
final class AccountsProvider
    extends $AsyncNotifierProvider<Accounts, AccountsState> {
  /// The accounts. Starts by restoring the saved ones; all of them sync all the time.
  AccountsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'accountsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$accountsHash();

  @$internal
  @override
  Accounts create() => Accounts();
}

String _$accountsHash() => r'e969814f73bb12e7c098a9fcc27c26207b28a762';

/// The accounts. Starts by restoring the saved ones; all of them sync all the time.

abstract class _$Accounts extends $AsyncNotifier<AccountsState> {
  FutureOr<AccountsState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<AccountsState>, AccountsState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<AccountsState>, AccountsState>,
              AsyncValue<AccountsState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The user ID of the account in front, or `null` when there are none.

@ProviderFor(activeAccount)
final activeAccountProvider = ActiveAccountProvider._();

/// The user ID of the account in front, or `null` when there are none.

final class ActiveAccountProvider
    extends $FunctionalProvider<String?, String?, String?>
    with $Provider<String?> {
  /// The user ID of the account in front, or `null` when there are none.
  ActiveAccountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'activeAccountProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$activeAccountHash();

  @$internal
  @override
  $ProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  String? create(Ref ref) {
    return activeAccount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$activeAccountHash() => r'6e1641153bbe8c536d7a9a8bf88892b9add5de52';

@ProviderFor(syncStatus)
final syncStatusProvider = SyncStatusFamily._();

final class SyncStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<SyncStatus>,
          SyncStatus,
          Stream<SyncStatus>
        >
    with $FutureModifier<SyncStatus>, $StreamProvider<SyncStatus> {
  SyncStatusProvider._({
    required SyncStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'syncStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$syncStatusHash();

  @override
  String toString() {
    return r'syncStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<SyncStatus> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<SyncStatus> create(Ref ref) {
    final argument = this.argument as String;
    return syncStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SyncStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$syncStatusHash() => r'987fdbdba3f33203be123d96e148e4e68e12a7fd';

final class SyncStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<SyncStatus>, String> {
  SyncStatusFamily._()
    : super(
        retry: null,
        name: r'syncStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SyncStatusProvider call(String account) =>
      SyncStatusProvider._(argument: account, from: this);

  @override
  String toString() => r'syncStatusProvider';
}

/// The account's verification status; [VerificationStatus.unknown] once it is gone.

@ProviderFor(verificationStatus)
final verificationStatusProvider = VerificationStatusFamily._();

/// The account's verification status; [VerificationStatus.unknown] once it is gone.

final class VerificationStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<VerificationStatus>,
          VerificationStatus,
          Stream<VerificationStatus>
        >
    with
        $FutureModifier<VerificationStatus>,
        $StreamProvider<VerificationStatus> {
  /// The account's verification status; [VerificationStatus.unknown] once it is gone.
  VerificationStatusProvider._({
    required VerificationStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'verificationStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$verificationStatusHash();

  @override
  String toString() {
    return r'verificationStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<VerificationStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<VerificationStatus> create(Ref ref) {
    final argument = this.argument as String;
    return verificationStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is VerificationStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$verificationStatusHash() =>
    r'8dbe39669d1f5f03329730a604c1143114ee8b42';

/// The account's verification status; [VerificationStatus.unknown] once it is gone.

final class VerificationStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<VerificationStatus>, String> {
  VerificationStatusFamily._()
    : super(
        retry: null,
        name: r'verificationStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The account's verification status; [VerificationStatus.unknown] once it is gone.

  VerificationStatusProvider call(String account) =>
      VerificationStatusProvider._(argument: account, from: this);

  @override
  String toString() => r'verificationStatusProvider';
}

@ProviderFor(verificationRequests)
final verificationRequestsProvider = VerificationRequestsFamily._();

final class VerificationRequestsProvider
    extends
        $FunctionalProvider<
          AsyncValue<VerificationRequest>,
          VerificationRequest,
          Stream<VerificationRequest>
        >
    with
        $FutureModifier<VerificationRequest>,
        $StreamProvider<VerificationRequest> {
  VerificationRequestsProvider._({
    required VerificationRequestsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'verificationRequestsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$verificationRequestsHash();

  @override
  String toString() {
    return r'verificationRequestsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<VerificationRequest> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<VerificationRequest> create(Ref ref) {
    final argument = this.argument as String;
    return verificationRequests(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is VerificationRequestsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$verificationRequestsHash() =>
    r'267a100b872cf1f50537d3675b2b3d1ebf4fd9b5';

final class VerificationRequestsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<VerificationRequest>, String> {
  VerificationRequestsFamily._()
    : super(
        retry: null,
        name: r'verificationRequestsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  VerificationRequestsProvider call(String account) =>
      VerificationRequestsProvider._(argument: account, from: this);

  @override
  String toString() => r'verificationRequestsProvider';
}

@ProviderFor(profile)
final profileProvider = ProfileFamily._();

final class ProfileProvider
    extends $FunctionalProvider<AsyncValue<Profile>, Profile, Stream<Profile>>
    with $FutureModifier<Profile>, $StreamProvider<Profile> {
  ProfileProvider._({
    required ProfileFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'profileProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$profileHash();

  @override
  String toString() {
    return r'profileProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Profile> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Profile> create(Ref ref) {
    final argument = this.argument as String;
    return profile(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ProfileProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$profileHash() => r'3103e9a1c0d9000b8338136774ca4f6c7c5c7600';

final class ProfileFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Profile>, String> {
  ProfileFamily._()
    : super(
        retry: null,
        name: r'profileProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  ProfileProvider call(String account) =>
      ProfileProvider._(argument: account, from: this);

  @override
  String toString() => r'profileProvider';
}

/// The account's recovery and key backup; unknown once it is gone.

@ProviderFor(encryptionStatus)
final encryptionStatusProvider = EncryptionStatusFamily._();

/// The account's recovery and key backup; unknown once it is gone.

final class EncryptionStatusProvider
    extends
        $FunctionalProvider<
          AsyncValue<EncryptionStatus>,
          EncryptionStatus,
          Stream<EncryptionStatus>
        >
    with $FutureModifier<EncryptionStatus>, $StreamProvider<EncryptionStatus> {
  /// The account's recovery and key backup; unknown once it is gone.
  EncryptionStatusProvider._({
    required EncryptionStatusFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'encryptionStatusProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$encryptionStatusHash();

  @override
  String toString() {
    return r'encryptionStatusProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<EncryptionStatus> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<EncryptionStatus> create(Ref ref) {
    final argument = this.argument as String;
    return encryptionStatus(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is EncryptionStatusProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$encryptionStatusHash() => r'd24c1351fca19a8059af5d204eaa4cd44430c63a';

/// The account's recovery and key backup; unknown once it is gone.

final class EncryptionStatusFamily extends $Family
    with $FunctionalFamilyOverride<Stream<EncryptionStatus>, String> {
  EncryptionStatusFamily._()
    : super(
        retry: null,
        name: r'encryptionStatusProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The account's recovery and key backup; unknown once it is gone.

  EncryptionStatusProvider call(String account) =>
      EncryptionStatusProvider._(argument: account, from: this);

  @override
  String toString() => r'encryptionStatusProvider';
}

/// What the account's homeserver tells about itself, asked when first watched and again
/// when invalidated (Refresh, Try again). A failure isn't retried by itself: each try is a
/// dozen requests to the server, so the user decides.

@ProviderFor(serverInfo)
final serverInfoProvider = ServerInfoFamily._();

/// What the account's homeserver tells about itself, asked when first watched and again
/// when invalidated (Refresh, Try again). A failure isn't retried by itself: each try is a
/// dozen requests to the server, so the user decides.

final class ServerInfoProvider
    extends
        $FunctionalProvider<
          AsyncValue<ServerInfo>,
          ServerInfo,
          FutureOr<ServerInfo>
        >
    with $FutureModifier<ServerInfo>, $FutureProvider<ServerInfo> {
  /// What the account's homeserver tells about itself, asked when first watched and again
  /// when invalidated (Refresh, Try again). A failure isn't retried by itself: each try is a
  /// dozen requests to the server, so the user decides.
  ServerInfoProvider._({
    required ServerInfoFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'serverInfoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serverInfoHash();

  @override
  String toString() {
    return r'serverInfoProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<ServerInfo> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<ServerInfo> create(Ref ref) {
    final argument = this.argument as String;
    return serverInfo(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ServerInfoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serverInfoHash() => r'5fde179b6bf9af81d3442f14c613ff8e65b60483';

/// What the account's homeserver tells about itself, asked when first watched and again
/// when invalidated (Refresh, Try again). A failure isn't retried by itself: each try is a
/// dozen requests to the server, so the user decides.

final class ServerInfoFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ServerInfo>, String> {
  ServerInfoFamily._()
    : super(
        retry: _noRetry,
        name: r'serverInfoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the account's homeserver tells about itself, asked when first watched and again
  /// when invalidated (Refresh, Try again). A failure isn't retried by itself: each try is a
  /// dozen requests to the server, so the user decides.

  ServerInfoProvider call(String account) =>
      ServerInfoProvider._(argument: account, from: this);

  @override
  String toString() => r'serverInfoProvider';
}

/// Whether [account] administers its homeserver; asks only the homeserver.

@ProviderFor(serverAdmin)
final serverAdminProvider = ServerAdminFamily._();

/// Whether [account] administers its homeserver; asks only the homeserver.

final class ServerAdminProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether [account] administers its homeserver; asks only the homeserver.
  ServerAdminProvider._({
    required ServerAdminFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'serverAdminProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serverAdminHash();

  @override
  String toString() {
    return r'serverAdminProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    final argument = this.argument as String;
    return serverAdmin(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ServerAdminProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serverAdminHash() => r'1831866df4a8df78a0d74a6a5a1d3dce97a877d2';

/// Whether [account] administers its homeserver; asks only the homeserver.

final class ServerAdminFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<bool>, String> {
  ServerAdminFamily._()
    : super(
        retry: _noRetry,
        name: r'serverAdminProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether [account] administers its homeserver; asks only the homeserver.

  ServerAdminProvider call(String account) =>
      ServerAdminProvider._(argument: account, from: this);

  @override
  String toString() => r'serverAdminProvider';
}

/// Whether [account], when it administers its server, compares the server's versions
/// with the latest releases; on unless turned off, kept per account on this device.

@ProviderFor(ServerUpdateCheck)
final serverUpdateCheckProvider = ServerUpdateCheckFamily._();

/// Whether [account], when it administers its server, compares the server's versions
/// with the latest releases; on unless turned off, kept per account on this device.
final class ServerUpdateCheckProvider
    extends $NotifierProvider<ServerUpdateCheck, bool> {
  /// Whether [account], when it administers its server, compares the server's versions
  /// with the latest releases; on unless turned off, kept per account on this device.
  ServerUpdateCheckProvider._({
    required ServerUpdateCheckFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'serverUpdateCheckProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serverUpdateCheckHash();

  @override
  String toString() {
    return r'serverUpdateCheckProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  ServerUpdateCheck create() => ServerUpdateCheck();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ServerUpdateCheckProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serverUpdateCheckHash() => r'02e8f7b56fa253fe24d57a28623402022200130f';

/// Whether [account], when it administers its server, compares the server's versions
/// with the latest releases; on unless turned off, kept per account on this device.

final class ServerUpdateCheckFamily extends $Family
    with $ClassFamilyOverride<ServerUpdateCheck, bool, bool, bool, String> {
  ServerUpdateCheckFamily._()
    : super(
        retry: null,
        name: r'serverUpdateCheckProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether [account], when it administers its server, compares the server's versions
  /// with the latest releases; on unless turned off, kept per account on this device.

  ServerUpdateCheckProvider call(String account) =>
      ServerUpdateCheckProvider._(argument: account, from: this);

  @override
  String toString() => r'serverUpdateCheckProvider';
}

/// Whether [account], when it administers its server, compares the server's versions
/// with the latest releases; on unless turned off, kept per account on this device.

abstract class _$ServerUpdateCheck extends $Notifier<bool> {
  late final _$args = ref.$arg as String;
  String get account => _$args;

  bool build(String account);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The latest release of [project] for [account]'s server, with [installed] compared;
/// `null` unless the account administers the server and has the check on, so other users
/// never contact the release pages. Kept for an hour.

@ProviderFor(releaseCheck)
final releaseCheckProvider = ReleaseCheckFamily._();

/// The latest release of [project] for [account]'s server, with [installed] compared;
/// `null` unless the account administers the server and has the check on, so other users
/// never contact the release pages. Kept for an hour.

final class ReleaseCheckProvider
    extends
        $FunctionalProvider<
          AsyncValue<ReleaseCheck?>,
          ReleaseCheck?,
          FutureOr<ReleaseCheck?>
        >
    with $FutureModifier<ReleaseCheck?>, $FutureProvider<ReleaseCheck?> {
  /// The latest release of [project] for [account]'s server, with [installed] compared;
  /// `null` unless the account administers the server and has the check on, so other users
  /// never contact the release pages. Kept for an hour.
  ReleaseCheckProvider._({
    required ReleaseCheckFamily super.from,
    required (String, String, String?) super.argument,
  }) : super(
         retry: _noRetry,
         name: r'releaseCheckProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$releaseCheckHash();

  @override
  String toString() {
    return r'releaseCheckProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ReleaseCheck?> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<ReleaseCheck?> create(Ref ref) {
    final argument = this.argument as (String, String, String?);
    return releaseCheck(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is ReleaseCheckProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$releaseCheckHash() => r'80efc6063a94e62eb75fcda814b6ed3d44cc51c8';

/// The latest release of [project] for [account]'s server, with [installed] compared;
/// `null` unless the account administers the server and has the check on, so other users
/// never contact the release pages. Kept for an hour.

final class ReleaseCheckFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<ReleaseCheck?>,
          (String, String, String?)
        > {
  ReleaseCheckFamily._()
    : super(
        retry: _noRetry,
        name: r'releaseCheckProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The latest release of [project] for [account]'s server, with [installed] compared;
  /// `null` unless the account administers the server and has the check on, so other users
  /// never contact the release pages. Kept for an hour.

  ReleaseCheckProvider call(
    String account,
    String project,
    String? installed,
  ) => ReleaseCheckProvider._(
    argument: (account, project, installed),
    from: this,
  );

  @override
  String toString() => r'releaseCheckProvider';
}

/// The call services [account]'s homeserver offers (empty: calls can't start there), asked
/// when watched and when invalidated; a failure isn't retried by itself.

@ProviderFor(callServices)
final callServicesProvider = CallServicesFamily._();

/// The call services [account]'s homeserver offers (empty: calls can't start there), asked
/// when watched and when invalidated; a failure isn't retried by itself.

final class CallServicesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// The call services [account]'s homeserver offers (empty: calls can't start there), asked
  /// when watched and when invalidated; a failure isn't retried by itself.
  CallServicesProvider._({
    required CallServicesFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'callServicesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$callServicesHash();

  @override
  String toString() {
    return r'callServicesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return callServices(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is CallServicesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$callServicesHash() => r'82b2beccc6551c50fa555b036fecc538da1a177d';

/// The call services [account]'s homeserver offers (empty: calls can't start there), asked
/// when watched and when invalidated; a failure isn't retried by itself.

final class CallServicesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  CallServicesFamily._()
    : super(
        retry: _noRetry,
        name: r'callServicesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The call services [account]'s homeserver offers (empty: calls can't start there), asked
  /// when watched and when invalidated; a failure isn't retried by itself.

  CallServicesProvider call(String account) =>
      CallServicesProvider._(argument: account, from: this);

  @override
  String toString() => r'callServicesProvider';
}

/// The Jitsi server [account]'s homeserver names for group calls (`null`: none), asked when
/// watched and when invalidated; the core asks the server once per session.

@ProviderFor(jitsiDomain)
final jitsiDomainProvider = JitsiDomainFamily._();

/// The Jitsi server [account]'s homeserver names for group calls (`null`: none), asked when
/// watched and when invalidated; the core asks the server once per session.

final class JitsiDomainProvider
    extends $FunctionalProvider<AsyncValue<String?>, String?, FutureOr<String?>>
    with $FutureModifier<String?>, $FutureProvider<String?> {
  /// The Jitsi server [account]'s homeserver names for group calls (`null`: none), asked when
  /// watched and when invalidated; the core asks the server once per session.
  JitsiDomainProvider._({
    required JitsiDomainFamily super.from,
    required String super.argument,
  }) : super(
         retry: _noRetry,
         name: r'jitsiDomainProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$jitsiDomainHash();

  @override
  String toString() {
    return r'jitsiDomainProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<String?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<String?> create(Ref ref) {
    final argument = this.argument as String;
    return jitsiDomain(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is JitsiDomainProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$jitsiDomainHash() => r'300c25fcd015198ce113c7b8bfb7a0f9a4ae8e2c';

/// The Jitsi server [account]'s homeserver names for group calls (`null`: none), asked when
/// watched and when invalidated; the core asks the server once per session.

final class JitsiDomainFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<String?>, String> {
  JitsiDomainFamily._()
    : super(
        retry: _noRetry,
        name: r'jitsiDomainProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The Jitsi server [account]'s homeserver names for group calls (`null`: none), asked when
  /// watched and when invalidated; the core asks the server once per session.

  JitsiDomainProvider call(String account) =>
      JitsiDomainProvider._(argument: account, from: this);

  @override
  String toString() => r'jitsiDomainProvider';
}

/// The account's devices, this one first; follows every change while it is watched.

@ProviderFor(AccountDevices)
final accountDevicesProvider = AccountDevicesFamily._();

/// The account's devices, this one first; follows every change while it is watched.
final class AccountDevicesProvider
    extends $AsyncNotifierProvider<AccountDevices, List<Device>> {
  /// The account's devices, this one first; follows every change while it is watched.
  AccountDevicesProvider._({
    required AccountDevicesFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'accountDevicesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$accountDevicesHash();

  @override
  String toString() {
    return r'accountDevicesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  AccountDevices create() => AccountDevices();

  @override
  bool operator ==(Object other) {
    return other is AccountDevicesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$accountDevicesHash() => r'82c40ae1afd392b5fc9ff906ba4a01fdc65565e8';

/// The account's devices, this one first; follows every change while it is watched.

final class AccountDevicesFamily extends $Family
    with
        $ClassFamilyOverride<
          AccountDevices,
          AsyncValue<List<Device>>,
          List<Device>,
          FutureOr<List<Device>>,
          String
        > {
  AccountDevicesFamily._()
    : super(
        retry: null,
        name: r'accountDevicesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The account's devices, this one first; follows every change while it is watched.

  AccountDevicesProvider call(String account) =>
      AccountDevicesProvider._(argument: account, from: this);

  @override
  String toString() => r'accountDevicesProvider';
}

/// The account's devices, this one first; follows every change while it is watched.

abstract class _$AccountDevices extends $AsyncNotifier<List<Device>> {
  late final _$args = ref.$arg as String;
  String get account => _$args;

  FutureOr<List<Device>> build(String account);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<Device>>, List<Device>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<Device>>, List<Device>>,
              AsyncValue<List<Device>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// The picture at [mxcUrl] (`mxc://`), as a thumbnail about [size] pixels wide. Kept while
/// shown and for [pictureKeptFor] after; a failed load is tried again the next time it is
/// shown.

@ProviderFor(picture)
final pictureProvider = PictureFamily._();

/// The picture at [mxcUrl] (`mxc://`), as a thumbnail about [size] pixels wide. Kept while
/// shown and for [pictureKeptFor] after; a failed load is tried again the next time it is
/// shown.

final class PictureProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// The picture at [mxcUrl] (`mxc://`), as a thumbnail about [size] pixels wide. Kept while
  /// shown and for [pictureKeptFor] after; a failed load is tried again the next time it is
  /// shown.
  PictureProvider._({
    required PictureFamily super.from,
    required (String, String, int) super.argument,
  }) : super(
         retry: null,
         name: r'pictureProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pictureHash();

  @override
  String toString() {
    return r'pictureProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as (String, String, int);
    return picture(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is PictureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pictureHash() => r'cbefa474086a0b26593d932b8d828e35616852ca';

/// The picture at [mxcUrl] (`mxc://`), as a thumbnail about [size] pixels wide. Kept while
/// shown and for [pictureKeptFor] after; a failed load is tried again the next time it is
/// shown.

final class PictureFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, (String, String, int)> {
  PictureFamily._()
    : super(
        retry: null,
        name: r'pictureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The picture at [mxcUrl] (`mxc://`), as a thumbnail about [size] pixels wide. Kept while
  /// shown and for [pictureKeptFor] after; a failed load is tried again the next time it is
  /// shown.

  PictureProvider call(String account, String mxcUrl, int size) =>
      PictureProvider._(argument: (account, mxcUrl, size), from: this);

  @override
  String toString() => r'pictureProvider';
}

/// The picture the user picked for [account] on this device, if any.

@ProviderFor(localPicture)
final localPictureProvider = LocalPictureFamily._();

/// The picture the user picked for [account] on this device, if any.

final class LocalPictureProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          FutureOr<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $FutureProvider<Uint8List?> {
  /// The picture the user picked for [account] on this device, if any.
  LocalPictureProvider._({
    required LocalPictureFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'localPictureProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$localPictureHash();

  @override
  String toString() {
    return r'localPictureProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List?> create(Ref ref) {
    final argument = this.argument as String;
    return localPicture(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LocalPictureProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$localPictureHash() => r'c4b9aaf0551ec5958739e4a8d9f478cec284942b';

/// The picture the user picked for [account] on this device, if any.

final class LocalPictureFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List?>, String> {
  LocalPictureFamily._()
    : super(
        retry: null,
        name: r'localPictureProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The picture the user picked for [account] on this device, if any.

  LocalPictureProvider call(String account) =>
      LocalPictureProvider._(argument: account, from: this);

  @override
  String toString() => r'localPictureProvider';
}

/// The website icon of [server], if it has one.

@ProviderFor(serverIcon)
final serverIconProvider = ServerIconFamily._();

/// The website icon of [server], if it has one.

final class ServerIconProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          FutureOr<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $FutureProvider<Uint8List?> {
  /// The website icon of [server], if it has one.
  ServerIconProvider._({
    required ServerIconFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'serverIconProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$serverIconHash();

  @override
  String toString() {
    return r'serverIconProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List?> create(Ref ref) {
    final argument = this.argument as String;
    return serverIcon(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ServerIconProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$serverIconHash() => r'f788efeed269d86f2d6d64b07092f8d7667466af';

/// The website icon of [server], if it has one.

final class ServerIconFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List?>, String> {
  ServerIconFamily._()
    : super(
        retry: null,
        name: r'serverIconProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The website icon of [server], if it has one.

  ServerIconProvider call(String server) =>
      ServerIconProvider._(argument: server, from: this);

  @override
  String toString() => r'serverIconProvider';
}

@ProviderFor(sections)
final sectionsProvider = SectionsFamily._();

final class SectionsProvider
    extends
        $FunctionalProvider<AsyncValue<Sections>, Sections, Stream<Sections>>
    with $FutureModifier<Sections>, $StreamProvider<Sections> {
  SectionsProvider._({
    required SectionsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'sectionsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$sectionsHash();

  @override
  String toString() {
    return r'sectionsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<Sections> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Sections> create(Ref ref) {
    final argument = this.argument as String;
    return sections(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is SectionsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$sectionsHash() => r'9fbcef995ac8f1bd167874ec1d216904218e3aaf';

final class SectionsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<Sections>, String> {
  SectionsFamily._()
    : super(
        retry: null,
        name: r'sectionsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  SectionsProvider call(String account) =>
      SectionsProvider._(argument: account, from: this);

  @override
  String toString() => r'sectionsProvider';
}

/// The sections of [account]'s room list that the user folded.

@ProviderFor(CollapsedSectionTags)
final collapsedSectionTagsProvider = CollapsedSectionTagsFamily._();

/// The sections of [account]'s room list that the user folded.
final class CollapsedSectionTagsProvider
    extends $AsyncNotifierProvider<CollapsedSectionTags, Set<String>> {
  /// The sections of [account]'s room list that the user folded.
  CollapsedSectionTagsProvider._({
    required CollapsedSectionTagsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'collapsedSectionTagsProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$collapsedSectionTagsHash();

  @override
  String toString() {
    return r'collapsedSectionTagsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  CollapsedSectionTags create() => CollapsedSectionTags();

  @override
  bool operator ==(Object other) {
    return other is CollapsedSectionTagsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$collapsedSectionTagsHash() =>
    r'0b98b18d84c068fdfde1aea95a3d0023a3aa797d';

/// The sections of [account]'s room list that the user folded.

final class CollapsedSectionTagsFamily extends $Family
    with
        $ClassFamilyOverride<
          CollapsedSectionTags,
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>,
          String
        > {
  CollapsedSectionTagsFamily._()
    : super(
        retry: null,
        name: r'collapsedSectionTagsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The sections of [account]'s room list that the user folded.

  CollapsedSectionTagsProvider call(String account) =>
      CollapsedSectionTagsProvider._(argument: account, from: this);

  @override
  String toString() => r'collapsedSectionTagsProvider';
}

/// The sections of [account]'s room list that the user folded.

abstract class _$CollapsedSectionTags extends $AsyncNotifier<Set<String>> {
  late final _$args = ref.$arg as String;
  String get account => _$args;

  FutureOr<Set<String>> build(String account);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<Set<String>>, Set<String>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<Set<String>>, Set<String>>,
              AsyncValue<Set<String>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// A picture of a message's file for showing it in the chat. Kept while shown and for
/// [mediaThumbnailKeptFor] after, so leaving a chat lets its pictures go.

@ProviderFor(mediaThumbnail)
final mediaThumbnailProvider = MediaThumbnailFamily._();

/// A picture of a message's file for showing it in the chat. Kept while shown and for
/// [mediaThumbnailKeptFor] after, so leaving a chat lets its pictures go.

final class MediaThumbnailProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// A picture of a message's file for showing it in the chat. Kept while shown and for
  /// [mediaThumbnailKeptFor] after, so leaving a chat lets its pictures go.
  MediaThumbnailProvider._({
    required MediaThumbnailFamily super.from,
    required (String, String, String?) super.argument,
  }) : super(
         retry: null,
         name: r'mediaThumbnailProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mediaThumbnailHash();

  @override
  String toString() {
    return r'mediaThumbnailProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as (String, String, String?);
    return mediaThumbnail(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is MediaThumbnailProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mediaThumbnailHash() => r'94d4ac6e66fd12cddd3d824a07aae75c64168cf7';

/// A picture of a message's file for showing it in the chat. Kept while shown and for
/// [mediaThumbnailKeptFor] after, so leaving a chat lets its pictures go.

final class MediaThumbnailFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<Uint8List>,
          (String, String, String?)
        > {
  MediaThumbnailFamily._()
    : super(
        retry: null,
        name: r'mediaThumbnailProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A picture of a message's file for showing it in the chat. Kept while shown and for
  /// [mediaThumbnailKeptFor] after, so leaving a chat lets its pictures go.

  MediaThumbnailProvider call(
    String account,
    String source,
    String? thumbnail,
  ) => MediaThumbnailProvider._(
    argument: (account, source, thumbnail),
    from: this,
  );

  @override
  String toString() => r'mediaThumbnailProvider';
}

/// A message's whole file, while something shows it.

@ProviderFor(mediaContent)
final mediaContentProvider = MediaContentFamily._();

/// A message's whole file, while something shows it.

final class MediaContentProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List>,
          Uint8List,
          FutureOr<Uint8List>
        >
    with $FutureModifier<Uint8List>, $FutureProvider<Uint8List> {
  /// A message's whole file, while something shows it.
  MediaContentProvider._({
    required MediaContentFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'mediaContentProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mediaContentHash();

  @override
  String toString() {
    return r'mediaContentProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<Uint8List> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<Uint8List> create(Ref ref) {
    final argument = this.argument as (String, String);
    return mediaContent(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MediaContentProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mediaContentHash() => r'a4afda7364212dea22c8a7f325fe96a3fad00901';

/// A message's whole file, while something shows it.

final class MediaContentFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Uint8List>, (String, String)> {
  MediaContentFamily._()
    : super(
        retry: null,
        name: r'mediaContentProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A message's whole file, while something shows it.

  MediaContentProvider call(String account, String source) =>
      MediaContentProvider._(argument: (account, source), from: this);

  @override
  String toString() => r'mediaContentProvider';
}

@ProviderFor(roomDetails)
final roomDetailsProvider = RoomDetailsFamily._();

final class RoomDetailsProvider
    extends
        $FunctionalProvider<
          AsyncValue<RoomDetails>,
          RoomDetails,
          FutureOr<RoomDetails>
        >
    with $FutureModifier<RoomDetails>, $FutureProvider<RoomDetails> {
  RoomDetailsProvider._({
    required RoomDetailsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'roomDetailsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomDetailsHash();

  @override
  String toString() {
    return r'roomDetailsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<RoomDetails> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RoomDetails> create(Ref ref) {
    final argument = this.argument as (String, String);
    return roomDetails(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RoomDetailsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomDetailsHash() => r'95b145362bd09fcf759bc3865efa699e58df6a86';

final class RoomDetailsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<RoomDetails>, (String, String)> {
  RoomDetailsFamily._()
    : super(
        retry: null,
        name: r'roomDetailsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RoomDetailsProvider call(String account, String roomId) =>
      RoomDetailsProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'roomDetailsProvider';
}

@ProviderFor(roomMembers)
final roomMembersProvider = RoomMembersFamily._();

final class RoomMembersProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RoomMember>>,
          List<RoomMember>,
          FutureOr<List<RoomMember>>
        >
    with $FutureModifier<List<RoomMember>>, $FutureProvider<List<RoomMember>> {
  RoomMembersProvider._({
    required RoomMembersFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'roomMembersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomMembersHash();

  @override
  String toString() {
    return r'roomMembersProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<List<RoomMember>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<RoomMember>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return roomMembers(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RoomMembersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomMembersHash() => r'822502e9721ea0928a1023118958c3309bdc6ac6';

final class RoomMembersFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<List<RoomMember>>,
          (String, String)
        > {
  RoomMembersFamily._()
    : super(
        retry: null,
        name: r'roomMembersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  RoomMembersProvider call(String account, String roomId) =>
      RoomMembersProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'roomMembersProvider';
}

/// The room's settings, as they change here or elsewhere.

@ProviderFor(roomSettings)
final roomSettingsProvider = RoomSettingsFamily._();

/// The room's settings, as they change here or elsewhere.

final class RoomSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<RoomSettings>,
          RoomSettings,
          Stream<RoomSettings>
        >
    with $FutureModifier<RoomSettings>, $StreamProvider<RoomSettings> {
  /// The room's settings, as they change here or elsewhere.
  RoomSettingsProvider._({
    required RoomSettingsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'roomSettingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomSettingsHash();

  @override
  String toString() {
    return r'roomSettingsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<RoomSettings> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<RoomSettings> create(Ref ref) {
    final argument = this.argument as (String, String);
    return roomSettings(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RoomSettingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomSettingsHash() => r'a1631a83041641e5d05b2b1be93743941c75e4be';

/// The room's settings, as they change here or elsewhere.

final class RoomSettingsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<RoomSettings>, (String, String)> {
  RoomSettingsFamily._()
    : super(
        retry: null,
        name: r'roomSettingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The room's settings, as they change here or elsewhere.

  RoomSettingsProvider call(String account, String roomId) =>
      RoomSettingsProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'roomSettingsProvider';
}

/// Whether the room is in the server's room directory; asked only when shown.

@ProviderFor(roomPublished)
final roomPublishedProvider = RoomPublishedFamily._();

/// Whether the room is in the server's room directory; asked only when shown.

final class RoomPublishedProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the room is in the server's room directory; asked only when shown.
  RoomPublishedProvider._({
    required RoomPublishedFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'roomPublishedProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomPublishedHash();

  @override
  String toString() {
    return r'roomPublishedProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    final argument = this.argument as (String, String);
    return roomPublished(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RoomPublishedProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomPublishedHash() => r'd8e5a1203d192481ac6992afcce2881a5f64e2ca';

/// Whether the room is in the server's room directory; asked only when shown.

final class RoomPublishedFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<bool>, (String, String)> {
  RoomPublishedFamily._()
    : super(
        retry: null,
        name: r'roomPublishedProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the room is in the server's room directory; asked only when shown.

  RoomPublishedProvider call(String account, String roomId) =>
      RoomPublishedProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'roomPublishedProvider';
}

/// The room's files and links, for its info screen; closed when no longer shown.

@ProviderFor(mediaTimeline)
final mediaTimelineProvider = MediaTimelineFamily._();

/// The room's files and links, for its info screen; closed when no longer shown.

final class MediaTimelineProvider
    extends
        $FunctionalProvider<
          AsyncValue<RoomTimeline>,
          RoomTimeline,
          FutureOr<RoomTimeline>
        >
    with $FutureModifier<RoomTimeline>, $FutureProvider<RoomTimeline> {
  /// The room's files and links, for its info screen; closed when no longer shown.
  MediaTimelineProvider._({
    required MediaTimelineFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'mediaTimelineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mediaTimelineHash();

  @override
  String toString() {
    return r'mediaTimelineProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<RoomTimeline> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RoomTimeline> create(Ref ref) {
    final argument = this.argument as (String, String);
    return mediaTimeline(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MediaTimelineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mediaTimelineHash() => r'13caf66f2b7e3dad83e167f005ff11ff94b952b9';

/// The room's files and links, for its info screen; closed when no longer shown.

final class MediaTimelineFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<RoomTimeline>, (String, String)> {
  MediaTimelineFamily._()
    : super(
        retry: null,
        name: r'mediaTimelineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The room's files and links, for its info screen; closed when no longer shown.

  MediaTimelineProvider call(String account, String roomId) =>
      MediaTimelineProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'mediaTimelineProvider';
}

/// As [timelineEntries], for [mediaTimeline].

@ProviderFor(mediaTimelineEntries)
final mediaTimelineEntriesProvider = MediaTimelineEntriesFamily._();

/// As [timelineEntries], for [mediaTimeline].

final class MediaTimelineEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimelineEntry>>,
          List<TimelineEntry>,
          Stream<List<TimelineEntry>>
        >
    with
        $FutureModifier<List<TimelineEntry>>,
        $StreamProvider<List<TimelineEntry>> {
  /// As [timelineEntries], for [mediaTimeline].
  MediaTimelineEntriesProvider._({
    required MediaTimelineEntriesFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'mediaTimelineEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$mediaTimelineEntriesHash();

  @override
  String toString() {
    return r'mediaTimelineEntriesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<TimelineEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TimelineEntry>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return mediaTimelineEntries(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is MediaTimelineEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$mediaTimelineEntriesHash() =>
    r'a0f7968fe974dca9de82311e6d0203ae26d7e3db';

/// As [timelineEntries], for [mediaTimeline].

final class MediaTimelineEntriesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<TimelineEntry>>,
          (String, String)
        > {
  MediaTimelineEntriesFamily._()
    : super(
        retry: null,
        name: r'mediaTimelineEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// As [timelineEntries], for [mediaTimeline].

  MediaTimelineEntriesProvider call(String account, String roomId) =>
      MediaTimelineEntriesProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'mediaTimelineEntriesProvider';
}

/// The emojis the user used lately, the last first.

@ProviderFor(recentEmojis)
final recentEmojisProvider = RecentEmojisFamily._();

/// The emojis the user used lately, the last first.

final class RecentEmojisProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          FutureOr<List<String>>
        >
    with $FutureModifier<List<String>>, $FutureProvider<List<String>> {
  /// The emojis the user used lately, the last first.
  RecentEmojisProvider._({
    required RecentEmojisFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'recentEmojisProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recentEmojisHash();

  @override
  String toString() {
    return r'recentEmojisProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<String>> create(Ref ref) {
    final argument = this.argument as String;
    return recentEmojis(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RecentEmojisProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recentEmojisHash() => r'ce98fdbe05862de6c4d8f14e375ed057fd980128';

/// The emojis the user used lately, the last first.

final class RecentEmojisFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<String>>, String> {
  RecentEmojisFamily._()
    : super(
        retry: null,
        name: r'recentEmojisProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The emojis the user used lately, the last first.

  RecentEmojisProvider call(String account) =>
      RecentEmojisProvider._(argument: account, from: this);

  @override
  String toString() => r'recentEmojisProvider';
}

/// Whether the user may delete other people's messages in the room.

@ProviderFor(canRedactOthers)
final canRedactOthersProvider = CanRedactOthersFamily._();

/// Whether the user may delete other people's messages in the room.

final class CanRedactOthersProvider
    extends $FunctionalProvider<AsyncValue<bool>, bool, FutureOr<bool>>
    with $FutureModifier<bool>, $FutureProvider<bool> {
  /// Whether the user may delete other people's messages in the room.
  CanRedactOthersProvider._({
    required CanRedactOthersFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'canRedactOthersProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$canRedactOthersHash();

  @override
  String toString() {
    return r'canRedactOthersProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<bool> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<bool> create(Ref ref) {
    final argument = this.argument as (String, String);
    return canRedactOthers(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is CanRedactOthersProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$canRedactOthersHash() => r'ca991f0671acb55003feb6f741dcf1fa20fbbceb';

/// Whether the user may delete other people's messages in the room.

final class CanRedactOthersFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<bool>, (String, String)> {
  CanRedactOthersFamily._()
    : super(
        retry: null,
        name: r'canRedactOthersProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Whether the user may delete other people's messages in the room.

  CanRedactOthersProvider call(String account, String roomId) =>
      CanRedactOthersProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'canRedactOthersProvider';
}

/// `null` until the first room list has arrived. Joined spaces aren't chats: they are left
/// out (see `spacesProvider`); an invitation to one stays, among the invites.

@ProviderFor(rooms)
final roomsProvider = RoomsFamily._();

/// `null` until the first room list has arrived. Joined spaces aren't chats: they are left
/// out (see `spacesProvider`); an invitation to one stays, among the invites.

final class RoomsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Room>?>,
          List<Room>?,
          Stream<List<Room>?>
        >
    with $FutureModifier<List<Room>?>, $StreamProvider<List<Room>?> {
  /// `null` until the first room list has arrived. Joined spaces aren't chats: they are left
  /// out (see `spacesProvider`); an invitation to one stays, among the invites.
  RoomsProvider._({
    required RoomsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'roomsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomsHash();

  @override
  String toString() {
    return r'roomsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<List<Room>?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<Room>?> create(Ref ref) {
    final argument = this.argument as String;
    return rooms(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is RoomsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomsHash() => r'a31c8590fd4524fabfb6129da431e49a4031cc57';

/// `null` until the first room list has arrived. Joined spaces aren't chats: they are left
/// out (see `spacesProvider`); an invitation to one stays, among the invites.

final class RoomsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<Room>?>, String> {
  RoomsFamily._()
    : super(
        retry: null,
        name: r'roomsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `null` until the first room list has arrived. Joined spaces aren't chats: they are left
  /// out (see `spacesProvider`); an invitation to one stays, among the invites.

  RoomsProvider call(String account) =>
      RoomsProvider._(argument: account, from: this);

  @override
  String toString() => r'roomsProvider';
}

/// What the account switcher shows: notifying unread messages plus invites, as Element X
/// counts; muted rooms count nothing.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountFamily._();

/// What the account switcher shows: notifying unread messages plus invites, as Element X
/// counts; muted rooms count nothing.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// What the account switcher shows: notifying unread messages plus invites, as Element X
  /// counts; muted rooms count nothing.
  UnreadCountProvider._({
    required UnreadCountFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'unreadCountProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @override
  String toString() {
    return r'unreadCountProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    final argument = this.argument as String;
    return unreadCount(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is UnreadCountProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$unreadCountHash() => r'177c4c530e29f78bfa754c0f6dcc4d461296cfe3';

/// What the account switcher shows: notifying unread messages plus invites, as Element X
/// counts; muted rooms count nothing.

final class UnreadCountFamily extends $Family
    with $FunctionalFamilyOverride<int, String> {
  UnreadCountFamily._()
    : super(
        retry: null,
        name: r'unreadCountProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What the account switcher shows: notifying unread messages plus invites, as Element X
  /// counts; muted rooms count nothing.

  UnreadCountProvider call(String account) =>
      UnreadCountProvider._(argument: account, from: this);

  @override
  String toString() => r'unreadCountProvider';
}

/// The account's notification settings; `null` until they are read.

@ProviderFor(notificationSettings)
final notificationSettingsProvider = NotificationSettingsFamily._();

/// The account's notification settings; `null` until they are read.

final class NotificationSettingsProvider
    extends
        $FunctionalProvider<
          AsyncValue<NotificationSettings?>,
          NotificationSettings?,
          Stream<NotificationSettings?>
        >
    with
        $FutureModifier<NotificationSettings?>,
        $StreamProvider<NotificationSettings?> {
  /// The account's notification settings; `null` until they are read.
  NotificationSettingsProvider._({
    required NotificationSettingsFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'notificationSettingsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$notificationSettingsHash();

  @override
  String toString() {
    return r'notificationSettingsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $StreamProviderElement<NotificationSettings?> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<NotificationSettings?> create(Ref ref) {
    final argument = this.argument as String;
    return notificationSettings(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is NotificationSettingsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$notificationSettingsHash() =>
    r'2bef8399b08a9d11ec728db8f46e82e1ee4f5315';

/// The account's notification settings; `null` until they are read.

final class NotificationSettingsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<NotificationSettings?>, String> {
  NotificationSettingsFamily._()
    : super(
        retry: null,
        name: r'notificationSettingsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The account's notification settings; `null` until they are read.

  NotificationSettingsProvider call(String account) =>
      NotificationSettingsProvider._(argument: account, from: this);

  @override
  String toString() => r'notificationSettingsProvider';
}

/// A room's timeline, or with [thread] the thread that starts at that event.

@ProviderFor(roomTimeline)
final roomTimelineProvider = RoomTimelineFamily._();

/// A room's timeline, or with [thread] the thread that starts at that event.

final class RoomTimelineProvider
    extends
        $FunctionalProvider<
          AsyncValue<RoomTimeline>,
          RoomTimeline,
          FutureOr<RoomTimeline>
        >
    with $FutureModifier<RoomTimeline>, $FutureProvider<RoomTimeline> {
  /// A room's timeline, or with [thread] the thread that starts at that event.
  RoomTimelineProvider._({
    required RoomTimelineFamily super.from,
    required (String, String, {String? thread}) super.argument,
  }) : super(
         retry: null,
         name: r'roomTimelineProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomTimelineHash();

  @override
  String toString() {
    return r'roomTimelineProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<RoomTimeline> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<RoomTimeline> create(Ref ref) {
    final argument = this.argument as (String, String, {String? thread});
    return roomTimeline(ref, argument.$1, argument.$2, thread: argument.thread);
  }

  @override
  bool operator ==(Object other) {
    return other is RoomTimelineProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomTimelineHash() => r'32bdfdf9924c3e45d9478a0360f88178d713f2c1';

/// A room's timeline, or with [thread] the thread that starts at that event.

final class RoomTimelineFamily extends $Family
    with
        $FunctionalFamilyOverride<
          FutureOr<RoomTimeline>,
          (String, String, {String? thread})
        > {
  RoomTimelineFamily._()
    : super(
        retry: null,
        name: r'roomTimelineProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// A room's timeline, or with [thread] the thread that starts at that event.

  RoomTimelineProvider call(String account, String roomId, {String? thread}) =>
      RoomTimelineProvider._(
        argument: (account, roomId, thread: thread),
        from: this,
      );

  @override
  String toString() => r'roomTimelineProvider';
}

/// Follows the timeline's state rather than awaiting its `future`: a logout disposes both
/// while the timeline may still be opening, and an awaited `future` then fails unhandled.

@ProviderFor(timelineEntries)
final timelineEntriesProvider = TimelineEntriesFamily._();

/// Follows the timeline's state rather than awaiting its `future`: a logout disposes both
/// while the timeline may still be opening, and an awaited `future` then fails unhandled.

final class TimelineEntriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<TimelineEntry>>,
          List<TimelineEntry>,
          Stream<List<TimelineEntry>>
        >
    with
        $FutureModifier<List<TimelineEntry>>,
        $StreamProvider<List<TimelineEntry>> {
  /// Follows the timeline's state rather than awaiting its `future`: a logout disposes both
  /// while the timeline may still be opening, and an awaited `future` then fails unhandled.
  TimelineEntriesProvider._({
    required TimelineEntriesFamily super.from,
    required (String, String, {String? thread}) super.argument,
  }) : super(
         retry: null,
         name: r'timelineEntriesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$timelineEntriesHash();

  @override
  String toString() {
    return r'timelineEntriesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<TimelineEntry>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<TimelineEntry>> create(Ref ref) {
    final argument = this.argument as (String, String, {String? thread});
    return timelineEntries(
      ref,
      argument.$1,
      argument.$2,
      thread: argument.thread,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is TimelineEntriesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$timelineEntriesHash() => r'd7555d1e1799d115b16e7e2da239fc9780a72d58';

/// Follows the timeline's state rather than awaiting its `future`: a logout disposes both
/// while the timeline may still be opening, and an awaited `future` then fails unhandled.

final class TimelineEntriesFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<List<TimelineEntry>>,
          (String, String, {String? thread})
        > {
  TimelineEntriesFamily._()
    : super(
        retry: null,
        name: r'timelineEntriesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Follows the timeline's state rather than awaiting its `future`: a logout disposes both
  /// while the timeline may still be opening, and an awaited `future` then fails unhandled.

  TimelineEntriesProvider call(
    String account,
    String roomId, {
    String? thread,
  }) => TimelineEntriesProvider._(
    argument: (account, roomId, thread: thread),
    from: this,
  );

  @override
  String toString() => r'timelineEntriesProvider';
}

/// The room's threads, for its thread list; closed when no longer shown.

@ProviderFor(threadList)
final threadListProvider = ThreadListFamily._();

/// The room's threads, for its thread list; closed when no longer shown.

final class ThreadListProvider
    extends
        $FunctionalProvider<
          AsyncValue<ThreadList>,
          ThreadList,
          FutureOr<ThreadList>
        >
    with $FutureModifier<ThreadList>, $FutureProvider<ThreadList> {
  /// The room's threads, for its thread list; closed when no longer shown.
  ThreadListProvider._({
    required ThreadListFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'threadListProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$threadListHash();

  @override
  String toString() {
    return r'threadListProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $FutureProviderElement<ThreadList> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<ThreadList> create(Ref ref) {
    final argument = this.argument as (String, String);
    return threadList(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is ThreadListProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$threadListHash() => r'fae9fcce72ee55dcc616087e38860c5020644943';

/// The room's threads, for its thread list; closed when no longer shown.

final class ThreadListFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<ThreadList>, (String, String)> {
  ThreadListFamily._()
    : super(
        retry: null,
        name: r'threadListProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The room's threads, for its thread list; closed when no longer shown.

  ThreadListProvider call(String account, String roomId) =>
      ThreadListProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'threadListProvider';
}

/// As [timelineEntries], for [threadList].

@ProviderFor(roomThreads)
final roomThreadsProvider = RoomThreadsFamily._();

/// As [timelineEntries], for [threadList].

final class RoomThreadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<RoomThread>>,
          List<RoomThread>,
          Stream<List<RoomThread>>
        >
    with $FutureModifier<List<RoomThread>>, $StreamProvider<List<RoomThread>> {
  /// As [timelineEntries], for [threadList].
  RoomThreadsProvider._({
    required RoomThreadsFamily super.from,
    required (String, String) super.argument,
  }) : super(
         retry: null,
         name: r'roomThreadsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$roomThreadsHash();

  @override
  String toString() {
    return r'roomThreadsProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<RoomThread>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<RoomThread>> create(Ref ref) {
    final argument = this.argument as (String, String);
    return roomThreads(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is RoomThreadsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$roomThreadsHash() => r'05c9dd4c286c952d0a3cce86d967b98abe5e62e7';

/// As [timelineEntries], for [threadList].

final class RoomThreadsFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<RoomThread>>, (String, String)> {
  RoomThreadsFamily._()
    : super(
        retry: null,
        name: r'roomThreadsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// As [timelineEntries], for [threadList].

  RoomThreadsProvider call(String account, String roomId) =>
      RoomThreadsProvider._(argument: (account, roomId), from: this);

  @override
  String toString() => r'roomThreadsProvider';
}
