package controller;

import exception.ValidasiException;
import exception.WarlokException;
import java.io.IOException;
import java.time.ZoneId;
import java.time.ZonedDateTime;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import model.Store;
import model.Ulasan;
import model.User;
import util.PasswordUtil;

/**
 * Controller Servlet khusus role Administrator (/admin/dashboard & /admin/verifikasi).
 */
@WebServlet(name = "AdminServlet", urlPatterns = {"/admin", "/admin/*"})
public class AdminServlet extends BaseWarlokServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User admin = requireRole(request, response, "admin");
        if (admin == null) {
            return;
        }

        String sub = getSubPath(request);
        if ("".equals(sub)) {
            response.sendRedirect(request.getContextPath() + "/admin/dashboard");
            return;
        }

        if ("/verifikasi".equals(sub)) {
            showVerifikasi(request, response);
        } else if ("/profil".equals(sub)) {
            request.setAttribute("user", admin);
            forwardView(request, response, "admin/profil.jsp", "admin.profil");
        } else {
            showDashboard(request, response);
        }
    }

    private void showDashboard(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        Map<String, Integer> stats = service.getAdminEcosystemStats();
        List<User> penggunaTerbaru = service.getUserDAO().findLatestNonAdminUsers(5);
        List<Ulasan> ulasanLaporan = service.getUlasanDAO().findFiltered(null, 4);
        List<Store> tokoTerdaftar = service.getStoreDAO().findLatestWithOwner(5);

        request.setAttribute("stats", stats);
        request.setAttribute("penggunaTerbaru", penggunaTerbaru);
        request.setAttribute("ulasanLaporan", ulasanLaporan);
        request.setAttribute("tokoTerdaftar", tokoTerdaftar);
        forwardView(request, response, "admin/dashboard.jsp", "admin.dashboard");
    }

    private void showVerifikasi(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String filterRole = request.getParameter("role");
        if (filterRole == null || filterRole.isEmpty()) {
            filterRole = "all";
        }
        String filterStatus = request.getParameter("status");
        if (filterStatus == null || filterStatus.isEmpty()) {
            filterStatus = "all";
        }

        List<User> users = service.getUserDAO().findFilteredUsers(filterRole, filterStatus);
        Map<String, Integer> stats = service.getUserDAO().getUserStats();

        request.setAttribute("users", users);
        request.setAttribute("stats", stats);
        request.setAttribute("filterRole", filterRole);
        request.setAttribute("filterStatus", filterStatus);
        forwardView(request, response, "admin/verifikasi.jsp", "admin.verifikasi");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User admin = requireRole(request, response, "admin");
        if (admin == null) {
            return;
        }

        String sub = getSubPath(request);
        if ("/profil/update".equals(sub)) {
            handleUpdateAdminProfil(request, response, admin);
            return;
        }

        try {
            int targetUserId = parseIntRequired(request.getParameter("user_id"), "ID Pengguna");
            User target = service.getUserDAO().findById(targetUserId);
            if (target == null) {
                throw new ValidasiException("Akun pengguna tidak ditemukan.");
            }
            if (target.isAdmin()) {
                throw new ValidasiException("Peran akun Administrator utama tidak dapat diubah.");
            }

            if ("/users/role".equals(sub)) {
                String newRole = request.getParameter("role");
                String namaToko = request.getParameter("nama_toko");
                if (!"konsumen".equalsIgnoreCase(newRole) && !"merchant".equalsIgnoreCase(newRole)) {
                    throw new ValidasiException("Pilihan role tidak valid.");
                }
                service.getUserDAO().updateRole(target.getId(), newRole.toLowerCase());
                if ("merchant".equalsIgnoreCase(newRole)) {
                    service.getStoreDAO().findOrCreateForUser(target, namaToko, "07:00", "22:00");
                }
                setFlashSuccess(request.getSession(), "Peran akun " + target.getNama()
                        + " berhasil diperbarui menjadi " + newRole.toUpperCase() + ".");

            } else if ("/verifikasi/approve".equals(sub)) {
                String stamp = ZonedDateTime.now(ZoneId.of("Asia/Jakarta"))
                        .format(DateTimeFormatter.ofPattern("dd MMM yyyy HH:mm", new Locale("id", "ID")));
                service.getUserDAO().updateVerificationStatus(target.getId(), "approved",
                        "Diaktifkan oleh Admin pada " + stamp);
                setFlashSuccess(request.getSession(), "Akun " + target.getNama() + " telah diaktifkan.");

            } else if ("/verifikasi/reject".equals(sub)) {
                String catatan = request.getParameter("catatan");
                if (catatan == null || catatan.trim().isEmpty()) {
                    catatan = "Dinonaktifkan sementara oleh Administrator.";
                }
                service.getUserDAO().updateVerificationStatus(target.getId(), "rejected", catatan.trim());
                setFlashSuccess(request.getSession(), "Akun " + target.getNama() + " telah dinonaktifkan.");
            }

        } catch (WarlokException e) {
            setFlashError(request.getSession(), e.getMessage());
        } catch (Exception e) {
            setFlashError(request.getSession(), "Gagal memperbarui data pengguna: " + e.getMessage());
        }

        redirectBackOr(request, response, "/admin/verifikasi");
    }

    private void handleUpdateAdminProfil(HttpServletRequest request, HttpServletResponse response, User admin)
            throws IOException {
        try {
            String name = request.getParameter("name");
            String email = request.getParameter("email");
            String currentPassword = request.getParameter("current_password");
            String passwordBaru = request.getParameter("password_baru");
            String passwordConfirm = request.getParameter("password_baru_confirmation");

            if (name == null || name.trim().isEmpty() || email == null || !email.trim().contains("@")) {
                throw new ValidasiException("Nama dan email Administrator wajib diisi dengan benar.");
            }
            if (service.getUserDAO().isEmailTaken(email.trim(), admin.getId())) {
                throw new ValidasiException("Email '" + email.trim() + "' sudah dipakai oleh akun lain.");
            }

            User freshAdmin = service.getUserDAO().findById(admin.getId());
            if (freshAdmin == null) {
                throw new ValidasiException("Data akun Administrator tidak ditemukan.");
            }

            boolean emailChanged = !email.trim().equalsIgnoreCase(freshAdmin.getEmail());
            boolean gantiPassword = passwordBaru != null && !passwordBaru.trim().isEmpty();

            if (emailChanged || gantiPassword) {
                if (currentPassword == null || currentPassword.isEmpty()
                        || !PasswordUtil.verifyPassword(currentPassword, freshAdmin.getPassword())) {
                    throw new ValidasiException("Password saat ini wajib diisi dengan benar untuk mengganti email atau password.");
                }
            }

            if (gantiPassword) {
                if (passwordBaru.trim().length() < 8) {
                    throw new ValidasiException("Password baru minimal harus 8 karakter.");
                }
                if (passwordConfirm == null || !passwordBaru.equals(passwordConfirm)) {
                    throw new ValidasiException("Konfirmasi password baru tidak cocok.");
                }
                freshAdmin.setPassword(PasswordUtil.hashPassword(passwordBaru.trim()));
            }

            freshAdmin.setNama(name.trim());
            freshAdmin.setEmail(email.trim());
            service.getUserDAO().updateProfile(freshAdmin, gantiPassword);

            User refreshed = service.refreshSessionUser(freshAdmin.getId());
            request.getSession().setAttribute("loggedUser", refreshed);
            setFlashSuccess(request.getSession(), "Profil dan pengaturan keamanan Administrator berhasil diperbarui.");
        } catch (WarlokException e) {
            setFlashError(request.getSession(), e.getMessage());
        } catch (Exception e) {
            setFlashError(request.getSession(), "Gagal menyimpan profil Administrator: " + e.getMessage());
        }
        response.sendRedirect(request.getContextPath() + "/admin/profil");
    }
}
