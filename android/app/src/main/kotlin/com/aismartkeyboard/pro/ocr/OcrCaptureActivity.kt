package com.aismartkeyboard.pro.ocr

import android.content.pm.PackageManager
import android.net.Uri
import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import androidx.core.content.FileProvider
import com.aismartkeyboard.pro.ime.channels.OcrChannel
import com.google.mlkit.vision.common.InputImage
import com.google.mlkit.vision.text.TextRecognition
import com.google.mlkit.vision.text.TextRecognizerOptionsInterface
import com.google.mlkit.vision.text.devanagari.DevanagariTextRecognizerOptions
import com.google.mlkit.vision.text.latin.TextRecognizerOptions
import java.io.File

class OcrCaptureActivity : ComponentActivity() {

    private var pendingCameraUri: Uri? = null

    private val cameraLauncher =
        registerForActivityResult(ActivityResultContracts.TakePicture()) { success ->
            val uri = pendingCameraUri
            if (success && uri != null) {
                recognizeText(uri)
            } else {
                OcrChannel.emitCancelled()
                finish()
            }
        }

    private val galleryLauncher =
        registerForActivityResult(ActivityResultContracts.GetContent()) { uri ->
            if (uri != null) {
                recognizeText(uri)
            } else {
                OcrChannel.emitCancelled()
                finish()
            }
        }

    private val cameraPermissionLauncher =
        registerForActivityResult(ActivityResultContracts.RequestPermission()) { granted ->
            if (granted) {
                launchCamera()
            } else {
                OcrChannel.emitError("Camera permission denied")
                finish()
            }
        }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        when (intent.getStringExtra(EXTRA_MODE)) {
            MODE_CAMERA -> ensureCameraPermissionThenLaunch()
            MODE_GALLERY -> galleryLauncher.launch("image/*")
            else -> {
                OcrChannel.emitError("Unknown OCR capture mode")
                finish()
            }
        }
    }

    private fun ensureCameraPermissionThenLaunch() {
        val granted =
            checkSelfPermission(android.Manifest.permission.CAMERA) ==
                    PackageManager.PERMISSION_GRANTED

        if (granted) {
            launchCamera()
        } else {
            cameraPermissionLauncher.launch(android.Manifest.permission.CAMERA)
        }
    }

    private fun launchCamera() {
        val file = File.createTempFile(
            "ocr_capture_",
            ".jpg",
            cacheDir
        )

        val uri = FileProvider.getUriForFile(
            this,
            "$packageName.fileprovider",
            file
        )

        pendingCameraUri = uri
        cameraLauncher.launch(uri)
    }

    private fun recognizeText(uri: Uri) {
        try {
            val image = InputImage.fromFilePath(this, uri)

            val recognizer =
                TextRecognition.getClient(
                    recognizerOptionsFor(script)
                )

            recognizer.process(image)
                .addOnSuccessListener { visionText ->
                    OcrChannel.emitResult(visionText.text)
                    finish()
                }
                .addOnFailureListener { e ->
                    OcrChannel.emitError(
                        e.message ?: "Text recognition failed"
                    )
                    finish()
                }

        } catch (e: Exception) {
            OcrChannel.emitError(
                e.message ?: "Could not read image"
            )
            finish()
        }
    }

    private val script: String
        get() = intent.getStringExtra(EXTRA_SCRIPT)
            ?: SCRIPT_LATIN

    private fun recognizerOptionsFor(
        script: String
    ): TextRecognizerOptionsInterface {

        return when (script) {
            SCRIPT_DEVANAGARI ->
                DevanagariTextRecognizerOptions.Builder().build()

            else ->
                TextRecognizerOptions.DEFAULT_OPTIONS
        }
    }

    companion object {

        const val EXTRA_MODE = "mode"
        const val EXTRA_SCRIPT = "script"

        const val MODE_CAMERA = "camera"
        const val MODE_GALLERY = "gallery"

        const val SCRIPT_LATIN = "latin"
        const val SCRIPT_DEVANAGARI = "devanagari"
    }
}