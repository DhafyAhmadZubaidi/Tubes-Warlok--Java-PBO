package controller;

import exception.ValidasiException;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.List;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import model.JsonSerializable;
import model.User;
import service.WarlokService;
import util.JsonUtil;

/**
 * Abstract Base Controller Servlet yang menyediakan utilitas autentikasi session,
 * flash notification message, validasi role, dan helper JSON/JSP view forwarding.
 */
public abstract class BaseWarlokServlet extends HttpServlet {

    protected final WarlokService service = new WarlokService();

    protected User getLoggedUser(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) {
            return null;
        }
        return (User) session.getAttribute("loggedUser");
    }

    protected User requireRole(HttpServletRequest request, HttpServletResponse response, String expectedRole)
            throws IOException, ServletException {
        request.setCharacterEncoding("UTF-8");
        User user = getLoggedUser(request);
        if (user == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return null;
        }

        // Segarkan data user dari DB agar perubahan role/status selalu sinkron
        User fresh = service.refreshSessionUser(user.getId());
        if (fresh == null || "rejected".equalsIgnoreCase(fresh.getStatusVerifikasi())) {
            request.getSession().invalidate();
            HttpSession newSession = request.getSession(true);
            setFlashError(newSession, "Sesi berakhir atau akun Anda sedang dinonaktifkan oleh Administrator.");
            response.sendRedirect(request.getContextPath() + "/login");
            return null;
        }

        request.getSession().setAttribute("loggedUser", fresh);

        if (!expectedRole.equalsIgnoreCase(fresh.getRole())) {
            // Arahkan secara polimorfik ke dashboard sesuai role aktifnya
            response.sendRedirect(request.getContextPath() + fresh.getDashboardPath());
            return null;
        }

        if (fresh.isKonsumen()) {
            int navCartQty = service.getCartDAO().sumQuantityByUser(fresh.getId());
            request.setAttribute("navCartQty", navCartQty);
        } else {
            request.setAttribute("navCartQty", 0);
        }

        pullFlashToRequest(request);
        return fresh;
    }

    protected void pullFlashToRequest(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) {
            Object succ = session.getAttribute("flashSuccess");
            if (succ != null) {
                request.setAttribute("flashSuccess", succ.toString());
                session.removeAttribute("flashSuccess");
            }
            Object err = session.getAttribute("flashError");
            if (err != null) {
                request.setAttribute("flashError", err.toString());
                session.removeAttribute("flashError");
            }
        }
    }

    protected void setFlashSuccess(HttpSession session, String msg) {
        if (session != null && msg != null) {
            session.setAttribute("flashSuccess", msg);
        }
    }

    protected void setFlashError(HttpSession session, String msg) {
        if (session != null && msg != null) {
            session.setAttribute("flashError", msg);
        }
    }

    protected void forwardView(HttpServletRequest request, HttpServletResponse response, String viewRelativePath, String activeMenu)
            throws ServletException, IOException {
        request.setAttribute("activeMenu", activeMenu);
        request.getRequestDispatcher("/WEB-INF/views/" + viewRelativePath).forward(request, response);
    }

    protected boolean isMultipart(HttpServletRequest request) {
        String ct = request.getContentType();
        return ct != null && ct.toLowerCase().startsWith("multipart/");
    }

    protected boolean wantsJson(HttpServletRequest request) {
        String accept = request.getHeader("Accept");
        String ct = request.getContentType();
        return (accept != null && accept.contains("application/json"))
                || (ct != null && ct.contains("application/json"));
    }

    protected void sendJson(HttpServletResponse response, int statusCode, String rawJson) throws IOException {
        response.setStatus(statusCode);
        response.setContentType("application/json;charset=UTF-8");
        response.setCharacterEncoding("UTF-8");
        try (PrintWriter out = response.getWriter()) {
            out.print(rawJson);
        }
    }

    protected String toJsonArray(List<? extends JsonSerializable> items, String contextPath) {
        StringBuilder sb = new StringBuilder("[");
        if (items != null) {
            for (int i = 0; i < items.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }
                sb.append(items.get(i).toJson(contextPath));
            }
        }
        sb.append("]");
        return sb.toString();
    }

    protected String serializeTrendSeries(List<Map<String, Object>> series) {
        StringBuilder sb = new StringBuilder("[");
        if (series != null) {
            for (int i = 0; i < series.size(); i++) {
                if (i > 0) {
                    sb.append(",");
                }
                Map<String, Object> pt = series.get(i);
                sb.append("{")
                        .append("\"label\":").append(JsonUtil.quote(String.valueOf(pt.get("label")))).append(",")
                        .append("\"dateLabel\":").append(JsonUtil.quote(String.valueOf(pt.get("dateLabel")))).append(",")
                        .append("\"orders\":").append(pt.get("orders")).append(",")
                        .append("\"revenue\":").append(pt.get("revenue"))
                        .append("}");
            }
        }
        sb.append("]");
        return sb.toString();
    }

    protected String getSubPath(HttpServletRequest request) {
        String pi = request.getPathInfo();
        if (pi == null || pi.isEmpty() || "/".equals(pi)) {
            return "";
        }
        return pi;
    }

    protected int parseIntRequired(String raw, String fieldLabel) throws ValidasiException {
        if (raw == null || raw.trim().isEmpty()) {
            throw new ValidasiException(fieldLabel + " wajib diisi.");
        }
        try {
            return Integer.parseInt(raw.trim());
        } catch (NumberFormatException e) {
            throw new ValidasiException(fieldLabel + " harus berupa angka bulat yang valid.");
        }
    }

    protected int parseIntOrDefault(String raw, int fallback) {
        if (raw == null || raw.trim().isEmpty()) {
            return fallback;
        }
        try {
            return Integer.parseInt(raw.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    protected double parseDoubleOrDefault(String raw, double fallback) {
        if (raw == null || raw.trim().isEmpty()) {
            return fallback;
        }
        try {
            return Double.parseDouble(raw.trim());
        } catch (NumberFormatException e) {
            return fallback;
        }
    }

    protected void redirectBackOr(HttpServletRequest request, HttpServletResponse response, String fallbackPath)
            throws IOException {
        String referer = request.getHeader("Referer");
        if (referer != null && referer.contains(request.getContextPath())) {
            response.sendRedirect(referer);
        } else {
            response.sendRedirect(request.getContextPath() + fallbackPath);
        }
    }
}
