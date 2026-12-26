import java.util.List;
import java.util.Map;
import model.AdminUser;
import model.KonsumenUser;
import model.MerchantUser;
import model.Produk;
import model.Store;
import model.User;
import service.WarlokService;

/**
 * Pengujian integrasi OOP, Polymorphism, Class Relationship, dan koneksi JDBC ke PBO_warlok.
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
                    + " | Rating=" + st.getAverageRating());
            for (Produk p : st.getDaftarProduk()) {
                // Uji Interface StokMonitor & JsonSerializable
                if (p.getStatusStok() == null || p.toJson("/WarlokPBO").isEmpty()) {
                    throw new AssertionError("Serialisasi Produk gagal!");
                }
            }
        }

        // 3. Uji Statistik Ekosistem Admin
        Map<String, Integer> stats = service.getAdminEcosystemStats();
        System.out.println("[OK] Statistik PBO_warlok -> Users=" + stats.get("total_user")
                + ", Produk=" + stats.get("total_produk")
                + ", Reservasi=" + stats.get("total_reservasi")
                + ", Ulasan=" + stats.get("total_ulasan"));

        // Reset status login kembali ke Offline setelah smoke test
        service.getUserDAO().updateLoginState(admin.getId(), false);
        service.getUserDAO().updateLoginState(konsumen.getId(), false);
        service.getUserDAO().updateLoginState(merchant.getId(), false);
        System.out.println("=== SELURUH PENGUJIAN OOP & JDBC PBO_warlok BERHASIL ===");
    }
}
