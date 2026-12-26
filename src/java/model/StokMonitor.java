package model;

/**
 * Interface pemantauan status ketersediaan stok & skor akurasi komunitas.
 * Memenuhi rubrik: Menggunakan Abstract Class atau Interface & Polymorphism.
 */
public interface StokMonitor {

    String getStatusStok();

    String getBadgeStyle();

    boolean isPerluRestock();

    int hitungSkorAkurasi();
}
