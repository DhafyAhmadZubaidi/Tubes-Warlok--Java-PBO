package dao;

import config.JDBC;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Store;
import model.Ulasan;
import model.User;
import model.UserFactory;

/**
 * Data Access Object untuk tabel reviews pada database PBO_warlok.
 */
public class UlasanDAO implements CrudRepository<Ulasan> {

    private static final String SELECT_FULL
            = "SELECT r.*, u.name AS u_name, u.username AS u_username, s.nama_toko, s.alamat_koordinat "
            + "FROM reviews r "
            + "LEFT JOIN users u ON u.id = r.user_id "
            + "LEFT JOIN stores s ON s.id = r.store_id ";

    private Ulasan mapRow(ResultSet rs) throws SQLException {
        Ulasan rev = new Ulasan();
        rev.setId(rs.getInt("id"));
        rev.setUserId(rs.getInt("user_id"));
        rev.setStoreId(rs.getInt("store_id"));
        rev.setRating(rs.getInt("rating"));
        rev.setStatusAkurasi(rs.getString("status_akurasi"));
        rev.setKomentar(rs.getString("komentar"));
        rev.setBalasanMerchant(rs.getString("balasan_merchant"));
        rev.setDibalasPada(rs.getTimestamp("dibalas_pada"));
        rev.setCreatedAt(rs.getTimestamp("created_at"));
        rev.setUpdatedAt(rs.getTimestamp("updated_at"));

        User u = UserFactory.createByRole("konsumen");
        u.setId(rev.getUserId());
        u.setNama(rs.getString("u_name"));
        u.setUsername(rs.getString("u_username"));
        rev.setUser(u);

        Store st = new Store(rev.getStoreId(), 0, rs.getString("nama_toko"), rs.getString("alamat_koordinat"));
        rev.setStore(st);
        return rev;
    }

    @Override
    public Ulasan findById(int id) {
        String sql = SELECT_FULL + "WHERE r.id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public List<Ulasan> findAll() {
        return findFiltered(null, 0);
    }

    public List<Ulasan> findFiltered(Integer storeId, int limit) {
        List<Ulasan> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(SELECT_FULL);
        if (storeId != null && storeId > 0) {
            sql.append("WHERE r.store_id = ? ");
        }
        sql.append("ORDER BY r.id DESC");
        if (limit > 0) {
            sql.append(" LIMIT ?");
        }

        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql.toString())) {
            int idx = 1;
            if (storeId != null && storeId > 0) {
                ps.setInt(idx++, storeId);
            }
            if (limit > 0) {
                ps.setInt(idx, limit);
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int insert(Ulasan u) throws SQLException {
        String sql = "INSERT INTO reviews (user_id, store_id, rating, status_akurasi, komentar) VALUES (?, ?, ?, ?, ?)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, u.getUserId());
            ps.setInt(2, u.getStoreId());
            ps.setInt(3, u.getRating());
            ps.setString(4, u.getStatusAkurasi());
            ps.setString(5, u.getKomentar());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int newId = keys.getInt(1);
                    u.setId(newId);
                    return newId;
                }
            }
        }
        return 0;
    }

    @Override
    public boolean update(Ulasan u) throws SQLException {
        return balasUlasan(u.getId(), u.getStoreId(), u.getBalasanMerchant());
    }

    public boolean balasUlasan(int reviewId, int storeId, String balasan) throws SQLException {
        String sql = "UPDATE reviews SET balasan_merchant = ?, dibalas_pada = NOW() WHERE id = ? AND store_id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, balasan);
            ps.setInt(2, reviewId);
            ps.setInt(3, storeId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countAll() {
        return JDBC.executeScalarInt("SELECT COUNT(*) FROM reviews");
    }

    @Override
    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM reviews WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
