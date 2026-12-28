package com.leanbitlab.ltvL;

import android.app.Activity;
import android.app.PendingIntent;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.pm.PackageInstaller;
import android.net.Uri;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.provider.Settings;
import android.util.Log;

import org.json.JSONObject;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import io.flutter.plugin.common.BinaryMessenger;
import io.flutter.plugin.common.MethodChannel;

/** Busca versiones nuevas en GitHub y las instala sobre la actual. */
final class Updater {
    private static final String REPO = "julenaules-ctrl/LtvLauncher-JulensVersion";
    private static final String ACTION = "es.casero.cristal.INSTALL_STATUS";
    private static final ExecutorService executor = Executors.newSingleThreadExecutor();
    private static final Handler main = new Handler(Looper.getMainLooper());
    private static boolean receiverRegistered;

    static void register(Activity activity, BinaryMessenger messenger) {
        new MethodChannel(messenger, "cristal/update").setMethodCallHandler((call, result) -> {
            if (call.method.equals("latest")) {
                executor.execute(() -> {
                    try {
                        ByteArrayOutputStream out = new ByteArrayOutputStream();
                        try (InputStream in = open("https://api.github.com/repos/" + REPO + "/releases/latest")) {
                            copy(in, out);
                        }
                        String tag = new JSONObject(out.toString("UTF-8")).getString("tag_name");
                        main.post(() -> result.success(tag));
                    } catch (Exception e) {
                        main.post(() -> result.error("NET", e.toString(), null));
                    }
                });
            } else if (call.method.equals("install")) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O
                        && !activity.getPackageManager().canRequestPackageInstalls()) {
                    try {
                        activity.startActivity(new Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                                Uri.parse("package:" + activity.getPackageName())));
                    } catch (Exception e) {
                        Log.w("Updater", "Sin pantalla de permisos", e);
                    }
                    result.error("PERMISSION", "Permite instalar apps desconocidas", null);
                    return;
                }
                Context context = activity.getApplicationContext();
                registerReceiver(context);
                executor.execute(() -> {
                    try {
                        install(context);
                        main.post(() -> result.success(null));
                    } catch (Exception e) {
                        main.post(() -> result.error("INSTALL", e.toString(), null));
                    }
                });
            } else {
                result.notImplemented();
            }
        });
    }

    private static InputStream open(String url) throws Exception {
        HttpURLConnection connection = (HttpURLConnection) new URL(url).openConnection();
        connection.setConnectTimeout(15000);
        connection.setReadTimeout(30000);
        connection.setRequestProperty("User-Agent", "Cristal");
        if (connection.getResponseCode() != 200) {
            throw new Exception("HTTP " + connection.getResponseCode());
        }
        return connection.getInputStream();
    }

    private static void copy(InputStream in, OutputStream out) throws Exception {
        byte[] buffer = new byte[65536];
        for (int n; (n = in.read(buffer)) != -1; ) out.write(buffer, 0, n);
    }

    private static void install(Context context) throws Exception {
        PackageInstaller installer = context.getPackageManager().getPackageInstaller();
        PackageInstaller.SessionParams params =
                new PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL);
        params.setAppPackageName(context.getPackageName());
        int id = installer.createSession(params);
        try (PackageInstaller.Session session = installer.openSession(id)) {
            try (InputStream in = open("https://github.com/" + REPO + "/releases/latest/download/Cristal.apk");
                 OutputStream out = session.openWrite("cristal", 0, -1)) {
                copy(in, out);
                session.fsync(out);
            }
            int flags = PendingIntent.FLAG_UPDATE_CURRENT;
            if (Build.VERSION.SDK_INT >= 31) flags |= PendingIntent.FLAG_MUTABLE;
            Intent status = new Intent(ACTION).setPackage(context.getPackageName());
            session.commit(PendingIntent.getBroadcast(context, id, status, flags).getIntentSender());
        } catch (Exception e) {
            installer.abandonSession(id);
            throw e;
        }
    }

    private static void registerReceiver(Context context) {
        if (receiverRegistered) return;
        BroadcastReceiver receiver = new BroadcastReceiver() {
            @Override
            public void onReceive(Context c, Intent intent) {
                int status = intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE);
                if (status == PackageInstaller.STATUS_PENDING_USER_ACTION) {
                    // Android pide confirmacion con el mando.
                    Intent confirm = intent.getParcelableExtra(Intent.EXTRA_INTENT);
                    if (confirm != null) c.startActivity(confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK));
                } else if (status != PackageInstaller.STATUS_SUCCESS) {
                    Log.e("Updater", "Instalacion: " + intent.getStringExtra(PackageInstaller.EXTRA_STATUS_MESSAGE));
                }
            }
        };
        IntentFilter filter = new IntentFilter(ACTION);
        if (Build.VERSION.SDK_INT >= 33) {
            context.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED);
        } else {
            context.registerReceiver(receiver, filter);
        }
        receiverRegistered = true;
    }
}
