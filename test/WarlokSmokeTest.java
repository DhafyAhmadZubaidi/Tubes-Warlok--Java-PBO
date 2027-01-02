import exception.AksesDitolakException;
import exception.ValidasiException;
import java.util.List;
import java.util.Map;
import model.AdminUser;
import model.KonsumenUser;
import model.MerchantUser;
import model.Produk;
import model.Reservasi;
import model.Store;
import model.Ulasan;
import model.User;
import service.WarlokService;

/**
 * Pengujian integrasi OOP, Polymorphism, Class Relationship, sistem ulasan terverifikasi
 * (Rating Produk & Rating Toko terpisah), dan koneksi JDBC ke PBO_warlok.
 * Dapat dijalankan langsung via Run File di Apache NetBeans.
 */
public class WarlokSmokeTest {

    public static void main(String[] args) throws Exception {
        WarlokService service = new WarlokService();

        // 1. Uji Autentikasi & Polymorphism Subclass User
        User admin = service.authenticate("admin", "WarlokPro123");
        if (!(admin instanceof AdminUser) || !"/admin/dashboard".equals(admin.getDashboardPath())) {
            throw new AssertionError("Polymorphism AdminUser gagal!");
        }
        System.out.println("[OK] Login Admin -> " + admin.getRingkasan() + " => " + admin.getDashboardPath());

        User konsumen = service.authenticate("Dhafy", "12345678");
        if (!(konsumen instanceof KonsumenUser) || !"/konsumen/dashboard".equals(konsumen.getDashboardPath())) {
            throw new AssertionError("Polymorphism KonsumenUser gagal!");
        }
        System.out.println("[OK] Login Konsumen -> " + konsumen.getRingkasan() + " => " + konsumen.getDashboardPath());

        User merchant = service.authenticate("warungberkah", "12345678");
        if (!(merchant instanceof MerchantUser) || merchant.getStore() == null) {
            throw new AssertionError("Polymorphism MerchantUser / Association Store gagal!");
        }
        System.out.println("[OK] Login Merchant -> " + merchant.getDisplayGreeting() + " => " + merchant.getDashboardPath());

        // 2. Uji Composition (JamOperasional & KoordinatPeta) + Aggregation (List<Produk> & List<Ulasan>)
        List<Store> stores = service.getStoreDAO().findAllApprovedWithRelations();
        if (stores.size() < 3) {
            throw new AssertionError("Jumlah toko seed di PBO_warlok kurang dari 3!");
        }
        for (Store st : stores) {
            System.out.println("[OK] " + st.getRingkasan()
                    + " | Koordinat=(" + st.getLatitude() + ", " + st.getLongitude() + ")"
                    + " | Jarak=" + st.hitungJarakMeter() + "m"
                    + " | RatingToko=" + st.getAverageRating()
                    + " | RatingProduk=" + st.getAverageProductRating());
            for (Produk p : st.getDaftarProduk()) {
                // Uji Interface StokMonitor & JsonSerializable (termasuk product_rate & store_rate terpisah)
                String json = p.toJson("/WarlokPBO");
                if (p.getStatusStok() == null || !json.contains("\"product_rate\"") || !json.contains("\"store_rate\"")) {
                    throw new AssertionError("Serialisasi Produk dengan rating terpisah gagal!");
                }
            }
        }

        // 3. Uji Fitur Ulasan Pembeli Terverifikasi (Rating Produk & Rating Toko Terpisah)
        List<Reservasi> belumDiulas = service.getReservasiDAO().findUnreviewedCompletedByUser(konsumen.getId());
        boolean foundWlk8822 = false;
        for (Reservasi r : belumDiulas) {
            if (!r.isBisaDiulas()) {
                throw new AssertionError("Reservasi di daftar belum diulas seharusnya isBisaDiulas() == true!");
            }
            if ("WLK-8822".equals(r.getKodeReservasi())) {
                foundWlk8822 = true;
            }
        }
        if (!foundWlk8822) {
            throw new AssertionError("Seed reservasi selesai belum diulas (WLK-8822) tidak ditemukan!");
        }
        System.out.println("[OK] Daftar pesanan selesai belum diulas konsumen Dhafy: " + belumDiulas.size() + " tiket (termasuk WLK-8822).");

        // 3a. Tolak ulasan untuk reservasi yang BELUM selesai (id=1, WLK-8821 status='ready')
        try {
            service.submitVerifiedReview(konsumen.getId(), 1, 5, 5, "Stok & Harga Akurat Sesuai Aplikasi", "Test produk", "Test toko");
            throw new AssertionError("Seharusnya menolak ulasan untuk reservasi berstatus 'ready'!");
        } catch (ValidasiException expected) {
            System.out.println("[OK] Proteksi anti-ulasan sebelum selesai aktif -> " + expected.getMessage());
        }

        // 3b. Tolak ulasan duplikat untuk reservasi yang SUDAH diulas (id=3, WLK-8820)
        try {
            service.submitVerifiedReview(konsumen.getId(), 3, 4, 5, "Stok & Harga Akurat Sesuai Aplikasi", "Duplikat produk", "Duplikat toko");
            throw new AssertionError("Seharusnya menolak ulasan ganda untuk reservasi WLK-8820!");
        } catch (ValidasiException expected) {
            System.out.println("[OK] Proteksi anti-duplikat ulasan aktif -> " + expected.getMessage());
        }

        // 3c. Tolak ulasan dari user yang bukan pemilik reservasi
        try {
            service.submitVerifiedReview(merchant.getId(), 2, 5, 5, "Stok & Harga Akurat Sesuai Aplikasi", "Bukan pembeli", "Bukan pembeli");
            throw new AssertionError("Seharusnya menolak ulasan dari akun yang bukan pemilik transaksi!");
        } catch (AksesDitolakException expected) {
            System.out.println("[OK] Proteksi anti-rating sembarangan (bukan pembeli) aktif -> " + expected.getMessage());
        }

        // 3d. Uji kirim ulasan terverifikasi TANPA mengisi rating produk (ratingProduk = null, komentarProduk = "")
        Ulasan optionalRev = service.submitVerifiedReview(
                konsumen.getId(), 2, null, 5,
                "Stok & Harga Akurat Sesuai Aplikasi", "", "Pelayanan Kios Maju Jaya cepat dan ramah."
        );
        try {
            Ulasan reloaded = service.getUlasanDAO().findById(optionalRev.getId());
            if (reloaded == null || reloaded.hasRatingProduk() || reloaded.getRatingProduk() != null) {
                throw new AssertionError("Rating produk opsional (null) seharusnya tersimpan NULL!");
            }
            Produk telurAfter = service.getProdukDAO().findById(4);
            if (telurAfter.getJumlahUlasanProduk() != 0 || telurAfter.getRatingProduk() != 0.0) {
                throw new AssertionError("Ulasan tanpa rating produk tidak boleh menghitung atau mengubah rata-rata rating produk!");
            }
            System.out.println("[OK] Ulasan tanpa rating produk (opsional) berhasil disimpan -> RatingProduk=NULL, RatingToko="
                    + reloaded.getRatingToko() + ".0 (rata-rata produk tetap tidak terdistorsi).");
        } finally {
            // Hapus kembali ulasan uji sementara agar WLK-8822 tetap siap didemokan di browser
            service.getUlasanDAO().delete(optionalRev.getId());
        }

        // 3e. Pastikan data ulasan memuat ratingProduk, ratingToko, dan relasi Produk & Reservasi terpisah
        List<Ulasan> reviews = service.getUlasanDAO().findFiltered(null, 0);
        if (reviews.isEmpty() || reviews.get(0).getProduct() == null || reviews.get(0).getReservasi() == null) {
            throw new AssertionError("Relasi Produk/Reservasi pada Ulasan tidak termuat!");
        }
        Ulasan firstRev = reviews.get(0);
        System.out.println("[OK] Ulasan Terverifikasi #" + firstRev.getId()
                + " (" + firstRev.getReservasi().getKodeReservasi() + ") -> Produk="
                + firstRev.getProduct().getNama() + " (" + (firstRev.hasRatingProduk() ? (firstRev.getRatingProduk() + ".0") : "opsional") + ")"
                + " | Toko=" + firstRev.getStore().getNama() + " (" + firstRev.getRatingToko() + ".0)");

        // 4. Uji Statistik Ekosistem Admin
        Map<String, Integer> stats = service.getAdminEcosystemStats();
        System.out.println("[OK] Statistik PBO_warlok -> Users=" + stats.get("total_user")
                + ", Produk=" + stats.get("total_produk")
                + ", Reservasi=" + stats.get("total_reservasi")
                + ", Ulasan=" + stats.get("total_ulasan"));

        // Reset status login kembali ke Offline setelah smoke test
        service.getUserDAO().updateLoginState(admin.getId(), false);
        service.getUserDAO().updateLoginState(konsumen.getId(), false);
        service.getUserDAO().updateLoginState(merchant.getId(), false);
        System.out.println("=== SELURUH PENGUJIAN OOP, ULASAN TERVERIFIKASI & JDBC PBO_warlok BERHASIL ===");
    }
}
