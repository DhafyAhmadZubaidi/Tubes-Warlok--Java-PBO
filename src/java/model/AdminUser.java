package model;

/**
 * Subclass AdminUser: Pengelola sistem, role pengguna, dan pemantau ekosistem WarLok.
 * Memenuhi rubrik: Inheritance & Polymorphism (Method Overriding).
 */
public class AdminUser extends User {

    public AdminUser() {
        super();
        setRole("admin");
    }

    public AdminUser(int id, String nama, String username, String email, String statusVerifikasi) {
        super(id, nama, username, email, "admin", statusVerifikasi);
    }

    @Override
    public String getDashboardPath() {
        return "/admin/dashboard";
    }

    @Override
    public String getRoleLabel() {
        return "ADMINISTRATOR";
    }

    @Override
    public String getDisplayGreeting() {
        return "Halo, " + (nama != null ? nama : "Administrator");
    }

    @Override
    public String getDisplaySubtitle() {
        return "Pengelolaan pengguna, pengaturan role akun, dan pemantauan ekosistem WarLok";
    }
}
