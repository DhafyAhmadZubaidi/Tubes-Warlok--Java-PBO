package exception;

/**
 * Exception khusus untuk kesalahan validasi input form dan aturan bisnis entitas.
 */
public class ValidasiException extends WarlokException {

    public ValidasiException(String message) {
        super("WLK-VAL", message);
    }
}
