package app.kiyi;

import android.app.*;
import android.content.*;
import android.media.AudioAttributes;
import android.os.*;

/** Yolculuk bitince sessizce titrer ve bildirim gösterir; ekran kapalıyken de çalışır. */
public class Uyari extends BroadcastReceiver {
  static final int NO = 1;
  static volatile boolean acik; // Kıyı ekranda mı

  static NotificationManager nm(Context c) { return (NotificationManager) c.getSystemService(Context.NOTIFICATION_SERVICE); }

  static int res(Context c) { return c.getResources().getIdentifier("yelken", "drawable", c.getPackageName()); }

  static PendingIntent ac(Context c) {
    return PendingIntent.getActivity(c, 0, new Intent(c, MainActivity.class).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK | Intent.FLAG_ACTIVITY_SINGLE_TOP), PendingIntent.FLAG_IMMUTABLE);
  }

  static PendingIntent alarm(Context c, String b, String m) {
    return PendingIntent.getBroadcast(c, 1, new Intent(c, Uyari.class).putExtra("b", b).putExtra("m", m), PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
  }

  static void kanal(Context c, String id, String ad, int onem) {
    NotificationChannel k = new NotificationChannel(id, ad, onem);
    k.setSound(null, null); k.enableVibration(false);
    nm(c).createNotificationChannel(k);
  }

  static void kur(Context c, long bitis, String is, String b, String m) {
    kanal(c, "yolda", "Yoldayken geri sayım", NotificationManager.IMPORTANCE_LOW);
    nm(c).notify(NO, new Notification.Builder(c, "yolda").setSmallIcon(res(c)).setColor(0xff0b6f86).setContentTitle(is).setContentText("Yolda")
        .setWhen(bitis).setShowWhen(true).setUsesChronometer(true).setChronometerCountDown(true).setOngoing(true).setOnlyAlertOnce(true).setContentIntent(ac(c)).build());
    AlarmManager a = (AlarmManager) c.getSystemService(Context.ALARM_SERVICE);
    PendingIntent p = alarm(c, b, m);
    try { a.setAlarmClock(new AlarmManager.AlarmClockInfo(bitis, ac(c)), p); }
    catch (SecurityException e) { a.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, bitis, p); }
  }

  static void iptal(Context c) {
    ((AlarmManager) c.getSystemService(Context.ALARM_SERVICE)).cancel(alarm(c, "", ""));
    nm(c).cancel(NO);
  }

  @Override public void onReceive(Context c, Intent i) {
    ((Vibrator) c.getSystemService(Context.VIBRATOR_SERVICE)).vibrate(VibrationEffect.createWaveform(new long[]{0, 350, 180, 350, 180, 700}, -1),
        new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).build());
    if (acik) { nm(c).cancel(NO); return; }
    kanal(c, "vardi", "Yolculuk bitti", NotificationManager.IMPORTANCE_HIGH);
    nm(c).cancel(NO);
    nm(c).notify(NO, new Notification.Builder(c, "vardi").setSmallIcon(res(c)).setColor(0xff0b6f86).setContentTitle(i.getStringExtra("b")).setContentText(i.getStringExtra("m"))
        .setCategory(Notification.CATEGORY_ALARM).setAutoCancel(true).setContentIntent(ac(c)).build());
  }
}
