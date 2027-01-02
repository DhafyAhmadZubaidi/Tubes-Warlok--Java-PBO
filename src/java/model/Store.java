package model;

import exception.ValidasiException;
import exception.WarlokException;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import util.JsonUtil;

/**
 * Kelas Store merepresentasikan Toko/Warung Lokal sekitar kampus.
 * Menerapkan:
 * - Inheritance: extends BaseEntity
 * - Interface: implements JsonSerializable
 * - Composition: memiliki JamOperasional & KoordinatPeta (diciptakan di dalam Store)
 * - Aggregation + Collection: daftarProduk (List<Produk>) & daftarUlasan (List<Ulasan>)
 * - Association: pemilik (User)
 * - Polymorphism: Overriding BaseEntity/JsonSerializable & Overloading hitungJarakMeter
 */
public class Store extends BaseEntity implements JsonSerializable {

    private int userId;
    private String alamatKoordinat;
    private String nomorLegalitas;
    private int jarakMeter;
    private long targetBulanan;

    // Composition (Strong Has-A): objek bagian diciptakan bersama objek Store
    private final JamOperasional jamOperasional;
    private final KoordinatPeta koordinatPeta;

    // Association: pemilik toko
    private User pemilik;

    // Aggregation + Collection (Weak Has-A)
    private List<Produk> daftarProduk = new ArrayList<>();
    private List<Ulasan> daftarUlasan = new ArrayList<>();

    public Store() {
        super();
        this.jamOperasional = new JamOperasional();
        this.koordinatPeta = new KoordinatPeta();
        this.jarakMeter = 250;
        this.targetBulanan = 20000000L;
    }

    public Store(int id, int userId, String namaToko, String alamatKoordinat) {
        super(id, namaToko);
        this.userId = userId;
        this.alamatKoordinat = alamatKoordinat;
        this.jamOperasional = new JamOperasional();
        this.koordinatPeta = new KoordinatPeta();
        this.jarakMeter = 250;
        this.targetBulanan = 20000000L;
    }

    // Method Overloading 1: Hitung jarak ke titik pusat kampus
    public int hitungJarakMeter() {
        this.jarakMeter = koordinatPeta.hitungJarakKeKampus();
        return this.jarakMeter;
    }

    // Method Overloading 2: Hitung jarak ke titik koordinat GPS device konsumen
    public int hitungJarakMeter(double latKonsumen, double lngKonsumen) {
        return koordinatPeta.hitungJarakDari(latKonsumen, lngKonsumen);
    }

    // Hitung dan perbarui jarak warung langsung dari lokasi GPS device user di backend
    public int perbaruiJarakDariDevice(double latDevice, double lngDevice) {
        this.jarakMeter = koordinatPeta.hitungJarakDari(latDevice, lngDevice);
        return this.jarakMeter;
    }

    public boolean isOperatingNow() {
        return jamOperasional.isOperatingNow();
    }

    public String getJamKerjaLabel() {
        return jamOperasional.getJamKerjaLabel();
    }

    public double getAverageRating() {
        if (daftarUlasan == null || daftarUlasan.isEmpty()) {
            return 0.0;
        }
        int sum = 0;
        for (Ulasan u : daftarUlasan) {
            sum += u.getRatingToko();
        }
        double avg = (double) sum / daftarUlasan.size();
        return Math.round(avg * 10.0) / 10.0;
    }

    public double getAverageProductRating() {
        if (daftarUlasan == null || daftarUlasan.isEmpty()) {
            return 0.0;
        }
        int sum = 0;
        int count = 0;
        for (Ulasan u : daftarUlasan) {
            if (u.hasRatingProduk()) {
                sum += u.getRatingProduk();
                count++;
            }
        }
        if (count == 0) {
            return 0.0;
        }
        double avg = (double) sum / count;
        return Math.round(avg * 10.0) / 10.0;
    }

    public int countReadyProducts() {
        int count = 0;
        for (Produk p : daftarProduk) {
            if (p.isAktif() && p.getStok() > 0) {
                count++;
            }
        }
        return count;
    }

    @Override
    public void validasi() throws WarlokException {
        if (nama == null || nama.trim().isEmpty()) {
            throw new ValidasiException("Nama toko / warung tidak boleh kosong.");
        }
        if (alamatKoordinat == null || alamatKoordinat.trim().isEmpty()) {
            throw new ValidasiException("Alamat lengkap warung tidak boleh kosong.");
        }
        if (koordinatPeta.getLatitude() < -90.0 || koordinatPeta.getLatitude() > 90.0
                || koordinatPeta.getLongitude() < -180.0 || koordinatPeta.getLongitude() > 180.0) {
            throw new ValidasiException("Titik koordinat latitude/longitude peta tidak valid.");
        }
    }

    @Override
    public String getRingkasan() {
        return "Toko: " + nama + " (" + daftarProduk.size() + " produk, " + getJamKerjaLabel() + ")";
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
                + "\"address\":" + JsonUtil.quote(alamatKoordinat) + ","
                + "\"lat\":" + String.format(Locale.US, "%.7f", koordinatPeta.getLatitude()) + ","
                + "\"lng\":" + String.format(Locale.US, "%.7f", koordinatPeta.getLongitude()) + ","
                + "\"dist\":" + jarakMeter + ","
                + "\"open\":" + (isOperatingNow() ? 1 : 0) + ","
                + "\"is_manual_open\":" + (jamOperasional.isBukaManual() ? 1 : 0) + ","
                + "\"jam_buka\":" + JsonUtil.quote(jamOperasional.getJamBuka()) + ","
                + "\"jam_tutup\":" + JsonUtil.quote(jamOperasional.getJamTutup()) + ","
                + "\"jam_kerja\":" + JsonUtil.quote(getJamKerjaLabel()) + ","
                + "\"hari_operasional\":" + JsonUtil.quote(jamOperasional.getHariOperasional()) + ","
                + "\"rate\":" + String.format(Locale.US, "%.1f", getAverageRating()) + ","
                + "\"product_rate\":" + String.format(Locale.US, "%.1f", getAverageProductRating()) + ","
                + "\"review_count\":" + daftarUlasan.size() + ","
                + "\"total_products\":" + daftarProduk.size() + ","
                + "\"ready_products\":" + countReadyProducts()
                + "}";
    }

    // Delegated getters/setters untuk atribut Composition
    public JamOperasional getJamOperasional() {
        return jamOperasional;
    }

    public KoordinatPeta getKoordinatPeta() {
        return koordinatPeta;
    }

    public double getLatitude() {
        return koordinatPeta.getLatitude();
    }

    public void setLatitude(double latitude) {
        koordinatPeta.setLatitude(latitude);
    }

    public double getLongitude() {
        return koordinatPeta.getLongitude();
    }

    public void setLongitude(double longitude) {
        koordinatPeta.setLongitude(longitude);
    }

    public int getSudutPeta() {
        return koordinatPeta.getSudutPeta();
    }

    public void setSudutPeta(int sudutPeta) {
        koordinatPeta.setSudutPeta(sudutPeta);
    }

    public boolean isBuka() {
        return jamOperasional.isBukaManual();
    }

    public void setBuka(boolean buka) {
        jamOperasional.setBukaManual(buka);
    }

    public String getJamBuka() {
        return jamOperasional.getJamBuka();
    }

    public void setJamBuka(String jamBuka) {
        jamOperasional.setJamBuka(jamBuka);
    }

    public String getJamTutup() {
        return jamOperasional.getJamTutup();
    }

    public void setJamTutup(String jamTutup) {
        jamOperasional.setJamTutup(jamTutup);
    }

    public String getHariOperasional() {
        return jamOperasional.getHariOperasional();
    }

    public void setHariOperasional(String hariOperasional) {
        jamOperasional.setHariOperasional(hariOperasional);
    }

    // Standard getters & setters
    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getAlamatKoordinat() {
        return alamatKoordinat;
    }

    public void setAlamatKoordinat(String alamatKoordinat) {
        this.alamatKoordinat = alamatKoordinat;
    }

    public String getNomorLegalitas() {
        return nomorLegalitas;
    }

    public void setNomorLegalitas(String nomorLegalitas) {
        this.nomorLegalitas = nomorLegalitas;
    }

    public int getJarakMeter() {
        return jarakMeter;
    }

    public void setJarakMeter(int jarakMeter) {
        this.jarakMeter = jarakMeter;
    }

    public long getTargetBulanan() {
        return targetBulanan;
    }

    public void setTargetBulanan(long targetBulanan) {
        this.targetBulanan = targetBulanan;
    }

    public User getPemilik() {
        return pemilik;
    }

    public void setPemilik(User pemilik) {
        this.pemilik = pemilik;
    }

    public List<Produk> getDaftarProduk() {
        return daftarProduk;
    }

    public void setDaftarProduk(List<Produk> daftarProduk) {
        this.daftarProduk = (daftarProduk != null) ? daftarProduk : new ArrayList<>();
    }

    public List<Ulasan> getDaftarUlasan() {
        return daftarUlasan;
    }

    public void setDaftarUlasan(List<Ulasan> daftarUlasan) {
        this.daftarUlasan = (daftarUlasan != null) ? daftarUlasan : new ArrayList<>();
    }
}
