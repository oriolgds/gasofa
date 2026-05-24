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

    companion object {
        const val ACTION_REFRESH_CLICKED = "com.oriolgds.gasofa.ACTION_REFRESH_CLICKED"
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_REFRESH_CLICKED) {
            val stationId = intent.getStringExtra("station_id")
            if (stationId != null) {
                val launchIntent = Intent(context, MainActivity::class.java).apply {
                    action = Intent.ACTION_VIEW
                    data = Uri.parse("gasofaWidget://station/$stationId")
                    flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
                }
                context.startActivity(launchIntent)
                return
            }

            val appWidgetId = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
            if (appWidgetId != AppWidgetManager.INVALID_APPWIDGET_ID) {
                val views = RemoteViews(context.packageName, R.layout.gasofa_widget)
                
                // Show spinner natively immediately
                views.setViewVisibility(R.id.widget_refresh_button, View.INVISIBLE)
                views.setViewVisibility(R.id.widget_refresh_spinner, View.VISIBLE)
                
                AppWidgetManager.getInstance(context).updateAppWidget(appWidgetId, views)
                
                // Trigger background update reliably
                val backgroundIntent = es.antonborri.home_widget.HomeWidgetBackgroundIntent.getBroadcast(
                    context, 
                    android.net.Uri.parse("gasofaWidget://refresh")
                )
                try {
                    backgroundIntent.send()
                } catch (e: android.app.PendingIntent.CanceledException) {
                    e.printStackTrace()
                }
            }
        }
    }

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
            val lastRefreshDate = widgetData.getString("last_refresh_date", "--")

            // 2. Set preferred fuel name and date
            views.setTextViewText(R.id.widget_fuel_type, fuelTypeName)
            views.setTextViewText(R.id.widget_last_refresh, lastRefreshDate)
            
            val isLoading = widgetData.getBoolean("is_loading", false)
            if (isLoading) {
                views.setViewVisibility(R.id.widget_refresh_button, View.INVISIBLE)
                views.setViewVisibility(R.id.widget_refresh_spinner, View.VISIBLE)
            } else {
                views.setViewVisibility(R.id.widget_refresh_button, View.VISIBLE)
                views.setViewVisibility(R.id.widget_refresh_spinner, View.GONE)
            }

            // 3. Connect dynamic scrollable list adapter via RemoteViewsService
            val intent = Intent(context, GasofaWidgetService::class.java).apply {
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
                data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
            }
            views.setRemoteAdapter(R.id.widget_list, intent)

            // 4. Set standard empty view indicator
            views.setEmptyView(R.id.widget_list, R.id.widget_empty_state)

            // 5. Add click listener to refresh button to spin and then open the app
            val refreshIntent = Intent(context, GasofaWidgetProvider::class.java).apply {
                action = ACTION_REFRESH_CLICKED
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            }
            val pendingRefreshIntent = android.app.PendingIntent.getBroadcast(
                context, appWidgetId, refreshIntent, android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE
            )
            views.setOnClickPendingIntent(R.id.widget_refresh_button, pendingRefreshIntent)

            // 5b. Add pending intent template for the list items (like bottom refresh button)
            val listRefreshIntent = Intent(context, GasofaWidgetProvider::class.java).apply {
                action = ACTION_REFRESH_CLICKED
                putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            }
            val pendingListRefreshIntent = android.app.PendingIntent.getBroadcast(
                context, appWidgetId, listRefreshIntent, android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_MUTABLE
            )
            views.setPendingIntentTemplate(R.id.widget_list, pendingListRefreshIntent)

            // 6. Instruct AppWidgetManager to update view hierarchy on device home screen first
            appWidgetManager.updateAppWidget(appWidgetId, views)

            // 7. Then tell ListView layout to force refresh/redraw scroll items
            appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetId, R.id.widget_list)
        }
    }
}
