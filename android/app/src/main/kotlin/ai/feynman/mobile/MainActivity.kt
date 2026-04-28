package ai.feynman.mobile

import android.util.Log
import com.adapty.flutter.AdaptyFlutterPlugin
import com.csdcorp.speech_to_text.SpeechToTextPlugin
import com.dexterous.flutterlocalnotifications.FlutterLocalNotificationsPlugin
import com.google_mlkit_commons.GoogleMlKitCommonsPlugin
import com.google_mlkit_text_recognition.GoogleMlKitTextRecognitionPlugin
import com.mr.flutter.plugin.filepicker.FilePickerPlugin
import com.tekartik.sqflite.SqflitePlugin
import dev.fluttercommunity.plus.packageinfo.PackageInfoPlugin
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugins.firebase.appcheck.FlutterFirebaseAppCheckPlugin
import io.flutter.plugins.firebase.auth.FlutterFirebaseAuthPlugin
import io.flutter.plugins.firebase.core.FlutterFirebaseCorePlugin
import io.flutter.plugins.flutter_plugin_android_lifecycle.FlutterAndroidLifecyclePlugin
import io.flutter.plugins.googlesignin.GoogleSignInPlugin
import io.flutter.plugins.imagepicker.ImagePickerPlugin
import io.flutter.plugins.pathprovider.PathProviderPlugin
import io.flutter.plugins.sharedpreferences.SharedPreferencesPlugin
import io.flutter.plugins.urllauncher.UrlLauncherPlugin
import xyz.luan.audioplayers.AudioplayersPlugin

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        if (registerGeneratedPluginsIfAvailable(flutterEngine)) {
            return
        }
        registerPluginFallbacks(flutterEngine)
    }

    private fun registerGeneratedPluginsIfAvailable(
        flutterEngine: FlutterEngine,
    ): Boolean {
        return try {
            val registrantClass = Class.forName("io.flutter.plugins.GeneratedPluginRegistrant")
            val registerMethod = registrantClass.getDeclaredMethod(
                "registerWith",
                FlutterEngine::class.java,
            )
            registerMethod.invoke(null, flutterEngine)
            true
        } catch (error: Throwable) {
            Log.w(TAG, "GeneratedPluginRegistrant missing; using manual fallback.", error)
            false
        }
    }

    private fun registerPluginFallbacks(flutterEngine: FlutterEngine) {
        with(flutterEngine.plugins) {
            add(AdaptyFlutterPlugin())
            add(AudioplayersPlugin())
            add(FilePickerPlugin())
            add(FlutterFirebaseAppCheckPlugin())
            add(FlutterFirebaseAuthPlugin())
            add(FlutterFirebaseCorePlugin())
            add(FlutterLocalNotificationsPlugin())
            add(FlutterAndroidLifecyclePlugin())
            add(GoogleMlKitCommonsPlugin())
            add(GoogleMlKitTextRecognitionPlugin())
            add(GoogleSignInPlugin())
            add(ImagePickerPlugin())
            add(PackageInfoPlugin())
            add(PathProviderPlugin())
            add(SharedPreferencesPlugin())
            add(SpeechToTextPlugin())
            add(SqflitePlugin())
            add(UrlLauncherPlugin())
        }
    }

    private companion object {
        const val TAG = "MainActivity"
    }
}
