package model;

import java.time.LocalTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;

/**
 * Kelas bagian dari Store melalui relasi Composition (Strong Has-A):
 * JamOperasional diciptakan dan dimiliki penuh oleh Store.
 * Memenuhi rubrik: Class Relationship (Composition) & Enkapsulasi.
 */
public class JamOperasional {

    private static final ZoneId ZONE_WIB = ZoneId.of("Asia/Jakarta");
    private static final DateTimeFormatter HM_FORMAT = DateTimeFormatter.ofPattern("HH:mm");

    private String jamBuka;
    private String jamTutup;
    private String hariOperasional;
    private boolean bukaManual;

    public JamOperasional() {
        this.jamBuka = "07:00";
        this.jamTutup = "22:00";
        this.hariOperasional = "Senin - Minggu";
        this.bukaManual = true;
    }

    public JamOperasional(String jamBuka, String jamTutup, String hariOperasional, boolean bukaManual) {
        this.jamBuka = (jamBuka == null || jamBuka.trim().isEmpty()) ? "07:00" : jamBuka.trim();
        this.jamTutup = (jamTutup == null || jamTutup.trim().isEmpty()) ? "22:00" : jamTutup.trim();
        this.hariOperasional = (hariOperasional == null || hariOperasional.trim().isEmpty())
                ? "Senin - Minggu" : hariOperasional.trim();
        this.bukaManual = bukaManual;
    }

    public String getJamKerjaLabel() {
        String b = (jamBuka == null || jamBuka.isEmpty()) ? "07:00" : jamBuka;
        String t = (jamTutup == null || jamTutup.isEmpty()) ? "22:00" : jamTutup;
        return b + " - " + t + " WIB";
    }

    public boolean isOperatingNow() {
        if (!bukaManual) {
            return false;
        }
        String b = (jamBuka == null || jamBuka.isEmpty()) ? "00:00" : jamBuka;
        String t = (jamTutup == null || jamTutup.isEmpty()) ? "23:59" : jamTutup;
        String nowStr = LocalTime.now(ZONE_WIB).format(HM_FORMAT);

        if (b.compareTo(t) <= 0) {
            return nowStr.compareTo(b) >= 0 && nowStr.compareTo(t) <= 0;
        }
        // Mendukung jam kerja lintas tengah malam (misal 18:00 - 02:00)
        return nowStr.compareTo(b) >= 0 || nowStr.compareTo(t) <= 0;
    }

    public String getJamBuka() {
        return jamBuka;
    }

    public void setJamBuka(String jamBuka) {
        this.jamBuka = (jamBuka == null || jamBuka.trim().isEmpty()) ? "07:00" : jamBuka.trim();
    }

    public String getJamTutup() {
        return jamTutup;
    }

    public void setJamTutup(String jamTutup) {
        this.jamTutup = (jamTutup == null || jamTutup.trim().isEmpty()) ? "22:00" : jamTutup.trim();
    }

    public String getHariOperasional() {
        return hariOperasional;
    }

    public void setHariOperasional(String hariOperasional) {
        this.hariOperasional = (hariOperasional == null || hariOperasional.trim().isEmpty())
                ? "Senin - Minggu" : hariOperasional.trim();
    }

    public boolean isBukaManual() {
        return bukaManual;
    }

    public void setBukaManual(boolean bukaManual) {
        this.bukaManual = bukaManual;
    }
}
