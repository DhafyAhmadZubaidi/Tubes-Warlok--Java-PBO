package model;

import exception.ValidasiException;
import exception.WarlokException;
import java.sql.Timestamp;
import util.FormatUtil;
import util.JsonUtil;

/**
 * Kelas Ulasan merepresentasikan ulasan pembeli terverifikasi (khusus transaksi reservasi selesai)
 * dengan pemisahan Rating Toko dan Rating Produk.
 * Menerapkan Inheritance, Interface, Enkapsulasi, Exceptions, dan Association (User, Store, Produk, Reservasi).
 */
public class Ulasan extends BaseEntity implements JsonSerializable {

    private int reservationId;
    private int userId;
    private int storeId;
    private int productId;
    private int ratingToko;
    // Rating Produk bersifat opsional (null jika konsumen tidak mengisi rating produk)
    private Integer ratingProduk;
    private String statusAkurasi;
    private String komentarProduk;
    private String komentar;
    private String balasanMerchant;
    private Timestamp dibalasPada;

    // Association ke User penulis, Store warung, Produk yang dibeli, dan Reservasi terverifikasi
    private User user;
    private Store store;
    private Produk product;
    private Reservasi reservasi;

    public Ulasan() {
        super();
        this.ratingToko = 5;
        this.ratingProduk = null;
        this.statusAkurasi = "Stok & Harga Akurat Sesuai Aplikasi";
    }

    public boolean hasRatingProduk() {
        return ratingProduk != null && ratingProduk >= 1 && ratingProduk <= 5;
    }

    public boolean hasKomentarProduk() {
        return komentarProduk != null && !komentarProduk.trim().isEmpty();
    }

    public boolean isAkuratSesuai() {
        return statusAkurasi != null && statusAkurasi.contains("Akurat Sesuai");
    }

    public String getWaktuRelatif() {
        return FormatUtil.diffForHumans(createdAt);
    }

    @Override
    public void validasi() throws WarlokException {
        if (reservationId <= 0 || productId <= 0 || storeId <= 0) {
            throw new ValidasiException("Ulasan hanya dapat dikirim untuk transaksi reservasi yang telah selesai.");
        }
        if (ratingProduk != null && (ratingProduk < 1 || ratingProduk > 5)) {
            throw new ValidasiException("Rating produk (opsional) harus bernilai 1 sampai 5 jika diisi.");
        }
        if (ratingToko < 1 || ratingToko > 5) {
            throw new ValidasiException("Rating pelayanan toko harus bernilai 1 sampai 5.");
        }
        if (statusAkurasi == null || statusAkurasi.trim().isEmpty()) {
            throw new ValidasiException("Status akurasi stok wajib dipilih.");
        }
        if (komentar == null || komentar.trim().isEmpty()) {
            throw new ValidasiException("Ulasan pelayanan toko wajib diisi.");
        }
    }

    @Override
    public String getRingkasan() {
        String prodPart = hasRatingProduk() ? ("Rating Produk " + ratingProduk + ".0 | ") : "";
        return prodPart + "Rating Toko " + ratingToko + ".0 - " + statusAkurasi;
    }

    @Override
    public String toJson() {
        return toJson("");
    }

    @Override
    public String toJson(String contextPath) {
        return "{"
                + "\"id\":" + id + ","
                + "\"reservation_id\":" + reservationId + ","
                + "\"user_id\":" + userId + ","
                + "\"store_id\":" + storeId + ","
                + "\"product_id\":" + productId + ","
                + "\"rating_toko\":" + ratingToko + ","
                + "\"rating_produk\":" + (hasRatingProduk() ? ratingProduk : "null") + ","
                + "\"status_akurasi\":" + JsonUtil.quote(statusAkurasi) + ","
                + "\"komentar_produk\":" + JsonUtil.quote(komentarProduk) + ","
                + "\"komentar\":" + JsonUtil.quote(komentar) + ","
                + "\"balasan_merchant\":" + JsonUtil.quote(balasanMerchant)
                + "}";
    }

    public int getReservationId() {
        return reservationId;
    }

    public void setReservationId(int reservationId) {
        this.reservationId = reservationId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public int getStoreId() {
        return storeId;
    }

    public void setStoreId(int storeId) {
        this.storeId = storeId;
    }

    public int getProductId() {
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public int getRatingToko() {
        return ratingToko;
    }

    public void setRatingToko(int ratingToko) {
        this.ratingToko = ratingToko;
    }

    // Alias untuk kompatibilitas pemanggilan rating toko
    public int getRating() {
        return ratingToko;
    }

    public void setRating(int rating) {
        this.ratingToko = rating;
    }

    public Integer getRatingProduk() {
        return ratingProduk;
    }

    public void setRatingProduk(Integer ratingProduk) {
        this.ratingProduk = (ratingProduk != null && ratingProduk > 0) ? ratingProduk : null;
    }

    public String getStatusAkurasi() {
        return statusAkurasi;
    }

    public void setStatusAkurasi(String statusAkurasi) {
        this.statusAkurasi = statusAkurasi;
    }

    public String getKomentarProduk() {
        return komentarProduk;
    }

    public void setKomentarProduk(String komentarProduk) {
        this.komentarProduk = komentarProduk;
    }

    public String getKomentar() {
        return komentar;
    }

    public void setKomentar(String komentar) {
        this.komentar = komentar;
    }

    public String getBalasanMerchant() {
        return balasanMerchant;
    }

    public void setBalasanMerchant(String balasanMerchant) {
        this.balasanMerchant = balasanMerchant;
    }

    public Timestamp getDibalasPada() {
        return dibalasPada;
    }

    public void setDibalasPada(Timestamp dibalasPada) {
        this.dibalasPada = dibalasPada;
    }

    public User getUser() {
        return user;
    }

    public void setUser(User user) {
        this.user = user;
    }

    public Store getStore() {
        return store;
    }

    public void setStore(Store store) {
        this.store = store;
    }

    public Produk getProduct() {
        return product;
    }

    public void setProduct(Produk product) {
        this.product = product;
    }

    public Reservasi getReservasi() {
        return reservasi;
    }

    public void setReservasi(Reservasi reservasi) {
        this.reservasi = reservasi;
    }
}
