package com.oriolgds.gasofa

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class GasofaWidgetProvider : HomeWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.gasofa_widget)

            // 1. Retrieve fuel name synced from Flutter
            val fuelTypeName = widgetData.getString("fuel_type_name", "Gasolina 95")

            // 2. Set preferred fuel name
            views.setTextViewText(R.id.widget_fuel_type, fuelTypeName)

            // 3. Connect dynamic scrollable list adapter via RemoteViewsService
            val intent = Intent(context, GasofaWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            views.setRemoteAdapter(R.id.widget_list, intent)

            // 4. Set standard empty view indicator
            views.setEmptyView(R.id.widget_list, R.id.widget_empty_state)

            // 5. Add click listener to refresh button to open the app
            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                val pendingIntent = android.app.PendingIntent.getActivity(
                    context, 0, launchIntent, android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
                )
                views.setOnClickPendingIntent(R.id.widget_refresh_button, pendingIntent)
            }

            // 6. Instruct AppWidgetManager to update view hierarchy on device home screen first
            appWidgetManager.updateAppWidget(appWidgetId, views)

            // 7. Then tell ListView layout to force refresh/redraw scroll items
            appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_list)
        }
    }
}
