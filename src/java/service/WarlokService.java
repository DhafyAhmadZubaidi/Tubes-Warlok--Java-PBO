package service;

import dao.CartDAO;
import dao.ProdukDAO;
import dao.ReservasiDAO;
import dao.StoreDAO;
import dao.UlasanDAO;
import dao.UserDAO;
import exception.AksesDitolakException;
import exception.StokTidakCukupException;
import exception.ValidasiException;
import exception.WarlokException;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import model.CartItem;
import model.Produk;
import model.Reservasi;
import model.Store;
import model.Ulasan;
import model.User;
import model.UserFactory;
import util.PasswordUtil;

/**
 * Service Layer (Use-Case Business Logic) dalam Clean Architecture MVC WarLok PBO.
 * Memisahkan aturan bisnis autentikasi, manajemen role, dan keranjang reservasi dari HTTP Servlet.
 */
public class WarlokService {

    private final UserDAO userDAO = new UserDAO();
    private final StoreDAO storeDAO = new StoreDAO();
    private final ProdukDAO produkDAO = new ProdukDAO();
    private final CartDAO cartDAO = new CartDAO();
    private final ReservasiDAO reservasiDAO = new ReservasiDAO();
    private final UlasanDAO ulasanDAO = new UlasanDAO();
    private final ShowcaseMapService showcaseMapService = new ShowcaseMapService();

    public User authenticate(String loginInput, String rawPassword) throws WarlokException {
        if (loginInput == null || loginInput.trim().isEmpty() || rawPassword == null || rawPassword.isEmpty()) {
            throw new ValidasiException("Username/email dan password wajib diisi.");
        }

        User user = userDAO.findByUsernameOrEmail(loginInput.trim());
        if (user == null || !PasswordUtil.verifyPassword(rawPassword, user.getPassword())) {
            throw new AksesDitolakException("Username atau password yang Anda masukkan salah.");
        }

        if ("rejected".equalsIgnoreCase(user.getStatusVerifikasi())) {
            String catatan = (user.getCatatanVerifikasi() != null && !user.getCatatanVerifikasi().isEmpty())
                    ? " Catatan: " + user.getCatatanVerifikasi() : "";
            throw new AksesDitolakException("Akun Anda sedang dinonaktifkan oleh Admin." + catatan);
        }

        if (!"approved".equalsIgnoreCase(user.getStatusVerifikasi())) {
            try {
                userDAO.updateVerificationStatus(user.getId(), "approved", "Diaktifkan otomatis saat login");
                user.setStatusVerifikasi("approved");
            } catch (SQLException ignored) {
            }
        }

        userDAO.updateLoginState(user.getId(), true);
        if (user.isMerchant() && user.getStore() == null) {
            try {
                Store st = storeDAO.findOrCreateForUser(user, null, "07:00", "22:00");
                user.setStore(st);
            } catch (SQLException ignored) {
            }
        }
        return user;
    }

    public User registerNewAccount(String role, String name, String username, String email,
                                   String password, String passwordConfirm, String alamat,
                                   String noIdentitas, String namaToko, String jamBuka, String jamTutup)
            throws WarlokException, SQLException {
        return registerNewAccount(role, name, username, email, password, passwordConfirm,
                alamat, noIdentitas, namaToko, jamBuka, jamTutup, "Senin - Minggu", null, null);
    }

    public User registerNewAccount(String role, String name, String username, String email,
                                   String password, String passwordConfirm, String alamat,
                                   String noIdentitas, String namaToko, String jamBuka, String jamTutup,
                                   String hariOperasional, Double customLat, Double customLng)
            throws WarlokException, SQLException {

        if (!"konsumen".equalsIgnoreCase(role) && !"merchant".equalsIgnoreCase(role)) {
            throw new ValidasiException("Peran pendaftaran hanya tersedia untuk Konsumen atau Merchant.");
        }
        if (name == null || name.trim().isEmpty()) {
            throw new ValidasiException("Nama lengkap wajib diisi.");
        }
        if (username == null || !username.trim().matches("^[A-Za-z0-9_-]{3,50}$")) {
            throw new ValidasiException("Username wajib diisi (3-50 karakter huruf, angka, garis bawah, atau strip).");
        }
        if (email == null || !email.trim().contains("@")) {
            throw new ValidasiException("Format alamat email tidak valid.");
        }
        if (password == null || password.length() < 6) {
            throw new ValidasiException("Password minimal harus 6 karakter.");
        }
        if (!password.equals(passwordConfirm)) {
            throw new ValidasiException("Konfirmasi password tidak cocok dengan password.");
        }
        if (alamat == null || alamat.trim().isEmpty() || noIdentitas == null || noIdentitas.trim().isEmpty()) {
            throw new ValidasiException("Alamat dan Nomor Identitas / Legalitas wajib diisi.");
        }
        if ("merchant".equalsIgnoreCase(role) && (namaToko == null || namaToko.trim().isEmpty())) {
            throw new ValidasiException("Nama Toko Fisik wajib diisi untuk pendaftaran Merchant.");
        }

        if (userDAO.isUsernameTaken(username.trim(), 0)) {
            throw new ValidasiException("Username '" + username.trim() + "' sudah terdaftar, silakan pilih username lain.");
        }
        if (userDAO.isEmailTaken(email.trim(), 0)) {
            throw new ValidasiException("Email '" + email.trim() + "' sudah terdaftar.");
        }

        User user = UserFactory.createByRole(role.toLowerCase());
        user.setNama(name.trim());
        user.setUsername(username.trim());
        user.setEmail(email.trim());
        user.setPassword(PasswordUtil.hashPassword(password));
        user.setRole(role.toLowerCase());
        user.setStatusVerifikasi("approved");
        user.setAlamat(alamat.trim());
        user.setNoIdentitas(noIdentitas.trim());
        user.validasi();

        userDAO.insert(user);

        if (user.isMerchant()) {
            Store st = storeDAO.findOrCreateForUser(
                    user, namaToko.trim(), jamBuka, jamTutup, hariOperasional, customLat, customLng
            );
            user.setStore(st);
        }

        return userDAO.findById(user.getId());
    }

    public int addToCartValidated(int userId, int productId, int qtyToAdd) throws WarlokException, SQLException {
        if (qtyToAdd < 1 || qtyToAdd > 50) {
            throw new ValidasiException("Jumlah barang harus antara 1 sampai 50.");
        }

        Produk product = produkDAO.findById(productId);
        if (product == null || product.getStore() == null) {
            throw new ValidasiException("Produk warung tidak ditemukan.");
        }

        Store store = product.getStore();
        Store fullStore = storeDAO.findById(store.getId());
        if (fullStore == null || fullStore.getPemilik() == null || !fullStore.getPemilik().isApproved()) {
            throw new StokTidakCukupException("Warung tujuan belum aktif.");
        }
        if (!fullStore.isOperatingNow()) {
            throw new StokTidakCukupException(fullStore.getNama()
                    + " sedang di luar jam operasional (" + fullStore.getJamKerjaLabel() + ").");
        }
        if (!product.isAktif() || product.getStok() < 1) {
            throw new StokTidakCukupException("Stok " + product.getNama() + " sedang habis.");
        }

        CartItem existing = cartDAO.findByUserAndProduct(userId, productId);
        int newQty = (existing != null ? existing.getJumlah() : 0) + qtyToAdd;
        if (newQty > product.getStok()) {
            throw new StokTidakCukupException("Jumlah melebihi stok tersedia di warung (maksimal "
                    + product.getStok() + " " + product.getSatuan() + ").");
        }

        cartDAO.upsertCartItem(userId, product.getStoreId(), productId, newQty);
        return newQty;
    }

    /**
     * Validasi & simpan ulasan pembeli terverifikasi (hanya untuk transaksi reservasi
     * milik konsumen yang sudah berstatus 'completed' dan belum pernah diulas).
     * Memisahkan Rating Toko (wajib) dan Rating Produk (opsional / boleh dikosongkan).
     */
    public Ulasan submitVerifiedReview(int userId, int reservationId, Integer ratingProduk, int ratingToko,
                                       String statusAkurasi, String komentarProduk, String komentarToko)
            throws WarlokException, SQLException {
        Reservasi res = reservasiDAO.findById(reservationId);
        if (res == null || res.getUserId() != userId) {
            throw new AksesDitolakException("Transaksi reservasi tidak ditemukan atau bukan milik akun Anda.");
        }
        if (!"completed".equalsIgnoreCase(res.getStatus())) {
            throw new ValidasiException("Ulasan hanya dapat diberikan setelah transaksi reservasi selesai diambil dan dibayar.");
        }
        if (res.isSudahDiulas() || ulasanDAO.existsByReservationId(reservationId)) {
            throw new ValidasiException("Transaksi reservasi " + res.getKodeReservasi() + " sudah pernah Anda ulas.");
        }

        Ulasan ulasan = new Ulasan();
        ulasan.setReservationId(res.getId());
        ulasan.setUserId(userId);
        // Paksa storeId & productId langsung dari transaksi asli agar tidak bisa rating barang lain sembarangan
        ulasan.setStoreId(res.getStoreId());
        ulasan.setProductId(res.getProductId());
        ulasan.setRatingProduk(ratingProduk);
        ulasan.setRatingToko(ratingToko);
        ulasan.setStatusAkurasi(statusAkurasi != null ? statusAkurasi.trim() : "");
        String kp = (komentarProduk != null && !komentarProduk.trim().isEmpty()) ? komentarProduk.trim() : null;
        ulasan.setKomentarProduk(kp);
        ulasan.setKomentar(komentarToko != null ? komentarToko.trim() : "");
        ulasan.validasi();

        ulasanDAO.insert(ulasan);
        return ulasan;
    }

    public Map<String, Integer> getAdminEcosystemStats() {
        Map<String, Integer> stats = userDAO.getUserStats();
        stats.put("total_produk", produkDAO.countAll());
        stats.put("total_reservasi", reservasiDAO.countAll());
        stats.put("reservasi_aktif", reservasiDAO.countActiveAll());
        stats.put("total_ulasan", ulasanDAO.countAll());
        return stats;
    }

    public Store ensureMerchantStore(User merchant) throws SQLException {
        Store st = storeDAO.findByUserId(merchant.getId());
        if (st == null) {
            st = storeDAO.findOrCreateForUser(merchant, null, "07:00", "22:00");
        }
        merchant.setStore(st);
        return st;
    }

    public User refreshSessionUser(int userId) {
        User u = userDAO.findById(userId);
        if (u != null && u.isKonsumen()) {
            List<CartItem> cart = cartDAO.findByUserId(userId);
            if (u instanceof model.KonsumenUser) {
                ((model.KonsumenUser) u).setKeranjang(cart);
            }
        }
        return u;
    }

    public UserDAO getUserDAO() {
        return userDAO;
    }

    public StoreDAO getStoreDAO() {
        return storeDAO;
    }

    public ProdukDAO getProdukDAO() {
        return produkDAO;
    }

    public CartDAO getCartDAO() {
        return cartDAO;
    }

    public ReservasiDAO getReservasiDAO() {
        return reservasiDAO;
    }

    public UlasanDAO getUlasanDAO() {
        return ulasanDAO;
    }

    public ShowcaseMapService getShowcaseMapService() {
        return showcaseMapService;
    }
}
