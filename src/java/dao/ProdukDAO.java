package dao;

import config.JDBC;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;
import model.Produk;
import model.Store;

/**
 * Data Access Object untuk tabel products pada database PBO_warlok.
 * Menghidrasi rata-rata Rating Produk tersendiri dari ulasan pembeli terverifikasi.
 */
public class ProdukDAO implements CrudRepository<Produk> {

    private static final String SELECT_WITH_RATING
            = "SELECT p.*, COALESCE(rs.avg_rating_produk, 0) AS avg_rating_produk, COALESCE(rs.cnt_ulasan, 0) AS cnt_ulasan "
            + "FROM products p "
            + "LEFT JOIN (SELECT product_id, AVG(rating_produk) AS avg_rating_produk, COUNT(rating_produk) AS cnt_ulasan "
            + "FROM reviews WHERE rating_produk IS NOT NULL GROUP BY product_id) rs ON rs.product_id = p.id ";

    public static Produk mapProdukRow(ResultSet rs) throws SQLException {
        return mapProdukRow(rs, false);
    }

    public static Produk mapProdukRow(ResultSet rs, boolean includeRatingStats) throws SQLException {
        Produk p = new Produk();
        p.setId(rs.getInt("id"));
        p.setStoreId(rs.getInt("store_id"));
        p.setSku(rs.getString("sku"));
        p.setNama(rs.getString("nama_produk"));
        p.setKategori(rs.getString("kategori"));
        p.setSatuan(rs.getString("satuan"));
        p.setHarga(rs.getInt("harga"));
        p.setStok(rs.getInt("stok"));
        p.setStokMinimum(rs.getInt("stok_minimum"));
        p.setGambar(rs.getString("gambar"));
        p.setAktif(rs.getInt("is_aktif") == 1);
        p.setCreatedAt(rs.getTimestamp("created_at"));
        p.setUpdatedAt(rs.getTimestamp("updated_at"));
        if (includeRatingStats) {
            p.setRatingProduk(rs.getDouble("avg_rating_produk"));
            p.setJumlahUlasanProduk(rs.getInt("cnt_ulasan"));
        }
        return p;
    }

    @Override
    public Produk findById(int id) {
        String sql = "SELECT p.*, COALESCE(rs.avg_rating_produk, 0) AS avg_rating_produk, COALESCE(rs.cnt_ulasan, 0) AS cnt_ulasan, "
                + "s.user_id AS s_user_id, s.nama_toko, s.alamat_koordinat, s.latitude, s.longitude, "
                + "s.nomor_legalitas, s.jarak_meter, s.sudut_peta, s.is_buka, s.jam_buka, s.jam_tutup, "
                + "s.hari_operasional, s.target_bulanan, u.status_verifikasi "
                + "FROM products p "
                + "LEFT JOIN (SELECT product_id, AVG(rating_produk) AS avg_rating_produk, COUNT(rating_produk) AS cnt_ulasan "
                + "FROM reviews WHERE rating_produk IS NOT NULL GROUP BY product_id) rs ON rs.product_id = p.id "
                + "JOIN stores s ON s.id = p.store_id JOIN users u ON u.id = s.user_id "
                + "WHERE p.id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Produk p = mapProdukRow(rs, true);
                    Store st = new Store(p.getStoreId(), rs.getInt("s_user_id"),
                            rs.getString("nama_toko"), rs.getString("alamat_koordinat"));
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
                    p.setStore(st);
                    return p;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public List<Produk> findAll() {
        List<Produk> list = new ArrayList<>();
        String sql = SELECT_WITH_RATING + "ORDER BY p.id DESC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapProdukRow(rs, true));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Produk> findByStoreId(int storeId) {
        List<Produk> list = new ArrayList<>();
        String sql = SELECT_WITH_RATING + "WHERE p.store_id = ? ORDER BY p.id DESC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProdukRow(rs, true));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Produk> findUrgentByStoreId(int storeId) {
        List<Produk> list = new ArrayList<>();
        String sql = SELECT_WITH_RATING + "WHERE p.store_id = ? AND p.stok <= p.stok_minimum ORDER BY p.stok ASC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProdukRow(rs, true));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Produk> findRecentByStoreId(int storeId, int limit) {
        List<Produk> list = new ArrayList<>();
        String sql = SELECT_WITH_RATING + "WHERE p.store_id = ? ORDER BY cnt_ulasan DESC, avg_rating_produk DESC, p.updated_at DESC LIMIT ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            ps.setInt(2, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProdukRow(rs, true));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Produk> findByStoreOrderByRating(int storeId) {
        List<Produk> list = new ArrayList<>();
        String sql = SELECT_WITH_RATING + "WHERE p.store_id = ? ORDER BY cnt_ulasan DESC, avg_rating_produk DESC, p.id DESC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapProdukRow(rs, true));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int insert(Produk p) throws SQLException {
        String sql = "INSERT INTO products (store_id, sku, nama_produk, kategori, satuan, harga, stok, stok_minimum, gambar, is_aktif) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, p.getStoreId());
            ps.setString(2, p.getSku());
            ps.setString(3, p.getNama());
            ps.setString(4, p.getKategori());
            ps.setString(5, p.getSatuan());
            ps.setInt(6, p.getHarga());
            ps.setInt(7, p.getStok());
            ps.setInt(8, p.getStokMinimum());
            ps.setString(9, p.getGambar());
            ps.setInt(10, p.isAktif() ? 1 : 0);
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int newId = keys.getInt(1);
                    p.setId(newId);
                    return newId;
                }
            }
        }
        return 0;
    }

    @Override
    public boolean update(Produk p) throws SQLException {
        String sql = "UPDATE products SET sku=?, nama_produk=?, kategori=?, satuan=?, harga=?, stok=?, stok_minimum=?, gambar=?, is_aktif=? "
                + "WHERE id=? AND store_id=?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, p.getSku());
            ps.setString(2, p.getNama());
            ps.setString(3, p.getKategori());
            ps.setString(4, p.getSatuan());
            ps.setInt(5, p.getHarga());
            ps.setInt(6, p.getStok());
            ps.setInt(7, p.getStokMinimum());
            ps.setString(8, p.getGambar());
            ps.setInt(9, p.isAktif() ? 1 : 0);
            ps.setInt(10, p.getId());
            ps.setInt(11, p.getStoreId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean toggleAktif(int productId, int storeId) throws SQLException {
        String sql = "UPDATE products SET is_aktif = IF(is_aktif = 1, 0, 1) WHERE id = ? AND store_id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.setInt(2, storeId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteByStore(int productId, int storeId) throws SQLException {
        String sql = "DELETE FROM products WHERE id = ? AND store_id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, productId);
            ps.setInt(2, storeId);
            return ps.executeUpdate() > 0;
        }
    }

    public int countAll() {
        return JDBC.executeScalarInt("SELECT COUNT(*) FROM products");
    }

    @Override
    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM products WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
