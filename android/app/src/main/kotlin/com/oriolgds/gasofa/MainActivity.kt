package com.oriolgds.gasofa

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import android.util.Log
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.IntegrityTokenRequest
import com.google.android.play.core.integrity.IntegrityServiceException

class MainActivity : FlutterFragmentActivity() {
    private val CHANNEL = "com.oriolgds.gasofa/play_integrity"
    private val GOOGLE_CLOUD_PROJECT_NUMBER = 857404000973L

    override fun onCreate(savedInstanceState: Bundle?) {
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "requestIntegrityToken") {
                val nonce = call.argument<String>("nonce")
                
                if (nonce == null) {
                    result.error("INVALID_ARGUMENT", "Nonce is required", null)
                    return@setMethodCallHandler
                }

                try {
                    val integrityManager = IntegrityManagerFactory.create(applicationContext)
                    val integrityTokenResponse = integrityManager.requestIntegrityToken(
                        IntegrityTokenRequest.builder()
                            .setCloudProjectNumber(GOOGLE_CLOUD_PROJECT_NUMBER)
                            .setNonce(nonce)
                            .build()
                    )

                    integrityTokenResponse.addOnSuccessListener { response ->
                        result.success(response.token())
                    }.addOnFailureListener { e ->
                        val errorCode = if (e is IntegrityServiceException) e.errorCode else null
                        Log.e("MainActivity", "Play Integrity request failed (code=$errorCode): ${e.message}", e)
                        result.error("INTEGRITY_ERROR", "ErrorCode $errorCode: ${e.message}", null)
                    }
                } catch (e: Exception) {
                    Log.e("MainActivity", "Play Integrity exception: ${e.message}", e)
                    result.error("INTEGRITY_EXCEPTION", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
