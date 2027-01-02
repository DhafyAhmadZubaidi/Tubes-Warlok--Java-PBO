package dao;

import config.JDBC;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import model.Produk;
import model.Store;
import model.Ulasan;
import model.User;
import model.UserFactory;

/**
 * Data Access Object untuk tabel reviews pada database PBO_warlok.
 */
public class UlasanDAO implements CrudRepository<Ulasan> {

    private static volatile boolean schemaReady = false;

    private static final String SELECT_FULL
            = "SELECT r.*, u.name AS u_name, u.username AS u_username, "
            + "s.nama_toko, s.alamat_koordinat, "
            + "p.nama_produk AS p_nama, p.satuan AS p_satuan, "
            + "res.kode_reservasi AS res_kode "
            + "FROM reviews r "
            + "LEFT JOIN users u ON u.id = r.user_id "
            + "LEFT JOIN stores s ON s.id = r.store_id "
            + "LEFT JOIN products p ON p.id = r.product_id "
            + "LEFT JOIN reservations res ON res.id = r.reservation_id ";

    public static synchronized void ensureTransactionReviewColumns() {
        if (schemaReady) {
            return;
        }
        try (JDBC db = new JDBC()) {
            Set<String> cols = new HashSet<>();
            String checkSql = "SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS "
                    + "WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'reviews'";
            try (PreparedStatement ps = db.getConnection().prepareStatement(checkSql);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    cols.add(rs.getString("COLUMN_NAME").toLowerCase());
                }
            }
            try (Statement st = db.getConnection().createStatement()) {
                if (!cols.contains("reservation_id")) {
                    st.executeUpdate("ALTER TABLE reviews ADD COLUMN reservation_id INT UNSIGNED DEFAULT NULL AFTER store_id, "
                            + "ADD UNIQUE KEY uq_reviews_reservation (reservation_id)");
                }
                if (!cols.contains("product_id")) {
                    st.executeUpdate("ALTER TABLE reviews ADD COLUMN product_id INT UNSIGNED DEFAULT NULL AFTER reservation_id, "
                            + "ADD KEY idx_reviews_product_id (product_id)");
                }
                if (!cols.contains("rating_produk")) {
                    st.executeUpdate("ALTER TABLE reviews ADD COLUMN rating_produk TINYINT UNSIGNED DEFAULT NULL AFTER rating");
                }
            }
            schemaReady = true;
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }

    private Ulasan mapRow(ResultSet rs) throws SQLException {
        Ulasan rev = new Ulasan();
        rev.setId(rs.getInt("id"));
        rev.setUserId(rs.getInt("user_id"));
        rev.setStoreId(rs.getInt("store_id"));

        Object resIdObj = rs.getObject("reservation_id");
        if (resIdObj instanceof Number) {
            rev.setReservationId(((Number) resIdObj).intValue());
        }
        Object prodIdObj = rs.getObject("product_id");
        if (prodIdObj instanceof Number) {
            rev.setProductId(((Number) prodIdObj).intValue());
        }
        rev.setRating(rs.getInt("rating"));
        Object ratingProdObj = rs.getObject("rating_produk");
        if (ratingProdObj instanceof Number) {
            rev.setRatingProduk(((Number) ratingProdObj).intValue());
        }
        rev.setStatusAkurasi(rs.getString("status_akurasi"));
        rev.setKomentar(rs.getString("komentar"));
        rev.setBalasanMerchant(rs.getString("balasan_merchant"));
        rev.setDibalasPada(rs.getTimestamp("dibalas_pada"));
        rev.setCreatedAt(rs.getTimestamp("created_at"));
        rev.setUpdatedAt(rs.getTimestamp("updated_at"));
        rev.setKodeReservasi(rs.getString("res_kode"));

        User u = UserFactory.createByRole("konsumen");
        u.setId(rev.getUserId());
        u.setNama(rs.getString("u_name"));
        u.setUsername(rs.getString("u_username"));
        rev.setUser(u);

        Store st = new Store(rev.getStoreId(), 0, rs.getString("nama_toko"), rs.getString("alamat_koordinat"));
        rev.setStore(st);

        String pNama = rs.getString("p_nama");
        if (rev.getProductId() != null && pNama != null) {
            Produk p = new Produk();
            p.setId(rev.getProductId());
            p.setNama(pNama);
            p.setSatuan(rs.getString("p_satuan"));
            rev.setProduct(p);
        }
        return rev;
    }

    @Override
    public Ulasan findById(int id) {
        ensureTransactionReviewColumns();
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
        ensureTransactionReviewColumns();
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
        ensureTransactionReviewColumns();
        String sql = "INSERT INTO reviews (user_id, store_id, reservation_id, product_id, rating, rating_produk, status_akurasi, komentar) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, u.getUserId());
            ps.setInt(2, u.getStoreId());
            if (u.getReservationId() != null && u.getReservationId() > 0) {
                ps.setInt(3, u.getReservationId());
            } else {
                ps.setNull(3, Types.INTEGER);
            }
            if (u.getProductId() != null && u.getProductId() > 0) {
                ps.setInt(4, u.getProductId());
            } else {
                ps.setNull(4, Types.INTEGER);
            }
            ps.setInt(5, u.getRating());
            if (u.getRatingProduk() != null && u.getRatingProduk() > 0) {
                ps.setInt(6, u.getRatingProduk());
            } else {
                ps.setNull(6, Types.TINYINT);
            }
            ps.setString(7, u.getStatusAkurasi());
            ps.setString(8, u.getKomentar());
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

    public Set<Integer> findReviewedReservationIdsByUser(int userId) {
        ensureTransactionReviewColumns();
        Set<Integer> ids = new HashSet<>();
        String sql = "SELECT reservation_id FROM reviews WHERE user_id = ? AND reservation_id IS NOT NULL";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    ids.add(rs.getInt("reservation_id"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return ids;
    }

    public Ulasan findByReservationId(int reservationId) {
        ensureTransactionReviewColumns();
        String sql = SELECT_FULL + "WHERE r.reservation_id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, reservationId);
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

    public int countInaccurate() {
        return JDBC.executeScalarInt("SELECT COUNT(*) FROM reviews WHERE status_akurasi NOT LIKE '%Akurat Sesuai%'");
    }

    public int countUnrepliedByStore(int storeId) {
        return JDBC.executeScalarInt(
                "SELECT COUNT(*) FROM reviews WHERE store_id = ? AND (balasan_merchant IS NULL OR TRIM(balasan_merchant) = '')",
                storeId
        );
    }

    public List<Ulasan> findInaccuratePrioritized(int limit) {
        ensureTransactionReviewColumns();
        List<Ulasan> list = new ArrayList<>();
        String sql = SELECT_FULL
                + "ORDER BY CASE WHEN r.status_akurasi NOT LIKE '%Akurat Sesuai%' THEN 0 ELSE 1 END ASC, r.id DESC"
                + (limit > 0 ? " LIMIT ?" : "");
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            if (limit > 0) {
                ps.setInt(1, limit);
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
    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM reviews WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
