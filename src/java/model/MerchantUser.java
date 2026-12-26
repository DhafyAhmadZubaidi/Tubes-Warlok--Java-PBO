package model;

/**
 * Subclass MerchantUser: Pemilik toko/warung lokal yang berasosiasi dengan Store.
 * Memenuhi rubrik: Inheritance, Polymorphism, & Association.
 */
public class MerchantUser extends User {

    public MerchantUser() {
        super();
        setRole("merchant");
    }

    public MerchantUser(int id, String nama, String username, String email, String statusVerifikasi) {
        super(id, nama, username, email, "merchant", statusVerifikasi);
    }

    @Override
    public String getDashboardPath() {
        return "/merchant/dashboard";
    }

    @Override
    public String getRoleLabel() {
        return "MITRA WARUNG";
    }

    @Override
    public String getDisplayGreeting() {
        Store toko = getStore();
        String namaTampil = (toko != null && toko.getNama() != null && !toko.getNama().isEmpty())
                ? toko.getNama()
                : (nama != null ? nama : "Mitra Warung");
        return "Selamat Datang, " + namaTampil;
    }

    @Override
    public String getDisplaySubtitle() {
        return "Ringkasan performa, jam operasional, dan pengelolaan toko harian";
    }
}
