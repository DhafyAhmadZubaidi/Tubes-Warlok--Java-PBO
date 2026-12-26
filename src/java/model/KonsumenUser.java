package model;

import java.util.ArrayList;
import java.util.List;

/**
 * Subclass KonsumenUser: Mahasiswa/pembeli yang memiliki agregasi keranjang reservasi.
 * Memenuhi rubrik: Inheritance, Polymorphism, Aggregation, & Collection.
 */
public class KonsumenUser extends User {

    // Aggregation + Collection: Konsumen memiliki kumpulan CartItem
    private List<CartItem> keranjang = new ArrayList<>();

    public KonsumenUser() {
        super();
        setRole("konsumen");
    }

    public KonsumenUser(int id, String nama, String username, String email, String statusVerifikasi) {
        super(id, nama, username, email, "konsumen", statusVerifikasi);
    }

    @Override
    public String getDashboardPath() {
        return "/konsumen/dashboard";
    }

    @Override
    public String getRoleLabel() {
        return "KONSUMEN / MAHASISWA";
    }

    @Override
    public String getDisplayGreeting() {
        return "Halo, " + (nama != null ? nama : "Konsumen");
    }

    @Override
    public String getDisplaySubtitle() {
        return "Pilih warung lokal di sekitar kamu, belanja kebutuhan harian, dan reservasi ambil di tempat";
    }

    public List<CartItem> getKeranjang() {
        return keranjang;
    }

    public void setKeranjang(List<CartItem> keranjang) {
        this.keranjang = (keranjang != null) ? keranjang : new ArrayList<>();
    }

    public int hitungTotalKuantitasKeranjang() {
        int total = 0;
        for (CartItem item : keranjang) {
            total += item.getJumlah();
        }
        return total;
    }
}
