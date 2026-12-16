package com.dexterous.flutterlocalnotifications;

import android.app.AlarmManager;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.SharedPreferences;
import android.os.Build;
import android.util.Log;

import org.json.JSONArray;
import org.json.JSONObject;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.util.ArrayList;
import java.util.List;

/**
 * Nouri's replacement for the plugin's ScheduledNotificationBootReceiver
 * (0012 "Delivery": push time-to-live 2 hours, so a dinner prompt never
 * arrives at breakfast).
 *
 * <p>After a reboot or an app update the plugin re-arms every one-shot alarm
 * in its cache, and Android fires those already past due at once. This
 * receiver first drops from the cache every one-shot reminder more than 2
 * hours past due, then lets the plugin re-arm the rest. One past due by less
 * than 2 hours is still delivered (straight away), as a late banner would be.
 *
 * <p>DEPENDS ON PLUGIN INTERNALS of flutter_local_notifications 23.2.0. It
 * lives in the plugin's Java package so it can call two package-private
 * static helpers, {@code removeNotificationFromCache} and
 * {@code rescheduleNotifications}, and it reads the plugin's private cache
 * (SharedPreferences file and key "scheduled_notifications", a JSON array of
 * the plugin's NotificationDetails written by Gson with field names as-is).
 * The time is worked out as the plugin's zonedScheduleNotification does:
 * {@code scheduledDateTime} (local ISO date-time) in {@code timeZoneName}.
 * Gson itself is not on the app's compile classpath, so the JSON is read with
 * org.json. The Native builds workflow fails if the plugin version in
 * pubspec.lock changes, so an upgrade forces this file to be checked again.
 *
 * <p>Anything it cannot read is left to the plugin unchanged: an entry whose
 * time does not parse is kept, and if the cache cannot be read at all the
 * plugin reschedules as it always did.
 *
 * <p>No androidx @Keep: that library is not necessarily on the app's compile
 * classpath, and R8 keeps a receiver named in the manifest anyway.
 */
public class NouriBootReceiver extends BroadcastReceiver {
  private static final String TAG = "NouriBootReceiver";

  /** 0012: push time-to-live. Matches notificationTimeToLive in Dart. */
  static final long TIME_TO_LIVE_MS = 2L * 60 * 60 * 1000;

  /** The plugin's private cache (FlutterLocalNotificationsPlugin.SCHEDULED_NOTIFICATIONS). */
  private static final String CACHE = "scheduled_notifications";

  @Override
  @SuppressWarnings("deprecation")
  public void onReceive(final Context context, Intent intent) {
    String action = intent.getAction();
    if (action == null) return;
    if (!action.equals(Intent.ACTION_BOOT_COMPLETED)
        && !action.equals(Intent.ACTION_MY_PACKAGE_REPLACED)
        && !action.equals("android.intent.action.QUICKBOOT_POWERON")
        && !action.equals("com.htc.intent.action.QUICKBOOT_POWERON")) {
      return;
    }
    try {
      for (Integer id : staleOneShotIds(context, System.currentTimeMillis())) {
        cancelAlarm(context, id);
        FlutterLocalNotificationsPlugin.removeNotificationFromCache(context, id);
      }
    } catch (Exception e) {
      // Never stop the plugin from rescheduling because of this filter.
      Log.e(TAG, "Could not drop stale reminders", e);
    }
    FlutterLocalNotificationsPlugin.rescheduleNotifications(context);
  }

  /** Ids of one-shot notifications more than {@link #TIME_TO_LIVE_MS} past due. */
  static List<Integer> staleOneShotIds(Context context, long nowMs) throws Exception {
    List<Integer> stale = new ArrayList<>();
    SharedPreferences prefs = context.getSharedPreferences(CACHE, Context.MODE_PRIVATE);
    String json = prefs.getString(CACHE, null);
    if (json == null) return stale;
    JSONArray all = new JSONArray(json);
    for (int i = 0; i < all.length(); i++) {
      JSONObject n = all.optJSONObject(i);
      if (n == null || !n.has("id") || isRepeating(n)) continue;
      Long at = scheduledAtMs(n);
      if (at != null && nowMs - at > TIME_TO_LIVE_MS) stale.add(n.getInt("id"));
    }
    return stale;
  }

  private static boolean isRepeating(JSONObject n) {
    return !n.isNull("repeatInterval")
        || !n.isNull("repeatIntervalMilliseconds")
        || !n.isNull("matchDateTimeComponents")
        || !n.isNull("scheduledNotificationRepeatFrequency");
  }

  /** The scheduled instant, or null if it cannot be read (the entry is kept). */
  private static Long scheduledAtMs(JSONObject n) {
    try {
      if (!n.isNull("timeZoneName") && !n.isNull("scheduledDateTime")) {
        return ZonedDateTime.of(
                LocalDateTime.parse(n.getString("scheduledDateTime")),
                ZoneId.of(n.getString("timeZoneName")))
            .toInstant()
            .toEpochMilli();
      }
      // The plugin's legacy schedule() path stores epoch milliseconds.
      if (n.isNull("timeZoneName") && !n.isNull("millisecondsSinceEpoch")) {
        return n.getLong("millisecondsSinceEpoch");
      }
    } catch (Exception e) {
      Log.w(TAG, "Unreadable scheduled time; keeping the entry", e);
    }
    return null;
  }

  /**
   * Cancels an alarm the system may still hold for this id. The plugin's
   * PendingIntent is a broadcast to ScheduledNotificationReceiver with the
   * notification id as request code and no action, so this one matches it.
   */
  private static void cancelAlarm(Context context, int id) {
    int flags = PendingIntent.FLAG_NO_CREATE;
    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) flags |= PendingIntent.FLAG_IMMUTABLE;
    PendingIntent pending =
        PendingIntent.getBroadcast(
            context, id, new Intent(context, ScheduledNotificationReceiver.class), flags);
    if (pending == null) return;
    AlarmManager alarms = (AlarmManager) context.getSystemService(Context.ALARM_SERVICE);
    if (alarms != null) alarms.cancel(pending);
    pending.cancel();
  }
}
