package com.timecube.timecube

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.app.PendingIntent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

/**
 * TimecubeWidgetProvider
 *
 * Reads timer state written by the Flutter side via HomeWidget.saveWidgetData()
 * and renders it in the home-screen widget.
 *
 * Preset buttons send an ACTION_START_TIMER broadcast that MainActivity
 * intercepts and forwards to the Flutter layer.
 */
class TimecubeWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_START_TIMER = "com.timecube.timecube.START_TIMER"
        const val EXTRA_PRESET_INDEX = "preset_index"
    }

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (id in appWidgetIds) {
            updateWidget(context, appWidgetManager, id)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_START_TIMER) {
            // Launch app and pass the preset index via deep-link URI
            val presetIndex = intent.getIntExtra(EXTRA_PRESET_INDEX, 0)
            val launchIntent = context.packageManager
                .getLaunchIntentForPackage(context.packageName)
                ?.apply {
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
                    putExtra(EXTRA_PRESET_INDEX, presetIndex)
                }
            launchIntent?.let { context.startActivity(it) }
        }
    }

    private fun updateWidget(
        context: Context,
        manager: AppWidgetManager,
        widgetId: Int
    ) {
        val data = HomeWidgetPlugin.getData(context)

        val timeText = data.getString("widget_time", "--:--") ?: "--:--"
        val labelText = data.getString("widget_label", "Tap to open") ?: "Tap to open"
        val p1Label = data.getString("preset_label_0", "5m") ?: "5m"
        val p2Label = data.getString("preset_label_1", "10m") ?: "10m"
        val p3Label = data.getString("preset_label_2", "15m") ?: "15m"
        val p4Label = data.getString("preset_label_3", "30m") ?: "30m"

        val views = RemoteViews(context.packageName, R.layout.timecube_widget)
        views.setTextViewText(R.id.widget_time, timeText)
        views.setTextViewText(R.id.widget_label, labelText)
        views.setTextViewText(R.id.btn_p1, p1Label)
        views.setTextViewText(R.id.btn_p2, p2Label)
        views.setTextViewText(R.id.btn_p3, p3Label)
        views.setTextViewText(R.id.btn_p4, p4Label)

        // Wire preset buttons
        for (i in 0..3) {
            val btnId = when (i) {
                0 -> R.id.btn_p1
                1 -> R.id.btn_p2
                2 -> R.id.btn_p3
                else -> R.id.btn_p4
            }
            val pi = PendingIntent.getBroadcast(
                context,
                i,
                Intent(context, TimecubeWidgetProvider::class.java).apply {
                    action = ACTION_START_TIMER
                    putExtra(EXTRA_PRESET_INDEX, i)
                },
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(btnId, pi)
        }

        // Main tap opens app
        val openIntent = PendingIntent.getActivity(
            context,
            100,
            context.packageManager.getLaunchIntentForPackage(context.packageName),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_time, openIntent)

        manager.updateAppWidget(widgetId, views)
    }
}
