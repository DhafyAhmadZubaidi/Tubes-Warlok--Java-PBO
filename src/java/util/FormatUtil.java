package util;

import java.io.UnsupportedEncodingException;
import java.net.URLEncoder;
import java.sql.Timestamp;
import java.text.NumberFormat;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/**
 * Utility Static untuk pemformatan mata uang Rupiah, HTML escaping, URL aset, dan waktu WIB.
 */
public final class FormatUtil {

    private static final Locale LOCALE_ID = new Locale("id", "ID");
    private static final ZoneId ZONE_WIB = ZoneId.of("Asia/Jakarta");
    private static final DateTimeFormatter TIME_HM = DateTimeFormatter.ofPattern("HH:mm", LOCALE_ID);
    private static final DateTimeFormatter DATE_FULL = DateTimeFormatter.ofPattern("EEE, dd MMMM yyyy", LOCALE_ID);
    private static final DateTimeFormatter DATE_SHORT_TIME = DateTimeFormatter.ofPattern("dd MMM, HH:mm", LOCALE_ID);
    private static final DateTimeFormatter TIME_HMS = DateTimeFormatter.ofPattern("HH:mm:ss", LOCALE_ID);

    private FormatUtil() {
    }

    public static String rupiahNumber(long nominal) {
        NumberFormat nf = NumberFormat.getInstance(LOCALE_ID);
        return nf.format(nominal);
    }

    public static String rupiah(long nominal) {
        return "Rp " + rupiahNumber(nominal);
    }

    public static String esc(String text) {
        if (text == null) {
            return "";
        }
        return text.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    public static String formatJamWib(Timestamp ts) {
        if (ts == null) {
            return "-";
        }
        ZonedDateTime zdt = ts.toInstant().atZone(ZONE_WIB);
        return zdt.format(TIME_HM);
    }

    public static String todayDateWib() {
        return ZonedDateTime.now(ZONE_WIB).format(DATE_FULL);
    }

    public static String nowTimeWib() {
        return ZonedDateTime.now(ZONE_WIB).format(TIME_HMS) + " WIB";
    }

    public static String diffForHumans(Timestamp ts) {
        if (ts == null) {
            return "Baru saja";
        }
        long seconds = Math.max(0, Duration.between(ts.toInstant(), Instant.now()).getSeconds());
        if (seconds < 60) {
            return "Baru saja";
        }
        long minutes = seconds / 60;
        if (minutes < 60) {
            return minutes + " menit yang lalu";
        }
        long hours = minutes / 60;
        if (hours < 24) {
            return hours + " jam yang lalu";
        }
        long days = hours / 24;
        return days + " hari yang lalu";
    }

    public static String formatJarak(int meter) {
        int safe = Math.max(0, meter);
        if (safe < 1000) {
            return safe + " m";
        }
        return String.format(LOCALE_ID, "%.1f km", safe / 1000.0);
    }

    public static int estimasiJalanMenit(int meter) {
        return Math.max(1, (int) Math.ceil(Math.max(0, meter) / 80.0));
    }

    public static String formatTanggalSingkatWib(Timestamp ts) {
        if (ts == null) {
            return "-";
        }
        return ts.toInstant().atZone(ZONE_WIB).format(DATE_SHORT_TIME) + " WIB";
    }

    public static String statusReservasiLabel(String status) {
        if (status == null) {
            return "-";
        }
        switch (status.trim().toLowerCase(Locale.ROOT)) {
            case "pending":
                return "Menunggu Toko";
            case "ready":
                return "Siap Diambil";
            case "completed":
                return "Selesai";
            case "rejected":
                return "Ditolak Toko";
            case "cancelled":
                return "Dibatalkan";
            default:
                return status;
        }
    }

    public static String statusReservasiBadgeClass(String status) {
        if (status == null) {
            return "badge-slate bg-slate-200 text-slate-700";
        }
        switch (status.trim().toLowerCase(Locale.ROOT)) {
            case "completed":
                return "badge-emerald bg-emerald-100 text-emerald-800";
            case "ready":
                return "badge-blue bg-blue-100 text-blue-800";
            case "pending":
                return "badge-amber bg-amber-100 text-amber-800";
            case "rejected":
                return "badge-red bg-red-100 text-red-700";
            default:
                return "badge-slate bg-slate-200 text-slate-700";
        }
    }

    public static boolean isExpired(Timestamp batasAmbil) {
        return batasAmbil != null && batasAmbil.toInstant().isBefore(Instant.now());
    }

    public static String sisaWaktuLabel(Timestamp batasAmbil) {
        if (batasAmbil == null) {
            return "-";
        }
        Duration dur = Duration.between(Instant.now(), batasAmbil.toInstant());
        if (dur.isNegative() || dur.isZero()) {
            return "Batas ambil lewat";
        }
        long totalMinutes = Math.max(1, (dur.getSeconds() + 59) / 60);
        if (totalMinutes < 60) {
            return "Sisa " + totalMinutes + " mnt";
        }
        long hours = totalMinutes / 60;
        long mins = totalMinutes % 60;
        return mins > 0 ? ("Sisa " + hours + " j " + mins + " mnt") : ("Sisa " + hours + " jam");
    }

    public static String resolveImageUrl(String contextPath, String rawPath, boolean isProductCatalog) {
        if (rawPath == null || rawPath.trim().isEmpty()) {
            return "";
        }
        String clean = rawPath.trim();
        if (clean.startsWith("http://") || clean.startsWith("https://")) {
            return clean;
        }
        String ctx = (contextPath == null) ? "" : contextPath;
        if (clean.startsWith("uploads/")) {
            return ctx + "/" + clean;
        }
        if (isProductCatalog) {
            try {
                String encoded = URLEncoder.encode(clean, "UTF-8").replace("+", "%20");
                return ctx + "/images/" + encoded;
            } catch (UnsupportedEncodingException e) {
                return ctx + "/images/" + clean;
            }
        }
        return ctx + "/" + clean;
    }
}
