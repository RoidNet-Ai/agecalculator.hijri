package com.roidnet.agecalculator.hijri

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.widget.RemoteViews
import org.json.JSONObject
import java.time.LocalDate
import java.time.temporal.ChronoUnit

/**
 * Home-screen widget: the next Gregorian birthday among the saved people
 * (or the last date entered). Reads the app state that Flutter keeps in
 * SharedPreferences, so it needs no extra plugin. Refreshes every 30 minutes
 * and whenever the system asks.
 */
class NextBirthdayWidget : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) {
        for (id in ids) manager.updateAppWidget(id, build(context))
    }

    private fun build(context: Context): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_next_birthday)
        val launch = context.packageManager.getLaunchIntentForPackage(context.packageName)
        if (launch != null) {
            val pi = PendingIntent.getActivity(
                context, 0, launch,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_root, pi)
        }
        val next = findNext(context)
        if (next == null) {
            views.setTextViewText(R.id.widget_name, context.getString(R.string.widget_empty))
            views.setTextViewText(R.id.widget_days, "")
            views.setTextViewText(R.id.widget_label, "")
        } else {
            val (name, days) = next
            views.setTextViewText(R.id.widget_name, name)
            if (days == 0L) {
                views.setTextViewText(R.id.widget_days, "\uD83C\uDF82")
                views.setTextViewText(R.id.widget_label, context.getString(R.string.widget_today))
            } else {
                views.setTextViewText(R.id.widget_days, days.toString())
                views.setTextViewText(R.id.widget_label, context.getString(R.string.widget_days_left))
            }
        }
        return views
    }

    private fun findNext(context: Context): Pair<String, Long>? {
        try {
            val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val raw = prefs.getString("flutter.app_state_v1", null) ?: return null
            val json = JSONObject(raw)
            val today = LocalDate.now()
            var best: Pair<String, Long>? = null
            fun consider(name: String, iso: String) {
                val birth = LocalDate.parse(iso)
                var next = nextOccurrence(birth, today)
                val days = ChronoUnit.DAYS.between(today, next)
                if (best == null || days < best!!.second) best = Pair(name, days)
            }
            val people = json.optJSONArray("people")
            if (people != null) {
                for (i in 0 until people.length()) {
                    val p = people.getJSONObject(i)
                    consider(p.getString("name"), p.getString("birth"))
                }
            }
            if (best == null && !json.isNull("lastBirth")) {
                consider(context.getString(R.string.widget_you), json.getString("lastBirth"))
            }
            return best
        } catch (e: Exception) {
            return null
        }
    }

    private fun nextOccurrence(birth: LocalDate, today: LocalDate): LocalDate {
        fun inYear(y: Int): LocalDate {
            // Feb 29 birthdays fall on Feb 28 in non-leap years.
            val day = if (birth.monthValue == 2 && birth.dayOfMonth == 29 && !java.time.Year.isLeap(y.toLong())) 28 else birth.dayOfMonth
            return LocalDate.of(y, birth.monthValue, day)
        }
        val thisYear = inYear(today.year)
        return if (thisYear.isBefore(today)) inYear(today.year + 1) else thisYear
    }
}
