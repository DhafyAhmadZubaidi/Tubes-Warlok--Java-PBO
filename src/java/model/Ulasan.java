package model;

import exception.ValidasiException;
import exception.WarlokException;
import java.sql.Timestamp;
import util.FormatUtil;
import util.JsonUtil;

/**
 * Kelas Ulasan merepresentasikan rating pelayanan & laporan akurasi stok warung oleh komunitas.
 * Menerapkan Inheritance, Interface, Enkapsulasi, Exceptions, dan Association (User & Store).
 */
public class Ulasan extends BaseEntity implements JsonSerializable {

    private int userId;
    private int storeId;
    private Integer reservationId;
    private Integer productId;
    private int rating;
    private Integer ratingProduk;
    private String statusAkurasi;
    private String komentar;
    private String balasanMerchant;
    private Timestamp dibalasPada;

    // Association ke User penulis, Store tujuan, dan Produk/Reservasi opsional
    private User user;
    private Store store;
    private Produk product;
    private String kodeReservasi;

    public Ulasan() {
        super();
        this.rating = 5;
        this.statusAkurasi = "Stok & Harga Akurat Sesuai Aplikasi";
    }

    public boolean isAkuratSesuai() {
        return statusAkurasi != null && statusAkurasi.contains("Akurat Sesuai");
    }

    public String getWaktuRelatif() {
        return FormatUtil.diffForHumans(createdAt);
    }

    @Override
    public void validasi() throws WarlokException {
        if (rating < 1 || rating > 5) {
            throw new ValidasiException("Rating pelayanan toko harus bernilai 1 sampai 5.");
        }
        if (ratingProduk != null && (ratingProduk < 1 || ratingProduk > 5)) {
            throw new ValidasiException("Rating kualitas produk harus bernilai 1 sampai 5.");
        }
        if (statusAkurasi == null || statusAkurasi.trim().isEmpty()) {
            throw new ValidasiException("Status akurasi stok wajib dipilih.");
        }
        if (komentar == null || komentar.trim().isEmpty()) {
            throw new ValidasiException("Isi komentar atau keterangan laporan wajib diisi.");
        }
    }

    @Override
    public String getRingkasan() {
        return "Ulasan Rating " + rating + ".0 - " + statusAkurasi;
    }

    @Override
    public String toJson() {
        return toJson("");
    }

    @Override
    public String toJson(String contextPath) {
        return "{"
                + "\"id\":" + id + ","
                + "\"user_id\":" + userId + ","
                + "\"store_id\":" + storeId + ","
                + "\"reservation_id\":" + (reservationId != null ? reservationId : "null") + ","
                + "\"product_id\":" + (productId != null ? productId : "null") + ","
                + "\"rating\":" + rating + ","
                + "\"rating_produk\":" + (ratingProduk != null ? ratingProduk : "null") + ","
                + "\"status_akurasi\":" + JsonUtil.quote(statusAkurasi) + ","
                + "\"komentar\":" + JsonUtil.quote(komentar) + ","
                + "\"balasan_merchant\":" + JsonUtil.quote(balasanMerchant)
                + "}";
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

    public int getRating() {
        return rating;
    }

    public void setRating(int rating) {
        this.rating = rating;
    }

    public String getStatusAkurasi() {
        return statusAkurasi;
    }

    public void setStatusAkurasi(String statusAkurasi) {
        this.statusAkurasi = statusAkurasi;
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

    public Integer getReservationId() {
        return reservationId;
    }

    public void setReservationId(Integer reservationId) {
        this.reservationId = reservationId;
    }

    public Integer getProductId() {
        return productId;
    }

    public void setProductId(Integer productId) {
        this.productId = productId;
    }

    public Integer getRatingProduk() {
        return ratingProduk;
    }

    public void setRatingProduk(Integer ratingProduk) {
        this.ratingProduk = ratingProduk;
    }

    public Produk getProduct() {
        return product;
    }

    public void setProduct(Produk product) {
        this.product = product;
    }

    public String getKodeReservasi() {
        return kodeReservasi;
    }

    public void setKodeReservasi(String kodeReservasi) {
        this.kodeReservasi = kodeReservasi;
    }
}
