package io.github.drayata.prokopa

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Dart hanya tahu selisih jamnya, bukan nama zona seperti "Asia/Jakarta".
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "prokopa/time_zone")
            .setMethodCallHandler { _, result -> result.success(TimeZone.getDefault().id) }
    }
}
