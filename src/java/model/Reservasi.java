package model;

import exception.ValidasiException;
import exception.WarlokException;
import java.sql.Timestamp;
import java.util.concurrent.ThreadLocalRandom;
import util.FormatUtil;
import util.JsonUtil;

/**
 * Kelas Reservasi merepresentasikan tiket kunci stok (hold-stock) di warung lokal.
 * Menerapkan Inheritance, Interface, Static generator, Enkapsulasi, dan Association (User, Store, Produk).
 */
public class Reservasi extends BaseEntity implements JsonSerializable {

    private String kodeReservasi;
    private int userId;
    private int storeId;
    private int productId;
    private int jumlah;
    private int totalHarga;
    private int durasiMenit;
    private String metodeBayar;
    private String status;
    private Timestamp batasAmbil;
    private boolean sudahDiulas;

    // Association ke User pemesan, Store warung, dan Produk barang
    private User user;
    private Store store;
    private Produk product;

    public Reservasi() {
        super();
        this.durasiMenit = 30;
        this.metodeBayar = "Tunai / QRIS di Warung";
        this.status = "pending";
    }

    public static String generateKodeReservasi() {
        int angka = ThreadLocalRandom.current().nextInt(1000, 9999);
        return "WLK-" + angka;
    }

    public boolean isAktif() {
        return "pending".equalsIgnoreCase(status) || "ready".equalsIgnoreCase(status);
    }

    public boolean isBisaDiulas() {
        return "completed".equalsIgnoreCase(status) && !sudahDiulas;
    }

    public String getBatasAmbilJamWib() {
        return FormatUtil.formatJamWib(batasAmbil);
    }

    @Override
    public void validasi() throws WarlokException {
        if (jumlah < 1) {
            throw new ValidasiException("Jumlah reservasi minimal 1 barang.");
        }
        if (durasiMenit != 15 && durasiMenit != 30 && durasiMenit != 60) {
            throw new ValidasiException("Durasi hold reservasi harus 15, 30, atau 60 menit.");
        }
    }

    @Override
    public String getRingkasan() {
        return kodeReservasi + " - " + (product != null ? product.getNama() : ("Produk #" + productId))
                + " (x" + jumlah + ") [" + status + "]";
    }

    @Override
    public String toJson() {
        return toJson("");
    }

    @Override
    public String toJson(String contextPath) {
        return "{"
                + "\"id\":" + id + ","
                + "\"kode_reservasi\":" + JsonUtil.quote(kodeReservasi) + ","
                + "\"user_id\":" + userId + ","
                + "\"store_id\":" + storeId + ","
                + "\"product_id\":" + productId + ","
                + "\"jumlah\":" + jumlah + ","
                + "\"total_harga\":" + totalHarga + ","
                + "\"durasi_menit\":" + durasiMenit + ","
                + "\"metode_bayar\":" + JsonUtil.quote(metodeBayar) + ","
                + "\"status\":" + JsonUtil.quote(status)
                + "}";
    }

    public String getKodeReservasi() {
        return kodeReservasi;
    }

    public void setKodeReservasi(String kodeReservasi) {
        this.kodeReservasi = kodeReservasi;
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

    public int getJumlah() {
        return jumlah;
    }

    public void setJumlah(int jumlah) {
        this.jumlah = jumlah;
    }

    public int getTotalHarga() {
        return totalHarga;
    }

    public void setTotalHarga(int totalHarga) {
        this.totalHarga = totalHarga;
    }

    public int getDurasiMenit() {
        return durasiMenit;
    }

    public void setDurasiMenit(int durasiMenit) {
        this.durasiMenit = durasiMenit;
    }

    public String getMetodeBayar() {
        return metodeBayar;
    }

    public void setMetodeBayar(String metodeBayar) {
        this.metodeBayar = metodeBayar;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Timestamp getBatasAmbil() {
        return batasAmbil;
    }

    public void setBatasAmbil(Timestamp batasAmbil) {
        this.batasAmbil = batasAmbil;
    }

    public boolean isSudahDiulas() {
        return sudahDiulas;
    }

    public void setSudahDiulas(boolean sudahDiulas) {
        this.sudahDiulas = sudahDiulas;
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
}
