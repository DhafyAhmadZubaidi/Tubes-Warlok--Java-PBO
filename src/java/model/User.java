package model;

import exception.ValidasiException;
import exception.WarlokException;
import util.FormatUtil;
import util.JsonUtil;

/**
 * Abstract Class User yang diturunkan menjadi AdminUser, KonsumenUser, dan MerchantUser.
 * Memenuhi rubrik: Abstract Class, Inheritance, Polymorphism, & Enkapsulasi.
 */
public abstract class User extends BaseEntity implements JsonSerializable {

    private String username;
    private String email;
    private String password;
    private String role;
    private String statusVerifikasi;
    private String alamat;
    private String noIdentitas;
    private String fotoProfil;
    private String catatanVerifikasi;
    private String statusLogin;
    private Store store;

    public User() {
        this.statusVerifikasi = "approved";
        this.statusLogin = "Offline";
    }

    public User(int id, String nama, String username, String email, String role, String statusVerifikasi) {
        super(id, nama);
        this.username = username;
        this.email = email;
        this.role = role;
        this.statusVerifikasi = statusVerifikasi;
        this.statusLogin = "Offline";
    }

    // Polymorphic contract untuk setiap role pengguna
    public abstract String getDashboardPath();

    public abstract String getRoleLabel();

    public abstract String getDisplayGreeting();

    public abstract String getDisplaySubtitle();

    public boolean isAdmin() {
        return "admin".equalsIgnoreCase(role);
    }

    public boolean isMerchant() {
        return "merchant".equalsIgnoreCase(role);
    }

    public boolean isKonsumen() {
        return "konsumen".equalsIgnoreCase(role);
    }

    public boolean isApproved() {
        return "approved".equalsIgnoreCase(statusVerifikasi);
    }

    public String getAvatarUrl(String contextPath) {
        if (fotoProfil == null || fotoProfil.trim().isEmpty()) {
            return null;
        }
        return FormatUtil.resolveImageUrl(contextPath, fotoProfil, false);
    }

    public String getInitial() {
        if (nama == null || nama.trim().isEmpty()) {
            return "U";
        }
        return nama.trim().substring(0, 1).toUpperCase();
    }

    @Override
    public void validasi() throws WarlokException {
        if (nama == null || nama.trim().isEmpty()) {
            throw new ValidasiException("Nama lengkap pengguna wajib diisi.");
        }
        if (username == null || username.trim().isEmpty()) {
            throw new ValidasiException("Username login wajib diisi.");
        }
        if (email == null || !email.contains("@")) {
            throw new ValidasiException("Alamat email tidak valid.");
        }
    }

    @Override
    public String getRingkasan() {
        return nama + " (@" + username + ") [" + getRoleLabel() + "]";
    }

    @Override
    public String toJson() {
        return toJson("");
    }

    @Override
    public String toJson(String contextPath) {
        return "{"
                + "\"id\":" + id + ","
                + "\"name\":" + JsonUtil.quote(nama) + ","
                + "\"username\":" + JsonUtil.quote(username) + ","
                + "\"email\":" + JsonUtil.quote(email) + ","
                + "\"role\":" + JsonUtil.quote(role) + ","
                + "\"status_verifikasi\":" + JsonUtil.quote(statusVerifikasi) + ","
                + "\"avatar\":" + JsonUtil.quote(getAvatarUrl(contextPath))
                + "}";
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getEmail() {
        return email;
    }

    public void setEmail(String email) {
        this.email = email;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public String getRole() {
        return role;
    }

    public void setRole(String role) {
        this.role = role;
    }

    public String getStatusVerifikasi() {
        return statusVerifikasi;
    }

    public void setStatusVerifikasi(String statusVerifikasi) {
        this.statusVerifikasi = statusVerifikasi;
    }

    public String getAlamat() {
        return alamat;
    }

    public void setAlamat(String alamat) {
        this.alamat = alamat;
    }

    public String getNoIdentitas() {
        return noIdentitas;
    }

    public void setNoIdentitas(String noIdentitas) {
        this.noIdentitas = noIdentitas;
    }

    public String getFotoProfil() {
        return fotoProfil;
    }

    public void setFotoProfil(String fotoProfil) {
        this.fotoProfil = fotoProfil;
    }

    public String getCatatanVerifikasi() {
        return catatanVerifikasi;
    }

    public void setCatatanVerifikasi(String catatanVerifikasi) {
        this.catatanVerifikasi = catatanVerifikasi;
    }

    public String getStatusLogin() {
        return statusLogin;
    }

    public void setStatusLogin(String statusLogin) {
        this.statusLogin = statusLogin;
    }

    public Store getStore() {
        return store;
    }

    public void setStore(Store store) {
        this.store = store;
    }
}
