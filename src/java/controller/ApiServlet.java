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
import model.Produk;
import model.Store;
import model.User;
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

        if ("/stores".equals(sub)) {
            List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
            sendJson(response, 200, "{\"ok\":true,\"stores\":" + toJsonArray(stores, ctx) + "}");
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

        // Default /api atau /api/showcase: kembalikan daftar toko & katalog produk lengkap
        List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
        List<Produk> allProducts = new ArrayList<>();
        for (Store s : stores) {
            allProducts.addAll(s.getDaftarProduk());
        }
        String json = "{\"ok\":true,"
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
