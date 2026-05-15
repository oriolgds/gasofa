package com.oriolgds.gasofa

import android.os.Bundle
import androidx.activity.enableEdgeToEdge
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.google.android.play.core.integrity.IntegrityManagerFactory
import com.google.android.play.core.integrity.IntegrityTokenRequest

class MainActivity : FlutterFragmentActivity() {
    private val CHANNEL = "com.oriolgds.gasofa/play_integrity"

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
                        IntegrityTokenRequest.builder().setNonce(nonce).build()
                    )

                    integrityTokenResponse.addOnSuccessListener { response ->
                        result.success(response.token())
                    }.addOnFailureListener { e ->
                        result.error("INTEGRITY_ERROR", e.message, null)
                    }
                } catch (e: Exception) {
                    result.error("INTEGRITY_EXCEPTION", e.message, null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
