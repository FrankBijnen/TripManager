package com.TDBware.app;

import com.embarcadero.firemonkey.FMXNativeActivity;
import android.app.Activity;
import android.content.Intent;
import android.os.Bundle;
import android.util.Log;

public class IntentProxyActivity extends Activity {

    private static final String TAG = "GpxXfer.IntentProxy";

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);

        Intent incoming = getIntent();
        if (incoming != null) {

            Log.d(TAG, "Incoming intent. Action:" + incoming.getAction() + " Type:" + incoming.getType());

            // Create new Intent for Delphi's FMXNativeActivity
            Intent forward = new Intent(this, com.embarcadero.firemonkey.FMXNativeActivity.class);
            forward.setAction(incoming.getAction());

            // Copy URI (data) and MIME-type
            if (incoming.getData() != null) {
                forward.setDataAndType(incoming.getData(), incoming.getType());
            } else {
                forward.setType(incoming.getType());
            }

            // Copy any extra's (like EXTRA_STREAM with ACTION_SEND)
            if (incoming.getExtras() != null) {
                forward.putExtras(incoming.getExtras());
            }

            // Keep read permissions on content:// URI and force new task. This is what some sending apps dont do, and for FireMonkey we need it.
            forward.addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION);
            forward.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_CLEAR_TOP | Intent.FLAG_ACTIVITY_SINGLE_TOP);

            startActivity(forward);
        }

        // Close the proxy, so it remains invisible to the user.
        finish();
    }
}

