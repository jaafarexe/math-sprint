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
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale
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
                        val title = call.argument<String>("title") ?: "Jaafarmath"
                        val body = call.argument<String>("body") ?: "Ready for today's workout?"
                        val followUpEnabled = call.argument<Boolean>("followUpEnabled") ?: true
                        val followUpHours = (call.argument<Int>("followUpHours") ?: 2).coerceIn(1, 6)
                        val followUpBody = call.argument<String>("followUpBody")
                            ?: "Still time to complete today's Jaafarmath session!"
                        val args = mapOf<String, Any>(
                            "hour" to hour,
                            "minute" to minute,
                            "title" to title,
                            "body" to body,
                            "followUpEnabled" to followUpEnabled,
                            "followUpHours" to followUpHours,
                            "followUpBody" to followUpBody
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
                            scheduleAlarms(
                                hour = hour,
                                minute = minute,
                                title = title,
                                body = body,
                                followUpEnabled = followUpEnabled,
                                followUpHours = followUpHours,
                                followUpBody = followUpBody
                            )
                            result.success(true)
                        }
                    }
                    "markPlanCompletedToday" -> {
                        val prefs = getSharedPreferences(ReminderReceiver.PREFS_NAME, Context.MODE_PRIVATE)
                        val todayIso = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())
                        prefs.edit().putString(ReminderReceiver.KEY_LAST_COMPLETED_DATE, todayIso).apply()
                        // Cancel only today's follow-up reminder so user isn't nagged after finishing.
                        cancelSpecificAlarm(REQ_FOLLOW_UP)
                        result.success(true)
                    }
                    "cancelReminder" -> {
                        cancelAllAlarms()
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
                scheduleAlarms(
                    hour = args["hour"] as Int,
                    minute = args["minute"] as Int,
                    title = args["title"] as String,
                    body = args["body"] as String,
                    followUpEnabled = args["followUpEnabled"] as Boolean,
                    followUpHours = args["followUpHours"] as Int,
                    followUpBody = args["followUpBody"] as String
                )
            }
        }
    }

    private fun scheduleAlarms(
        hour: Int,
        minute: Int,
        title: String,
        body: String,
        followUpEnabled: Boolean,
        followUpHours: Int,
        followUpBody: String
    ) {
        val prefs = getSharedPreferences(ReminderReceiver.PREFS_NAME, Context.MODE_PRIVATE)
        prefs.edit()
            .putString(ReminderReceiver.KEY_TITLE, title)
            .putString(ReminderReceiver.KEY_BODY, body)
            .putString(ReminderReceiver.KEY_FOLLOW_UP_BODY, followUpBody)
            .apply()

        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager

        // Primary daily plan alarm
        val primaryIntent = Intent(this, ReminderReceiver::class.java).apply {
            putExtra("title", title)
            putExtra("body", body)
            putExtra("followUpBody", followUpBody)
            putExtra("isFollowUp", false)
        }
        val primaryPending = PendingIntent.getBroadcast(
            this,
            REQ_PRIMARY,
            primaryIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val calPrimary = Calendar.getInstance().apply {
            set(Calendar.HOUR_OF_DAY, hour)
            set(Calendar.MINUTE, minute)
            set(Calendar.SECOND, 0)
            if (timeInMillis <= System.currentTimeMillis()) {
                add(Calendar.DAY_OF_YEAR, 1)
            }
        }

        alarmManager.setInexactRepeating(
            AlarmManager.RTC_WAKEUP,
            calPrimary.timeInMillis,
            AlarmManager.INTERVAL_DAY,
            primaryPending
        )

        // Optional follow-up retry alarm (+followUpHours after primary) if user skips Day workout
        if (followUpEnabled) {
            val followIntent = Intent(this, ReminderReceiver::class.java).apply {
                putExtra("title", title)
                putExtra("body", body)
                putExtra("followUpBody", followUpBody)
                putExtra("isFollowUp", true)
            }
            val followPending = PendingIntent.getBroadcast(
                this,
                REQ_FOLLOW_UP,
                followIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            val calFollow = Calendar.getInstance().apply {
                timeInMillis = calPrimary.timeInMillis
                add(Calendar.HOUR_OF_DAY, followUpHours)
            }
            alarmManager.setInexactRepeating(
                AlarmManager.RTC_WAKEUP,
                calFollow.timeInMillis,
                AlarmManager.INTERVAL_DAY,
                followPending
            )
        } else {
            cancelSpecificAlarm(REQ_FOLLOW_UP)
        }
    }

    private fun cancelSpecificAlarm(reqCode: Int) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, ReminderReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            this,
            reqCode,
            intent,
            PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE
        )
        if (pendingIntent != null) {
            alarmManager.cancel(pendingIntent)
            pendingIntent.cancel()
        }
    }

    private fun cancelAllAlarms() {
        cancelSpecificAlarm(REQ_PRIMARY)
        cancelSpecificAlarm(REQ_FOLLOW_UP)
    }

    private fun initSoundPool() {
        val attrs = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_GAME)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val pool = SoundPool.Builder()
            .setMaxStreams(8)
            .setAudioAttributes(attrs)
            .build()
        soundPool = pool

        ioExecutor.execute {
            try {
                // Crystalline Liquid Glass synthesized acoustic chimes (44.1 kHz, 16-bit PCM)
                val tapFile = writeLiquidTap("jm_lg_tap_v3.wav")
                val okFile = writeLiquidCorrect("jm_lg_ok_v3.wav")
                val badFile = writeLiquidWrong("jm_lg_bad_v3.wav")
                val winFile = writeLiquidFinish("jm_lg_win_v3.wav")

                tapSoundId = pool.load(tapFile.absolutePath, 1)
                correctSoundId = pool.load(okFile.absolutePath, 1)
                wrongSoundId = pool.load(badFile.absolutePath, 1)
                finishSoundId = pool.load(winFile.absolutePath, 1)
            } catch (_: Exception) {
                // Graceful fallback if audio cache cannot initialize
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
            val pitch = if (type == "tap") (0.98f + Math.random().toFloat() * 0.04f) else 1f
            pool.play(id, 1f, 1f, 1, 0, pitch)
        }
    }

    /// Delicate water-droplet glass tick with subtle downward pitch glide & shimmer harmonic.
    private fun writeLiquidTap(filename: String): File {
        val sr = SAMPLE_RATE
        val n = (sr * 0.032).toInt()
        val pcm = ShortArray(n)
        var phase1 = 0.0
        var phase2 = 0.0
        for (i in 0 until n) {
            val t = i.toDouble() / n
            val f = 1480.0 - 440.0 * t
            phase1 += 2.0 * PI * f / sr
            phase2 += 2.0 * PI * (f * 2.756) / sr
            val env = (t / 0.04).coerceAtMost(1.0) * exp(-7.2 * t)
            val s = (sin(phase1) * 0.72 + sin(phase2) * 0.28 * exp(-9.0 * t)) * env * 0.34
            pcm[i] = clampSample(s)
        }
        return writeWav(filename, pcm, sr)
    }

    /// Shimmering frosted-glass harmonic fifth chime (C6 + G6 crystalline bloom).
    private fun writeLiquidCorrect(filename: String): File {
        val sr = SAMPLE_RATE
        val dur = 0.19
        val n = (sr * dur).toInt()
        val pcm = ShortArray(n)
        for (i in 0 until n) {
            val sec = i.toDouble() / sr
            val n1 = glassBellSample(sec, 1046.5, 0.0, 14.0) * 0.55
            val n2 = glassBellSample(sec, 1567.98, 0.042, 11.5) * 0.45
            val shimmer = glassBellSample(sec, 2093.0, 0.042, 18.0) * 0.16
            pcm[i] = clampSample((n1 + n2 + shimmer) * 0.44)
        }
        return writeWav(filename, pcm, sr)
    }

    /// Soft muted ceramic/glass double-knock — gentle tactile feedback, never harsh.
    private fun writeLiquidWrong(filename: String): File {
        val sr = SAMPLE_RATE
        val dur = 0.18
        val n = (sr * dur).toInt()
        val pcm = ShortArray(n)
        for (i in 0 until n) {
            val sec = i.toDouble() / sr
            val k1 = glassBellSample(sec, 310.0, 0.0, 22.0) * 0.65
            val k2 = glassBellSample(sec, 232.0, 0.055, 20.0) * 0.62
            pcm[i] = clampSample((k1 + k2) * 0.46)
        }
        return writeWav(filename, pcm, sr)
    }

    /// Luminous Apple-style Liquid Glass chord bloom on completing a sprint.
    private fun writeLiquidFinish(filename: String): File {
        val sr = SAMPLE_RATE
        val dur = 0.62
        val n = (sr * dur).toInt()
        val pcm = ShortArray(n)
        val notes = listOf(
            Triple(523.25, 0.00, 6.2),   // C5
            Triple(659.25, 0.055, 5.8),  // E5
            Triple(783.99, 0.11, 5.4),   // G5
            Triple(987.77, 0.165, 5.0),  // B5
            Triple(1046.50, 0.22, 4.4),  // C6
            Triple(1567.98, 0.26, 6.0)   // G6 shimmer
        )
        for (i in 0 until n) {
            val sec = i.toDouble() / sr
            var sum = 0.0
            for ((freq, start, decay) in notes) {
                sum += glassBellSample(sec, freq, start, decay) * 0.24
            }
            pcm[i] = clampSample(sum * 0.58)
        }
        return writeWav(filename, pcm, sr)
    }

    private fun glassBellSample(sec: Double, freq: Double, start: Double, decayRate: Double): Double {
        val local = sec - start
        if (local < 0.0) return 0.0
        val attack = (local / 0.006).coerceAtMost(1.0)
        val env = attack * exp(-decayRate * local)
        val fundamental = sin(2.0 * PI * freq * local)
        val overtone = sin(2.0 * PI * (freq * 2.0) * local) * 0.22 * exp(-decayRate * 1.4 * local)
        val crystal = sin(2.0 * PI * (freq * 3.0) * local) * 0.08 * exp(-decayRate * 2.1 * local)
        return (fundamental + overtone + crystal) * env
    }

    private fun clampSample(s: Double): Short {
        return (s * Short.MAX_VALUE)
            .toInt()
            .coerceIn(Short.MIN_VALUE.toInt(), Short.MAX_VALUE.toInt())
            .toShort()
    }

    private fun writeWav(filename: String, pcm: ShortArray, sampleRate: Int): File {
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
        private const val SAMPLE_RATE = 44100
        private const val REQ_NOTIF_PERMISSION = 4041
        private const val REQ_PRIMARY = 7001
        private const val REQ_FOLLOW_UP = 7002
    }
}
