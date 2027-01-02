package util;

import java.io.BufferedReader;
import java.io.InputStreamReader;
import java.net.HttpURLConnection;
import java.net.URL;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import model.JsonSerializable;
import model.KoordinatPeta;

/**
 * Utility OOP Geocoding Alamat Warung (Forward & Reverse Geocoding).
 * Menghubungkan pencarian alamat ke OpenStreetMap Nominatim dengan fallback
 * gazetteer lokal kawasan Kampus Telkom University / Bojongsoang / Bandung
 * agar fitur peta tetap berjalan lancar meski koneksi internet terbatas.
 */
public final class GeocoderUtil {

    private static final String NOMINATIM_SEARCH_URL = "https://nominatim.openstreetmap.org/search";
    private static final String NOMINATIM_REVERSE_URL = "https://nominatim.openstreetmap.org/reverse";
    private static final String USER_AGENT = "WarLok-Kampus-JavaPBO/1.0 (support@warlok-kampus.id)";

    private static final Pattern OBJ_PATTERN = Pattern.compile("\\{[^{}]*\\}");
    private static final Pattern LAT_PATTERN = Pattern.compile("\"lat\"\\s*:\\s*\"?(-?\\d+(?:\\.\\d+)?)\"?");
    private static final Pattern LON_PATTERN = Pattern.compile("\"lon\"\\s*:\\s*\"?(-?\\d+(?:\\.\\d+)?)\"?");
    private static final Pattern DISPLAY_PATTERN = Pattern.compile("\"display_name\"\\s*:\\s*\"((?:\\\\.|[^\"\\\\])*)\"");

    /**
     * Objek hasil pencarian koordinat peta (implementasi JsonSerializable).
     */
    public static class GeocodeResult implements JsonSerializable {

        private final String displayName;
        private final double lat;
        private final double lng;

        public GeocodeResult(String displayName, double lat, double lng) {
            this.displayName = displayName;
            this.lat = Math.round(lat * 10000000.0) / 10000000.0;
            this.lng = Math.round(lng * 10000000.0) / 10000000.0;
        }

        public String getDisplayName() {
            return displayName;
        }

        public double getLat() {
            return lat;
        }

        public double getLng() {
            return lng;
        }

        @Override
        public String toJson() {
            return "{"
                    + "\"display_name\":" + JsonUtil.quote(displayName) + ","
                    + "\"lat\":" + String.format(Locale.US, "%.7f", lat) + ","
                    + "\"lng\":" + String.format(Locale.US, "%.7f", lng)
                    + "}";
        }

        @Override
        public String toJson(String contextPath) {
            return toJson();
        }
    }

    // Gazetteer lokal area sekitar kampus Telkom University & Bandung Selatan sebagai fallback andal
    private static final GeocodeResult[] LOCAL_GAZETTEER = new GeocodeResult[]{
        new GeocodeResult("Jl. Telekomunikasi Terusan Buahbatu, Sukapura, Dayeuhkolot, Bandung", -6.9733000, 107.6305000),
        new GeocodeResult("Jl. Sukabirus, Citeureup, Dayeuhkolot, Kabupaten Bandung", -6.9772000, 107.6302000),
        new GeocodeResult("Jl. Sukapura, Dayeuhkolot, Kabupaten Bandung", -6.9708000, 107.6331000),
        new GeocodeResult("Gg. PGA, Lengkong, Bojongsoang, Kabupaten Bandung", -6.9756000, 107.6352000),
        new GeocodeResult("Jl. Raya Bojongsoang, Lengkong, Bojongsoang, Kabupaten Bandung", -6.9795000, 107.6378000),
        new GeocodeResult("Jl. Cikoneng, Bojongsoang, Kabupaten Bandung", -6.9834000, 107.6409000),
        new GeocodeResult("Jl. Ciganitri, Cipagalo, Bojongsoang, Kabupaten Bandung", -6.9685000, 107.6392000),
        new GeocodeResult("Kawasan Mangga Dua Sukabirus, Citeureup, Dayeuhkolot, Bandung", -6.9786000, 107.6289000),
        new GeocodeResult("Jl. Raya Dayeuhkolot, Citeureup, Dayeuhkolot, Kabupaten Bandung", -6.9852000, 107.6251000),
        new GeocodeResult("Jl. Terusan Buahbatu, Cipagalo, Bojongsoang, Bandung", -6.9634000, 107.6375000)
    };

    private GeocoderUtil() {
    }

    public static List<GeocodeResult> search(String query, int limit) {
        if (query == null) {
            return new ArrayList<>();
        }
        String clean = query.trim();
        if (clean.length() < 3) {
            return new ArrayList<>();
        }
        int safeLimit = Math.max(1, Math.min(8, limit));
        List<String> variants = buildQueryVariants(clean);

        // 1. Prioritaskan area Bandung & Bojongsoang di OpenStreetMap Nominatim
        for (String variant : variants) {
            List<GeocodeResult> results = requestNominatimSearch(variant, safeLimit, true);
            if (!results.isEmpty()) {
                return results;
            }
        }

        // 2. Perluas pencarian ke seluruh Indonesia
        for (String variant : variants) {
            List<GeocodeResult> results = requestNominatimSearch(variant, safeLimit, false);
            if (!results.isEmpty()) {
                return results;
            }
        }

        // 3. Fallback gazetteer lokal kawasan kampus jika jaringan eksternal tidak terjangkau
        return searchLocalGazetteer(clean, safeLimit);
    }

    public static GeocodeResult geocodeFirst(String address) {
        List<GeocodeResult> list = search(address, 1);
        return list.isEmpty() ? null : list.get(0);
    }

    public static String reverse(double lat, double lng) {
        if (lat < -90.0 || lat > 90.0 || lng < -180.0 || lng > 180.0) {
            return null;
        }
        try {
            String urlStr = NOMINATIM_REVERSE_URL
                    + "?format=jsonv2"
                    + "&lat=" + String.format(Locale.US, "%.7f", lat)
                    + "&lon=" + String.format(Locale.US, "%.7f", lng)
                    + "&zoom=18&addressdetails=1";
            String body = httpGet(urlStr);
            if (body != null && !body.isEmpty()) {
                Matcher dm = DISPLAY_PATTERN.matcher(body);
                if (dm.find()) {
                    String found = unescapeJsonString(dm.group(1)).trim();
                    if (!found.isEmpty()) {
                        return found;
                    }
                }
            }
        } catch (Exception ignored) {
        }

        // Fallback terdekat dari gazetteer lokal jika dalam radius 3 km kampus
        GeocodeResult nearest = null;
        int bestDist = Integer.MAX_VALUE;
        for (GeocodeResult g : LOCAL_GAZETTEER) {
            int dist = KoordinatPeta.hitungHaversineMeter(lat, lng, g.getLat(), g.getLng());
            if (dist < bestDist) {
                bestDist = dist;
                nearest = g;
            }
        }
        if (nearest != null && bestDist <= 3000) {
            return "Sekitar " + nearest.getDisplayName();
        }
        return null;
    }

    private static List<String> buildQueryVariants(String query) {
        Set<String> variants = new LinkedHashSet<>();
        variants.add(query);

        String norm = query
                .replaceAll("(?i)\\bJl\\.?\\s+", "Jalan ")
                .replaceAll("(?i)\\bGg\\.?\\s+", "Gang ")
                .replaceAll("(?i)\\b(No\\.?|Nomor)\\s*[A-Za-z0-9\\-/]+", "")
                .replaceAll("(?i)\\b(RT|RW)\\.?\\s*\\d+(\\s*/\\s*\\d+)?", "")
                .replaceAll("\\s*,\\s*", ", ")
                .replaceAll("\\s+", " ")
                .replaceAll("^[ ,]+|[ ,]+$", "");

        if (norm.length() >= 3) {
            variants.add(norm);
        }

        String[] rawParts = norm.split(",");
        List<String> parts = new ArrayList<>();
        for (String p : rawParts) {
            String t = p.trim();
            if (!t.isEmpty()) {
                parts.add(t);
            }
        }
        if (parts.size() >= 3) {
            String streetAndCity = parts.get(0) + ", " + parts.get(parts.size() - 2) + ", " + parts.get(parts.size() - 1);
            variants.add(streetAndCity);

            StringBuilder areaOnly = new StringBuilder();
            for (int i = 1; i < parts.size(); i++) {
                if (i > 1) {
                    areaOnly.append(", ");
                }
                areaOnly.append(parts.get(i));
            }
            if (areaOnly.length() >= 3) {
                variants.add(areaOnly.toString());
            }
        }

        return new ArrayList<>(variants);
    }

    private static List<GeocodeResult> requestNominatimSearch(String query, int limit, boolean preferBandung) {
        List<GeocodeResult> results = new ArrayList<>();
        try {
            StringBuilder urlSb = new StringBuilder(NOMINATIM_SEARCH_URL);
            urlSb.append("?format=jsonv2");
            urlSb.append("&q=").append(URLEncoder.encode(query, "UTF-8"));
            urlSb.append("&limit=").append(limit);
            urlSb.append("&countrycodes=id&addressdetails=1");
            if (preferBandung) {
                urlSb.append("&viewbox=107.45,-6.80,107.85,-7.12&bounded=0");
            }

            String body = httpGet(urlSb.toString());
            if (body == null || body.isEmpty()) {
                return results;
            }

            // Hapus objek bersarang "address":{...} agar ekstraksi top-level akurat
            String flattened = body.replaceAll("\"address\"\\s*:\\s*\\{[^{}]*\\}", "");
            Matcher objMatcher = OBJ_PATTERN.matcher(flattened);
            while (objMatcher.find()) {
                String obj = objMatcher.group();
                Matcher latM = LAT_PATTERN.matcher(obj);
                Matcher lonM = LON_PATTERN.matcher(obj);
                if (!latM.find() || !lonM.find()) {
                    continue;
                }
                double lat = Double.parseDouble(latM.group(1));
                double lng = Double.parseDouble(lonM.group(1));
                if (lat < -90.0 || lat > 90.0 || lng < -180.0 || lng > 180.0) {
                    continue;
                }
                Matcher dispM = DISPLAY_PATTERN.matcher(obj);
                String disp = dispM.find() ? unescapeJsonString(dispM.group(1)).trim() : query;
                results.add(new GeocodeResult(disp.isEmpty() ? query : disp, lat, lng));
            }
        } catch (Exception ignored) {
        }
        return results;
    }

    private static List<GeocodeResult> searchLocalGazetteer(String query, int limit) {
        List<GeocodeResult> matched = new ArrayList<>();
        String lower = query.toLowerCase(Locale.ROOT);
        String[] tokens = lower.split("[^a-z0-9]+");

        for (GeocodeResult item : LOCAL_GAZETTEER) {
            String hay = item.getDisplayName().toLowerCase(Locale.ROOT);
            boolean hit = hay.contains(lower);
            if (!hit) {
                for (String tk : tokens) {
                    if (tk.length() >= 4 && !"jalan".equals(tk) && !"gang".equals(tk)
                            && !"nomor".equals(tk) && hay.contains(tk)) {
                        hit = true;
                        break;
                    }
                }
            }
            if (hit) {
                matched.add(item);
                if (matched.size() >= limit) {
                    break;
                }
            }
        }
        return matched;
    }

    private static String httpGet(String urlStr) throws Exception {
        URL url = new URL(urlStr);
        HttpURLConnection conn = (HttpURLConnection) url.openConnection();
        conn.setRequestMethod("GET");
        conn.setConnectTimeout(4000);
        conn.setReadTimeout(4000);
        conn.setRequestProperty("User-Agent", USER_AGENT);
        conn.setRequestProperty("Accept", "application/json");
        conn.setRequestProperty("Accept-Language", "id,en;q=0.8");

        int code = conn.getResponseCode();
        if (code < 200 || code >= 300) {
            return null;
        }
        StringBuilder sb = new StringBuilder();
        try (BufferedReader br = new BufferedReader(
                new InputStreamReader(conn.getInputStream(), StandardCharsets.UTF_8))) {
            String line;
            while ((line = br.readLine()) != null) {
                sb.append(line);
            }
        }
        return sb.toString();
    }

    private static String unescapeJsonString(String raw) {
        if (raw == null) {
            return "";
        }
        StringBuilder sb = new StringBuilder(raw.length());
        for (int i = 0; i < raw.length(); i++) {
            char c = raw.charAt(i);
            if (c == '\\' && i + 1 < raw.length()) {
                char next = raw.charAt(++i);
                switch (next) {
                    case '"':
                        sb.append('"');
                        break;
                    case '\\':
                        sb.append('\\');
                        break;
                    case '/':
                        sb.append('/');
                        break;
                    case 'n':
                        sb.append(' ');
                        break;
                    case 'r':
                    case 't':
                        sb.append(' ');
                        break;
                    case 'u':
                        if (i + 4 < raw.length()) {
                            String hex = raw.substring(i + 1, i + 5);
                            try {
                                sb.append((char) Integer.parseInt(hex, 16));
                                i += 4;
                            } catch (NumberFormatException e) {
                                sb.append("\\u").append(hex);
                                i += 4;
                            }
                        }
                        break;
                    default:
                        sb.append(next);
                        break;
                }
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }
}
