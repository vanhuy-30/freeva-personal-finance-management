package com.vanhuy.freeva

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews

/**
 * Home-screen widget with two buttons, "+ Expense" and "+ Income". It shows no
 * data: a tap opens freeva://record[?type=income], which the app turns into the
 * record screen (behind the lock screen like any other route).
 */
class QuickRecordWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val views = RemoteViews(context.packageName, R.layout.widget_quick_record)
        views.setOnClickPendingIntent(
            R.id.widget_expense,
            open(context, "freeva://record", 0),
        )
        views.setOnClickPendingIntent(
            R.id.widget_income,
            open(context, "freeva://record?type=income", 1),
        )
        appWidgetManager.updateAppWidget(appWidgetIds, views)
    }

    private fun open(context: Context, link: String, requestCode: Int): PendingIntent {
        val intent = Intent(Intent.ACTION_VIEW, Uri.parse(link)).apply {
            setPackage(context.packageName)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
    }
}
