package controller;

import exception.WarlokException;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.CartItem;
import model.KoordinatPeta;
import model.Produk;
import model.Store;
import model.User;
import service.ShowcaseMapService;
import util.GeocoderUtil;
import util.JsonUtil;

/**
 * RESTful JSON Backend API Servlet (/api/showcase, /api/stores, /api/cart, /api/stats).
 * Dikonsumsi secara asynchronous oleh kelas-kelas JavaScript ES6 OOP pada Frontend.
 * Memenuhi rubrik tambahan: Backend APIs (Beda bahasa Front JS OOP & Back Java OOP).
 */
@WebServlet(name = "ApiServlet", urlPatterns = {"/api", "/api/*"})
public class ApiServlet extends BaseWarlokServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String sub = getSubPath(request);
        String ctx = request.getContextPath();

        if ("/geocode/search".equals(sub)) {
            String q = request.getParameter("q");
            if (q == null || q.trim().length() < 3) {
                sendJson(response, 422, "{\"ok\":false,\"message\":\"Masukkan alamat minimal 3 karakter.\",\"results\":[]}");
                return;
            }
            List<GeocoderUtil.GeocodeResult> results = GeocoderUtil.search(q.trim(), 5);
            sendJson(response, 200, "{\"ok\":true,\"results\":" + toJsonArray(results, ctx) + "}");
            return;
        }

        if ("/geocode/reverse".equals(sub)) {
            try {
                double lat = Double.parseDouble(request.getParameter("lat"));
                double lng = Double.parseDouble(request.getParameter("lng"));
                if (lat < -90.0 || lat > 90.0 || lng < -180.0 || lng > 180.0) {
                    sendJson(response, 422, "{\"ok\":false,\"display_name\":null}");
                    return;
                }
                String displayName = GeocoderUtil.reverse(lat, lng);
                String json = "{\"ok\":" + (displayName != null ? "true" : "false")
                        + ",\"display_name\":" + JsonUtil.quote(displayName) + "}";
                sendJson(response, 200, json);
            } catch (Exception e) {
                sendJson(response, 422, "{\"ok\":false,\"display_name\":null}");
            }
            return;
        }

        if ("/stores".equals(sub)) {
            ShowcaseMapService mapService = service.getShowcaseMapService();
            List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
            ShowcaseMapService.DeviceLocation deviceLoc = mapService.resolveDeviceLocation(request, stores);
            mapService.applyDeviceDistancesAndSort(stores, deviceLoc);
            String json = "{\"ok\":true,"
                    + "\"user_location\":" + deviceLoc.toJson(ctx) + ","
                    + "\"stores\":" + toJsonArray(stores, ctx)
                    + "}";
            sendJson(response, 200, json);
            return;
        }

        if ("/showcase/map".equals(sub)) {
            ShowcaseMapService mapService = service.getShowcaseMapService();
            List<Store> allStores = service.getStoreDAO().findAllApprovedWithRelations();
            ShowcaseMapService.DeviceLocation deviceLoc = mapService.resolveDeviceLocation(request, allStores);
            mapService.applyDeviceDistancesAndSort(allStores, deviceLoc);

            int radius = parseIntOrDefault(request.getParameter("radius"), 0);
            int storeId = parseIntOrDefault(request.getParameter("store_id"), 0);
            boolean onlyOpen = "1".equals(request.getParameter("only_open"))
                    || "true".equalsIgnoreCase(request.getParameter("only_open"));
            boolean onlyStock = "1".equals(request.getParameter("only_stock"))
                    || "true".equalsIgnoreCase(request.getParameter("only_stock"));
            String storeQuery = request.getParameter("store_q");
            String productQuery = request.getParameter("q");
            String category = request.getParameter("cat");
            String sortBy = request.getParameter("sort");

            List<Store> visibleStores = mapService.filterStores(allStores, deviceLoc, radius, onlyOpen, storeQuery);
            List<Produk> filteredProducts = mapService.filterAndSortProducts(
                    allStores, visibleStores, deviceLoc, radius, storeId,
                    productQuery, category, onlyStock, onlyOpen, sortBy
            );

            String json = "{\"ok\":true,"
                    + "\"user_location\":" + deviceLoc.toJson(ctx) + ","
                    + "\"map_config\":" + mapService.buildMapConfigJson(visibleStores, deviceLoc, radius) + ","
                    + "\"all_stores\":" + toJsonArray(allStores, ctx) + ","
                    + "\"stores\":" + toJsonArray(visibleStores, ctx) + ","
                    + "\"products\":" + toJsonArray(filteredProducts, ctx)
                    + "}";
            sendJson(response, 200, json);
            return;
        }

        if ("/stats".equals(sub)) {
            Map<String, Integer> stats = service.getAdminEcosystemStats();
            String json = "{\"ok\":true,"
                    + "\"total_user\":" + stats.getOrDefault("total_user", 0) + ","
                    + "\"approved_merchant\":" + stats.getOrDefault("approved_merchant", 0) + ","
                    + "\"approved_konsumen\":" + stats.getOrDefault("approved_konsumen", 0) + ","
                    + "\"total_produk\":" + stats.getOrDefault("total_produk", 0) + ","
                    + "\"total_reservasi\":" + stats.getOrDefault("total_reservasi", 0) + ","
                    + "\"reservasi_aktif\":" + stats.getOrDefault("reservasi_aktif", 0) + ","
                    + "\"total_ulasan\":" + stats.getOrDefault("total_ulasan", 0)
                    + "}";
            sendJson(response, 200, json);
            return;
        }

        if ("/cart".equals(sub)) {
            User user = getLoggedUser(request);
            if (user == null || !user.isKonsumen()) {
                sendJson(response, 401, "{\"ok\":false,\"message\":\"Silakan login sebagai Konsumen.\"}");
                return;
            }
            List<CartItem> items = service.getCartDAO().findByUserId(user.getId());
            int totalQty = 0;
            int totalPrice = 0;
            for (CartItem c : items) {
                totalQty += c.getJumlah();
                totalPrice += c.getSubtotal();
            }
            String json = "{\"ok\":true,"
                    + "\"items_count\":" + items.size() + ","
                    + "\"total_qty\":" + totalQty + ","
                    + "\"total_price\":" + totalPrice + ","
                    + "\"items\":" + toJsonArray(items, ctx)
                    + "}";
            sendJson(response, 200, json);
            return;
        }

        // Default /api atau /api/showcase: kembalikan daftar toko, produk, & konfigurasi peta dengan jarak dari GPS device
        ShowcaseMapService mapService = service.getShowcaseMapService();
        List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
        ShowcaseMapService.DeviceLocation deviceLoc = mapService.resolveDeviceLocation(request, stores);
        mapService.applyDeviceDistancesAndSort(stores, deviceLoc);
        List<Produk> allProducts = new ArrayList<>();
        for (Store s : stores) {
            allProducts.addAll(s.getDaftarProduk());
        }
        String json = "{\"ok\":true,"
                + "\"user_location\":" + deviceLoc.toJson(ctx) + ","
                + "\"map_config\":" + mapService.buildMapConfigJson(stores, deviceLoc, 0) + ","
                + "\"stores\":" + toJsonArray(stores, ctx) + ","
                + "\"products\":" + toJsonArray(allProducts, ctx)
                + "}";
        sendJson(response, 200, json);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String sub = getSubPath(request);

        if ("/location".equals(sub) || "/showcase/location".equals(sub)) {
            try {
                Map<String, String> payload = JsonUtil.parseFlatJsonObject(request.getReader());
                Double lat = ShowcaseMapService.parseDoubleOrNull(
                        payload.getOrDefault("lat", request.getParameter("lat"))
                );
                Double lng = ShowcaseMapService.parseDoubleOrNull(
                        payload.getOrDefault("lng", request.getParameter("lng"))
                );
                Integer accuracy = ShowcaseMapService.parsePositiveIntOrNull(
                        payload.getOrDefault("accuracy", request.getParameter("accuracy"))
                );
                if (lat == null || lng == null || !KoordinatPeta.isValidCoordinate(lat, lng)) {
                    sendJson(response, 422, "{\"ok\":false,\"message\":\"Koordinat GPS device tidak valid.\"}");
                    return;
                }

                ShowcaseMapService mapService = service.getShowcaseMapService();
                ShowcaseMapService.saveDeviceLocation(request.getSession(true), lat, lng, accuracy);

                String ctx = request.getContextPath();
                List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
                ShowcaseMapService.DeviceLocation deviceLoc = new ShowcaseMapService.DeviceLocation(
                        lat, lng, accuracy, true, lat, lng
                );
                mapService.applyDeviceDistancesAndSort(stores, deviceLoc);

                List<Produk> allProducts = new ArrayList<>();
                for (Store s : stores) {
                    allProducts.addAll(s.getDaftarProduk());
                }

                String json = "{\"ok\":true,"
                        + "\"message\":\"Titik lokasi GPS device berhasil disinkronkan di backend.\","
                        + "\"user_location\":" + deviceLoc.toJson(ctx) + ","
                        + "\"map_config\":" + mapService.buildMapConfigJson(stores, deviceLoc, 0) + ","
                        + "\"stores\":" + toJsonArray(stores, ctx) + ","
                        + "\"products\":" + toJsonArray(allProducts, ctx)
                        + "}";
                sendJson(response, 200, json);
            } catch (Exception e) {
                sendJson(response, 500, "{\"ok\":false,\"message\":" + JsonUtil.quote("Gagal menyinkronkan GPS device: " + e.getMessage()) + "}");
            }
            return;
        }

        if ("/cart/add".equals(sub)) {
            User user = getLoggedUser(request);
            if (user == null || !user.isKonsumen()) {
                sendJson(response, 401, "{\"ok\":false,\"message\":\"Silakan login sebagai Konsumen terlebih dahulu.\"}");
                return;
            }

            try {
                Map<String, String> payload = JsonUtil.parseFlatJsonObject(request.getReader());
                int productId = parseIntRequired(
                        payload.getOrDefault("product_id", request.getParameter("product_id")),
                        "Produk"
                );
                int qtyToAdd = parseIntOrDefault(
                        payload.getOrDefault("jumlah", request.getParameter("jumlah")),
                        1
                );

                int newProductQty = service.addToCartValidated(user.getId(), productId, qtyToAdd);
                Produk product = service.getProdukDAO().findById(productId);
                List<CartItem> allCart = service.getCartDAO().findByUserId(user.getId());
                int totalQty = 0;
                int totalPrice = 0;
                for (CartItem c : allCart) {
                    totalQty += c.getJumlah();
                    totalPrice += c.getSubtotal();
                }

                String successMsg = (product != null ? product.getNama() : "Barang")
                        + " (x" + qtyToAdd + ") disimpan ke Keranjang Reservasi.";

                String json = "{\"ok\":true,"
                        + "\"message\":" + JsonUtil.quote(successMsg) + ","
                        + "\"product_id\":" + productId + ","
                        + "\"product_qty\":" + newProductQty + ","
                        + "\"items_count\":" + allCart.size() + ","
                        + "\"total_qty\":" + totalQty + ","
                        + "\"total_price\":" + totalPrice
                        + "}";
                sendJson(response, 200, json);
            } catch (WarlokException e) {
                sendJson(response, 422, "{\"ok\":false,\"message\":" + JsonUtil.quote(e.getMessage()) + "}");
            } catch (Exception e) {
                sendJson(response, 500, "{\"ok\":false,\"message\":" + JsonUtil.quote("Kesalahan server: " + e.getMessage()) + "}");
            }
            return;
        }

        sendJson(response, 404, "{\"ok\":false,\"message\":\"Endpoint API tidak ditemukan.\"}");
    }
}
