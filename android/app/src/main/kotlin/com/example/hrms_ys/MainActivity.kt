package com.tys.eattendanceapp

import android.net.Uri
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, OfficeExitGeofence.channel
        ).setMethodCallHandler { call, result ->
            OfficeExitGeofence.handle(this, call, result)
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger, "com.tys.hrms/document_ocr"
        ).setMethodCallHandler { call, result ->
            if (call.method != "recognize") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val path = call.argument<String>("path")
            if (path.isNullOrBlank()) {
                result.error("invalid_image", "Image path is missing.", null)
                return@setMethodCallHandler
            }
            val image = try {
                InputImage.fromFilePath(applicationContext, Uri.fromFile(File(path)))
            } catch (_: IOException) {
                result.error("invalid_image", "Could not open the image.", null)
                return@setMethodCallHandler
            }
            val recognizer = TextRecognition.getClient(TextRecognizerOptions.DEFAULT_OPTIONS)
            recognizer.process(image)
                .addOnSuccessListener { result.success(it.text) }
                .addOnFailureListener { result.error("ocr_failed", "Could not read image text.", null) }
                .addOnCanceledListener { result.error("ocr_cancelled", "Image scan was cancelled.", null) }
                .addOnCompleteListener { recognizer.close() }
        }
    }
}
