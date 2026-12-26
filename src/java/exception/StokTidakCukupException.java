package exception;

/**
 * Exception khusus saat stok produk warung tidak mencukupi atau warung sedang tutup.
 */
public class StokTidakCukupException extends WarlokException {

    public StokTidakCukupException(String message) {
        super("WLK-STK", message);
    }
}
