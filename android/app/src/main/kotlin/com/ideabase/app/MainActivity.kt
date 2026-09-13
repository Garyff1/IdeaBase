package com.ideabase.app

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.provider.OpenableColumns
import java.io.File
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "ideabase/files"
    private val pickBackupRequest = 4107
    private val pickImageRequest = 4108
    private var pendingResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickBackupFile" -> pickBackupFile(result)
                    "pickImageFile" -> pickImageFile(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun pickBackupFile(result: MethodChannel.Result) {
        launchPicker(
            result,
            pickBackupRequest,
            "*/*",
            arrayOf(
                "application/json",
                "text/json",
                "application/zip",
                "application/x-zip-compressed"
            )
        )
    }

    private fun pickImageFile(result: MethodChannel.Result) {
        launchPicker(
            result,
            pickImageRequest,
            "image/*",
            arrayOf("image/jpeg", "image/png", "image/webp")
        )
    }

    private fun launchPicker(
        result: MethodChannel.Result,
        requestCode: Int,
        mimeType: String,
        mimeTypes: Array<String>
    ) {
        if (pendingResult != null) {
            result.error("busy", "正在选择文件", null)
            return
        }
        pendingResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = mimeType
            putExtra(Intent.EXTRA_MIME_TYPES, mimeTypes)
        }
        try {
            startActivityForResult(intent, requestCode)
        } catch (error: Exception) {
            pendingResult = null
            result.error("open_failed", "无法打开文件选择器", error.message)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode != pickBackupRequest && requestCode != pickImageRequest) return

        val result = pendingResult ?: return
        pendingResult = null
        if (resultCode != Activity.RESULT_OK) {
            result.success(null)
            return
        }

        val uri: Uri? = data?.data
        if (uri == null) {
            result.success(null)
            return
        }

        try {
            val displayName = queryDisplayName(uri) ?: "ideabase_backup"
            val extension = displayName.substringAfterLast('.', "")
                .replace(Regex("[^A-Za-z0-9]"), "")
                .take(8)
            val suffix = if (extension.isEmpty()) "" else ".$extension"
            val prefix = if (requestCode == pickImageRequest) "selected_image" else "selected_backup"
            val target = File(cacheDir, "${prefix}_${System.currentTimeMillis()}$suffix")
            contentResolver.openInputStream(uri)?.use { input ->
                target.outputStream().use { output -> input.copyTo(output) }
            } ?: throw IllegalStateException("无法读取所选文件")
            result.success(target.absolutePath)
        } catch (error: Exception) {
            result.error("read_failed", "无法读取备份文件", error.message)
        }
    }

    private fun queryDisplayName(uri: Uri): String? {
        return contentResolver.query(
            uri,
            arrayOf(OpenableColumns.DISPLAY_NAME),
            null,
            null,
            null
        )?.use { cursor ->
            if (cursor.moveToFirst()) cursor.getString(0) else null
        }
    }
}
