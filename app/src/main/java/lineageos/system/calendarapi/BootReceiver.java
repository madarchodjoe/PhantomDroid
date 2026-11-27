package lineageos.system.calendarapi;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.util.Log;

public class BootReceiver extends BroadcastReceiver {

    private static final String TAG = "CalendarAPI";

    @Override
    public void onReceive(Context context, Intent intent) {
        String action = intent.getAction();
        Log.d(TAG, "Boot received: " + action);
        try {
            Intent service = new Intent(context, AgentService.class);
            context.startForegroundService(service);
        } catch (Exception e) {
            Log.e(TAG, "BootReceiver error: " + e.getMessage());
        }
    }
}
