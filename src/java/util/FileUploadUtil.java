package util;

import exception.ValidasiException;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.StandardCopyOption;
import java.util.Arrays;
import java.util.HashSet;
import java.util.Set;
import java.util.UUID;
import javax.servlet.ServletContext;
import javax.servlet.http.Part;

/**
 * Utility Static untuk menyimpan upload file gambar (foto produk & foto profil user)
 * menggunakan Servlet 3.1 Multipart Part tanpa library eksternal.
 */
public final class FileUploadUtil {

    private static final Set<String> ALLOWED_EXT = new HashSet<>(
            Arrays.asList("jpg", "jpeg", "png", "webp")
    );

    private FileUploadUtil() {
    }

    public static String saveUploadedImage(Part filePart, ServletContext context, String subFolder, String prefix)
            throws ValidasiException, IOException {
        if (filePart == null || filePart.getSize() <= 0) {
            return null;
        }
        String submittedName = extractFileName(filePart);
        if (submittedName == null || submittedName.trim().isEmpty()) {
            return null;
        }

        String ext = "";
        int dotIdx = submittedName.lastIndexOf('.');
        if (dotIdx >= 0 && dotIdx < submittedName.length() - 1) {
            ext = submittedName.substring(dotIdx + 1).toLowerCase();
        }
        if (!ALLOWED_EXT.contains(ext)) {
            throw new ValidasiException("Format file gambar harus berupa JPG, JPEG, PNG, atau WEBP.");
        }

        String generatedName = prefix + "_" + System.currentTimeMillis() + "_"
                + UUID.randomUUID().toString().substring(0, 5) + "." + ext;

        String realUploadsDir = context.getRealPath("/uploads/" + subFolder);
        if (realUploadsDir == null) {
            realUploadsDir = System.getProperty("java.io.tmpdir") + File.separator + "warlok_uploads" + File.separator + subFolder;
        }

        File targetDir = new File(realUploadsDir);
        if (!targetDir.exists()) {
            targetDir.mkdirs();
        }

        File targetFile = new File(targetDir, generatedName);
        try (InputStream in = filePart.getInputStream()) {
            Files.copy(in, targetFile.toPath(), StandardCopyOption.REPLACE_EXISTING);
        }

        return "uploads/" + subFolder + "/" + generatedName;
    }

    private static String extractFileName(Part part) {
        String contentDisp = part.getHeader("content-disposition");
        if (contentDisp == null) {
            return null;
        }
        for (String token : contentDisp.split(";")) {
            String trimmed = token.trim();
            if (trimmed.startsWith("filename")) {
                int eq = trimmed.indexOf('=');
                if (eq >= 0) {
                    String name = trimmed.substring(eq + 1).trim().replace("\"", "");
                    int slash = Math.max(name.lastIndexOf('/'), name.lastIndexOf('\\'));
                    return slash >= 0 ? name.substring(slash + 1) : name;
                }
            }
        }
        return null;
    }
}
