package controller;

import dao.CartDAO;
import exception.ValidasiException;
import exception.WarlokException;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import model.CartItem;
import model.Produk;
import model.Reservasi;
import model.Store;
import model.Ulasan;
import model.User;
import service.ShowcaseMapService;
import util.FileUploadUtil;
import util.JsonUtil;
import util.PasswordUtil;

/**
 * Controller Servlet khusus role Konsumen (/konsumen/dashboard, /showcase, /reservasi, /ulasan, /profil).
 */
@WebServlet(name = "KonsumenServlet", urlPatterns = {"/konsumen", "/konsumen/*"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 512,
        maxFileSize = 1024 * 1024 * 4,
        maxRequestSize = 1024 * 1024 * 8
)
public class KonsumenServlet extends BaseWarlokServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User user = requireRole(request, response, "konsumen");
        if (user == null) {
            return;
        }

        String sub = getSubPath(request);
        if ("".equals(sub)) {
            response.sendRedirect(request.getContextPath() + "/konsumen/dashboard");
            return;
        }

        switch (sub) {
            case "/showcase":
                showShowcase(request, response, user);
                break;
            case "/reservasi":
                showReservasi(request, response, user);
                break;
            case "/ulasan":
                showUlasan(request, response, user);
                break;
            case "/profil":
                request.setAttribute("user", user);
                forwardView(request, response, "konsumen/profil.jsp", "konsumen.profil");
                break;
            default:
                showDashboard(request, response, user);
                break;
        }
    }

    private void showDashboard(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        List<Reservasi> reservasiAktif = service.getReservasiDAO().findActiveByUserId(user.getId());
        List<Reservasi> riwayatReservasi = service.getReservasiDAO().findByUserId(user.getId(), 5);
        long totalBelanjaSelesai = service.getReservasiDAO().sumCompletedByUser(user.getId());

        List<Store> allApprovedStores = service.getStoreDAO().findAllApprovedWithRelations();
        ShowcaseMapService mapService = service.getShowcaseMapService();
        ShowcaseMapService.DeviceLocation deviceLoc = mapService.resolveDeviceLocation(request, allApprovedStores);
        if (deviceLoc.isDetected()) {
            mapService.applyDeviceDistancesAndSort(allApprovedStores, deviceLoc);
        }
        List<Store> tokoTerdekat = allApprovedStores.size() > 4
                ? new ArrayList<>(allApprovedStores.subList(0, 4))
                : allApprovedStores;

        List<Ulasan> ulasanTerbaru = service.getUlasanDAO().findFiltered(null, 4);

        request.setAttribute("user", user);
        request.setAttribute("reservasiAktif", reservasiAktif);
        request.setAttribute("riwayatReservasi", riwayatReservasi);
        request.setAttribute("totalBelanjaSelesai", totalBelanjaSelesai);
        request.setAttribute("tokoTerdekat", tokoTerdekat);
        request.setAttribute("ulasanTerbaru", ulasanTerbaru);
        forwardView(request, response, "konsumen/dashboard.jsp", "konsumen.dashboard");
    }

    private void showShowcase(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        String ctx = request.getContextPath();
        ShowcaseMapService mapService = service.getShowcaseMapService();
        List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
        ShowcaseMapService.DeviceLocation deviceLoc = mapService.resolveDeviceLocation(request, stores);
        mapService.applyDeviceDistancesAndSort(stores, deviceLoc);

        List<Produk> allProducts = new ArrayList<>();
        // Collection Set<String> untuk daftar kategori unik
        Set<String> categories = new LinkedHashSet<>();

        for (Store st : stores) {
            for (Produk p : st.getDaftarProduk()) {
                allProducts.add(p);
                if (p.getKategori() != null && !p.getKategori().trim().isEmpty()) {
                    categories.add(p.getKategori().trim());
                }
            }
        }

        List<CartItem> cartItems = service.getCartDAO().findByUserId(user.getId());
        int totalQty = 0;
        int totalPrice = 0;
        StringBuilder byProductJson = new StringBuilder("{");
        for (int i = 0; i < cartItems.size(); i++) {
            CartItem c = cartItems.get(i);
            totalQty += c.getJumlah();
            totalPrice += c.getSubtotal();
            if (i > 0) {
                byProductJson.append(",");
            }
            byProductJson.append("\"").append(c.getProductId()).append("\":").append(c.getJumlah());
        }
        byProductJson.append("}");

        int initialStoreId = parseIntOrDefault(request.getParameter("store_id"), 0);
        String initialQuery = request.getParameter("q") != null ? request.getParameter("q") : "";

        request.setAttribute("userLocationJson", deviceLoc.toJson(ctx));
        request.setAttribute("mapConfigJson", mapService.buildMapConfigJson(stores, deviceLoc, 0));
        request.setAttribute("storesJson", toJsonArray(stores, ctx));
        request.setAttribute("showcaseJson", toJsonArray(allProducts, ctx));
        request.setAttribute("categories", categories);
        request.setAttribute("cartTotalQty", totalQty);
        request.setAttribute("cartTotalPrice", totalPrice);
        request.setAttribute("cartByProductJson", byProductJson.toString());
        request.setAttribute("initialStoreId", initialStoreId);
        request.setAttribute("initialQuery", initialQuery);
        forwardView(request, response, "konsumen/showcase.jsp", "konsumen.showcase");
    }

    private void showReservasi(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int quickProductId = parseIntOrDefault(request.getParameter("product_id"), 0);
        if (quickProductId > 0) {
            CartItem existing = service.getCartDAO().findByUserAndProduct(user.getId(), quickProductId);
            if (existing == null) {
                try {
                    service.addToCartValidated(user.getId(), quickProductId, 1);
                } catch (Exception ignored) {
                }
            }
        }

        List<CartItem> cartItems = service.getCartDAO().findByUserId(user.getId());
        Map<Integer, List<CartItem>> cartGroupedByStore = CartDAO.groupByStore(cartItems);

        int cartTotalQty = 0;
        int cartTotalHarga = 0;
        for (CartItem c : cartItems) {
            cartTotalQty += c.getJumlah();
            cartTotalHarga += c.getSubtotal();
        }

        List<Reservasi> reservations = service.getReservasiDAO().findByUserId(user.getId(), 0);

        request.setAttribute("navCartQty", cartTotalQty);
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("cartGroupedByStore", cartGroupedByStore);
        request.setAttribute("cartTotalQty", cartTotalQty);
        request.setAttribute("cartTotalHarga", cartTotalHarga);
        request.setAttribute("reservations", reservations);
        forwardView(request, response, "konsumen/reservasi.jsp", "konsumen.reservasi");
    }

    private void showUlasan(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int selectedStoreId = parseIntOrDefault(request.getParameter("store_id"), 0);
        int selectedReservationId = parseIntOrDefault(request.getParameter("reservation_id"), 0);
        Integer filterStore = selectedStoreId > 0 ? selectedStoreId : null;

        List<Reservasi> pesananBelumDiulas = service.getReservasiDAO().findUnreviewedCompletedByUser(user.getId());
        if (selectedReservationId <= 0 && !pesananBelumDiulas.isEmpty()) {
            selectedReservationId = pesananBelumDiulas.get(0).getId();
        }

        List<Ulasan> reviews = service.getUlasanDAO().findFiltered(filterStore, 0);

        request.setAttribute("pesananBelumDiulas", pesananBelumDiulas);
        request.setAttribute("reviews", reviews);
        request.setAttribute("selectedStoreId", selectedStoreId);
        request.setAttribute("selectedReservationId", selectedReservationId);
        forwardView(request, response, "konsumen/ulasan.jsp", "konsumen.ulasan");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String sub = getSubPath(request);
        boolean jsonReq = wantsJson(request);

        // Endpoint AJAX JSON tidak boleh redirect HTML jika belum login
        if (jsonReq && "/reservasi/keranjang".equals(sub)) {
            handleTambahKeranjangJson(request, response);
            return;
        }
        if (jsonReq && ("/reservasi/keranjang/update".equals(sub) || "/reservasi/keranjang/hapus".equals(sub))) {
            User ajaxUser = getLoggedUser(request);
            if (ajaxUser == null || !ajaxUser.isKonsumen()) {
                sendJson(response, 401, "{\"ok\":false,\"message\":\"Sesi login Konsumen berakhir. Silakan login ulang.\"}");
                return;
            }
        }

        User user = requireRole(request, response, "konsumen");
        if (user == null) {
            return;
        }

        try {
            switch (sub) {
                case "/reservasi/keranjang":
                    handleTambahKeranjangForm(request, response, user);
                    return;
                case "/reservasi/keranjang/update":
                    handleUpdateKeranjang(request, response, user);
                    return;
                case "/reservasi/keranjang/hapus":
                    handleHapusKeranjang(request, response, user);
                    return;
                case "/reservasi/checkout":
                    handleCheckoutKeranjang(request, response, user);
                    return;
                case "/reservasi/selesai":
                    handleSelesaiReservasi(request, response, user);
                    return;
                case "/reservasi/batal":
                    handleBatalReservasi(request, response, user);
                    return;
                case "/ulasan/store":
                    handleStoreUlasan(request, response, user);
                    return;
                case "/profil/update":
                    handleUpdateProfil(request, response, user);
                    return;
                default:
                    response.sendRedirect(request.getContextPath() + "/konsumen/dashboard");
            }
        } catch (WarlokException e) {
            if (jsonReq) {
                sendJson(response, 422, "{\"ok\":false,\"message\":" + JsonUtil.quote(e.getMessage()) + "}");
                return;
            }
            setFlashError(request.getSession(), e.getMessage());
            redirectBackOr(request, response, "/konsumen/dashboard");
        } catch (Exception e) {
            if (jsonReq) {
                sendJson(response, 500, "{\"ok\":false,\"message\":" + JsonUtil.quote("Terjadi kesalahan: " + e.getMessage()) + "}");
                return;
            }
            setFlashError(request.getSession(), "Terjadi kesalahan: " + e.getMessage());
            redirectBackOr(request, response, "/konsumen/dashboard");
        }
    }

    private void handleTambahKeranjangJson(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        request.setCharacterEncoding("UTF-8");
        User user = getLoggedUser(request);
        if (user == null || !user.isKonsumen()) {
            sendJson(response, 401, "{\"ok\":false,\"message\":\"Sesi login Konsumen berakhir. Silakan login ulang.\"}");
            return;
        }

        try {
            Map<String, String> body = JsonUtil.parseFlatJsonObject(request.getReader());
            int productId = parseIntRequired(body.get("product_id"), "Produk");
            int qty = parseIntOrDefault(body.get("jumlah"), 1);

            int newProductQty = service.addToCartValidated(user.getId(), productId, qty);
            Produk product = service.getProdukDAO().findById(productId);
            List<CartItem> allCart = service.getCartDAO().findByUserId(user.getId());

            int totalQty = 0;
            int totalPrice = 0;
            for (CartItem c : allCart) {
                totalQty += c.getJumlah();
                totalPrice += c.getSubtotal();
            }

            String msg = (product != null ? product.getNama() : "Barang")
                    + " (x" + qty + ") disimpan ke Keranjang Reservasi.";
            String json = "{\"ok\":true,"
                    + "\"message\":" + JsonUtil.quote(msg) + ","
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
            sendJson(response, 500, "{\"ok\":false,\"message\":" + JsonUtil.quote("Gagal menyimpan barang: " + e.getMessage()) + "}");
        }
    }

    private void handleTambahKeranjangForm(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int productId = parseIntRequired(request.getParameter("product_id"), "Produk");
        int qty = parseIntOrDefault(request.getParameter("jumlah"), 1);
        boolean langsung = "1".equals(request.getParameter("langsung_checkout"))
                || "true".equalsIgnoreCase(request.getParameter("langsung_checkout"));

        service.addToCartValidated(user.getId(), productId, qty);
        Produk product = service.getProdukDAO().findById(productId);
        String msg = (product != null ? product.getNama() : "Barang") + " (x" + qty + ") disimpan ke Keranjang Reservasi.";

        if (langsung) {
            setFlashSuccess(request.getSession(), msg + " Silakan selesaikan checkout reservasi Anda.");
            response.sendRedirect(request.getContextPath() + "/konsumen/reservasi");
        } else {
            setFlashSuccess(request.getSession(), msg);
            redirectBackOr(request, response, "/konsumen/showcase");
        }
    }

    private void handleUpdateKeranjang(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int cartId = parseIntRequired(request.getParameter("cart_id"), "Item Keranjang");
        int jumlah = parseIntRequired(request.getParameter("jumlah"), "Jumlah");
        if (jumlah < 1 || jumlah > 50) {
            throw new ValidasiException("Jumlah barang harus antara 1 sampai 50.");
        }

        CartItem item = service.getCartDAO().findByIdAndUser(cartId, user.getId());
        if (item == null) {
            throw new ValidasiException("Item keranjang tidak ditemukan.");
        }
        Produk p = item.getProduct();
        if (p == null || !p.isAktif() || jumlah > p.getStok()) {
            int sisa = p != null ? p.getStok() : 0;
            throw new ValidasiException("Stok tersedia untuk produk ini hanya " + sisa + ".");
        }

        service.getCartDAO().updateQuantity(cartId, user.getId(), jumlah);
        String msg = "Jumlah " + p.getNama() + " di keranjang reservasi diperbarui.";

        if (wantsJson(request)) {
            int maxStok = Math.min(50, p.getStok());
            int itemSubtotal = p.getHarga() * jumlah;
            sendJson(response, 200, buildCartAjaxJson(user.getId(), item.getStoreId(), msg, jumlah, itemSubtotal, maxStok));
            return;
        }

        setFlashSuccess(request.getSession(), msg);
        response.sendRedirect(request.getContextPath() + "/konsumen/reservasi");
    }

    private void handleHapusKeranjang(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int cartId = parseIntRequired(request.getParameter("cart_id"), "Item Keranjang");
        CartItem item = service.getCartDAO().findByIdAndUser(cartId, user.getId());
        int storeId = item != null ? item.getStoreId() : 0;
        String nama = (item != null && item.getProduct() != null) ? item.getProduct().getNama() : "Barang";
        service.getCartDAO().deleteByIdAndUser(cartId, user.getId());
        String msg = nama + " dihapus dari keranjang reservasi.";

        if (wantsJson(request)) {
            sendJson(response, 200, buildCartAjaxJson(user.getId(), storeId, msg, 0, 0, 0));
            return;
        }

        setFlashSuccess(request.getSession(), msg);
        response.sendRedirect(request.getContextPath() + "/konsumen/reservasi");
    }

    private String buildCartAjaxJson(int userId, int targetStoreId, String message,
                                     int itemJumlah, int itemSubtotal, int maxStok) {
        List<CartItem> allItems = service.getCartDAO().findByUserId(userId);
        Map<Integer, List<CartItem>> grouped = CartDAO.groupByStore(allItems);

        int totalQty = 0;
        int totalPrice = 0;
        for (CartItem ci : allItems) {
            totalQty += ci.getJumlah();
            totalPrice += ci.getSubtotal();
        }

        int storeQty = 0;
        int storeSubtotal = 0;
        List<CartItem> storeItems = grouped.get(targetStoreId);
        boolean storeEmpty = (storeItems == null || storeItems.isEmpty());
        if (!storeEmpty) {
            for (CartItem sci : storeItems) {
                storeQty += sci.getJumlah();
                storeSubtotal += sci.getSubtotal();
            }
        }

        return "{\"ok\":true,"
                + "\"message\":" + JsonUtil.quote(message) + ","
                + "\"jumlah\":" + itemJumlah + ","
                + "\"item_subtotal\":" + itemSubtotal + ","
                + "\"max_stok\":" + maxStok + ","
                + "\"store_id\":" + targetStoreId + ","
                + "\"store_empty\":" + storeEmpty + ","
                + "\"store_qty\":" + storeQty + ","
                + "\"store_subtotal\":" + storeSubtotal + ","
                + "\"stores_count\":" + grouped.size() + ","
                + "\"total_qty\":" + totalQty + ","
                + "\"total_price\":" + totalPrice
                + "}";
    }

    private void handleCheckoutKeranjang(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int storeId = parseIntOrDefault(request.getParameter("store_id"), 0);
        int durasiMenit = parseIntOrDefault(request.getParameter("durasi_menit"), 30);
        if (durasiMenit != 15 && durasiMenit != 30 && durasiMenit != 60) {
            durasiMenit = 30;
        }
        String metodeBayar = request.getParameter("metode_bayar");
        if (metodeBayar == null || metodeBayar.trim().isEmpty()) {
            metodeBayar = "Tunai / QRIS di Warung";
        }

        List<CartItem> cartItems = service.getCartDAO().findByUserId(user.getId());
        int jumlahTiket = service.getReservasiDAO().checkoutFromCart(
                user.getId(),
                storeId > 0 ? storeId : null,
                durasiMenit,
                metodeBayar.trim(),
                cartItems
        );

        setFlashSuccess(request.getSession(), "Checkout berhasil. " + jumlahTiket
                + " item pesanan telah dikunci stoknya (batas ambil " + durasiMenit
                + " menit). Silakan ambil dan bayar di warung tujuan.");
        response.sendRedirect(request.getContextPath() + "/konsumen/reservasi");
    }

    private void handleSelesaiReservasi(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int resId = parseIntRequired(request.getParameter("reservation_id"), "Tiket Reservasi");
        Reservasi r = service.getReservasiDAO().completeByKonsumen(resId, user.getId());
        if (r != null) {
            setFlashSuccess(request.getSession(), "Pesanan " + r.getKodeReservasi()
                    + " selesai diambil dan dibayar di lokasi. Tombol Beri Ulasan kini aktif untuk menilai produk dan toko.");
        }
        redirectBackOr(request, response, "/konsumen/reservasi");
    }

    private void handleBatalReservasi(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int resId = parseIntRequired(request.getParameter("reservation_id"), "Tiket Reservasi");
        Reservasi r = service.getReservasiDAO().cancelByKonsumen(resId, user.getId());
        if (r != null) {
            setFlashSuccess(request.getSession(), "Reservasi " + r.getKodeReservasi() + " dibatalkan dan kuota stok dikembalikan.");
        }
        redirectBackOr(request, response, "/konsumen/reservasi");
    }

    private void handleStoreUlasan(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int reservationId = parseIntRequired(request.getParameter("reservation_id"), "Pesanan Selesai");
        // Rating Produk bersifat opsional (konsumen bebas mengisi atau mengosongkan)
        String ratingProdukRaw = request.getParameter("rating_produk");
        Integer ratingProduk = null;
        if (ratingProdukRaw != null && !ratingProdukRaw.trim().isEmpty()) {
            int parsedProduk = parseIntOrDefault(ratingProdukRaw, 0);
            if (parsedProduk > 0) {
                ratingProduk = parsedProduk;
            }
        }
        int ratingToko = parseIntRequired(request.getParameter("rating_toko"), "Rating Toko");
        String statusAkurasi = request.getParameter("status_akurasi");
        String komentarProduk = request.getParameter("komentar_produk");
        String komentarToko = request.getParameter("komentar");

        service.submitVerifiedReview(
                user.getId(),
                reservationId,
                ratingProduk,
                ratingToko,
                statusAkurasi,
                komentarProduk,
                komentarToko
        );
        String msg = (ratingProduk != null)
                ? "Terima kasih! Rating toko dan rating produk untuk pesanan terverifikasi berhasil dikirim."
                : "Terima kasih! Rating dan ulasan toko untuk pesanan terverifikasi berhasil dikirim.";
        setFlashSuccess(request.getSession(), msg);
        response.sendRedirect(request.getContextPath() + "/konsumen/ulasan");
    }

    private void handleUpdateProfil(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String role = request.getParameter("role");
        String namaToko = request.getParameter("nama_toko");
        String alamat = request.getParameter("alamat");
        String noIdentitas = request.getParameter("no_identitas");
        String fotoUrl = request.getParameter("foto_profil_url");
        String currentPassword = request.getParameter("current_password");
        String passwordBaru = request.getParameter("password_baru");
        String passwordConfirm = request.getParameter("password_baru_confirmation");

        if (name == null || name.trim().isEmpty() || email == null || !email.contains("@")
                || alamat == null || alamat.trim().isEmpty() || noIdentitas == null || noIdentitas.trim().isEmpty()) {
            throw new ValidasiException("Nama, email, alamat kos, dan nomor identitas wajib diisi dengan benar.");
        }
        if (!"konsumen".equalsIgnoreCase(role) && !"merchant".equalsIgnoreCase(role)) {
            role = "konsumen";
        }
        if (service.getUserDAO().isEmailTaken(email.trim(), user.getId())) {
            throw new ValidasiException("Email '" + email.trim() + "' sudah dipakai oleh akun lain.");
        }

        String fotoProfil = user.getFotoProfil();
        if (isMultipart(request)) {
            Part avatarPart = request.getPart("foto_profil_file");
            String uploaded = FileUploadUtil.saveUploadedImage(avatarPart, getServletContext(), "avatars", "av_" + user.getId());
            if (uploaded != null) {
                fotoProfil = uploaded;
            } else if (fotoUrl != null && !fotoUrl.trim().isEmpty()) {
                fotoProfil = fotoUrl.trim();
            }
        } else if (fotoUrl != null && !fotoUrl.trim().isEmpty()) {
            fotoProfil = fotoUrl.trim();
        }

        boolean emailChanged = !email.trim().equalsIgnoreCase(user.getEmail());
        boolean gantiPassword = passwordBaru != null && !passwordBaru.trim().isEmpty();
        if (emailChanged || gantiPassword) {
            User fresh = service.getUserDAO().findById(user.getId());
            if (fresh == null || currentPassword == null || currentPassword.isEmpty()
                    || !PasswordUtil.verifyPassword(currentPassword, fresh.getPassword())) {
                throw new ValidasiException("Password saat ini wajib diisi dengan benar untuk mengganti email atau password.");
            }
        }
        if (gantiPassword) {
            if (passwordBaru.trim().length() < 8) {
                throw new ValidasiException("Password baru minimal harus 8 karakter.");
            }
            if (passwordConfirm == null || !passwordBaru.equals(passwordConfirm)) {
                throw new ValidasiException("Konfirmasi password baru tidak cocok.");
            }
        }

        user.setNama(name.trim());
        user.setEmail(email.trim());
        user.setRole(role.toLowerCase());
        user.setAlamat(alamat.trim());
        user.setNoIdentitas(noIdentitas.trim());
        user.setFotoProfil(fotoProfil);
        if (gantiPassword) {
            user.setPassword(PasswordUtil.hashPassword(passwordBaru.trim()));
        }

        service.getUserDAO().updateProfile(user, gantiPassword);

        if ("merchant".equalsIgnoreCase(role)) {
            service.getStoreDAO().findOrCreateForUser(user, namaToko, "07:00", "22:00");
            User upgraded = service.refreshSessionUser(user.getId());
            request.getSession().setAttribute("loggedUser", upgraded);
            setFlashSuccess(request.getSession(), "Peran akun berhasil diubah menjadi Merchant dan toko Anda langsung aktif.");
            response.sendRedirect(request.getContextPath() + "/merchant/dashboard");
            return;
        }

        User refreshed = service.refreshSessionUser(user.getId());
        request.getSession().setAttribute("loggedUser", refreshed);
        setFlashSuccess(request.getSession(), "Profil, identitas, dan pengaturan akun Konsumen berhasil diperbarui.");
        response.sendRedirect(request.getContextPath() + "/konsumen/profil");
    }
}
