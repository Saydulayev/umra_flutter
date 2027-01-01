package saydulayev.wien_gmail.com.umra

import android.content.Intent
import android.hardware.GeomagneticField
import android.os.Bundle
import androidx.core.view.WindowCompat
import com.android.installreferrer.api.InstallReferrerClient
import com.android.installreferrer.api.InstallReferrerStateListener
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        WindowCompat.setDecorFitsSystemWindows(window, false)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Магнитное склонение для компаса киблы: датчик отдаёт heading от
        // магнитного севера, а азимут киблы считается от истинного.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "umra/geomagnetic")
            .setMethodCallHandler { call, result ->
                if (call.method != "declination") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val lat = call.argument<Double>("latitude")
                val lng = call.argument<Double>("longitude")
                if (lat == null || lng == null) {
                    result.error("bad_args", "latitude/longitude required", null)
                    return@setMethodCallHandler
                }
                val alt = call.argument<Double>("altitude") ?: 0.0
                val field = GeomagneticField(
                    lat.toFloat(),
                    lng.toFloat(),
                    alt.toFloat(),
                    System.currentTimeMillis(),
                )
                result.success(field.declination.toDouble())
            }
        // Системное окно «Поделиться», см. shareText.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "umra/share")
            .setMethodCallHandler { call, result ->
                val text = call.arguments as? String
                if (call.method != "text" || text == null) {
                    result.notImplemented()
                    return@setMethodCallHandler
                }
                val send = Intent(Intent.ACTION_SEND)
                    .setType("text/plain")
                    .putExtra(Intent.EXTRA_TEXT, text)
                startActivity(Intent.createChooser(send, null))
                result.success(null)
            }
        // Приглашение от Google Play, см. PlayInvitation.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "umra/install_referrer")
            .setMethodCallHandler { call, result ->
                if (call.method == "read") readInstallReferrer(result) else result.notImplemented()
            }
    }

    private fun readInstallReferrer(result: MethodChannel.Result) {
        val client = InstallReferrerClient.newBuilder(this).build()
        var isAnswered = false
        fun answer(send: () -> Unit) {
            if (isAnswered) return
            isAnswered = true
            send()
        }
        val listener = object : InstallReferrerStateListener {
            override fun onInstallReferrerSetupFinished(code: Int) {
                try {
                    when (code) {
                        InstallReferrerClient.InstallReferrerResponse.OK -> {
                            val referrer = client.installReferrer.installReferrer
                            answer { result.success(referrer) }
                        }
                        // Магазина нет или он слишком старый: спрашивать снова незачем.
                        InstallReferrerClient.InstallReferrerResponse.FEATURE_NOT_SUPPORTED ->
                            answer { result.success(null) }
                        else -> answer { result.error("unavailable", "code $code", null) }
                    }
                } catch (error: Exception) {
                    answer { result.error("unavailable", error.message, null) }
                } finally {
                    client.endConnection()
                }
            }

            override fun onInstallReferrerServiceDisconnected() =
                answer { result.error("unavailable", "disconnected", null) }
        }
        try {
            client.startConnection(listener)
        } catch (error: Exception) {
            answer { result.error("unavailable", error.message, null) }
        }
    }
}
