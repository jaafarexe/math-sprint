package com.mathsprint.math_sprint

import android.Manifest
import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.SoundPool
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream
import java.nio.ByteBuffer
import java.nio.ByteOrder
import java.util.Calendar
import java.util.concurrent.Executors
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private var tapSoundId: Int = 0
    private var correctSoundId: Int = 0
    private var wrongSoundId: Int = 0
    private var finishSoundId: Int = 0
    private val ioExecutor = Executors.newSingleThreadExecutor()
    private var pendingReminderArgs: Map<String, Any>? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        initSoundPool()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mathsprint/audio")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "play" -> {
                        val type = call.argument<String>("type") ?: "tap"
                        playSound(type)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.mathsprint/reminders")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "scheduleDaily" -> {
                        val hour = call.argument<Int>("hour") ?: 19
                        val minute = call.argument<Int>("minute") ?: 0
                        val title = call.argument<String>("title") ?: "Math Sprint"
                        val body = call.argument<String>("body") ?: "Ready for your daily workout?"
                        val args = mapOf(
                            "hour" to hour,
                            "minute" to minute,
                            "title" to title,
                            "body" to body
                        )
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
                            ContextCompat.checkSelfPermission(
                                this,
                                Manifest.permission.POST_NOTIFICATIONS
                            ) != PackageManager.PERMISSION_GRANTED
                        ) {
                            pendingReminderArgs = args
                            ActivityCompat.requestPermissions(
                                this,
                                arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                                REQ_NOTIF_PERMISSION
                            )
                            result.success(true)
                        } else {
                            scheduleAlarm(hour, minute, title, body)
                            result.success(true)
                        }
                    }
                    "cancelReminder" -> {
                        cancelAlarm()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQ_NOTIF_PERMISSION) {
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            val args = pendingReminderArgs
            pendingReminderArgs = null
            if (granted && args != null) {
                scheduleAlarm(
                    args["hour"] as Int,
                    args["minute"] as Int,
                    args["title"] as String,
                    args["body"] as String
                )
            }
        }
    }

    private fun scheduleAlarm(hour: Int, minute: Int, title: String, body: String) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, ReminderReceiver::class.java).apply {
            putExtra("title", title)
            putExtra("body", body)
        }
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            7001,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val cal = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }

        alarmManager.setInexactRepeating(
            AlarmManager.RTC_WAKEUP,
            cal.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            pendingIntent
        )
    }

    private fun cancelAlarm() {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, ReminderReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            7001,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
        )
        if (pendingIntent != null) {
            alarmManager.cancel(pendingIntent)
            pendingIntent.cancel()
        }
    }

    private fun initSoundPool() {
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val pool = SoundPool.Builder()
            .setMaxStreams(6)
            .setAudioAttributes(attrs)
            .build()
        soundPool = pool

        ioExecutor.execute {
            try {
                val tapFile = writeToneWav("ms_tap.wav", doubleArrayOf(920.0), 0.018, 0.25)
                val okFile = writeToneWav("ms_ok.wav", doubleArrayOf(660.0, 990.0), 0.065, 0.35)
                val badFile = writeToneWav("ms_bad.wav", doubleArrayOf(210.0, 165.0), 0.09, 0.38)
                val winFile = writeToneWav("ms_win.wav", doubleArrayOf(523.25, 659.25, 783.99, 1046.5), 0.24, 0.42)

                tapSoundId = pool.load(tapFile.absolutePath, 1)
                correctSoundId = pool.load(okFile.absolutePath, 1)
                wrongSoundId = pool.load(badFile.absolutePath, 1)
                finishSoundId = pool.load(winFile.absolutePath, 1)
            } catch (_: Exception) {
                // Ignore audio init errors gracefully
            }
        }
    }

    private fun playSound(type: String) {
        val pool = soundPool ?: return
        val id = when (type) {
            "correct" -> correctSoundId
            "wrong" -> wrongSoundId
            "finish" -> finishSoundId
            else -> tapSoundId
        }
        if (id != 0) {
            pool.play(id, 1f, 1f, 1, 0, 1f)
        }
    }

    private fun writeToneWav(
        filename: String,
        frequencies: DoubleArray,
        durationSec: Double,
        volume: Double
    ): File {
        val sampleRate = 22050
        val totalSamples = (sampleRate * durationSec).toInt().coerceAtLeast(1)
        val pcm = ShortArray(totalSamples)
        val segmentLen = totalSamples.toDouble() / frequencies.size

        for (i in 0 until totalSamples) {
            val segIdx = (i / segmentLen).toInt().coerceIn(0, frequencies.lastIndex)
            val freq = frequencies[segIdx]
            val localT = (i - segIdx * segmentLen) / segmentLen
            val attack = (localT / 0.08).coerceAtMost(1.0)
            val decay = exp(-3.5 * localT)
            val sample = sin(2.0 * PI * freq * i / sampleRate) * attack * decay * volume
            pcm[i] = (sample * Short.MAX_VALUE).toInt().coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt()).toShort()
        }

        val dataSize = pcm.size * 2
        val header = ByteBuffer.allocate(44).order(ByteOrder.LITTLE_ENDIAN).apply {
            put("RIFF".toByteArray())
            putInt(36 + dataSize)
            put("WAVE".toByteArray())
            put("fmt ".toByteArray())
            putInt(16)
            putShort(1)
            putShort(1)
            putInt(sampleRate)
            putInt(sampleRate * 2)
            putShort(2)
            putShort(16)
            put("data".toByteArray())
            putInt(dataSize)
        }.array()

        val outFile = File(cacheDir, filename)
        FileOutputStream(outFile).use { fos ->
            fos.write(header)
            val bb = ByteBuffer.allocate(dataSize).order(ByteOrder.LITTLE_ENDIAN)
            for (s in pcm) bb.putShort(s)
            fos.write(bb.array())
        }
        return outFile
    }

    override fun onDestroy() {
        soundPool?.release()
        soundPool = null
        ioExecutor.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val REQ_NOTIF_PERMISSION = 4041
    }
}
