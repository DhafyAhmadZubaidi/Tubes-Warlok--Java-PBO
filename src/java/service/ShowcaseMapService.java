package service;

import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import model.JsonSerializable;
import model.KoordinatPeta;
import model.Produk;
import model.Store;
import util.FormatUtil;
import util.JsonUtil;

/**
 * Service Backend khusus Peta Showcase & Perhitungan Jarak Berbasis Lokasi GPS Device User.
 * Seluruh kalkulasi Haversine, konfigurasi peta Leaflet, penyaringan radius, pengurutan jarak,
 * dan penyimpanan titik lokasi device di HttpSession ditangani terpusat di sisi backend Java.
 */
public class ShowcaseMapService {

    public static final String SESSION_DEVICE_LAT = "warlok_device_lat";
    public static final String SESSION_DEVICE_LNG = "warlok_device_lng";
    public static final String SESSION_DEVICE_ACC = "warlok_device_acc";

    public static final String TILE_URL = "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png";
    public static final String TILE_ATTRIBUTION = "&copy; OpenStreetMap";
    public static final int MAX_ZOOM = 19;
    public static final int DEFAULT_ZOOM = 15;
    public static final int FOCUS_ZOOM = 16;
    public static final int[] RADIUS_OPTIONS = {0, 500, 1000, 2000, 5000, 10000};

    /**
     * Representasi lokasi device pengguna (titik acuan utama perhitungan jarak warung).
     */
    public static class DeviceLocation implements JsonSerializable {

        private final Double lat;
        private final Double lng;
        private final Integer accuracy;
        private final boolean detected;
        private final double viewCenterLat;
        private final double viewCenterLng;

        public DeviceLocation(Double lat, Double lng, Integer accuracy, boolean detected,
                              double viewCenterLat, double viewCenterLng) {
            this.lat = lat;
            this.lng = lng;
            this.accuracy = accuracy;
            this.detected = detected;
            this.viewCenterLat = viewCenterLat;
            this.viewCenterLng = viewCenterLng;
        }

        public Double getLat() {
            return lat;
        }

        public Double getLng() {
            return lng;
        }

        public Integer getAccuracy() {
            return accuracy;
        }

        public boolean isDetected() {
            return detected && lat != null && lng != null;
        }

        public double getViewCenterLat() {
            return viewCenterLat;
        }

        public double getViewCenterLng() {
            return viewCenterLng;
        }

        @Override
        public String toJson() {
            return toJson("");
        }

        @Override
        public String toJson(String contextPath) {
            return "{"
                    + "\"detected\":" + isDetected() + ","
                    + "\"lat\":" + (lat != null ? String.format(Locale.US, "%.7f", lat) : "null") + ","
                    + "\"lng\":" + (lng != null ? String.format(Locale.US, "%.7f", lng) : "null") + ","
                    + "\"accuracy\":" + (accuracy != null && accuracy > 0 ? accuracy : "null") + ","
                    + "\"view_center_lat\":" + String.format(Locale.US, "%.7f", viewCenterLat) + ","
                    + "\"view_center_lng\":" + String.format(Locale.US, "%.7f", viewCenterLng)
                    + "}";
        }
    }

    public static void saveDeviceLocation(HttpSession session, double lat, double lng, Integer accuracy) {
        if (session == null || !KoordinatPeta.isValidCoordinate(lat, lng)) {
            return;
        }
        session.setAttribute(SESSION_DEVICE_LAT, lat);
        session.setAttribute(SESSION_DEVICE_LNG, lng);
        if (accuracy != null && accuracy > 0) {
            session.setAttribute(SESSION_DEVICE_ACC, accuracy);
        } else {
            session.removeAttribute(SESSION_DEVICE_ACC);
        }
    }

    public static Double parseDoubleOrNull(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return null;
        }
        try {
            double v = Double.parseDouble(raw.trim());
            return (Double.isNaN(v) || Double.isInfinite(v)) ? null : v;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    public static Integer parsePositiveIntOrNull(String raw) {
        if (raw == null || raw.trim().isEmpty()) {
            return null;
        }
        try {
            double d = Double.parseDouble(raw.trim());
            int v = (int) Math.round(d);
            return v > 0 ? v : null;
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /**
     * Resolusi titik lokasi device user:
     * 1. Prioritas parameter koordinat GPS terbaru (jika dikirim via query/API) -> simpan ke session.
     * 2. Jika tidak ada di parameter, ambil dari HttpSession (hasil deteksi GPS device sebelumnya).
     * 3. Jika device belum memberikan lokasi GPS, titik user belum terdeteksi (detected=false),
     *    sedangkan pusat tampilan peta awal menggunakan centroid warung yang tersedia (bukan titik kampus).
     */
    public DeviceLocation resolveDeviceLocation(HttpServletRequest request, List<Store> stores) {
        HttpSession session = request.getSession(false);
        Double paramLat = parseDoubleOrNull(request.getParameter("lat"));
        Double paramLng = parseDoubleOrNull(request.getParameter("lng"));
        Integer paramAcc = parsePositiveIntOrNull(request.getParameter("accuracy"));

        if (paramLat != null && paramLng != null && KoordinatPeta.isValidCoordinate(paramLat, paramLng)) {
            HttpSession activeSession = request.getSession(true);
            saveDeviceLocation(activeSession, paramLat, paramLng, paramAcc);
            return new DeviceLocation(paramLat, paramLng, paramAcc, true, paramLat, paramLng);
        }

        if (session != null) {
            Object sLat = session.getAttribute(SESSION_DEVICE_LAT);
            Object sLng = session.getAttribute(SESSION_DEVICE_LNG);
            Object sAcc = session.getAttribute(SESSION_DEVICE_ACC);
            if (sLat instanceof Double && sLng instanceof Double) {
                double lat = (Double) sLat;
                double lng = (Double) sLng;
                if (KoordinatPeta.isValidCoordinate(lat, lng)) {
                    Integer acc = (sAcc instanceof Integer) ? (Integer) sAcc : null;
                    return new DeviceLocation(lat, lng, acc, true, lat, lng);
                }
            }
        }

        double[] centroid = computeStoreCentroid(stores);
        return new DeviceLocation(null, null, null, false, centroid[0], centroid[1]);
    }

    public double[] computeStoreCentroid(List<Store> stores) {
        if (stores == null || stores.isEmpty()) {
            return new double[]{-6.9175, 107.6191};
        }
        double sumLat = 0.0;
        double sumLng = 0.0;
        int valid = 0;
        for (Store st : stores) {
            if (KoordinatPeta.isValidCoordinate(st.getLatitude(), st.getLongitude())) {
                sumLat += st.getLatitude();
                sumLng += st.getLongitude();
                valid++;
            }
        }
        if (valid == 0) {
            return new double[]{-6.9175, 107.6191};
        }
        return new double[]{sumLat / valid, sumLng / valid};
    }

    /**
     * Hitung ulang jarak setiap warung di backend menggunakan titik GPS asli device user,
     * lalu urutkan warung dari yang paling dekat dengan lokasi device user.
     * Jika lokasi device belum aktif, jarak ditandai -1 (Menunggu GPS) agar tidak memakai jarak kampus.
     */
    public void applyDeviceDistancesAndSort(List<Store> stores, DeviceLocation deviceLoc) {
        if (stores == null || stores.isEmpty()) {
            return;
        }
        if (deviceLoc != null && deviceLoc.isDetected()) {
            double uLat = deviceLoc.getLat();
            double uLng = deviceLoc.getLng();
            for (Store st : stores) {
                st.perbaruiJarakDariDevice(uLat, uLng);
            }
            stores.sort(Comparator.comparingInt(Store::getJarakMeter).thenComparingInt(Store::getId));
        } else {
            for (Store st : stores) {
                st.setJarakMeter(-1);
            }
            stores.sort(Comparator.comparingInt(Store::getId));
        }
    }

    public List<Store> filterStores(List<Store> stores, DeviceLocation deviceLoc,
                                    int radiusMeter, boolean onlyOpen, String storeQuery) {
        List<Store> result = new ArrayList<>();
        String sq = (storeQuery != null) ? storeQuery.trim().toLowerCase(Locale.ROOT) : "";
        boolean canFilterRadius = radiusMeter > 0 && deviceLoc != null && deviceLoc.isDetected();

        for (Store st : stores) {
            if (canFilterRadius && (st.getJarakMeter() < 0 || st.getJarakMeter() > radiusMeter)) {
                continue;
            }
            if (onlyOpen && !st.isOperatingNow()) {
                continue;
            }
            if (!sq.isEmpty()) {
                String name = st.getNama() != null ? st.getNama().toLowerCase(Locale.ROOT) : "";
                String addr = st.getAlamatKoordinat() != null ? st.getAlamatKoordinat().toLowerCase(Locale.ROOT) : "";
                if (!name.contains(sq) && !addr.contains(sq)) {
                    continue;
                }
            }
            result.add(st);
        }
        return result;
    }

    public List<Produk> filterAndSortProducts(List<Store> allStores, List<Store> visibleStores,
                                              DeviceLocation deviceLoc, int radiusMeter, int selectedStoreId,
                                              String productQuery, String category, boolean onlyStock,
                                              boolean onlyOpen, String sortBy) {
        Set<Integer> visibleIds = new HashSet<>();
        for (Store st : visibleStores) {
            visibleIds.add(st.getId());
        }

        String q = (productQuery != null) ? productQuery.trim().toLowerCase(Locale.ROOT) : "";
        String cat = (category != null) ? category.trim() : "";
        boolean canFilterRadius = radiusMeter > 0 && deviceLoc != null && deviceLoc.isDetected();

        List<Produk> result = new ArrayList<>();
        for (Store st : allStores) {
            if (selectedStoreId > 0) {
                if (st.getId() != selectedStoreId) {
                    continue;
                }
            } else if (!visibleIds.contains(st.getId())) {
                continue;
            }

            if (canFilterRadius && (st.getJarakMeter() < 0 || st.getJarakMeter() > radiusMeter)) {
                continue;
            }
            if (onlyOpen && !st.isOperatingNow()) {
                continue;
            }

            for (Produk p : st.getDaftarProduk()) {
                int effStock = p.isAktif() ? p.getStok() : 0;
                if (onlyStock && effStock <= 0) {
                    continue;
                }
                if (!cat.isEmpty() && !cat.equals(p.getKategori())) {
                    continue;
                }
                if (!q.isEmpty()) {
                    String pName = p.getNama() != null ? p.getNama().toLowerCase(Locale.ROOT) : "";
                    String sName = st.getNama() != null ? st.getNama().toLowerCase(Locale.ROOT) : "";
                    String pCat = p.getKategori() != null ? p.getKategori().toLowerCase(Locale.ROOT) : "";
                    if (!pName.contains(q) && !sName.contains(q) && !pCat.contains(q)) {
                        continue;
                    }
                }
                result.add(p);
            }
        }

        String sort = (sortBy != null) ? sortBy.trim() : "dist";
        result.sort((a, b) -> {
            if ("price".equals(sort)) {
                return Integer.compare(a.getHarga(), b.getHarga());
            }
            if ("product_rate".equals(sort)) {
                int cmp = Double.compare(b.getRatingProduk(), a.getRatingProduk());
                return cmp != 0 ? cmp : Integer.compare(b.getJumlahUlasanProduk(), a.getJumlahUlasanProduk());
            }
            if ("store_rate".equals(sort)) {
                double ra = a.getStore() != null ? a.getStore().getAverageRating() : 0.0;
                double rb = b.getStore() != null ? b.getStore().getAverageRating() : 0.0;
                return Double.compare(rb, ra);
            }
            int da = a.getStore() != null ? a.getStore().getJarakMeter() : Integer.MAX_VALUE;
            int db = b.getStore() != null ? b.getStore().getJarakMeter() : Integer.MAX_VALUE;
            if (da < 0) da = Integer.MAX_VALUE;
            if (db < 0) db = Integer.MAX_VALUE;
            int cmp = Integer.compare(da, db);
            return cmp != 0 ? cmp : Integer.compare(a.getId(), b.getId());
        });

        return result;
    }

    public String buildMapConfigJson(List<Store> stores, DeviceLocation deviceLoc, int radiusMeter) {
        StringBuilder radiusJson = new StringBuilder("[");
        for (int i = 0; i < RADIUS_OPTIONS.length; i++) {
            int val = RADIUS_OPTIONS[i];
            if (i > 0) {
                radiusJson.append(",");
            }
            String label = (val == 0) ? "Semua" : FormatUtil.formatJarak(val).replace(",0 ", " ");
            radiusJson.append("{\"val\":").append(val).append(",\"label\":").append(JsonUtil.quote(label)).append("}");
        }
        radiusJson.append("]");

        double centerLat = deviceLoc != null ? deviceLoc.getViewCenterLat() : -6.9175;
        double centerLng = deviceLoc != null ? deviceLoc.getViewCenterLng() : 107.6191;

        return "{"
                + "\"tile_url\":" + JsonUtil.quote(TILE_URL) + ","
                + "\"attribution\":" + JsonUtil.quote(TILE_ATTRIBUTION) + ","
                + "\"max_zoom\":" + MAX_ZOOM + ","
                + "\"default_zoom\":" + DEFAULT_ZOOM + ","
                + "\"focus_zoom\":" + FOCUS_ZOOM + ","
                + "\"center_lat\":" + String.format(Locale.US, "%.7f", centerLat) + ","
                + "\"center_lng\":" + String.format(Locale.US, "%.7f", centerLng) + ","
                + "\"radius_meter\":" + Math.max(0, radiusMeter) + ","
                + "\"has_device_location\":" + (deviceLoc != null && deviceLoc.isDetected()) + ","
                + "\"store_count\":" + (stores != null ? stores.size() : 0) + ","
                + "\"radius_options\":" + radiusJson
                + "}";
    }
}
