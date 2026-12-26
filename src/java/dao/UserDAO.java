package dao;

import config.JDBC;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Store;
import model.User;
import model.UserFactory;

/**
 * Data Access Object untuk tabel users pada database PBO_warlok.
 * Menghasilkan objek subclass User secara polimorfik (AdminUser, MerchantUser, KonsumenUser).
 */
public class UserDAO implements CrudRepository<User> {

    private static final String SELECT_WITH_STORE
            = "SELECT u.*, s.id AS s_id, s.nama_toko, s.alamat_koordinat, s.latitude, s.longitude, "
            + "s.nomor_legalitas, s.jarak_meter, s.sudut_peta, s.is_buka, s.jam_buka, s.jam_tutup, "
            + "s.hari_operasional, s.target_bulanan "
            + "FROM users u LEFT JOIN stores s ON s.user_id = u.id ";

    public static User mapRow(ResultSet rs, boolean includeStore) throws SQLException {
        String role = rs.getString("role");
        User u = UserFactory.createByRole(role);
        u.setId(rs.getInt("id"));
        u.setNama(rs.getString("name"));
        u.setUsername(rs.getString("username"));
        u.setEmail(rs.getString("email"));
        u.setPassword(rs.getString("password"));
        u.setRole(role);
        u.setStatusVerifikasi(rs.getString("status_verifikasi"));
        u.setAlamat(rs.getString("alamat"));
        u.setNoIdentitas(rs.getString("no_identitas"));
        u.setFotoProfil(rs.getString("foto_profil"));
        u.setCatatanVerifikasi(rs.getString("catatan_verifikasi"));
        u.setStatusLogin(rs.getString("status_login"));
        u.setCreatedAt(rs.getTimestamp("created_at"));
        u.setUpdatedAt(rs.getTimestamp("updated_at"));

        if (includeStore) {
            int storeId = rs.getInt("s_id");
            if (!rs.wasNull() && storeId > 0) {
                Store st = new Store(storeId, u.getId(), rs.getString("nama_toko"), rs.getString("alamat_koordinat"));
                st.setLatitude(rs.getDouble("latitude"));
                st.setLongitude(rs.getDouble("longitude"));
                st.setNomorLegalitas(rs.getString("nomor_legalitas"));
                st.setJarakMeter(rs.getInt("jarak_meter"));
                st.setSudutPeta(rs.getInt("sudut_peta"));
                st.setBuka(rs.getInt("is_buka") == 1);
                st.setJamBuka(rs.getString("jam_buka"));
                st.setJamTutup(rs.getString("jam_tutup"));
                st.setHariOperasional(rs.getString("hari_operasional"));
                st.setTargetBulanan(rs.getLong("target_bulanan"));
                st.setPemilik(u);
                u.setStore(st);
            }
        }
        return u;
    }

    @Override
    public User findById(int id) {
        String sql = SELECT_WITH_STORE + "WHERE u.id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs, true);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public User findByUsernameOrEmail(String loginInput) {
        if (loginInput == null || loginInput.trim().isEmpty()) {
            return null;
        }
        String clean = loginInput.trim().toLowerCase();
        String sql = SELECT_WITH_STORE + "WHERE LOWER(u.username) = ? OR LOWER(u.email) = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, clean);
            ps.setString(2, clean);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs, true);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean isUsernameTaken(String username, int excludeUserId) {
        String sql = "SELECT COUNT(*) FROM users WHERE LOWER(username) = LOWER(?) AND id <> ?";
        return JDBC.executeScalarInt(sql, username, excludeUserId) > 0;
    }

    public boolean isEmailTaken(String email, int excludeUserId) {
        String sql = "SELECT COUNT(*) FROM users WHERE LOWER(email) = LOWER(?) AND id <> ?";
        return JDBC.executeScalarInt(sql, email, excludeUserId) > 0;
    }

    @Override
    public List<User> findAll() {
        return findFilteredUsers("all", "all");
    }

    public List<User> findFilteredUsers(String filterRole, String filterStatus) {
        List<User> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(SELECT_WITH_STORE);
        sql.append("WHERE u.role IN ('merchant', 'konsumen') ");

        List<String> params = new ArrayList<>();
        if ("merchant".equalsIgnoreCase(filterRole) || "konsumen".equalsIgnoreCase(filterRole)) {
            sql.append("AND u.role = ? ");
            params.add(filterRole.toLowerCase());
        }
        if ("approved".equalsIgnoreCase(filterStatus) || "rejected".equalsIgnoreCase(filterStatus)) {
            sql.append("AND u.status_verifikasi = ? ");
            params.add(filterStatus.toLowerCase());
        }
        sql.append("ORDER BY u.id DESC");

        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setString(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs, true));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<User> findLatestNonAdminUsers(int limit) {
        List<User> list = new ArrayList<>();
        String sql = SELECT_WITH_STORE + "WHERE u.role IN ('merchant', 'konsumen') ORDER BY u.id DESC LIMIT ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs, true));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int insert(User u) throws SQLException {
        String sql = "INSERT INTO users (name, username, email, password, role, status_verifikasi, alamat, no_identitas, foto_profil, status_login) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 'Online')";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, u.getNama());
            ps.setString(2, u.getUsername());
            ps.setString(3, u.getEmail());
            ps.setString(4, u.getPassword());
            ps.setString(5, u.getRole());
            ps.setString(6, u.getStatusVerifikasi() != null ? u.getStatusVerifikasi() : "approved");
            ps.setString(7, u.getAlamat());
            ps.setString(8, u.getNoIdentitas());
            ps.setString(9, u.getFotoProfil());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int generatedId = keys.getInt(1);
                    u.setId(generatedId);
                    return generatedId;
                }
            }
        }
        return 0;
    }

    @Override
    public boolean update(User u) throws SQLException {
        return updateProfile(u, false);
    }

    public boolean updateProfile(User u, boolean updatePassword) throws SQLException {
        String sql = updatePassword
                ? "UPDATE users SET name=?, email=?, role=?, alamat=?, no_identitas=?, foto_profil=?, status_verifikasi='approved', password=? WHERE id=?"
                : "UPDATE users SET name=?, email=?, role=?, alamat=?, no_identitas=?, foto_profil=?, status_verifikasi='approved' WHERE id=?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, u.getNama());
            ps.setString(2, u.getEmail());
            ps.setString(3, u.getRole());
            ps.setString(4, u.getAlamat());
            ps.setString(5, u.getNoIdentitas());
            ps.setString(6, u.getFotoProfil());
            if (updatePassword) {
                ps.setString(7, u.getPassword());
                ps.setInt(8, u.getId());
            } else {
                ps.setInt(7, u.getId());
            }
            return ps.executeUpdate() > 0;
        }
    }

    public void updateRole(int userId, String newRole) throws SQLException {
        String sql = "UPDATE users SET role = ?, status_verifikasi = 'approved' WHERE id = ? AND role <> 'admin'";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, newRole);
            ps.setInt(2, userId);
            ps.executeUpdate();
        }
    }

    public void updateVerificationStatus(int userId, String status, String catatan) throws SQLException {
        String sql = "UPDATE users SET status_verifikasi = ?, catatan_verifikasi = ? WHERE id = ? AND role <> 'admin'";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setString(2, catatan);
            ps.setInt(3, userId);
            ps.executeUpdate();
        }
    }

    public void updateLoginState(int userId, boolean online) {
        String sql = online
                ? "UPDATE users SET status_login = 'Online', last_login = NOW() WHERE id = ?"
                : "UPDATE users SET status_login = 'Offline' WHERE id = ?";
        try (JDBC db = new JDBC();
             Connection con = db.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.executeUpdate();
        } catch (SQLException ignored) {
        }
    }

    public Map<String, Integer> getUserStats() {
        Map<String, Integer> stats = new HashMap<>();
        stats.put("total_user", JDBC.executeScalarInt("SELECT COUNT(*) FROM users WHERE role IN ('merchant','konsumen')"));
        stats.put("total_akun", stats.get("total_user"));
        stats.put("approved_merchant", JDBC.executeScalarInt("SELECT COUNT(*) FROM users WHERE role='merchant' AND status_verifikasi='approved'"));
        stats.put("approved_konsumen", JDBC.executeScalarInt("SELECT COUNT(*) FROM users WHERE role='konsumen' AND status_verifikasi='approved'"));
        stats.put("rejected_total", JDBC.executeScalarInt("SELECT COUNT(*) FROM users WHERE role IN ('merchant','konsumen') AND status_verifikasi='rejected'"));
        stats.put("nonaktif_total", stats.get("rejected_total"));
        return stats;
    }

    @Override
    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM users WHERE id = ? AND role <> 'admin'";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
