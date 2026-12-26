package exception;

/**
 * Exception khusus untuk pembatasan hak akses antar role (Admin, Konsumen, Merchant).
 */
public class AksesDitolakException extends WarlokException {

    public AksesDitolakException(String message) {
        super("WLK-AUTH", message);
    }
}
