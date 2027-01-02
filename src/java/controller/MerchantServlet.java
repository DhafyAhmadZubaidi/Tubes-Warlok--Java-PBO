package controller;

import exception.ValidasiException;
import exception.WarlokException;
import java.io.IOException;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import model.Produk;
import model.Reservasi;
import model.Store;
import model.Ulasan;
import model.User;
import util.FileUploadUtil;
import util.PasswordUtil;

/**
 * Controller Servlet khusus role Merchant (/merchant/dashboard, /kelola-toko, /reservasi, /ulasan, /profil).
 */
@WebServlet(name = "MerchantServlet", urlPatterns = {"/merchant", "/merchant/*"})
@MultipartConfig(
        fileSizeThreshold = 1024 * 512,
        maxFileSize = 1024 * 1024 * 4,
        maxRequestSize = 1024 * 1024 * 8
)
public class MerchantServlet extends BaseWarlokServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User merchant = requireRole(request, response, "merchant");
        if (merchant == null) {
            return;
        }

        String sub = getSubPath(request);
        if ("".equals(sub)) {
            response.sendRedirect(request.getContextPath() + "/merchant/dashboard");
            return;
        }
        if ("/inventaris".equals(sub)) {
            response.sendRedirect(request.getContextPath() + "/merchant/kelola-toko");
            return;
        }

        try {
            Store store = service.ensureMerchantStore(merchant);

            switch (sub) {
                case "/kelola-toko":
                    showInventaris(request, response, store);
                    break;
                case "/reservasi":
                    showReservasi(request, response, store);
                    break;
                case "/ulasan":
                    showUlasan(request, response, store);
                    break;
                case "/profil":
                    request.setAttribute("user", merchant);
                    request.setAttribute("store", store);
                    forwardView(request, response, "merchant/profil.jsp", "merchant.profil");
                    break;
                default:
                    showDashboard(request, response, store);
                    break;
            }
        } catch (Exception e) {
            request.setAttribute("flashError", "Gagal memuat data toko: " + e.getMessage());
            forwardView(request, response, "merchant/dashboard.jsp", "merchant.dashboard");
        }
    }

    private void showDashboard(HttpServletRequest request, HttpServletResponse response, Store store)
            throws ServletException, IOException {
        long omzetSelesai = service.getReservasiDAO().sumCompletedByStore(store.getId(), false);
        long pendapatanHariIni = service.getReservasiDAO().sumCompletedByStore(store.getId(), true);
        long pendapatanKemarin = service.getReservasiDAO().sumCompletedYesterdayByStore(store.getId());
        double pertumbuhanHarian = pendapatanKemarin > 0
                ? Math.round(((double) (pendapatanHariIni - pendapatanKemarin) / pendapatanKemarin) * 1000.0) / 10.0
                : (pendapatanHariIni > 0 ? 100.0 : 0.0);

        // Tren riil reservasi 7 hari terakhir dari database MySQL PBO_warlok
        LocalDate todayWib = LocalDate.now(ZoneId.of("Asia/Jakarta"));
        DateTimeFormatter shortDateFmt = DateTimeFormatter.ofPattern("dd MMM", new Locale("id", "ID"));
        List<Map<String, Object>> trendHarian = new ArrayList<>();
        int maxCount = 0;
        int totalReservasi7Hari = 0;

        for (int i = 6; i >= 0; i--) {
            LocalDate day = todayWib.minusDays(i);
            int cnt = service.getReservasiDAO().countCreatedOnDateByStore(store.getId(), day);
            if (cnt > maxCount) {
                maxCount = cnt;
            }
            totalReservasi7Hari += cnt;

            Map<String, Object> entry = new HashMap<>();
            entry.put("label", getDayLabelId(day.getDayOfWeek()));
            entry.put("day_name", getDayFullNameId(day.getDayOfWeek()));
            entry.put("date", day.format(shortDateFmt));
            entry.put("count", cnt);
            trendHarian.add(entry);
        }

        String peakDayName = "-";
        for (Map<String, Object> entry : trendHarian) {
            int cnt = (Integer) entry.get("count");
            int heightPct = maxCount > 0 ? Math.max(12, Math.round((cnt * 92.0f) / maxCount)) : 12;
            boolean isPeak = maxCount > 0 && cnt == maxCount;
            entry.put("height_pct", heightPct);
            entry.put("is_peak", isPeak);
            if (isPeak) {
                peakDayName = entry.get("day_name") + " (" + cnt + " reservasi)";
            }
        }

        List<Reservasi> antreanReservasi = service.getReservasiDAO().findActiveByStoreId(store.getId());
        long estimasiAntrean = 0;
        for (Reservasi r : antreanReservasi) {
            estimasiAntrean += r.getTotalHarga();
        }

        List<Produk> stokUrgent = service.getProdukDAO().findUrgentByStoreId(store.getId());
        List<Produk> produkValidasi = service.getProdukDAO().findRecentByStoreId(store.getId(), 4);
        List<Ulasan> semuaUlasan = service.getUlasanDAO().findFiltered(store.getId(), 0);
        List<Ulasan> ulasanTerbaru = semuaUlasan.size() > 3 ? semuaUlasan.subList(0, 3) : semuaUlasan;

        double avgRatingToko = 0.0;
        double avgRatingProduk = 0.0;
        if (!semuaUlasan.isEmpty()) {
            int sumToko = 0;
            int sumProduk = 0;
            int countProduk = 0;
            for (Ulasan u : semuaUlasan) {
                sumToko += u.getRatingToko();
                if (u.hasRatingProduk()) {
                    sumProduk += u.getRatingProduk();
                    countProduk++;
                }
            }
            avgRatingToko = Math.round(((double) sumToko / semuaUlasan.size()) * 10.0) / 10.0;
            if (countProduk > 0) {
                avgRatingProduk = Math.round(((double) sumProduk / countProduk) * 10.0) / 10.0;
            }
        }

        request.setAttribute("store", store);
        request.setAttribute("omzetSelesai", omzetSelesai);
        request.setAttribute("pendapatanHariIni", pendapatanHariIni);
        request.setAttribute("pertumbuhanHarian", pertumbuhanHarian);
        request.setAttribute("trendHarian", trendHarian);
        request.setAttribute("totalReservasi7Hari", totalReservasi7Hari);
        request.setAttribute("peakDayName", peakDayName);
        request.setAttribute("antreanReservasi", antreanReservasi);
        request.setAttribute("estimasiAntrean", estimasiAntrean);
        request.setAttribute("stokUrgent", stokUrgent);
        request.setAttribute("produkValidasi", produkValidasi);
        request.setAttribute("ulasanTerbaru", ulasanTerbaru);
        request.setAttribute("avgRatingToko", avgRatingToko);
        request.setAttribute("avgRatingProduk", avgRatingProduk);
        request.setAttribute("totalUlasan", semuaUlasan.size());
        forwardView(request, response, "merchant/dashboard.jsp", "merchant.dashboard");
    }

    private void showInventaris(HttpServletRequest request, HttpServletResponse response, Store store)
            throws ServletException, IOException {
        List<Produk> products = service.getProdukDAO().findByStoreId(store.getId());
        store.setDaftarProduk(products);
        request.setAttribute("store", store);
        request.setAttribute("products", products);
        forwardView(request, response, "merchant/inventaris.jsp", "merchant.inventaris");
    }

    private void showReservasi(HttpServletRequest request, HttpServletResponse response, Store store)
            throws ServletException, IOException {
        String filterStatus = request.getParameter("status");
        if (filterStatus == null || filterStatus.trim().isEmpty()) {
            filterStatus = "all";
        }
        List<Reservasi> reservations = service.getReservasiDAO().findByStoreFiltered(store.getId(), filterStatus);
        Map<String, Integer> counts = service.getReservasiDAO().getCountsByStore(store.getId());

        request.setAttribute("store", store);
        request.setAttribute("reservations", reservations);
        request.setAttribute("filterStatus", filterStatus);
        request.setAttribute("counts", counts);
        forwardView(request, response, "merchant/reservasi.jsp", "merchant.reservasi");
    }

    private void showUlasan(HttpServletRequest request, HttpServletResponse response, Store store)
            throws ServletException, IOException {
        List<Ulasan> reviews = service.getUlasanDAO().findFiltered(store.getId(), 0);
        List<Produk> products = service.getProdukDAO().findByStoreOrderByRating(store.getId());

        double avgRatingToko = 0.0;
        double avgRatingProduk = 0.0;
        int laporanTidakAkurat = 0;
        if (!reviews.isEmpty()) {
            int sumToko = 0;
            int sumProduk = 0;
            int countProduk = 0;
            for (Ulasan r : reviews) {
                sumToko += r.getRatingToko();
                if (r.hasRatingProduk()) {
                    sumProduk += r.getRatingProduk();
                    countProduk++;
                }
                if (!r.isAkuratSesuai()) {
                    laporanTidakAkurat++;
                }
            }
            avgRatingToko = Math.round(((double) sumToko / reviews.size()) * 10.0) / 10.0;
            if (countProduk > 0) {
                avgRatingProduk = Math.round(((double) sumProduk / countProduk) * 10.0) / 10.0;
            }
        }

        request.setAttribute("store", store);
        request.setAttribute("reviews", reviews);
        request.setAttribute("products", products);
        request.setAttribute("avgRatingToko", avgRatingToko);
        request.setAttribute("avgRatingProduk", avgRatingProduk);
        request.setAttribute("laporanTidakAkurat", laporanTidakAkurat);
        forwardView(request, response, "merchant/ulasan.jsp", "merchant.ulasan");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User merchant = requireRole(request, response, "merchant");
        if (merchant == null) {
            return;
        }

        String sub = getSubPath(request);
        try {
            Store store = service.ensureMerchantStore(merchant);

            switch (sub) {
                case "/toko/toggle-buka": {
                    boolean bukaBaru = service.getStoreDAO().toggleBuka(store.getId());
                    String statusLabel = bukaBaru ? "BUKA" : "TUTUP";
                    setFlashSuccess(request.getSession(), "Status operasional " + store.getNama() + " diubah menjadi " + statusLabel + ".");
                    redirectBackOr(request, response, "/merchant/dashboard");
                    return;
                }
                case "/kelola-toko/operasional":
                    handleUpdateOperasional(request, response, store);
                    return;
                case "/kelola-toko/produk":
                    handleStoreProduk(request, response, store);
                    return;
                case "/kelola-toko/produk/toggle":
                    handleToggleProduk(request, response, store);
                    return;
                case "/kelola-toko/produk/hapus":
                    handleHapusProduk(request, response, store);
                    return;
                case "/reservasi/status":
                    handleUpdateReservasi(request, response, store);
                    return;
                case "/ulasan/balas":
                    handleBalasUlasan(request, response, store);
                    return;
                case "/profil/update":
                    handleUpdateProfil(request, response, merchant, store);
                    return;
                default:
                    response.sendRedirect(request.getContextPath() + "/merchant/dashboard");
            }
        } catch (WarlokException e) {
            setFlashError(request.getSession(), e.getMessage());
            redirectBackOr(request, response, "/merchant/dashboard");
        } catch (Exception e) {
            setFlashError(request.getSession(), "Terjadi kesalahan: " + e.getMessage());
            redirectBackOr(request, response, "/merchant/dashboard");
        }
    }

    private void handleUpdateOperasional(HttpServletRequest request, HttpServletResponse response, Store store)
            throws Exception {
        String namaToko = request.getParameter("nama_toko");
        String alamat = request.getParameter("alamat_koordinat");
        double lat = parseDoubleOrDefault(request.getParameter("latitude"), store.getLatitude());
        double lng = parseDoubleOrDefault(request.getParameter("longitude"), store.getLongitude());
        String jamBuka = request.getParameter("jam_buka");
        String jamTutup = request.getParameter("jam_tutup");
        String hariOp = request.getParameter("hari_operasional");
        String isBukaRaw = request.getParameter("is_buka");
        boolean isBuka = !"0".equals(isBukaRaw) && !"false".equalsIgnoreCase(isBukaRaw);

        store.setNama(namaToko != null ? namaToko.trim() : "");
        store.setAlamatKoordinat(alamat != null ? alamat.trim() : "");
        store.setLatitude(lat);
        store.setLongitude(lng);
        store.hitungJarakMeter(); // Polymorphic overloaded Haversine ke pusat kampus
        store.setJamBuka(jamBuka);
        store.setJamTutup(jamTutup);
        store.setHariOperasional(hariOp);
        store.setBuka(isBuka);
        store.validasi();

        service.getStoreDAO().update(store);
        setFlashSuccess(request.getSession(), "Pengaturan jam kerja (" + store.getJamKerjaLabel()
                + ") dan titik lokasi peta " + store.getNama() + " berhasil disimpan.");
        response.sendRedirect(request.getContextPath() + "/merchant/kelola-toko");
    }

    private void handleStoreProduk(HttpServletRequest request, HttpServletResponse response, Store store)
            throws Exception {
        String idParam = request.getParameter("product_id");
        String sku = request.getParameter("sku");
        String namaProduk = request.getParameter("nama_produk");
        String kategori = request.getParameter("kategori");
        String satuan = request.getParameter("satuan");
        int harga = parseIntRequired(request.getParameter("harga"), "Harga jual");
        int stok = parseIntRequired(request.getParameter("stok"), "Jumlah stok");
        int stokMin = parseIntOrDefault(request.getParameter("stok_minimum"), 5);
        String fotoUrl = request.getParameter("foto_url");
        String gambarKatalog = request.getParameter("gambar_katalog");

        String gambarValue = null;
        if (isMultipart(request)) {
            Part filePart = request.getPart("foto_file");
            String uploaded = FileUploadUtil.saveUploadedImage(filePart, getServletContext(), "products", "prd_" + store.getId());
            if (uploaded != null) {
                gambarValue = uploaded;
            }
        }
        if (gambarValue == null && fotoUrl != null && !fotoUrl.trim().isEmpty()) {
            gambarValue = fotoUrl.trim();
        }
        if (gambarValue == null && gambarKatalog != null && !gambarKatalog.trim().isEmpty()) {
            gambarValue = gambarKatalog.trim();
        }

        if (idParam != null && !idParam.trim().isEmpty()) {
            int productId = parseIntRequired(idParam, "ID Produk");
            Produk existing = service.getProdukDAO().findById(productId);
            if (existing == null || existing.getStoreId() != store.getId()) {
                throw new ValidasiException("Produk tidak ditemukan pada toko Anda.");
            }
            existing.setSku((sku != null && !sku.trim().isEmpty()) ? sku.trim().toUpperCase() : existing.getSku());
            existing.setNama(namaProduk != null ? namaProduk.trim() : "");
            existing.setKategori(kategori != null ? kategori.trim() : "Bahan pokok");
            existing.setSatuan(satuan != null ? satuan.trim() : "Bungkus (Satuan)");
            existing.setHarga(harga);
            existing.setStok(stok);
            existing.setStokMinimum(stokMin);
            if (gambarValue != null) {
                existing.setGambar(gambarValue);
            }
            existing.setAktif(stok > 0);
            existing.validasi();

            service.getProdukDAO().update(existing);
            setFlashSuccess(request.getSession(), "Produk " + existing.getNama() + " berhasil diperbarui.");
        } else {
            Produk baru = new Produk();
            baru.setStoreId(store.getId());
            baru.setNama(namaProduk != null ? namaProduk.trim() : "");
            baru.setSku((sku != null && !sku.trim().isEmpty()) ? sku.trim().toUpperCase() : Produk.generateSKU(namaProduk));
            baru.setKategori(kategori != null ? kategori.trim() : "Bahan pokok");
            baru.setSatuan(satuan != null ? satuan.trim() : "Bungkus (Satuan)");
            baru.setHarga(harga);
            baru.setStok(stok);
            baru.setStokMinimum(stokMin);
            baru.setGambar(gambarValue);
            baru.setAktif(stok > 0);
            baru.validasi();

            service.getProdukDAO().insert(baru);
            setFlashSuccess(request.getSession(), "Produk baru beserta foto berhasil ditambahkan ke toko.");
        }

        response.sendRedirect(request.getContextPath() + "/merchant/kelola-toko");
    }

    private void handleToggleProduk(HttpServletRequest request, HttpServletResponse response, Store store)
            throws Exception {
        int productId = parseIntRequired(request.getParameter("product_id"), "Produk");
        Produk p = service.getProdukDAO().findById(productId);
        if (p == null || p.getStoreId() != store.getId()) {
            throw new ValidasiException("Anda tidak berhak mengubah produk toko lain.");
        }
        service.getProdukDAO().toggleAktif(productId, store.getId());
        Produk after = service.getProdukDAO().findById(productId);
        String label = (after != null && after.isAktif()) ? "Aktif (Tersedia)" : "Nonaktif (Habis)";
        setFlashSuccess(request.getSession(), "Status " + p.getNama() + " diubah menjadi " + label + ".");
        response.sendRedirect(request.getContextPath() + "/merchant/kelola-toko");
    }

    private void handleHapusProduk(HttpServletRequest request, HttpServletResponse response, Store store)
            throws Exception {
        int productId = parseIntRequired(request.getParameter("product_id"), "Produk");
        Produk p = service.getProdukDAO().findById(productId);
        if (p == null || p.getStoreId() != store.getId()) {
            throw new ValidasiException("Anda tidak berhak menghapus produk toko lain.");
        }
        service.getProdukDAO().deleteByStore(productId, store.getId());
        setFlashSuccess(request.getSession(), "Produk " + p.getNama() + " berhasil dihapus dari toko.");
        response.sendRedirect(request.getContextPath() + "/merchant/kelola-toko");
    }

    private void handleUpdateReservasi(HttpServletRequest request, HttpServletResponse response, Store store)
            throws Exception {
        int resId = parseIntRequired(request.getParameter("reservation_id"), "Reservasi");
        String aksi = request.getParameter("aksi");
        Reservasi updated = service.getReservasiDAO().processByMerchant(resId, store.getId(), aksi);
        if (updated == null) {
            throw new ValidasiException("Tiket reservasi tidak ditemukan pada toko Anda.");
        }

        if ("terima".equalsIgnoreCase(aksi)) {
            setFlashSuccess(request.getSession(), "Reservasi " + updated.getKodeReservasi() + " diterima dan stok dikunci untuk pembeli.");
        } else if ("selesai".equalsIgnoreCase(aksi)) {
            setFlashSuccess(request.getSession(), "Pesanan " + updated.getKodeReservasi() + " selesai diambil dan dibayar di lokasi.");
        } else if ("tolak".equalsIgnoreCase(aksi)) {
            setFlashSuccess(request.getSession(), "Reservasi " + updated.getKodeReservasi() + " ditolak dan stok telah dikembalikan.");
        }
        redirectBackOr(request, response, "/merchant/reservasi");
    }

    private void handleBalasUlasan(HttpServletRequest request, HttpServletResponse response, Store store)
            throws Exception {
        int reviewId = parseIntRequired(request.getParameter("review_id"), "Ulasan");
        String balasan = request.getParameter("balasan_merchant");
        if (balasan == null || balasan.trim().isEmpty()) {
            throw new ValidasiException("Isi tanggapan merchant tidak boleh kosong.");
        }
        boolean ok = service.getUlasanDAO().balasUlasan(reviewId, store.getId(), balasan.trim());
        if (!ok) {
            throw new ValidasiException("Anda hanya dapat menanggapi ulasan konsumen untuk toko Anda sendiri.");
        }
        setFlashSuccess(request.getSession(), "Tanggapan toko atas ulasan konsumen berhasil disimpan.");
        response.sendRedirect(request.getContextPath() + "/merchant/ulasan");
    }

    private void handleUpdateProfil(HttpServletRequest request, HttpServletResponse response, User merchant, Store store)
            throws Exception {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String role = request.getParameter("role");
        String nomorLegalitas = request.getParameter("nomor_legalitas");
        String alamatKoordinat = request.getParameter("alamat_koordinat");
        String fotoUrl = request.getParameter("foto_profil_url");
        String currentPassword = request.getParameter("current_password");
        String passwordBaru = request.getParameter("password_baru");
        String passwordConfirm = request.getParameter("password_baru_confirmation");

        if (name == null || name.trim().isEmpty() || email == null || !email.contains("@")
                || nomorLegalitas == null || nomorLegalitas.trim().isEmpty()
                || alamatKoordinat == null || alamatKoordinat.trim().isEmpty()) {
            throw new ValidasiException("Nama pemilik, email, nomor legalitas, dan alamat warung wajib diisi.");
        }
        if (!"merchant".equalsIgnoreCase(role) && !"konsumen".equalsIgnoreCase(role)) {
            role = "merchant";
        }
        if (service.getUserDAO().isEmailTaken(email.trim(), merchant.getId())) {
            throw new ValidasiException("Email '" + email.trim() + "' sudah dipakai oleh akun lain.");
        }

        String fotoProfil = merchant.getFotoProfil();
        if (isMultipart(request)) {
            Part avatarPart = request.getPart("foto_profil_file");
            String uploaded = FileUploadUtil.saveUploadedImage(avatarPart, getServletContext(), "avatars", "av_" + merchant.getId());
            if (uploaded != null) {
                fotoProfil = uploaded;
            } else if (fotoUrl != null && !fotoUrl.trim().isEmpty()) {
                fotoProfil = fotoUrl.trim();
            }
        } else if (fotoUrl != null && !fotoUrl.trim().isEmpty()) {
            fotoProfil = fotoUrl.trim();
        }

        boolean emailChanged = !email.trim().equalsIgnoreCase(merchant.getEmail());
        boolean gantiPassword = passwordBaru != null && !passwordBaru.trim().isEmpty();
        if (emailChanged || gantiPassword) {
            User fresh = service.getUserDAO().findById(merchant.getId());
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

        merchant.setNama(name.trim());
        merchant.setEmail(email.trim());
        merchant.setRole(role.toLowerCase());
        merchant.setAlamat(alamatKoordinat.trim());
        merchant.setNoIdentitas(nomorLegalitas.trim());
        merchant.setFotoProfil(fotoProfil);
        if (gantiPassword) {
            merchant.setPassword(PasswordUtil.hashPassword(passwordBaru.trim()));
        }

        service.getUserDAO().updateProfile(merchant, gantiPassword);

        store.setAlamatKoordinat(alamatKoordinat.trim());
        store.setNomorLegalitas(nomorLegalitas.trim());
        service.getStoreDAO().update(store);

        if ("konsumen".equalsIgnoreCase(role)) {
            User switched = service.refreshSessionUser(merchant.getId());
            request.getSession().setAttribute("loggedUser", switched);
            setFlashSuccess(request.getSession(), "Pengaturan akun disimpan dan peran Anda berhasil dialihkan menjadi Konsumen.");
            response.sendRedirect(request.getContextPath() + "/konsumen/dashboard");
            return;
        }

        User refreshed = service.refreshSessionUser(merchant.getId());
        request.getSession().setAttribute("loggedUser", refreshed);
        setFlashSuccess(request.getSession(), "Profil, identitas, dan pengaturan akun Merchant berhasil diperbarui.");
        response.sendRedirect(request.getContextPath() + "/merchant/profil");
    }

    private static String getDayLabelId(DayOfWeek dow) {
        switch (dow) {
            case MONDAY:
                return "SEN";
            case TUESDAY:
                return "SEL";
            case WEDNESDAY:
                return "RAB";
            case THURSDAY:
                return "KAM";
            case FRIDAY:
                return "JUM";
            case SATURDAY:
                return "SAB";
            default:
                return "MIN";
        }
    }

    private static String getDayFullNameId(DayOfWeek dow) {
        switch (dow) {
            case MONDAY:
                return "Senin";
            case TUESDAY:
                return "Selasa";
            case WEDNESDAY:
                return "Rabu";
            case THURSDAY:
                return "Kamis";
            case FRIDAY:
                return "Jumat";
            case SATURDAY:
                return "Sabtu";
            default:
                return "Minggu";
        }
    }
}
