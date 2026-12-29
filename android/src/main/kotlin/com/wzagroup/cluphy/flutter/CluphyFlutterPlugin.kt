package com.wzagroup.cluphy.flutter

import android.content.Context
import android.os.Handler
import android.os.Looper
import com.wzagroup.cluphy.Cluphy
import com.wzagroup.cluphy.CluphyConfig
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/**
 * Bridges Dart calls to the native Cluphy Android SDK. It keeps no queue or state of its own, and
 * every call replies exactly once, including on error.
 */
class CluphyFlutterPlugin : FlutterPlugin, MethodCallHandler {

    private lateinit var channel: MethodChannel
    private lateinit var context: Context
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        channel = MethodChannel(binding.binaryMessenger, "com.wzagroup.cluphy/flutter")
        channel.setMethodCallHandler(this)
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        try {
            when (call.method) {
                "initialize" -> {
                    Cluphy.setWrapper(call.string("wrapperName"), call.string("wrapperVersion"))
                    val config = CluphyConfig.Builder(call.string("writeKey"), call.string("serverUrl"))
                        .flushIntervalSeconds(call.int("flushIntervalSeconds").toLong())
                        .flushAt(call.int("flushAt"))
                        .maxQueueSize(call.int("maxQueueSize"))
                        .sessionTimeoutSeconds(call.int("sessionTimeoutSeconds").toLong())
                        .trackAppLifecycle(call.argument<Boolean>("trackAppLifecycle") ?: true)
                        .optOutByDefault(call.argument<Boolean>("optOutByDefault") ?: false)
                        .debug(call.argument<Boolean>("debug") ?: false)
                        .build()
                    Cluphy.initialize(context, config)
                    result.success(null)
                }
                "track" -> reply(result) { Cluphy.track(call.string("name"), call.map("properties")) }
                "screen" -> reply(result) { Cluphy.screen(call.string("name"), call.map("properties")) }
                "identify" -> reply(result) { Cluphy.identify(call.string("userId"), call.map("traits")) }
                "group" -> reply(result) { Cluphy.group(call.string("groupType"), call.string("groupKey"), call.map("traits")) }
                "unsetGroup" -> reply(result) { Cluphy.unsetGroup(call.string("groupType")) }
                "register" -> reply(result) { Cluphy.register(call.map("properties") ?: emptyMap()) }
                "unregister" -> reply(result) { Cluphy.unregister(call.string("key")) }
                "reset" -> reply(result) { Cluphy.reset() }
                "optOut" -> reply(result) { Cluphy.optOut() }
                "optIn" -> reply(result) { Cluphy.optIn() }
                "isOptedOut" -> result.success(Cluphy.isOptedOut())
                "distinctId" -> result.success(Cluphy.distinctId())
                // The native callback runs on a background thread; Flutter replies must be sent on the main thread.
                "flush" -> Cluphy.flush { mainHandler.post { result.success(null) } }
                else -> result.notImplemented()
            }
        } catch (e: Exception) {
            result.error("cluphy_error", e.message, null)
        }
    }

    private inline fun reply(result: Result, action: () -> Unit) {
        action()
        result.success(null)
    }

    private fun MethodCall.string(key: String): String =
        argument<String>(key) ?: throw IllegalArgumentException("Missing argument '$key'")

    private fun MethodCall.int(key: String): Int =
        argument<Number>(key)?.toInt() ?: throw IllegalArgumentException("Missing argument '$key'")

    @Suppress("UNCHECKED_CAST")
    private fun MethodCall.map(key: String): Map<String, Any?>? = argument<Map<String, Any?>>(key)
}
