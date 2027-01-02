package dao;

import config.JDBC;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Types;
import java.util.ArrayList;
import java.util.List;
import model.Produk;
import model.Reservasi;
import model.Store;
import model.Ulasan;
import model.User;
import model.UserFactory;

/**
 * Data Access Object untuk tabel reviews pada database PBO_warlok.
 * Menyimpan & mengambil ulasan pembeli terverifikasi dengan Rating Toko dan Rating Produk terpisah.
 */
public class UlasanDAO implements CrudRepository<Ulasan> {

    private static final String SELECT_FULL
            = "SELECT r.*, "
            + "u.name AS u_name, u.username AS u_username, "
            + "s.nama_toko, s.alamat_koordinat, "
            + "p.nama_produk, p.sku AS p_sku, p.satuan AS p_satuan, p.gambar AS p_gambar, "
            + "res.kode_reservasi, res.jumlah AS res_jumlah "
            + "FROM reviews r "
            + "LEFT JOIN users u ON u.id = r.user_id "
            + "LEFT JOIN stores s ON s.id = r.store_id "
            + "LEFT JOIN products p ON p.id = r.product_id "
            + "LEFT JOIN reservations res ON res.id = r.reservation_id ";

    private Ulasan mapRow(ResultSet rs) throws SQLException {
        Ulasan rev = new Ulasan();
        rev.setId(rs.getInt("id"));
        rev.setReservationId(rs.getInt("reservation_id"));
        rev.setUserId(rs.getInt("user_id"));
        rev.setStoreId(rs.getInt("store_id"));
        rev.setProductId(rs.getInt("product_id"));
        rev.setRatingToko(rs.getInt("rating_toko"));
        Object rpObj = rs.getObject("rating_produk");
        rev.setRatingProduk(rpObj != null ? ((Number) rpObj).intValue() : null);
        rev.setStatusAkurasi(rs.getString("status_akurasi"));
        rev.setKomentarProduk(rs.getString("komentar_produk"));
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

        Produk pr = new Produk();
        pr.setId(rev.getProductId());
        pr.setStoreId(rev.getStoreId());
        pr.setNama(rs.getString("nama_produk"));
        pr.setSku(rs.getString("p_sku"));
        pr.setSatuan(rs.getString("p_satuan"));
        pr.setGambar(rs.getString("p_gambar"));
        rev.setProduct(pr);

        Reservasi res = new Reservasi();
        res.setId(rev.getReservationId());
        res.setKodeReservasi(rs.getString("kode_reservasi"));
        res.setJumlah(rs.getInt("res_jumlah"));
        rev.setReservasi(res);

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

    public boolean existsByReservationId(int reservationId) {
        return JDBC.executeScalarInt("SELECT COUNT(*) FROM reviews WHERE reservation_id = ?", reservationId) > 0;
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
        String sql = "INSERT INTO reviews (reservation_id, user_id, store_id, product_id, rating_toko, rating_produk, "
                + "status_akurasi, komentar_produk, komentar) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, u.getReservationId());
            ps.setInt(2, u.getUserId());
            ps.setInt(3, u.getStoreId());
            ps.setInt(4, u.getProductId());
            ps.setInt(5, u.getRatingToko());
            if (u.hasRatingProduk()) {
                ps.setInt(6, u.getRatingProduk());
            } else {
                ps.setNull(6, Types.INTEGER);
            }
            ps.setString(7, u.getStatusAkurasi());
            if (u.hasKomentarProduk()) {
                ps.setString(8, u.getKomentarProduk().trim());
            } else {
                ps.setNull(8, Types.VARCHAR);
            }
            ps.setString(9, u.getKomentar());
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
