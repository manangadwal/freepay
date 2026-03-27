package com.freepay.app

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var ussdMethodHandler: UssdMethodHandler? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Register the USSD MethodChannel + EventChannel handler
        ussdMethodHandler = UssdMethodHandler(applicationContext, flutterEngine)
        ussdMethodHandler?.register()
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        ussdMethodHandler?.dispose()
        ussdMethodHandler = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
