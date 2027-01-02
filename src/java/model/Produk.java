package model;

import exception.ValidasiException;
import exception.WarlokException;
import java.util.Locale;
import java.util.concurrent.ThreadLocalRandom;
import util.FormatUtil;
import util.JsonUtil;

/**
 * Kelas Produk merepresentasikan barang kebutuhan harian yang dijual di warung lokal.
 * Menyimpan Rating Produk tersendiri (dihitung khusus dari ulasan pembeli terverifikasi).
 * Menerapkan: Inheritance, Multiple Interfaces (StokMonitor, JsonSerializable), Enkapsulasi, Static, Exceptions, Association.
 */
public class Produk extends BaseEntity implements StokMonitor, JsonSerializable {

    private int storeId;
    private String sku;
    private String kategori;
    private String satuan;
    private int harga;
    private int stok;
    private int stokMinimum;
    private String gambar;
    private boolean aktif;

    // Rating Produk tersendiri (dari transaksi reservasi yang sudah selesai & diulas)
    private double ratingProduk;
    private int jumlahUlasanProduk;

    // Association ke Store pemilik produk
    private Store store;

    // Static counter untuk auto-generate SKU produk baru
    private static int urutanSku = 100;

    public Produk() {
        super();
        this.kategori = "Bahan pokok";
        this.satuan = "Bungkus (Satuan)";
        this.stokMinimum = 5;
        this.aktif = true;
        this.ratingProduk = 0.0;
        this.jumlahUlasanProduk = 0;
    }

    public static synchronized String generateSKU(String namaProduk) {
        urutanSku++;
        String bersih = (namaProduk == null) ? "" : namaProduk.replaceAll("[^A-Za-z]", "");
        String prefix = bersih.length() >= 3 ? bersih.substring(0, 3).toUpperCase() : "PRD";
        int acak = ThreadLocalRandom.current().nextInt(100, 999);
        return prefix + "-" + acak;
    }

    @Override
    public void validasi() throws WarlokException {
        if (nama == null || nama.trim().isEmpty()) {
            throw new ValidasiException("Nama produk tidak boleh kosong.");
        }
        if (harga < 100) {
            throw new ValidasiException("Harga jual minimal Rp 100.");
        }
        if (stok < 0) {
            throw new ValidasiException("Jumlah stok tidak boleh bernilai negatif.");
        }
        if (stokMinimum < 1) {
            this.stokMinimum = 5;
        }
    }

    @Override
    public String getRingkasan() {
        return "[" + sku + "] " + nama + " - Rp " + harga + " (Stok: " + stok + ")";
    }

    @Override
    public String getStatusStok() {
        if (stok == 0) {
            return "Stok Habis";
        }
        if (stok <= stokMinimum) {
            return "Stok Menipis";
        }
        return "Stok Aman";
    }

    @Override
    public String getBadgeStyle() {
        if (stok == 0) {
            return "bg-gray-200 text-gray-700";
        }
        if (stok <= stokMinimum) {
            return "bg-red-100 text-[#E74C3C]";
        }
        return "bg-green-100 text-green-700";
    }

    @Override
    public boolean isPerluRestock() {
        return stok <= stokMinimum;
    }

    @Override
    public int hitungSkorAkurasi() {
        if (jumlahUlasanProduk <= 0) {
            return 100;
        }
        return (int) Math.round((ratingProduk / 5.0) * 100.0);
    }

    public String getImageUrl(String contextPath) {
        return FormatUtil.resolveImageUrl(contextPath, gambar, true);
    }

    @Override
    public String toJson() {
        return toJson("");
    }

    @Override
    public String toJson(String contextPath) {
        String storeName = (store != null) ? store.getNama() : "";
        String address = (store != null) ? store.getAlamatKoordinat() : "";
        double lat = (store != null) ? store.getLatitude() : -6.9740;
        double lng = (store != null) ? store.getLongitude() : 107.6308;
        double storeRate = (store != null) ? store.getAverageRating() : 0.0;
        int dist = (store != null) ? store.getJarakMeter() : 250;
        int open = (store != null && store.isOperatingNow()) ? 1 : 0;
        String jamKerja = (store != null) ? store.getJamKerjaLabel() : "07:00 - 22:00 WIB";
        String hariOp = (store != null) ? store.getHariOperasional() : "Senin - Minggu";
        int effectiveStock = aktif ? stok : 0;

        return "{"
                + "\"id\":" + id + ","
                + "\"name\":" + JsonUtil.quote(nama) + ","
                + "\"nama_produk\":" + JsonUtil.quote(nama) + ","
                + "\"sku\":" + JsonUtil.quote(sku) + ","
                + "\"store\":" + JsonUtil.quote(storeName) + ","
                + "\"store_id\":" + storeId + ","
                + "\"address\":" + JsonUtil.quote(address) + ","
                + "\"lat\":" + String.format(Locale.US, "%.7f", lat) + ","
                + "\"lng\":" + String.format(Locale.US, "%.7f", lng) + ","
                + "\"ver\":1,"
                + "\"rate\":" + String.format(Locale.US, "%.1f", jumlahUlasanProduk > 0 ? ratingProduk : storeRate) + ","
                + "\"product_rate\":" + String.format(Locale.US, "%.1f", ratingProduk) + ","
                + "\"product_review_count\":" + jumlahUlasanProduk + ","
                + "\"store_rate\":" + String.format(Locale.US, "%.1f", storeRate) + ","
                + "\"dist\":" + dist + ","
                + "\"open\":" + open + ","
                + "\"jam_kerja\":" + JsonUtil.quote(jamKerja) + ","
                + "\"hari_operasional\":" + JsonUtil.quote(hariOp) + ","
                + "\"price\":" + harga + ","
                + "\"harga\":" + harga + ","
                + "\"stock\":" + effectiveStock + ","
                + "\"stok\":" + stok + ","
                + "\"stok_minimum\":" + stokMinimum + ","
                + "\"unit\":" + JsonUtil.quote(satuan) + ","
                + "\"satuan\":" + JsonUtil.quote(satuan) + ","
                + "\"cat\":" + JsonUtil.quote(kategori) + ","
                + "\"kategori\":" + JsonUtil.quote(kategori) + ","
                + "\"gambar\":" + JsonUtil.quote(gambar != null ? gambar : "") + ","
                + "\"img\":" + JsonUtil.quote(getImageUrl(contextPath)) + ","
                + "\"resolved_img\":" + JsonUtil.quote(getImageUrl(contextPath))
                + "}";
    }

    public int getStoreId() {
        return storeId;
    }

    public void setStoreId(int storeId) {
        this.storeId = storeId;
    }

    public String getSku() {
        return sku;
    }

    public void setSku(String sku) {
        this.sku = sku;
    }

    public String getKategori() {
        return kategori;
    }

    public void setKategori(String kategori) {
        this.kategori = kategori;
    }

    public String getSatuan() {
        return satuan;
    }

    public void setSatuan(String satuan) {
        this.satuan = satuan;
    }

    public int getHarga() {
        return harga;
    }

    public void setHarga(int harga) {
        this.harga = harga;
    }

    public int getStok() {
        return stok;
    }

    public void setStok(int stok) {
        this.stok = stok;
    }

    public int getStokMinimum() {
        return stokMinimum;
    }

    public void setStokMinimum(int stokMinimum) {
        this.stokMinimum = stokMinimum;
    }

    public String getGambar() {
        return gambar;
    }

    public void setGambar(String gambar) {
        this.gambar = gambar;
    }

    public boolean isAktif() {
        return aktif;
    }

    public void setAktif(boolean aktif) {
        this.aktif = aktif;
    }

    public double getRatingProduk() {
        return ratingProduk;
    }

    public void setRatingProduk(double ratingProduk) {
        this.ratingProduk = Math.round(ratingProduk * 10.0) / 10.0;
    }

    public int getJumlahUlasanProduk() {
        return jumlahUlasanProduk;
    }

    public void setJumlahUlasanProduk(int jumlahUlasanProduk) {
        this.jumlahUlasanProduk = jumlahUlasanProduk;
    }

    public Store getStore() {
        return store;
    }

    public void setStore(Store store) {
        this.store = store;
    }
}
