package com.oriolgds.gasofa

import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import org.json.JSONArray
import org.json.JSONException
import org.json.JSONObject

class GasofaWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return GasofaRemoteViewsFactory(this.applicationContext)
    }
}

class GasofaRemoteViewsFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {

    private var favoritesList: MutableList<JSONObject> = mutableListOf()

    override fun onCreate() {
        // No-op
    }

    override fun onDataSetChanged() {
        favoritesList.clear()
        try {
            // Retrieve shared preferences used by home_widget package
            val prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE)
            val favoritesJsonStr = prefs.getString("favorites_json", null)
            
            if (!favoritesJsonStr.isNullOrEmpty()) {
                val jsonArray = JSONArray(favoritesJsonStr)
                for (i in 0 until jsonArray.length()) {
                    favoritesList.add(jsonArray.getJSONObject(i))
                }
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    override fun onDestroy() {
        favoritesList.clear()
    }

    override fun getCount(): Int {
        return if (favoritesList.isEmpty()) 0 else favoritesList.size + 1
    }

    override fun getViewAt(position: Int): RemoteViews {
        if (position >= count) {
            return RemoteViews(context.packageName, R.layout.widget_item)
        }
        
        if (position == favoritesList.size) {
            val views = RemoteViews(context.packageName, R.layout.widget_refresh_item)
            views.setOnClickFillInIntent(R.id.widget_bottom_refresh_button, Intent())
            return views
        }

        val views = RemoteViews(context.packageName, R.layout.widget_item)
        
        try {
            val stationObj = favoritesList[position]
            
            val stationId = stationObj.optString("id", "")
            if (stationId.isNotEmpty()) {
                val fillInIntent = Intent().apply {
                    putExtra("station_id", stationId)
                }
                views.setOnClickFillInIntent(R.id.widget_item_root, fillInIntent)
            }

            val name = stationObj.optString("name", "-")
            val locality = stationObj.optString("locality", "-")
            val price = stationObj.optString("price", "-")
            val priceUnit = stationObj.optString("priceUnit", "€/L")
            val category = stationObj.optString("priceCategory", "unknown")

            // Populate view values
            views.setTextViewText(R.id.item_station_name, name)
            views.setTextViewText(R.id.item_station_locality, locality)
            views.setTextViewText(R.id.item_station_price, price)
            views.setTextViewText(R.id.item_station_unit, priceUnit)

            // Dynamic color code styling based on price category
            val priceColor = when (category) {
                "excellent" -> 0xFF68D391.toInt() // Premium light green
                "low" -> 0xFF9AE6B4.toInt() // Softer green
                "medium" -> 0xFFF6AD55.toInt() // Warm orange
                "high" -> 0xFFFC8181.toInt() // Soft red
                else -> 0xFFE2E8F0.toInt() // Off-white fallback
            }
            views.setTextColor(R.id.item_station_price, priceColor)

        } catch (e: Exception) {
            e.printStackTrace()
        }

        return views
    }

    override fun getLoadingView(): RemoteViews? {
        return null
    }

    override fun getViewTypeCount(): Int {
        return 2
    }

    override fun getItemId(position: Int): Long {
        return position.toLong()
    }

    override fun hasStableIds(): Boolean {
        return true
    }
}
