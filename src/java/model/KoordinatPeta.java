package model;

/**
 * Kelas bagian dari Store melalui relasi Composition (Strong Has-A):
 * Menyimpan koordinat geografis Leaflet & perhitungan jarak Haversine ke kampus.
 * Memenuhi rubrik: Composition, Static, Enkapsulasi, & Polymorphism (Overloading).
 */
public class KoordinatPeta {

    public static final double CAMPUS_LAT = -6.9733;
    public static final double CAMPUS_LNG = 107.6305;
    private static final double EARTH_RADIUS_METERS = 6371000.0;

    private double latitude;
    private double longitude;
    private int sudutPeta;

    public KoordinatPeta() {
        this.latitude = -6.9740;
        this.longitude = 107.6308;
        this.sudutPeta = 45;
    }

    public KoordinatPeta(double latitude, double longitude, int sudutPeta) {
        this.latitude = latitude;
        this.longitude = longitude;
        this.sudutPeta = sudutPeta;
    }

    // Method Overloading 1: Hitung jarak ke titik pusat kampus Telkom University
    public static int hitungHaversineMeter(double targetLat, double targetLng) {
        return hitungHaversineMeter(CAMPUS_LAT, CAMPUS_LNG, targetLat, targetLng);
    }

    // Method Overloading 2: Hitung jarak antara dua titik koordinat bebas
    public static int hitungHaversineMeter(double lat1, double lng1, double lat2, double lng2) {
        double dLat = Math.toRadians(lat2 - lat1);
        double dLng = Math.toRadians(lng2 - lng1);
        double a = Math.sin(dLat / 2.0) * Math.sin(dLat / 2.0)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLng / 2.0) * Math.sin(dLng / 2.0);
        double c = 2.0 * Math.atan2(Math.sqrt(a), Math.sqrt(1.0 - a));
        return Math.max(20, (int) Math.round(EARTH_RADIUS_METERS * c));
    }

    public int hitungJarakKeKampus() {
        return hitungHaversineMeter(this.latitude, this.longitude);
    }

    public double getLatitude() {
        return latitude;
    }

    public void setLatitude(double latitude) {
        this.latitude = latitude;
    }

    public double getLongitude() {
        return longitude;
    }

    public void setLongitude(double longitude) {
        this.longitude = longitude;
    }

    public int getSudutPeta() {
        return sudutPeta;
    }

    public void setSudutPeta(int sudutPeta) {
        this.sudutPeta = sudutPeta;
    }
}
