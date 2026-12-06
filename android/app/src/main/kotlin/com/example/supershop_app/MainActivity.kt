package com.example.supershop_app

import android.Manifest
import android.bluetooth.BluetoothManager
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.UUID
import java.util.concurrent.Executors

class MainActivity: FlutterActivity() {
    private val worker = Executors.newSingleThreadExecutor()
    private var pending: Pair<io.flutter.plugin.common.MethodCall, MethodChannel.Result>? = null
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "restaurant_pos/bluetooth").setMethodCallHandler { call, result ->
            if (call.method != "paired" && call.method != "print") { result.notImplemented(); return@setMethodCallHandler }
            if (Build.VERSION.SDK_INT >= 31 && checkSelfPermission(Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED) {
                if (pending != null) { result.error("BUSY", "Permission request in progress", null); return@setMethodCallHandler }
                pending = Pair(call, result)
                requestPermissions(arrayOf(Manifest.permission.BLUETOOTH_CONNECT), 901)
            } else execute(call, result)
        }
    }
    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == 901) {
            val task = pending ?: return
            pending = null
            if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) execute(task.first, task.second)
            else task.second.error("PERMISSION", "Nearby devices permission denied", null)
        }
    }
    @Suppress("MissingPermission")
    private fun execute(call: io.flutter.plugin.common.MethodCall, result: MethodChannel.Result) {
        worker.execute {
            try {
                val adapter = getSystemService(BluetoothManager::class.java)?.adapter ?: error("Bluetooth not supported")
                check(adapter.isEnabled) { "Turn Bluetooth on" }
                if (call.method == "paired") {
                    val devices = adapter.bondedDevices.map { mapOf("name" to (it.name ?: "Unknown"), "address" to it.address) }
                    runOnUiThread { result.success(devices) }
                } else {
                    val address = call.argument<String>("address") ?: error("No printer address")
                    val bytes = call.argument<ByteArray>("bytes") ?: error("No print data")
                    val device = adapter.bondedDevices.firstOrNull { it.address == address } ?: error("Pair the printer in Android settings first")
                    device.createRfcommSocketToServiceRecord(UUID.fromString("00001101-0000-1000-8000-00805F9B34FB")).use { socket ->
                        socket.connect()
                        socket.outputStream.write(bytes)
                        socket.outputStream.flush()
                    }
                    runOnUiThread { result.success(null) }
                }
            } catch (e: Exception) { runOnUiThread { result.error("BLUETOOTH", e.message ?: "Printing failed", null) } }
        }
    }
    override fun onDestroy() { worker.shutdown(); super.onDestroy() }
}
