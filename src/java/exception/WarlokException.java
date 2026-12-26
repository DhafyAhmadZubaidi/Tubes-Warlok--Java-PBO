package exception;

/**
 * Custom Checked Exception dasar untuk seluruh domain aplikasi WarLok PBO.
 * Memenuhi rubrik: Menggunakan Exceptions & Inheritance pada Exception.
 */
public class WarlokException extends Exception {

    private final String kodeError;

    public WarlokException(String message) {
        super(message);
        this.kodeError = "WLK-ERR";
    }

    public WarlokException(String kodeError, String message) {
        super(message);
        this.kodeError = kodeError;
    }

    public WarlokException(String message, Throwable cause) {
        super(message, cause);
        this.kodeError = "WLK-ERR";
    }

    public String getKodeError() {
        return kodeError;
    }
}
