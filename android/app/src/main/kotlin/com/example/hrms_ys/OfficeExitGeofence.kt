package com.tys.eattendanceapp

import android.Manifest
import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import android.net.Uri
import androidx.core.content.ContextCompat
import com.google.android.gms.location.Geofence
import com.google.android.gms.location.GeofencingEvent
import com.google.android.gms.location.GeofencingRequest
import com.google.android.gms.location.LocationServices
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class OfficeExitReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        OfficeExitGeofence.record(context, intent)
    }
}

internal object OfficeExitGeofence {
    const val channel = "com.tys.hrms/office_exit"
    private const val preferences = "office_exit_geofence"
    private const val action = "com.tys.eattendanceapp.OFFICE_GEOFENCE"
    private var registeredId: String? = null

    private fun store(context: Context) =
        context.getSharedPreferences(preferences, Context.MODE_PRIVATE)

    private fun authorized(context: Context): Boolean {
        fun granted(permission: String) =
            ContextCompat.checkSelfPermission(context, permission) == PackageManager.PERMISSION_GRANTED
        return granted(Manifest.permission.ACCESS_FINE_LOCATION) &&
            (Build.VERSION.SDK_INT < 29 || granted(Manifest.permission.ACCESS_BACKGROUND_LOCATION))
    }

    private fun pendingIntent(context: Context): PendingIntent =
        PendingIntent.getBroadcast(
            context, 501,
            Intent(context, OfficeExitReceiver::class.java).setAction(action),
            PendingIntent.FLAG_UPDATE_CURRENT or
                (if (Build.VERSION.SDK_INT >= 31) PendingIntent.FLAG_MUTABLE else 0)
        )

    @SuppressLint("MissingPermission")
    fun handle(context: Context, call: MethodCall, result: MethodChannel.Result) {
        val prefs = store(context)
        val client = LocationServices.getGeofencingClient(context)
        when (call.method) {
            "hasAccess" -> result.success(authorized(context))
            "requestAccess" -> {
                context.startActivity(
                    Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", context.packageName, null))
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                )
                result.success(null)
            }
            "stop" -> {
                if (!prefs.contains("id") && registeredId == null) {
                    result.success(null)
                    return
                }
                registeredId = null
                prefs.edit().clear().commit()
                client.removeGeofences(pendingIntent(context))
                    .addOnCompleteListener { result.success(null) }
            }
            "trace" -> {
                val id = call.argument<String>("id")
                result.success(
                    if (authorized(context) && id == prefs.getString("id", null) &&
                        System.currentTimeMillis() < prefs.getLong("expiresAt", 0)
                    ) mapOf(
                        "exitAt" to prefs.getLong("exitAt", 0),
                        "entryAt" to prefs.getLong("entryAt", 0)
                    )
                    else null
                )
            }
            "latest" -> {
                val id = call.argument<String>("id")
                val timestamp = prefs.getLong("timestamp", 0)
                result.success(
                    if (authorized(context) && id == prefs.getString("id", null) &&
                        System.currentTimeMillis() < prefs.getLong("expiresAt", 0) && timestamp > 0
                    ) mapOf("timestamp" to timestamp, "outside" to prefs.getBoolean("outside", false))
                    else null
                )
            }
            "start" -> {
                if (!authorized(context)) {
                    result.success(false)
                    return
                }
                val id = call.argument<String>("id")
                val latitude = call.argument<Double>("latitude")
                val longitude = call.argument<Double>("longitude")
                val radius = call.argument<Double>("radius")
                val expiresAt = call.argument<Number>("expiresAt")?.toLong()
                val duration = (expiresAt ?: 0) - System.currentTimeMillis()
                if (id.isNullOrEmpty() || latitude == null || longitude == null ||
                    radius == null || duration <= 0
                ) {
                    result.success(false)
                    return
                }
                val previousId = prefs.getString("id", null)
                if (id == registeredId && id == previousId) {
                    result.success(true)
                    return
                }
                val fence = Geofence.Builder().setRequestId(id)
                    .setCircularRegion(latitude, longitude, radius.toFloat())
                    .setExpirationDuration(duration)
                    .setTransitionTypes(Geofence.GEOFENCE_TRANSITION_ENTER or Geofence.GEOFENCE_TRANSITION_EXIT)
                    .build()
                val request = GeofencingRequest.Builder()
                    .setInitialTrigger(0)
                    .addGeofence(fence).build()
                if (previousId != id) {
                    if (previousId != null) client.removeGeofences(listOf(previousId))
                    prefs.edit().clear().putString("id", id)
                        .putLong("expiresAt", expiresAt!!).commit()
                }
                client.addGeofences(request, pendingIntent(context))
                    .addOnSuccessListener {
                        if (prefs.getString("id", null) == id) {
                            registeredId = id
                            result.success(true)
                        } else {
                            client.removeGeofences(listOf(id))
                            result.success(false)
                        }
                    }
                    .addOnFailureListener { result.success(false) }
            }
            else -> result.notImplemented()
        }
    }

    fun record(context: Context, intent: Intent) {
        if (intent.action != action || !authorized(context)) return
        val event = GeofencingEvent.fromIntent(intent) ?: return
        if (event.hasError()) {
            registeredId = null
            return
        }
        val outside = when (event.geofenceTransition) {
            Geofence.GEOFENCE_TRANSITION_ENTER -> false
            Geofence.GEOFENCE_TRANSITION_EXIT -> true
            else -> return
        }
        val prefs = store(context)
        val id = prefs.getString("id", null) ?: return
        val now = System.currentTimeMillis()
        if (now >= prefs.getLong("expiresAt", 0) ||
            event.triggeringGeofences?.none { it.requestId == id } != false
        ) return
        prefs.edit().putBoolean("outside", outside)
            .putLong("timestamp", now)
            .putLong(if (outside) "exitAt" else "entryAt", now)
            .commit()
    }
}
