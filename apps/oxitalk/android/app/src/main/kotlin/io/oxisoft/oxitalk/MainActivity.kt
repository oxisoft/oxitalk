package io.oxisoft.oxitalk

import android.app.DownloadManager
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.content.pm.verify.domain.DomainVerificationManager
import android.content.pm.verify.domain.DomainVerificationUserState
import android.net.Uri
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.provider.DocumentsContract
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.provider.Settings
import android.util.Log
import android.webkit.MimeTypeMap
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * The app, and the target of Android's share sheet: what another app shares (files, images,
 * videos, text, links) is copied into the app's cache, since the content:// grant ends with
 * the share, and handed to Flutter on the "io.oxisoft.oxitalk/share" channel: Flutter asks
 * with takeShared; sharedArrived tells it something came while it runs.
 *
 * Also the target of matrix.to and matrix: links (VIEW intents): the link waits for Flutter
 * on the "io.oxisoft.oxitalk/links" channel (takeLink; linkArrived while it runs), which also
 * tells whether the user let OxiTalk open matrix.to links (opensMatrixTo) and opens that
 * system setting (openLinkSettings).
 *
 * Saving a chat file goes on the "io.oxisoft.oxitalk/files" channel: saveToDownloads copies
 * a file the app wrote into Downloads/OxiTalk through the MediaStore (no storage permission
 * for the app's own files) and answers its content:// address; exists, open (the system's
 * app for it) and showDownloads (the Files app at that folder) work on that address.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var links: MethodChannel? = null

    /** The last link opened with the app, until Flutter takes it; main thread only. */
    private var pendingLink: String? = null
    private val copier = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    /** Copied paths and text waiting for Flutter; touched on the main thread only. */
    private val pendingPaths = mutableListOf<String>()
    private var pendingText = ""

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeShared" -> result.success(takePending())
                    else -> result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, FILES).setMethodCallHandler {
                call, result ->
            when (call.method) {
                "saveToDownloads" -> {
                    val path = call.argument<String>("path")
                    val name = call.argument<String>("name")
                    if (path == null || name == null) {
                        result.error("args", "path and name are needed", null)
                    } else {
                        copier.execute {
                            val saved = try {
                                saveToDownloads(File(path), safeName(name))
                            } catch (e: Exception) {
                                Log.w("OxiTalk", "Can't save to Downloads: ${e.javaClass.simpleName}")
                                null
                            }
                            main.post {
                                if (saved == null) {
                                    result.error("save", "can't save to Downloads", null)
                                } else {
                                    result.success(saved)
                                }
                            }
                        }
                    }
                }
                "exists" -> result.success(exists(Uri.parse(call.argument<String>("uri") ?: "")))
                "open" -> result.success(
                    open(
                        Uri.parse(call.argument<String>("uri") ?: ""),
                        call.argument<String>("mime") ?: "*/*",
                    ),
                )
                "showDownloads" -> result.success(showDownloads())
                else -> result.notImplemented()
            }
        }
        links = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, LINKS).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "takeLink" -> {
                        result.success(pendingLink)
                        pendingLink = null
                    }
                    "opensMatrixTo" -> result.success(opensMatrixTo())
                    "openLinkSettings" -> {
                        openLinkSettings()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    /**
     * Whether matrix.to links open here: Android 12+ opens unverified web links in the
     * browser until the user selects the app for them (Open by default).
     */
    private fun opensMatrixTo(): Boolean {
        val manager = getSystemService(DomainVerificationManager::class.java) ?: return false
        val state: DomainVerificationUserState? = try {
            manager.getDomainVerificationUserState(packageName)
        } catch (e: Exception) {
            null
        }
        if (state == null) return false
        if (!state.isLinkHandlingAllowed) return false
        return when (state.hostToStateMap[MATRIX_TO]) {
            DomainVerificationUserState.DOMAIN_STATE_SELECTED,
            DomainVerificationUserState.DOMAIN_STATE_VERIFIED -> true
            else -> false
        }
    }

    private fun openLinkSettings() {
        val intent = Intent(
            Settings.ACTION_APP_OPEN_BY_DEFAULT_SETTINGS,
            Uri.parse("package:$packageName"),
        )
        try {
            startActivity(intent)
        } catch (e: Exception) {
            startActivity(
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.parse("package:$packageName"),
                ),
            )
        }
    }

    /** A matrix.to or matrix: link from a VIEW intent, kept for Flutter; `true` if it was one. */
    private fun receiveLink(intent: Intent): Boolean {
        if (intent.action != Intent.ACTION_VIEW) return false
        val uri = intent.data ?: return false
        val isLink = uri.scheme == "matrix" ||
            ((uri.scheme == "https" || uri.scheme == "http") && uri.host == MATRIX_TO)
        if (!isLink) return false
        // Handled once: a later recreation of the activity must not open it again.
        intent.action = Intent.ACTION_MAIN
        pendingLink = uri.toString()
        links?.invokeMethod("linkArrived", null)
        return true
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        // Before Flutter starts the core: its HTTPS client needs Android's trust manager.
        TlsInit.ensure(this)
        super.onCreate(savedInstanceState)
        // Not again when Android recreates the activity (rotation, back from the background).
        if (savedInstanceState == null) receive(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        receive(intent)
    }

    override fun onDestroy() {
        copier.shutdown()
        super.onDestroy()
    }

    private fun takePending(): Map<String, Any>? {
        if (pendingPaths.isEmpty() && pendingText.isEmpty()) return null
        val shared = mapOf("paths" to pendingPaths.toList(), "text" to pendingText)
        pendingPaths.clear()
        pendingText = ""
        return shared
    }

    private fun receive(intent: Intent?) {
        if (intent == null) return
        if (receiveLink(intent)) return
        val action = intent.action
        if (action != Intent.ACTION_SEND && action != Intent.ACTION_SEND_MULTIPLE) return
        val uris = sharedUris(intent, action)
        val text = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()?.trim() ?: ""
        // Handled once: a later recreation of the activity must not share it again.
        intent.action = Intent.ACTION_MAIN
        if (uris.isEmpty() && text.isEmpty()) return
        copier.execute {
            val paths = copyToCache(uris)
            main.post {
                pendingPaths.addAll(paths)
                if (text.isNotEmpty()) {
                    pendingText = if (pendingText.isEmpty()) text else "$pendingText\n$text"
                }
                channel?.invokeMethod("sharedArrived", null)
            }
        }
    }

    private fun sharedUris(intent: Intent, action: String): List<Uri> {
        val uris = mutableListOf<Uri>()
        if (action == Intent.ACTION_SEND) {
            intent.getParcelableExtra(Intent.EXTRA_STREAM, Uri::class.java)?.let(uris::add)
        } else {
            intent.getParcelableArrayListExtra(Intent.EXTRA_STREAM, Uri::class.java)
                ?.let(uris::addAll)
        }
        // Some apps put the files only in the clip data.
        if (uris.isEmpty()) {
            val clip = intent.clipData
            if (clip != null) {
                for (i in 0 until clip.itemCount) clip.getItemAt(i).uri?.let(uris::add)
            }
        }
        return uris.distinct()
    }

    /** Copies [uris] into cache/shared/<time>/, each under its own name; old shares go. */
    private fun copyToCache(uris: List<Uri>): List<String> {
        if (uris.isEmpty()) return emptyList()
        val root = File(cacheDir, "shared")
        val dayAgo = System.currentTimeMillis() - 24 * 60 * 60 * 1000
        root.listFiles()?.filter { it.lastModified() < dayAgo }?.forEach { it.deleteRecursively() }
        val dir = File(root, System.currentTimeMillis().toString())
        dir.mkdirs()
        val paths = mutableListOf<String>()
        for ((index, uri) in uris.withIndex()) {
            try {
                // Only content the sharing app grants; never a file:// path into our own data.
                if (uri.scheme != "content") continue
                val name = safeName(displayName(uri) ?: "shared-${index + 1}")
                var file = File(dir, name)
                var n = 1
                while (file.exists()) file = File(dir, "${n++}-$name")
                val input = contentResolver.openInputStream(uri) ?: continue
                input.use { stream -> file.outputStream().use { stream.copyTo(it) } }
                paths.add(file.absolutePath)
            } catch (e: Exception) {
                Log.w("OxiTalk", "Can't copy a shared file: ${e.javaClass.simpleName}")
            }
        }
        return paths
    }

    /** Copies [file] into Downloads/OxiTalk; its address and the name Android gave it. */
    private fun saveToDownloads(file: File, name: String): Map<String, String>? {
        // The type the name's extension stands for, not the sender's: for a type whose own
        // extension differs (server.log sent as text/plain) the MediaStore adds one
        // ("server.log.txt"). Opening uses the sender's type.
        val extension = name.substringAfterLast('.', "").lowercase()
        val storedMime = MimeTypeMap.getSingleton().getMimeTypeFromExtension(extension)
            ?: "application/octet-stream"
        val values = ContentValues().apply {
            put(MediaStore.Downloads.DISPLAY_NAME, name)
            put(MediaStore.Downloads.MIME_TYPE, storedMime)
            put(MediaStore.Downloads.RELATIVE_PATH, "$DOWNLOADS_DIR/")
            put(MediaStore.Downloads.IS_PENDING, 1)
        }
        val resolver = contentResolver
        val uri = resolver.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, values) ?: return null
        try {
            val output = resolver.openOutputStream(uri) ?: throw IllegalStateException("no stream")
            output.use { out -> file.inputStream().use { it.copyTo(out) } }
            resolver.update(
                uri,
                ContentValues().apply { put(MediaStore.Downloads.IS_PENDING, 0) },
                null,
                null,
            )
        } catch (e: Exception) {
            resolver.delete(uri, null, null)
            throw e
        }
        // Android renames a second "report.pdf" to "report (1).pdf".
        return mapOf("uri" to uri.toString(), "name" to (displayName(uri) ?: name))
    }

    /** Whether the saved file at [uri] is still there (the user may have deleted it). */
    private fun exists(uri: Uri): Boolean {
        if (uri.scheme != "content") return false
        return try {
            contentResolver.query(uri, arrayOf(MediaStore.MediaColumns._ID), null, null, null)
                ?.use { it.moveToFirst() } ?: false
        } catch (e: Exception) {
            false
        }
    }

    /** Opens the saved file at [uri] in the app the user picks for [mime]. */
    private fun open(uri: Uri, mime: String): Boolean {
        if (uri.scheme != "content") return false
        val intent = Intent(Intent.ACTION_VIEW).apply {
            setDataAndType(uri, mime)
            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
        }
        return try {
            startActivity(intent)
            true
        } catch (e: ActivityNotFoundException) {
            // No app for this type: let the user pick any.
            try {
                startActivity(
                    Intent(Intent.ACTION_VIEW).apply {
                        setDataAndType(uri, "*/*")
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    },
                )
                true
            } catch (e: ActivityNotFoundException) {
                false
            }
        }
    }

    /** The Files app at Downloads/OxiTalk, or the system's Downloads list. */
    private fun showDownloads(): Boolean {
        val folder = DocumentsContract.buildDocumentUri(
            "com.android.externalstorage.documents",
            "primary:$DOWNLOADS_DIR",
        )
        val intents = listOf(
            Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(folder, DocumentsContract.Document.MIME_TYPE_DIR)
            },
            Intent(DownloadManager.ACTION_VIEW_DOWNLOADS),
        )
        for (intent in intents) {
            try {
                startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                return true
            } catch (e: Exception) {
                // Try the next.
            }
        }
        return false
    }

    private fun displayName(uri: Uri): String? {
        val name = try {
            contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
                ?.use { cursor ->
                    if (cursor.moveToFirst() && !cursor.isNull(0)) cursor.getString(0) else null
                }
        } catch (e: Exception) {
            null
        }
        return name ?: uri.lastPathSegment
    }

    private fun safeName(name: String): String {
        val safe = name.substringAfterLast('/')
            .replace(Regex("[\\\\:*?\"<>|\\x00-\\x1f]"), "_")
            .trim()
        return if (safe.isEmpty() || safe == "." || safe == "..") "file" else safe
    }

    companion object {
        private const val CHANNEL = "io.oxisoft.oxitalk/share"
        private const val LINKS = "io.oxisoft.oxitalk/links"
        private const val FILES = "io.oxisoft.oxitalk/files"
        private const val DOWNLOADS_DIR = "Download/OxiTalk"
        private const val MATRIX_TO = "matrix.to"
    }
}
