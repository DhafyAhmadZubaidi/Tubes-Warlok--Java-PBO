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

    // Validasi koordinat geografis bumi (latitude -90..90, longitude -180..180)
    public static boolean isValidCoordinate(double lat, double lng) {
        return !Double.isNaN(lat) && !Double.isNaN(lng)
                && !Double.isInfinite(lat) && !Double.isInfinite(lng)
                && lat >= -90.0 && lat <= 90.0
                && lng >= -180.0 && lng <= 180.0;
    }

    // Method Overloading 1: Hitung jarak ke titik fallback default
    public static int hitungHaversineMeter(double targetLat, double targetLng) {
        return hitungHaversineMeter(CAMPUS_LAT, CAMPUS_LNG, targetLat, targetLng);
    }

    // Method Overloading 2: Hitung jarak Haversine akurat antara dua titik koordinat (titik device user <-> warung)
    public static int hitungHaversineMeter(double lat1, double lng1, double lat2, double lng2) {
        double dLat = Math.toRadians(lat2 - lat1);
        double dLng = Math.toRadians(lng2 - lng1);
        double a = Math.sin(dLat / 2.0) * Math.sin(dLat / 2.0)
                + Math.cos(Math.toRadians(lat1)) * Math.cos(Math.toRadians(lat2))
                * Math.sin(dLng / 2.0) * Math.sin(dLng / 2.0);
        double c = 2.0 * Math.atan2(Math.sqrt(a), Math.sqrt(1.0 - a));
        return Math.max(0, (int) Math.round(EARTH_RADIUS_METERS * c));
    }

    public int hitungJarakDari(double originLat, double originLng) {
        return hitungHaversineMeter(originLat, originLng, this.latitude, this.longitude);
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
