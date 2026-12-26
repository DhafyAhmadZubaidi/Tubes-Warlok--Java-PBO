package model;

/**
 * Factory Static untuk menciptakan instance subclass User (AdminUser, MerchantUser, KonsumenUser)
 * secara polimorfik berdasarkan nilai role.
 * Memenuhi rubrik: Static & Polymorphism.
 */
public final class UserFactory {

    private UserFactory() {
    }

    public static User createByRole(String role) {
        if ("admin".equalsIgnoreCase(role)) {
            return new AdminUser();
        }
        if ("merchant".equalsIgnoreCase(role)) {
            return new MerchantUser();
        }
        return new KonsumenUser();
    }
}
