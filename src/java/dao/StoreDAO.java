package dao;

import config.JDBC;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ThreadLocalRandom;
import model.Produk;
import model.Store;
import model.Ulasan;
import model.User;
import model.UserFactory;

/**
 * Data Access Object untuk tabel stores pada database PBO_warlok.
 * Menghidrasi relasi Composition (JamOperasional, KoordinatPeta), Aggregation (Produk, Ulasan), dan Association (User).
 */
public class StoreDAO implements CrudRepository<Store> {

    public static Store mapStoreRow(ResultSet rs) throws SQLException {
        Store s = new Store(
                rs.getInt("id"),
                rs.getInt("user_id"),
                rs.getString("nama_toko"),
                rs.getString("alamat_koordinat")
        );
        s.setLatitude(rs.getDouble("latitude"));
        s.setLongitude(rs.getDouble("longitude"));
        s.setNomorLegalitas(rs.getString("nomor_legalitas"));
        s.setJarakMeter(rs.getInt("jarak_meter"));
        s.setSudutPeta(rs.getInt("sudut_peta"));
        s.setBuka(rs.getInt("is_buka") == 1);
        s.setJamBuka(rs.getString("jam_buka"));
        s.setJamTutup(rs.getString("jam_tutup"));
        s.setHariOperasional(rs.getString("hari_operasional"));
        s.setTargetBulanan(rs.getLong("target_bulanan"));
        s.setCreatedAt(rs.getTimestamp("created_at"));
        s.setUpdatedAt(rs.getTimestamp("updated_at"));
        return s;
    }

    @Override
    public Store findById(int id) {
        String sql = "SELECT s.*, u.name AS owner_name, u.username AS owner_username, u.email AS owner_email, u.status_verifikasi "
                + "FROM stores s JOIN users u ON u.id = s.user_id WHERE s.id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Store s = mapStoreRow(rs);
                    User owner = UserFactory.createByRole("merchant");
                    owner.setId(s.getUserId());
                    owner.setNama(rs.getString("owner_name"));
                    owner.setUsername(rs.getString("owner_username"));
                    owner.setEmail(rs.getString("owner_email"));
                    owner.setStatusVerifikasi(rs.getString("status_verifikasi"));
                    s.setPemilik(owner);
                    return s;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Store findByUserId(int userId) {
        String sql = "SELECT * FROM stores WHERE user_id = ? LIMIT 1";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapStoreRow(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public Store findOrCreateForUser(User user, String preferredStoreName, String jamBuka, String jamTutup) throws SQLException {
        Store existing = findByUserId(user.getId());
        if (existing != null) {
            if (preferredStoreName != null && !preferredStoreName.trim().isEmpty()) {
                existing.setNama(preferredStoreName.trim());
                existing.setAlamatKoordinat(user.getAlamat() != null && !user.getAlamat().isEmpty()
                        ? user.getAlamat() : existing.getAlamatKoordinat());
                existing.setNomorLegalitas(user.getNoIdentitas() != null && !user.getNoIdentitas().isEmpty()
                        ? user.getNoIdentitas() : existing.getNomorLegalitas());
                update(existing);
            }
            return existing;
        }

        Store baru = new Store();
        baru.setUserId(user.getId());
        baru.setNama((preferredStoreName != null && !preferredStoreName.trim().isEmpty())
                ? preferredStoreName.trim() : ("Warung " + user.getNama()));
        baru.setAlamatKoordinat((user.getAlamat() != null && !user.getAlamat().trim().isEmpty())
                ? user.getAlamat().trim() : "Sekitar Kampus Telkom University Bojongsoang");

        double latOffset = ThreadLocalRandom.current().nextInt(-35, 36) / 10000.0;
        double lngOffset = ThreadLocalRandom.current().nextInt(-35, 36) / 10000.0;
        baru.setLatitude(-6.9733 + latOffset);
        baru.setLongitude(107.6305 + lngOffset);
        baru.setNomorLegalitas((user.getNoIdentitas() != null && !user.getNoIdentitas().trim().isEmpty())
                ? user.getNoIdentitas().trim() : "NIB-TERDAFTAR");
        baru.hitungJarakMeter();
        baru.setSudutPeta(ThreadLocalRandom.current().nextInt(20, 340));
        baru.setBuka(true);
        baru.setJamBuka((jamBuka != null && !jamBuka.trim().isEmpty()) ? jamBuka.trim() : "07:00");
        baru.setJamTutup((jamTutup != null && !jamTutup.trim().isEmpty()) ? jamTutup.trim() : "22:00");
        baru.setHariOperasional("Senin - Minggu");
        baru.setTargetBulanan(20000000L);

        insert(baru);
        return baru;
    }

    @Override
    public List<Store> findAll() {
        return findAllApprovedWithRelations();
    }

    public List<Store> findAllApprovedWithRelations() {
        Map<Integer, Store> storeMap = new LinkedHashMap<>();
        String sqlStores = "SELECT s.*, u.name AS owner_name, u.username AS owner_username, u.email AS owner_email, u.status_verifikasi "
                + "FROM stores s JOIN users u ON u.id = s.user_id "
                + "WHERE u.status_verifikasi = 'approved' "
                + "ORDER BY s.jarak_meter ASC, s.id ASC";

        try (JDBC db = new JDBC();
             Connection con = db.getConnection()) {

            try (PreparedStatement ps = con.prepareStatement(sqlStores);
                 ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Store s = mapStoreRow(rs);
                    User owner = UserFactory.createByRole("merchant");
                    owner.setId(s.getUserId());
                    owner.setNama(rs.getString("owner_name"));
                    owner.setUsername(rs.getString("owner_username"));
                    owner.setEmail(rs.getString("owner_email"));
                    owner.setStatusVerifikasi(rs.getString("status_verifikasi"));
                    s.setPemilik(owner);
                    storeMap.put(s.getId(), s);
                }
            }

            if (!storeMap.isEmpty()) {
                // Hidrasi Aggregation: Produk milik setiap Store
                String sqlProd = "SELECT * FROM products ORDER BY id DESC";
                try (PreparedStatement ps = con.prepareStatement(sqlProd);
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Store parent = storeMap.get(rs.getInt("store_id"));
                        if (parent != null) {
                            Produk p = ProdukDAO.mapProdukRow(rs);
                            p.setStore(parent);
                            parent.getDaftarProduk().add(p);
                        }
                    }
                }

                // Hidrasi Aggregation: Ulasan milik setiap Store
                String sqlRev = "SELECT * FROM reviews ORDER BY id DESC";
                try (PreparedStatement ps = con.prepareStatement(sqlRev);
                     ResultSet rs = ps.executeQuery()) {
                    while (rs.next()) {
                        Store parent = storeMap.get(rs.getInt("store_id"));
                        if (parent != null) {
                            Ulasan u = new Ulasan();
                            u.setId(rs.getInt("id"));
                            u.setUserId(rs.getInt("user_id"));
                            u.setStoreId(rs.getInt("store_id"));
                            u.setRating(rs.getInt("rating"));
                            u.setStatusAkurasi(rs.getString("status_akurasi"));
                            u.setKomentar(rs.getString("komentar"));
                            u.setBalasanMerchant(rs.getString("balasan_merchant"));
                            u.setStore(parent);
                            parent.getDaftarUlasan().add(u);
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return new ArrayList<>(storeMap.values());
    }

    public int countAll() {
        return JDBC.executeScalarInt("SELECT COUNT(*) FROM stores");
    }

    public List<Store> findLatestWithOwner(int limit) {
        List<Store> list = new ArrayList<>();
        Map<Integer, Store> byId = new LinkedHashMap<>();
        String sql = "SELECT s.*, u.name AS owner_name, u.username AS owner_username, u.email AS owner_email, u.status_verifikasi "
                + "FROM stores s JOIN users u ON u.id = s.user_id ORDER BY s.id DESC LIMIT ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, limit);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Store s = mapStoreRow(rs);
                    User owner = UserFactory.createByRole("merchant");
                    owner.setId(s.getUserId());
                    owner.setNama(rs.getString("owner_name"));
                    owner.setUsername(rs.getString("owner_username"));
                    owner.setEmail(rs.getString("owner_email"));
                    owner.setStatusVerifikasi(rs.getString("status_verifikasi"));
                    s.setPemilik(owner);
                    list.add(s);
                    byId.put(s.getId(), s);
                }
            }
            if (!byId.isEmpty()) {
                StringBuilder placeholders = new StringBuilder();
                int idx = 0;
                for (int i = 0; i < byId.size(); i++) {
                    if (i > 0) {
                        placeholders.append(",");
                    }
                    placeholders.append("?");
                }
                String revSql = "SELECT id, store_id, rating, status_akurasi FROM reviews WHERE store_id IN ("
                        + placeholders + ")";
                try (PreparedStatement psRev = db.getConnection().prepareStatement(revSql)) {
                    for (Integer storeId : byId.keySet()) {
                        psRev.setInt(++idx, storeId);
                    }
                    try (ResultSet rsRev = psRev.executeQuery()) {
                        while (rsRev.next()) {
                            Store target = byId.get(rsRev.getInt("store_id"));
                            if (target != null) {
                                Ulasan rev = new Ulasan();
                                rev.setId(rsRev.getInt("id"));
                                rev.setStoreId(rsRev.getInt("store_id"));
                                rev.setRating(rsRev.getInt("rating"));
                                rev.setStatusAkurasi(rsRev.getString("status_akurasi"));
                                target.getDaftarUlasan().add(rev);
                            }
                        }
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int insert(Store s) throws SQLException {
        String sql = "INSERT INTO stores (user_id, nama_toko, alamat_koordinat, latitude, longitude, nomor_legalitas, "
                + "jarak_meter, sudut_peta, is_buka, jam_buka, jam_tutup, hari_operasional, target_bulanan) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setInt(1, s.getUserId());
            ps.setString(2, s.getNama());
            ps.setString(3, s.getAlamatKoordinat());
            ps.setDouble(4, s.getLatitude());
            ps.setDouble(5, s.getLongitude());
            ps.setString(6, s.getNomorLegalitas());
            ps.setInt(7, s.getJarakMeter());
            ps.setInt(8, s.getSudutPeta());
            ps.setInt(9, s.isBuka() ? 1 : 0);
            ps.setString(10, s.getJamBuka());
            ps.setString(11, s.getJamTutup());
            ps.setString(12, s.getHariOperasional());
            ps.setLong(13, s.getTargetBulanan());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    int newId = keys.getInt(1);
                    s.setId(newId);
                    return newId;
                }
            }
        }
        return 0;
    }

    @Override
    public boolean update(Store s) throws SQLException {
        String sql = "UPDATE stores SET nama_toko=?, alamat_koordinat=?, latitude=?, longitude=?, nomor_legalitas=?, "
                + "jarak_meter=?, is_buka=?, jam_buka=?, jam_tutup=?, hari_operasional=?, target_bulanan=? WHERE id=?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, s.getNama());
            ps.setString(2, s.getAlamatKoordinat());
            ps.setDouble(3, s.getLatitude());
            ps.setDouble(4, s.getLongitude());
            ps.setString(5, s.getNomorLegalitas());
            ps.setInt(6, s.getJarakMeter());
            ps.setInt(7, s.isBuka() ? 1 : 0);
            ps.setString(8, s.getJamBuka());
            ps.setString(9, s.getJamTutup());
            ps.setString(10, s.getHariOperasional());
            ps.setLong(11, s.getTargetBulanan());
            ps.setInt(12, s.getId());
            return ps.executeUpdate() > 0;
        }
    }

    public boolean toggleBuka(int storeId) throws SQLException {
        String sql = "UPDATE stores SET is_buka = IF(is_buka = 1, 0, 1) WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            ps.executeUpdate();
        }
        Store updated = findById(storeId);
        return updated != null && updated.isBuka();
    }

    public boolean updateTargetBulanan(int storeId, long targetBulanan) throws SQLException {
        String sql = "UPDATE stores SET target_bulanan = ?, updated_at = NOW() WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setLong(1, targetBulanan);
            ps.setInt(2, storeId);
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM stores WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
