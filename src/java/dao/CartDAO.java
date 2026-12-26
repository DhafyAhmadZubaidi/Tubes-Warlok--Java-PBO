package dao;

import config.JDBC;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import model.CartItem;
import model.Produk;
import model.Store;

/**
 * Data Access Object untuk tabel cart_items pada database PBO_warlok.
 * Menggunakan Collection (List & LinkedHashMap) untuk mengelompokkan keranjang per warung.
 */
public class CartDAO {

    private static final String SELECT_FULL
            = "SELECT c.id AS c_id, c.user_id AS c_user_id, c.store_id AS c_store_id, c.product_id AS c_product_id, c.jumlah AS c_jumlah, "
            + "p.sku, p.nama_produk, p.kategori, p.satuan, p.harga, p.stok, p.stok_minimum, p.gambar, p.is_aktif, "
            + "s.user_id AS s_user_id, s.nama_toko, s.alamat_koordinat, s.latitude, s.longitude, s.nomor_legalitas, "
            + "s.jarak_meter, s.sudut_peta, s.is_buka, s.jam_buka, s.jam_tutup, s.hari_operasional, s.target_bulanan "
            + "FROM cart_items c "
            + "JOIN products p ON p.id = c.product_id "
            + "JOIN stores s ON s.id = c.store_id ";

    private CartItem mapCartRow(ResultSet rs) throws SQLException {
        CartItem c = new CartItem();
        c.setId(rs.getInt("c_id"));
        c.setUserId(rs.getInt("c_user_id"));
        c.setStoreId(rs.getInt("c_store_id"));
        c.setProductId(rs.getInt("c_product_id"));
        c.setJumlah(rs.getInt("c_jumlah"));

        Store st = new Store(c.getStoreId(), rs.getInt("s_user_id"),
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

        Produk p = new Produk();
        p.setId(c.getProductId());
        p.setStoreId(c.getStoreId());
        p.setSku(rs.getString("sku"));
        p.setNama(rs.getString("nama_produk"));
        p.setKategori(rs.getString("kategori"));
        p.setSatuan(rs.getString("satuan"));
        p.setHarga(rs.getInt("harga"));
        p.setStok(rs.getInt("stok"));
        p.setStokMinimum(rs.getInt("stok_minimum"));
        p.setGambar(rs.getString("gambar"));
        p.setAktif(rs.getInt("is_aktif") == 1);
        p.setStore(st);

        c.setStore(st);
        c.setProduct(p);
        return c;
    }

    public List<CartItem> findByUserId(int userId) {
        List<CartItem> list = new ArrayList<>();
        String sql = SELECT_FULL + "WHERE c.user_id = ? ORDER BY c.id DESC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapCartRow(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public CartItem findByIdAndUser(int cartId, int userId) {
        String sql = SELECT_FULL + "WHERE c.id = ? AND c.user_id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.setInt(2, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapCartRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public CartItem findByUserAndProduct(int userId, int productId) {
        String sql = SELECT_FULL + "WHERE c.user_id = ? AND c.product_id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, productId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapCartRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public void upsertCartItem(int userId, int storeId, int productId, int newQty) throws SQLException {
        String sql = "INSERT INTO cart_items (user_id, store_id, product_id, jumlah) VALUES (?, ?, ?, ?) "
                + "ON DUPLICATE KEY UPDATE jumlah = VALUES(jumlah), store_id = VALUES(store_id), updated_at = NOW()";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
            ps.setInt(2, storeId);
            ps.setInt(3, productId);
            ps.setInt(4, newQty);
            ps.executeUpdate();
        }
    }

    public boolean updateQuantity(int cartId, int userId, int newQty) throws SQLException {
        String sql = "UPDATE cart_items SET jumlah = ? WHERE id = ? AND user_id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, newQty);
            ps.setInt(2, cartId);
            ps.setInt(3, userId);
            return ps.executeUpdate() > 0;
        }
    }

    public boolean deleteByIdAndUser(int cartId, int userId) throws SQLException {
        String sql = "DELETE FROM cart_items WHERE id = ? AND user_id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, cartId);
            ps.setInt(2, userId);
            return ps.executeUpdate() > 0;
        }
    }

    public int sumQuantityByUser(int userId) {
        return JDBC.executeScalarInt("SELECT COALESCE(SUM(jumlah), 0) FROM cart_items WHERE user_id = ?", userId);
    }

    // Collection Map<Integer, List<CartItem>> untuk pengelompokan item keranjang berdasarkan warung
    public static Map<Integer, List<CartItem>> groupByStore(List<CartItem> items) {
        Map<Integer, List<CartItem>> grouped = new LinkedHashMap<>();
        if (items == null) {
            return grouped;
        }
        for (CartItem item : items) {
            grouped.computeIfAbsent(item.getStoreId(), k -> new ArrayList<>()).add(item);
        }
        return grouped;
    }
}
