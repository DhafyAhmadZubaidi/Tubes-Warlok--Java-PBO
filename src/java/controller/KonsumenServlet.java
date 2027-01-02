package controller;

import dao.CartDAO;
import exception.ValidasiException;
import exception.WarlokException;
import java.io.IOException;
import java.util.ArrayList;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Locale;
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
        List<Reservasi> riwayatReservasi = service.getReservasiDAO().findHistoryByUserId(user.getId(), 10);
        int totalRiwayat = service.getReservasiDAO().countHistoryByUserId(user.getId());
        long totalBelanjaSelesai = service.getReservasiDAO().sumCompletedByUser(user.getId());

        List<Store> allApprovedStores = service.getStoreDAO().findAllApprovedWithRelations();
        int totalTokoBuka = 0;
        Set<String> categories = new LinkedHashSet<>();
        List<Produk> produkTerdekat = new ArrayList<>();
        Set<Integer> pickedProductIds = new LinkedHashSet<>();

        for (Store st : allApprovedStores) {
            if (st.isOperatingNow()) {
                totalTokoBuka++;
            }
            for (Produk p : st.getDaftarProduk()) {
                if (p.isAktif() && p.getKategori() != null && !p.getKategori().trim().isEmpty() && categories.size() < 6) {
                    categories.add(p.getKategori().trim());
                }
            }
        }

        // Pass 1: ambil 1 produk siap per warung yang sedang buka agar variasi toko merata
        for (Store st : allApprovedStores) {
            if (produkTerdekat.size() >= 4) {
                break;
            }
            if (!st.isOperatingNow()) {
                continue;
            }
            for (Produk p : st.getDaftarProduk()) {
                if (p.isAktif() && p.getStok() > 0) {
                    produkTerdekat.add(p);
                    pickedProductIds.add(p.getId());
                    break;
                }
            }
        }
        // Pass 2: lengkapi hingga 4 dari produk siap lain di warung yang sedang buka
        if (produkTerdekat.size() < 4) {
            for (Store st : allApprovedStores) {
                if (!st.isOperatingNow()) {
                    continue;
                }
                for (Produk p : st.getDaftarProduk()) {
                    if (produkTerdekat.size() >= 4) {
                        break;
                    }
                    if (p.isAktif() && p.getStok() > 0 && pickedProductIds.add(p.getId())) {
                        produkTerdekat.add(p);
                    }
                }
            }
        }
        // Pass 3: fallback jika di luar jam operasional agar grid tetap terisi
        if (produkTerdekat.size() < 4) {
            for (Store st : allApprovedStores) {
                for (Produk p : st.getDaftarProduk()) {
                    if (produkTerdekat.size() >= 4) {
                        break;
                    }
                    if (p.isAktif() && p.getStok() > 0 && pickedProductIds.add(p.getId())) {
                        produkTerdekat.add(p);
                    }
                }
            }
        }

        List<Store> tokoTerdekat = allApprovedStores.size() > 4
                ? new ArrayList<>(allApprovedStores.subList(0, 4))
                : allApprovedStores;

        List<Ulasan> ulasanTerbaru = service.getUlasanDAO().findFiltered(null, 3);
        Set<Integer> reviewedReservationIds = service.getUlasanDAO().findReviewedReservationIdsByUser(user.getId());

        request.setAttribute("user", user);
        request.setAttribute("reservasiAktif", reservasiAktif);
        request.setAttribute("riwayatReservasi", riwayatReservasi);
        request.setAttribute("totalRiwayat", totalRiwayat);
        request.setAttribute("totalBelanjaSelesai", totalBelanjaSelesai);
        request.setAttribute("tokoTerdekat", tokoTerdekat);
        request.setAttribute("semuaTokoJson", serializeStoresForGps(allApprovedStores));
        request.setAttribute("totalTokoBuka", totalTokoBuka);
        request.setAttribute("categories", categories);
        request.setAttribute("produkTerdekat", produkTerdekat);
        request.setAttribute("ulasanTerbaru", ulasanTerbaru);
        request.setAttribute("reviewedReservationIds", reviewedReservationIds);
        forwardView(request, response, "konsumen/dashboard.jsp", "konsumen.dashboard");
    }

    private String serializeStoresForGps(List<Store> stores) {
        StringBuilder sb = new StringBuilder("[");
        if (stores != null) {
            for (int i = 0; i < stores.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }
                Store st = stores.get(i);
                sb.append("{")
                        .append("\"id\":").append(st.getId()).append(",")
                        .append("\"nama\":").append(JsonUtil.quote(st.getNama())).append(",")
                        .append("\"lat\":").append(String.format(Locale.US, "%.7f", st.getLatitude())).append(",")
                        .append("\"lng\":").append(String.format(Locale.US, "%.7f", st.getLongitude())).append(",")
                        .append("\"jarakDefault\":").append(st.getJarakMeter()).append(",")
                        .append("\"readyCount\":").append(st.countReadyProducts()).append(",")
                        .append("\"jamKerja\":").append(JsonUtil.quote(st.getJamKerjaLabel())).append(",")
                        .append("\"hasReviews\":").append(st.hasReviews()).append(",")
                        .append("\"ratingDisplay\":").append(JsonUtil.quote(st.getRatingDisplay())).append(",")
                        .append("\"isOpen\":").append(st.isOperatingNow())
                        .append("}");
            }
        }
        sb.append("]");
        return sb.toString();
    }

    private void showShowcase(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        String ctx = request.getContextPath();
        List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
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
        Set<Integer> reviewedReservationIds = service.getUlasanDAO().findReviewedReservationIdsByUser(user.getId());

        request.setAttribute("navCartQty", cartTotalQty);
        request.setAttribute("cartItems", cartItems);
        request.setAttribute("cartGroupedByStore", cartGroupedByStore);
        request.setAttribute("cartTotalQty", cartTotalQty);
        request.setAttribute("cartTotalHarga", cartTotalHarga);
        request.setAttribute("reservations", reservations);
        request.setAttribute("reviewedReservationIds", reviewedReservationIds);
        forwardView(request, response, "konsumen/reservasi.jsp", "konsumen.reservasi");
    }

    private void showUlasan(HttpServletRequest request, HttpServletResponse response, User user)
            throws ServletException, IOException {
        int selectedStoreId = parseIntOrDefault(request.getParameter("store_id"), 0);
        int selectedReservationId = parseIntOrDefault(request.getParameter("reservation_id"), 0);

        Set<Integer> reviewedReservationIds = service.getUlasanDAO().findReviewedReservationIdsByUser(user.getId());
        List<Reservasi> completedHistory = service.getReservasiDAO().findHistoryByUserId(user.getId(), 30);
        List<Reservasi> unreviewedTransactions = new ArrayList<>();
        for (Reservasi r : completedHistory) {
            if ("completed".equalsIgnoreCase(r.getStatus()) && !reviewedReservationIds.contains(r.getId())) {
                unreviewedTransactions.add(r);
                if (selectedReservationId == r.getId() && selectedStoreId == 0) {
                    selectedStoreId = r.getStoreId();
                }
            }
        }

        Integer filterStore = selectedStoreId > 0 ? selectedStoreId : null;

        List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
        List<Produk> productsForVote = service.getProdukDAO().findProductsForVoting(filterStore, 6);
        List<Ulasan> reviews = service.getUlasanDAO().findFiltered(filterStore, 0);

        request.setAttribute("stores", stores);
        request.setAttribute("productsForVote", productsForVote);
        request.setAttribute("reviews", reviews);
        request.setAttribute("selectedStoreId", selectedStoreId);
        request.setAttribute("selectedReservationId", selectedReservationId);
        request.setAttribute("unreviewedTransactions", unreviewedTransactions);
        forwardView(request, response, "konsumen/ulasan.jsp", "konsumen.ulasan");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        // Endpoint AJAX JSON tidak boleh redirect HTML jika belum login
        if (wantsJson(request) && "/reservasi/keranjang".equals(getSubPath(request))) {
            handleTambahKeranjangJson(request, response);
            return;
        }

        User user = requireRole(request, response, "konsumen");
        if (user == null) {
            return;
        }

        String sub = getSubPath(request);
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
                case "/ulasan/vote":
                    handleVoteProduk(request, response);
                    return;
                case "/profil/update":
                    handleUpdateProfil(request, response, user);
                    return;
                default:
                    response.sendRedirect(request.getContextPath() + "/konsumen/dashboard");
            }
        } catch (WarlokException e) {
            setFlashError(request.getSession(), e.getMessage());
            redirectBackOr(request, response, "/konsumen/dashboard");
        } catch (Exception e) {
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
        setFlashSuccess(request.getSession(), "Jumlah " + p.getNama() + " di keranjang reservasi diperbarui.");
        response.sendRedirect(request.getContextPath() + "/konsumen/reservasi");
    }

    private void handleHapusKeranjang(HttpServletRequest request, HttpServletResponse response, User user)
            throws Exception {
        int cartId = parseIntRequired(request.getParameter("cart_id"), "Item Keranjang");
        CartItem item = service.getCartDAO().findByIdAndUser(cartId, user.getId());
        String nama = (item != null && item.getProduct() != null) ? item.getProduct().getNama() : "Barang";
        service.getCartDAO().deleteByIdAndUser(cartId, user.getId());
        setFlashSuccess(request.getSession(), nama + " dihapus dari keranjang reservasi.");
        response.sendRedirect(request.getContextPath() + "/konsumen/reservasi");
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
            setFlashSuccess(request.getSession(), "Pesanan " + r.getKodeReservasi() + " selesai diambil dan dibayar di lokasi.");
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
        int reservationId = parseIntOrDefault(request.getParameter("reservation_id"), 0);
        String ratingTarget = request.getParameter("rating_target");
        if (ratingTarget == null || ratingTarget.trim().isEmpty()) {
            ratingTarget = "toko_produk";
        }
        String statusAkurasi = request.getParameter("status_akurasi");
        String[] rawTags = request.getParameterValues("review_tags");
        Set<String> selectedTags = new LinkedHashSet<>();
        if (rawTags != null) {
            for (String tag : rawTags) {
                if (tag != null && !tag.trim().isEmpty()) {
                    selectedTags.add(tag.trim());
                }
            }
        }
        String rawKomentar = request.getParameter("komentar");
        String komentarBersih = rawKomentar != null ? rawKomentar.trim() : "";
        String finalKomentar;
        if (!selectedTags.isEmpty() && !komentarBersih.isEmpty()) {
            finalKomentar = String.join(", ", selectedTags) + " — " + komentarBersih;
        } else if (!selectedTags.isEmpty()) {
            finalKomentar = String.join(", ", selectedTags);
        } else {
            finalKomentar = komentarBersih;
        }
        if (finalKomentar.isEmpty()) {
            throw new ValidasiException("Pilih minimal 1 tag checkbox penilaian atau tulis ulasan singkat.");
        }
        String redirectTo = request.getParameter("redirect_to");

        Ulasan ulasan = new Ulasan();
        ulasan.setUserId(user.getId());
        ulasan.setStatusAkurasi(statusAkurasi != null ? statusAkurasi.trim() : "");
        ulasan.setKomentar(finalKomentar);

        String kodeTransaksi = null;
        if (reservationId > 0) {
            Reservasi res = service.getReservasiDAO().findById(reservationId);
            if (res == null || res.getUserId() != user.getId()) {
                throw new ValidasiException("Riwayat transaksi tidak ditemukan untuk akun Anda.");
            }
            if (!"completed".equalsIgnoreCase(res.getStatus())) {
                throw new ValidasiException("Hanya transaksi yang sudah selesai diambil yang dapat diberi rating.");
            }
            if (service.getUlasanDAO().findByReservationId(reservationId) != null) {
                throw new ValidasiException("Transaksi " + res.getKodeReservasi() + " sudah pernah diberi ulasan.");
            }

            ulasan.setReservationId(res.getId());
            ulasan.setStoreId(res.getStoreId());
            ulasan.setProductId(res.getProductId() > 0 ? res.getProductId() : null);
            kodeTransaksi = res.getKodeReservasi();

            int ratingToko = parseIntOrDefault(request.getParameter("rating"), 0);
            int ratingProduk = parseIntOrDefault(request.getParameter("rating_produk"), 0);

            if ("toko".equalsIgnoreCase(ratingTarget)) {
                if (ratingToko < 1 || ratingToko > 5) {
                    throw new ValidasiException("Rating pelayanan toko harus bernilai 1 sampai 5.");
                }
                ulasan.setRating(ratingToko);
                ulasan.setRatingProduk(null);
            } else if ("produk".equalsIgnoreCase(ratingTarget)) {
                if (ratingProduk < 1 || ratingProduk > 5) {
                    throw new ValidasiException("Rating kualitas produk harus bernilai 1 sampai 5.");
                }
                ulasan.setRating(ratingProduk);
                ulasan.setRatingProduk(ratingProduk);
            } else {
                if (ratingToko < 1 || ratingToko > 5) {
                    throw new ValidasiException("Rating pelayanan toko harus bernilai 1 sampai 5.");
                }
                ulasan.setRating(ratingToko);
                ulasan.setRatingProduk((ratingProduk >= 1 && ratingProduk <= 5) ? ratingProduk : ratingToko);
            }
        } else {
            int storeId = parseIntRequired(request.getParameter("store_id"), "Warung");
            int rating = parseIntRequired(request.getParameter("rating"), "Rating");
            ulasan.setStoreId(storeId);
            ulasan.setRating(rating);
        }

        ulasan.validasi();
        service.getUlasanDAO().insert(ulasan);

        String successMsg = kodeTransaksi != null
                ? "Terima kasih! Rating & ulasan untuk transaksi " + kodeTransaksi + " berhasil dikirim."
                : "Ulasan pelayanan toko dan laporan akurasi stok berhasil dikirim.";
        setFlashSuccess(request.getSession(), successMsg);

        if ("dashboard".equalsIgnoreCase(redirectTo)) {
            response.sendRedirect(request.getContextPath() + "/konsumen/dashboard");
        } else if ("reservasi".equalsIgnoreCase(redirectTo)) {
            response.sendRedirect(request.getContextPath() + "/konsumen/reservasi");
        } else {
            response.sendRedirect(request.getContextPath() + "/konsumen/ulasan");
        }
    }

    private void handleVoteProduk(HttpServletRequest request, HttpServletResponse response)
            throws Exception {
        int productId = parseIntRequired(request.getParameter("product_id"), "Produk");
        String tipe = request.getParameter("tipe");
        Produk p = service.getProdukDAO().findById(productId);
        if (p == null) {
            throw new ValidasiException("Produk tidak ditemukan.");
        }

        boolean isSesuai = "sesuai".equalsIgnoreCase(tipe);
        service.getProdukDAO().incrementVote(productId, isSesuai);

        String pesan = isSesuai
                ? "Terima kasih. Voting Stok Sesuai untuk " + p.getNama() + " berhasil dicatat."
                : "Laporan Stok Kosong untuk " + p.getNama() + " telah dicatat.";
        setFlashSuccess(request.getSession(), pesan);
        redirectBackOr(request, response, "/konsumen/ulasan");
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
        String passwordBaru = request.getParameter("password_baru");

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

        boolean gantiPassword = passwordBaru != null && !passwordBaru.trim().isEmpty();
        if (gantiPassword && passwordBaru.trim().length() < 6) {
            throw new ValidasiException("Password baru minimal harus 6 karakter.");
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
