package controller;

import exception.WarlokException;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.User;

/**
 * Controller Servlet Autentikasi (Login, Registrasi Multi-Role, & Logout).
 * Menggunakan Dynamic Polymorphism user.getDashboardPath() saat pengalihan halaman setelah login.
 */
@WebServlet(name = "AuthServlet", urlPatterns = {"/auth", "/login", "/register", "/logout"})
public class AuthServlet extends BaseWarlokServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String servletPath = request.getServletPath();
        String action = request.getParameter("action");

        if ("/logout".equals(servletPath) || "logout".equalsIgnoreCase(action)) {
            performLogout(request, response);
            return;
        }

        User loggedUser = getLoggedUser(request);
        if (loggedUser != null && loggedUser.isApproved()) {
            // Polymorphic dispatch ke dashboard sesuai subclass User
            response.sendRedirect(request.getContextPath() + loggedUser.getDashboardPath());
            return;
        }

        pullFlashToRequest(request);

        if ("/register".equals(servletPath) || "register".equalsIgnoreCase(action)) {
            forwardView(request, response, "auth/register.jsp", "register");
        } else {
            forwardView(request, response, "auth/login.jsp", "login");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String servletPath = request.getServletPath();
        String action = request.getParameter("action");

        if ("/logout".equals(servletPath) || "logout".equalsIgnoreCase(action)) {
            performLogout(request, response);
            return;
        }

        if ("/register".equals(servletPath) || "register".equalsIgnoreCase(action)) {
            handleRegister(request, response);
        } else {
            handleLogin(request, response);
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String username = request.getParameter("username");
        String password = request.getParameter("password");

        try {
            User user = service.authenticate(username, password);
            HttpSession oldSession = request.getSession(false);
            if (oldSession != null) {
                oldSession.invalidate();
            }
            HttpSession session = request.getSession(true);
            session.setAttribute("loggedUser", user);
            setFlashSuccess(session, "Selamat datang kembali, " + user.getNama() + ".");
            response.sendRedirect(request.getContextPath() + user.getDashboardPath());
        } catch (WarlokException e) {
            request.setAttribute("flashError", e.getMessage());
            request.setAttribute("oldUsername", username);
            forwardView(request, response, "auth/login.jsp", "login");
        } catch (Exception e) {
            request.setAttribute("flashError", "Terjadi kesalahan sistem: " + e.getMessage());
            request.setAttribute("oldUsername", username);
            forwardView(request, response, "auth/login.jsp", "login");
        }
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String role = request.getParameter("role");
        String name = request.getParameter("name");
        String username = request.getParameter("username");
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        String passwordConfirm = request.getParameter("password_confirmation");
        String alamat = request.getParameter("alamat");
        String noIdentitas = request.getParameter("no_identitas");
        String namaToko = request.getParameter("nama_toko");
        String jamBuka = request.getParameter("jam_buka");
        String jamTutup = request.getParameter("jam_tutup");
        String hariOperasional = request.getParameter("hari_operasional");
        String latRaw = request.getParameter("latitude");
        String lngRaw = request.getParameter("longitude");
        String coordsConfirmed = request.getParameter("coords_confirmed");

        Double customLat = null;
        Double customLng = null;
        if ("1".equals(coordsConfirmed) && latRaw != null && lngRaw != null) {
            try {
                customLat = Double.parseDouble(latRaw.trim());
                customLng = Double.parseDouble(lngRaw.trim());
            } catch (NumberFormatException ignored) {
                customLat = null;
                customLng = null;
            }
        }

        try {
            User created = service.registerNewAccount(
                    role, name, username, email, password, passwordConfirm,
                    alamat, noIdentitas, namaToko, jamBuka, jamTutup,
                    hariOperasional, customLat, customLng
            );

            HttpSession session = request.getSession(true);
            session.setAttribute("loggedUser", created);
            setFlashSuccess(session, "Registrasi berhasil dan akun Anda langsung aktif.");
            response.sendRedirect(request.getContextPath() + created.getDashboardPath());
        } catch (WarlokException e) {
            preserveRegisterForm(request, role, name, username, email, alamat, noIdentitas,
                    namaToko, jamBuka, jamTutup, hariOperasional, latRaw, lngRaw, coordsConfirmed);
            request.setAttribute("flashError", e.getMessage());
            forwardView(request, response, "auth/register.jsp", "register");
        } catch (Exception e) {
            preserveRegisterForm(request, role, name, username, email, alamat, noIdentitas,
                    namaToko, jamBuka, jamTutup, hariOperasional, latRaw, lngRaw, coordsConfirmed);
            request.setAttribute("flashError", "Gagal memproses pendaftaran: " + e.getMessage());
            forwardView(request, response, "auth/register.jsp", "register");
        }
    }

    private void preserveRegisterForm(HttpServletRequest req, String role, String name, String username,
                                      String email, String alamat, String noIdentitas,
                                      String namaToko, String jamBuka, String jamTutup,
                                      String hariOperasional, String latRaw, String lngRaw, String coordsConfirmed) {
        req.setAttribute("oldRole", role);
        req.setAttribute("oldName", name);
        req.setAttribute("oldUsername", username);
        req.setAttribute("oldEmail", email);
        req.setAttribute("oldAlamat", alamat);
        req.setAttribute("oldNoIdentitas", noIdentitas);
        req.setAttribute("oldNamaToko", namaToko);
        req.setAttribute("oldJamBuka", jamBuka);
        req.setAttribute("oldJamTutup", jamTutup);
        req.setAttribute("oldHariOperasional", hariOperasional);
        req.setAttribute("oldLatitude", latRaw);
        req.setAttribute("oldLongitude", lngRaw);
        req.setAttribute("oldCoordsConfirmed", coordsConfirmed);
    }

    private void performLogout(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(false);
        if (session != null) {
            User logged = (User) session.getAttribute("loggedUser");
            if (logged != null) {
                service.getUserDAO().updateLoginState(logged.getId(), false);
            }
            session.invalidate();
        }
        HttpSession freshSession = request.getSession(true);
        setFlashSuccess(freshSession, "Anda telah berhasil keluar dari sistem WarLok.");
        response.sendRedirect(request.getContextPath() + "/login");
    }
}
