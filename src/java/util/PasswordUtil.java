package util;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;

/**
 * Utility Static untuk hashing dan verifikasi password menggunakan SHA-256 murni Java
 * tanpa framework eksternal.
 */
public final class PasswordUtil {

    private PasswordUtil() {
    }

    public static String hashPassword(String rawPassword) {
        if (rawPassword == null) {
            return "";
        }
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(rawPassword.getBytes(StandardCharsets.UTF_8));
            StringBuilder sb = new StringBuilder(digest.length * 2);
            for (byte b : digest) {
                sb.append(String.format("%02x", b));
            }
            return sb.toString();
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("Algoritma SHA-256 tidak tersedia.", e);
        }
    }

    public static boolean verifyPassword(String inputPassword, String storedHash) {
        if (inputPassword == null || storedHash == null || storedHash.isEmpty()) {
            return false;
        }
        String hashedInput = hashPassword(inputPassword);
        if (hashedInput.equalsIgnoreCase(storedHash.trim())) {
            return true;
        }
        // Fallback kompatibilitas jika akun dimasukkan manual berupa plain text di phpMyAdmin
        return storedHash.length() != 64 && storedHash.equals(inputPassword);
    }
}
