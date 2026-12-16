package fr.revizz.revizz

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.time.LocalDate

/** Home-screen widget: the streak and whether today's session is done. */
class RevizzWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val streak = widgetData.getInt("streak", 0)
        val level = widgetData.getInt("level", 1)
        val last = widgetData.getString("lastSessionDay", null)
        val today = LocalDate.now()
        // Computed here too, so the widget is right after midnight
        // even if the app has not been opened.
        val (shown, status) = when (last) {
            today.toString() -> streak to "Flamme à l'abri ✅"
            today.minusDays(1).toString() -> streak to "À allumer aujourd'hui"
            null -> 0 to "Première flamme à allumer"
            else -> 0 to "Flamme éteinte, on repart ?"
        }
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.revizz_widget).apply {
                setTextViewText(R.id.widget_streak, "🔥 $shown")
                setTextViewText(R.id.widget_status, status)
                setTextViewText(R.id.widget_level, "Niveau $level")
                setOnClickPendingIntent(
                    R.id.widget_root,
                    HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java),
                )
            }
            appWidgetManager.updateAppWidget(id, views)
        }
    }
}
