package dao;

import config.JDBC;
import exception.StokTidakCukupException;
import exception.ValidasiException;
import exception.WarlokException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.time.LocalDate;
import java.time.YearMonth;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import model.CartItem;
import model.Produk;
import model.Reservasi;
import model.Store;
import model.User;
import model.UserFactory;

/**
 * Data Access Object untuk tabel reservations pada database PBO_warlok.
 * Mendukung JDBC Atomic Transaction (setAutoCommit(false), commit, rollback)
 * untuk penguncian kuota stok saat checkout dan pengembalian stok saat pembatalan/penolakan.
 */
public class ReservasiDAO implements CrudRepository<Reservasi> {

    private static final String SELECT_FULL
            = "SELECT r.*, p.nama_produk, p.sku, p.satuan, p.harga AS p_harga, p.stok AS p_stok, p.is_aktif AS p_aktif, "
            + "s.nama_toko, s.alamat_koordinat, s.jam_buka, s.jam_tutup, s.is_buka, "
            + "u.name AS u_name, u.username AS u_username, u.email AS u_email, u.alamat AS u_alamat "
            + "FROM reservations r "
            + "LEFT JOIN products p ON p.id = r.product_id "
            + "LEFT JOIN stores s ON s.id = r.store_id "
            + "LEFT JOIN users u ON u.id = r.user_id ";

    private Reservasi mapRow(ResultSet rs) throws SQLException {
        Reservasi r = new Reservasi();
        r.setId(rs.getInt("id"));
        r.setKodeReservasi(rs.getString("kode_reservasi"));
        r.setUserId(rs.getInt("user_id"));
        r.setStoreId(rs.getInt("store_id"));
        r.setProductId(rs.getInt("product_id"));
        r.setJumlah(rs.getInt("jumlah"));
        r.setTotalHarga(rs.getInt("total_harga"));
        r.setDurasiMenit(rs.getInt("durasi_menit"));
        r.setMetodeBayar(rs.getString("metode_bayar"));
        r.setStatus(rs.getString("status"));
        r.setBatasAmbil(rs.getTimestamp("batas_ambil"));
        r.setCreatedAt(rs.getTimestamp("created_at"));
        r.setUpdatedAt(rs.getTimestamp("updated_at"));

        Produk p = new Produk();
        p.setId(r.getProductId());
        p.setNama(rs.getString("nama_produk"));
        p.setSku(rs.getString("sku"));
        p.setSatuan(rs.getString("satuan"));
        p.setHarga(rs.getInt("p_harga"));
        p.setStok(rs.getInt("p_stok"));
        p.setAktif(rs.getInt("p_aktif") == 1);
        r.setProduct(p);

        Store st = new Store(r.getStoreId(), 0, rs.getString("nama_toko"), rs.getString("alamat_koordinat"));
        st.setJamBuka(rs.getString("jam_buka"));
        st.setJamTutup(rs.getString("jam_tutup"));
        st.setBuka(rs.getInt("is_buka") == 1);
        r.setStore(st);

        User u = UserFactory.createByRole("konsumen");
        u.setId(r.getUserId());
        u.setNama(rs.getString("u_name"));
        u.setUsername(rs.getString("u_username"));
        u.setEmail(rs.getString("u_email"));
        u.setAlamat(rs.getString("u_alamat"));
        r.setUser(u);

        return r;
    }

    @Override
    public Reservasi findById(int id) {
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
    public List<Reservasi> findAll() {
        List<Reservasi> list = new ArrayList<>();
        String sql = SELECT_FULL + "ORDER BY r.id DESC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                list.add(mapRow(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<Reservasi> findByUserId(int userId, int limit) {
        List<Reservasi> list = new ArrayList<>();
        String sql = SELECT_FULL + "WHERE r.user_id = ? ORDER BY r.id DESC" + (limit > 0 ? " LIMIT ?" : "");
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
            if (limit > 0) {
                ps.setInt(2, limit);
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

    public List<Reservasi> findActiveByUserId(int userId) {
        List<Reservasi> list = new ArrayList<>();
        String sql = SELECT_FULL + "WHERE r.user_id = ? AND r.status IN ('pending', 'ready') ORDER BY r.id DESC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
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

    public List<Reservasi> findActiveByStoreId(int storeId) {
        List<Reservasi> list = new ArrayList<>();
        String sql = SELECT_FULL + "WHERE r.store_id = ? AND r.status IN ('pending', 'ready') ORDER BY r.id DESC";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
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

    public List<Reservasi> findByStoreFiltered(int storeId, String filterStatus) {
        List<Reservasi> list = new ArrayList<>();
        boolean validFilter = "pending".equals(filterStatus) || "ready".equals(filterStatus)
                || "completed".equals(filterStatus) || "rejected".equals(filterStatus)
                || "cancelled".equals(filterStatus);

        StringBuilder sql = new StringBuilder(SELECT_FULL);
        sql.append("WHERE r.store_id = ? ");
        if (validFilter) {
            sql.append("AND r.status = ? ");
        }
        sql.append("ORDER BY FIELD(r.status, 'pending', 'ready', 'completed', 'rejected', 'cancelled'), r.id DESC");

        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql.toString())) {
            ps.setInt(1, storeId);
            if (validFilter) {
                ps.setString(2, filterStatus);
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

    /**
     * Transaksi JDBC Atomik: mengunci stok produk, membuat tiket reservasi WLK-XXXX,
     * dan mengosongkan item keranjang yang di-checkout.
     */
    public int checkoutFromCart(int userId, Integer filterStoreId, int durasiMenit, String metodeBayar,
                                List<CartItem> cartItems) throws WarlokException, SQLException {
        List<CartItem> targets = new ArrayList<>();
        for (CartItem c : cartItems) {
            if (filterStoreId == null || filterStoreId <= 0 || c.getStoreId() == filterStoreId) {
                targets.add(c);
            }
        }
        if (targets.isEmpty()) {
            throw new ValidasiException("Keranjang reservasi Anda masih kosong.");
        }

        for (CartItem item : targets) {
            Store st = item.getStore();
            if (st == null || !st.isOperatingNow()) {
                String namaToko = (st != null) ? st.getNama() : "Warung";
                String jam = (st != null) ? st.getJamKerjaLabel() : "-";
                throw new StokTidakCukupException(namaToko + " sedang tutup (Jam kerja: " + jam + ").");
            }
            Produk pr = item.getProduct();
            if (pr == null || !pr.isAktif() || pr.getStok() < item.getJumlah()) {
                String namaProduk = (pr != null) ? pr.getNama() : "Barang";
                int sisa = (pr != null) ? pr.getStok() : 0;
                throw new StokTidakCukupException("Stok " + namaProduk + " tidak mencukupi (tersisa " + sisa + ").");
            }
        }

        int jumlahTiket = 0;
        try (JDBC db = new JDBC();
             Connection con = db.getConnection()) {
            con.setAutoCommit(false);
            try {
                String decSql = "UPDATE products SET stok = stok - ? WHERE id = ? AND is_aktif = 1 AND stok >= ?";
                String checkKodeSql = "SELECT COUNT(*) FROM reservations WHERE kode_reservasi = ?";
                String insResSql = "INSERT INTO reservations (kode_reservasi, user_id, store_id, product_id, jumlah, "
                        + "total_harga, durasi_menit, metode_bayar, status, batas_ambil) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pending', DATE_ADD(NOW(), INTERVAL ? MINUTE))";
                String delCartSql = "DELETE FROM cart_items WHERE id = ? AND user_id = ?";

                try (PreparedStatement psDec = con.prepareStatement(decSql);
                     PreparedStatement psCheck = con.prepareStatement(checkKodeSql);
                     PreparedStatement psIns = con.prepareStatement(insResSql);
                     PreparedStatement psDel = con.prepareStatement(delCartSql)) {

                    for (CartItem item : targets) {
                        psDec.setInt(1, item.getJumlah());
                        psDec.setInt(2, item.getProductId());
                        psDec.setInt(3, item.getJumlah());
                        if (psDec.executeUpdate() == 0) {
                            throw new StokTidakCukupException(
                                    "Stok " + item.getProduct().getNama() + " baru saja habis atau tidak mencukupi."
                            );
                        }

                        String kodeUnik;
                        do {
                            kodeUnik = Reservasi.generateKodeReservasi();
                            psCheck.setString(1, kodeUnik);
                            try (ResultSet rsK = psCheck.executeQuery()) {
                                rsK.next();
                                if (rsK.getInt(1) == 0) {
                                    break;
                                }
                            }
                        } while (true);

                        psIns.setString(1, kodeUnik);
                        psIns.setInt(2, userId);
                        psIns.setInt(3, item.getStoreId());
                        psIns.setInt(4, item.getProductId());
                        psIns.setInt(5, item.getJumlah());
                        psIns.setInt(6, item.getProduct().getHarga() * item.getJumlah());
                        psIns.setInt(7, durasiMenit);
                        psIns.setString(8, metodeBayar);
                        psIns.setInt(9, durasiMenit);
                        psIns.executeUpdate();

                        psDel.setInt(1, item.getId());
                        psDel.setInt(2, userId);
                        psDel.executeUpdate();

                        jumlahTiket++;
                    }
                }
                con.commit();
            } catch (WarlokException | SQLException ex) {
                con.rollback();
                throw ex;
            } finally {
                con.setAutoCommit(true);
            }
        }
        return jumlahTiket;
    }

    public Reservasi completeByKonsumen(int reservationId, int userId) throws SQLException {
        Reservasi r = findById(reservationId);
        if (r == null || r.getUserId() != userId) {
            return null;
        }
        if (r.isAktif()) {
            String sql = "UPDATE reservations SET status = 'completed', updated_at = NOW() WHERE id = ? AND user_id = ?";
            try (JDBC db = new JDBC();
                 PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
                ps.setInt(1, reservationId);
                ps.setInt(2, userId);
                ps.executeUpdate();
            }
            r.setStatus("completed");
        }
        return r;
    }

    public Reservasi cancelByKonsumen(int reservationId, int userId) throws SQLException {
        Reservasi r = findById(reservationId);
        if (r == null || r.getUserId() != userId) {
            return null;
        }
        if (r.isAktif()) {
            try (JDBC db = new JDBC();
                 Connection con = db.getConnection()) {
                con.setAutoCommit(false);
                try (PreparedStatement psInc = con.prepareStatement("UPDATE products SET stok = stok + ? WHERE id = ?");
                     PreparedStatement psUpd = con.prepareStatement("UPDATE reservations SET status = 'cancelled', updated_at = NOW() WHERE id = ?")) {
                    psInc.setInt(1, r.getJumlah());
                    psInc.setInt(2, r.getProductId());
                    psInc.executeUpdate();

                    psUpd.setInt(1, reservationId);
                    psUpd.executeUpdate();
                    con.commit();
                    r.setStatus("cancelled");
                } catch (SQLException ex) {
                    con.rollback();
                    throw ex;
                } finally {
                    con.setAutoCommit(true);
                }
            }
        }
        return r;
    }

    public Reservasi processByMerchant(int reservationId, int storeId, String aksi) throws SQLException {
        Reservasi r = findById(reservationId);
        if (r == null || r.getStoreId() != storeId) {
            return null;
        }

        if ("terima".equalsIgnoreCase(aksi) && "pending".equalsIgnoreCase(r.getStatus())) {
            try (JDBC db = new JDBC();
                 PreparedStatement ps = db.getConnection().prepareStatement(
                         "UPDATE reservations SET status = 'ready', updated_at = NOW() WHERE id = ?")) {
                ps.setInt(1, reservationId);
                ps.executeUpdate();
                r.setStatus("ready");
            }
        } else if ("selesai".equalsIgnoreCase(aksi) && r.isAktif()) {
            try (JDBC db = new JDBC();
                 PreparedStatement ps = db.getConnection().prepareStatement(
                         "UPDATE reservations SET status = 'completed', updated_at = NOW() WHERE id = ?")) {
                ps.setInt(1, reservationId);
                ps.executeUpdate();
                r.setStatus("completed");
            }
        } else if ("tolak".equalsIgnoreCase(aksi) && r.isAktif()) {
            try (JDBC db = new JDBC();
                 Connection con = db.getConnection()) {
                con.setAutoCommit(false);
                try (PreparedStatement psInc = con.prepareStatement("UPDATE products SET stok = stok + ? WHERE id = ?");
                     PreparedStatement psUpd = con.prepareStatement("UPDATE reservations SET status = 'rejected', updated_at = NOW() WHERE id = ?")) {
                    psInc.setInt(1, r.getJumlah());
                    psInc.setInt(2, r.getProductId());
                    psInc.executeUpdate();

                    psUpd.setInt(1, reservationId);
                    psUpd.executeUpdate();
                    con.commit();
                    r.setStatus("rejected");
                } catch (SQLException ex) {
                    con.rollback();
                    throw ex;
                } finally {
                    con.setAutoCommit(true);
                }
            }
        }
        return r;
    }

    public long sumCompletedByUser(int userId) {
        String sql = "SELECT COALESCE(SUM(total_harga), 0) FROM reservations WHERE user_id = ? AND status = 'completed'";
        return JDBC.executeScalarLong(sql, userId);
    }

    public long sumCompletedByStore(int storeId, boolean todayOnly) {
        String sql = todayOnly
                ? "SELECT COALESCE(SUM(total_harga), 0) FROM reservations WHERE store_id = ? AND status = 'completed' AND DATE(updated_at) = CURDATE()"
                : "SELECT COALESCE(SUM(total_harga), 0) FROM reservations WHERE store_id = ? AND status = 'completed'";
        return JDBC.executeScalarLong(sql, storeId);
    }

    public long sumCompletedByStoreThisMonth(int storeId) {
        String sql = "SELECT COALESCE(SUM(total_harga), 0) FROM reservations "
                + "WHERE store_id = ? AND status = 'completed' "
                + "AND YEAR(updated_at) = YEAR(CURDATE()) AND MONTH(updated_at) = MONTH(CURDATE())";
        return JDBC.executeScalarLong(sql, storeId);
    }

    public long sumCompletedByStoreYesterday(int storeId) {
        String sql = "SELECT COALESCE(SUM(total_harga), 0) FROM reservations "
                + "WHERE store_id = ? AND status = 'completed' "
                + "AND DATE(updated_at) = DATE_SUB(CURDATE(), INTERVAL 1 DAY)";
        return JDBC.executeScalarLong(sql, storeId);
    }

    public long sumCompletedGmvAll() {
        return JDBC.executeScalarLong("SELECT COALESCE(SUM(total_harga), 0) FROM reservations WHERE status = 'completed'");
    }

    public long sumCompletedGmvToday() {
        return JDBC.executeScalarLong(
                "SELECT COALESCE(SUM(total_harga), 0) FROM reservations WHERE status = 'completed' AND DATE(updated_at) = CURDATE()"
        );
    }

    public List<Reservasi> findHistoryByUserId(int userId, int limit) {
        List<Reservasi> list = new ArrayList<>();
        String sql = SELECT_FULL
                + "WHERE r.user_id = ? AND r.status NOT IN ('pending', 'ready') ORDER BY r.id DESC"
                + (limit > 0 ? " LIMIT ?" : "");
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, userId);
            if (limit > 0) {
                ps.setInt(2, limit);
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

    public int countHistoryByUserId(int userId) {
        return JDBC.executeScalarInt(
                "SELECT COUNT(*) FROM reservations WHERE user_id = ? AND status NOT IN ('pending', 'ready')",
                userId
        );
    }

    public List<Map<String, Object>> getDailyGlobalTrend(int days) {
        int safeDays = Math.max(1, Math.min(31, days));
        ZoneId zoneWib = ZoneId.of("Asia/Jakarta");
        Locale localeId = new Locale("id", "ID");
        DateTimeFormatter keyFmt = DateTimeFormatter.ISO_LOCAL_DATE;
        DateTimeFormatter dayFmt = DateTimeFormatter.ofPattern("EEE", localeId);
        DateTimeFormatter dateFmt = DateTimeFormatter.ofPattern("dd MMM", localeId);

        LocalDate today = LocalDate.now(zoneWib);
        LocalDate start = today.minusDays(safeDays - 1L);

        Map<String, Integer> ordersByDate = new HashMap<>();
        Map<String, Long> revByDate = new HashMap<>();

        String sql = "SELECT DATE(created_at) AS tgl, "
                + "COUNT(*) AS jml_order, "
                + "COALESCE(SUM(CASE WHEN status = 'completed' THEN total_harga ELSE 0 END), 0) AS total_rev "
                + "FROM reservations "
                + "WHERE DATE(created_at) >= ? "
                + "GROUP BY DATE(created_at)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, start.format(keyFmt));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String key = rs.getString("tgl");
                    if (key != null) {
                        ordersByDate.put(key, rs.getInt("jml_order"));
                        revByDate.put(key, rs.getLong("total_rev"));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        List<Map<String, Object>> series = new ArrayList<>();
        for (int i = 0; i < safeDays; i++) {
            LocalDate d = start.plusDays(i);
            String key = d.format(keyFmt);
            Map<String, Object> point = new LinkedHashMap<>();
            point.put("label", d.format(dayFmt).replace(".", ""));
            point.put("dateLabel", d.format(dateFmt));
            point.put("orders", ordersByDate.getOrDefault(key, 0));
            point.put("revenue", revByDate.getOrDefault(key, 0L));
            series.add(point);
        }
        return series;
    }

    public List<Map<String, Object>> findTopSellingProductsByStore(int storeId, int limit, boolean thisMonthOnly) {
        List<Map<String, Object>> list = new ArrayList<>();
        String sql = "SELECT p.id, p.nama_produk, p.satuan, p.stok, "
                + "COALESCE(SUM(r.jumlah), 0) AS total_qty, "
                + "COALESCE(SUM(r.total_harga), 0) AS total_rev "
                + "FROM reservations r "
                + "JOIN products p ON p.id = r.product_id "
                + "WHERE r.store_id = ? AND r.status = 'completed' "
                + (thisMonthOnly ? "AND YEAR(r.updated_at) = YEAR(CURDATE()) AND MONTH(r.updated_at) = MONTH(CURDATE()) " : "")
                + "GROUP BY p.id, p.nama_produk, p.satuan, p.stok "
                + "ORDER BY total_qty DESC, total_rev DESC "
                + "LIMIT ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            ps.setInt(2, Math.max(1, limit));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Map<String, Object> row = new LinkedHashMap<>();
                    row.put("id", rs.getInt("id"));
                    row.put("nama", rs.getString("nama_produk"));
                    row.put("satuan", rs.getString("satuan"));
                    row.put("stok", rs.getInt("stok"));
                    row.put("qty", rs.getInt("total_qty"));
                    row.put("revenue", rs.getLong("total_rev"));
                    list.add(row);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Map<String, Integer> getGlobalStatusCounts() {
        Map<String, Integer> counts = new HashMap<>();
        counts.put("pending", 0);
        counts.put("ready", 0);
        counts.put("completed", 0);
        counts.put("rejected", 0);
        counts.put("cancelled", 0);
        String sql = "SELECT status, COUNT(*) AS cnt FROM reservations GROUP BY status";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                String st = rs.getString("status");
                if (st != null) {
                    counts.put(st.toLowerCase(Locale.ROOT), rs.getInt("cnt"));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return counts;
    }

    public List<Map<String, Object>> getDailyReservationTrendByStore(int storeId, int days) {
        int safeDays = Math.max(1, Math.min(31, days));
        ZoneId zoneWib = ZoneId.of("Asia/Jakarta");
        Locale localeId = new Locale("id", "ID");
        DateTimeFormatter keyFmt = DateTimeFormatter.ISO_LOCAL_DATE;
        DateTimeFormatter dayFmt = DateTimeFormatter.ofPattern("EEE", localeId);
        DateTimeFormatter dateFmt = DateTimeFormatter.ofPattern("dd MMM", localeId);

        LocalDate today = LocalDate.now(zoneWib);
        LocalDate start = today.minusDays(safeDays - 1L);

        Map<String, int[]> ordersByDate = new HashMap<>();
        Map<String, Long> revByDate = new HashMap<>();

        String sql = "SELECT DATE(created_at) AS tgl, "
                + "COUNT(*) AS jml_order, "
                + "COALESCE(SUM(CASE WHEN status = 'completed' THEN total_harga ELSE 0 END), 0) AS total_rev "
                + "FROM reservations "
                + "WHERE store_id = ? AND DATE(created_at) >= ? "
                + "GROUP BY DATE(created_at)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            ps.setString(2, start.format(keyFmt));
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String key = rs.getString("tgl");
                    if (key != null) {
                        ordersByDate.put(key, new int[]{rs.getInt("jml_order")});
                        revByDate.put(key, rs.getLong("total_rev"));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        List<Map<String, Object>> series = new ArrayList<>();
        for (int i = 0; i < safeDays; i++) {
            LocalDate d = start.plusDays(i);
            String key = d.format(keyFmt);
            int[] ordArr = ordersByDate.get(key);
            int ord = ordArr != null ? ordArr[0] : 0;
            long rev = revByDate.getOrDefault(key, 0L);

            Map<String, Object> point = new LinkedHashMap<>();
            point.put("label", d.format(dayFmt).replace(".", ""));
            point.put("dateLabel", d.format(dateFmt));
            point.put("orders", ord);
            point.put("revenue", rev);
            series.add(point);
        }
        return series;
    }

    public List<Map<String, Object>> getMonthlyReservationTrendByStore(int storeId, int months) {
        int safeMonths = Math.max(1, Math.min(12, months));
        ZoneId zoneWib = ZoneId.of("Asia/Jakarta");
        Locale localeId = new Locale("id", "ID");
        DateTimeFormatter keyFmt = DateTimeFormatter.ofPattern("yyyy-MM");
        DateTimeFormatter shortFmt = DateTimeFormatter.ofPattern("MMM", localeId);
        DateTimeFormatter fullFmt = DateTimeFormatter.ofPattern("MMM yyyy", localeId);

        YearMonth current = YearMonth.now(zoneWib);
        YearMonth start = current.minusMonths(safeMonths - 1L);

        Map<String, Integer> ordersByMonth = new HashMap<>();
        Map<String, Long> revByMonth = new HashMap<>();

        String sql = "SELECT DATE_FORMAT(created_at, '%Y-%m') AS bln, "
                + "COUNT(*) AS jml_order, "
                + "COALESCE(SUM(CASE WHEN status = 'completed' THEN total_harga ELSE 0 END), 0) AS total_rev "
                + "FROM reservations "
                + "WHERE store_id = ? AND created_at >= ? "
                + "GROUP BY DATE_FORMAT(created_at, '%Y-%m')";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, storeId);
            ps.setString(2, start.atDay(1).toString() + " 00:00:00");
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    String key = rs.getString("bln");
                    if (key != null) {
                        ordersByMonth.put(key, rs.getInt("jml_order"));
                        revByMonth.put(key, rs.getLong("total_rev"));
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        List<Map<String, Object>> series = new ArrayList<>();
        for (int i = 0; i < safeMonths; i++) {
            YearMonth ym = start.plusMonths(i);
            String key = ym.format(keyFmt);
            Map<String, Object> point = new LinkedHashMap<>();
            point.put("label", ym.format(shortFmt).replace(".", ""));
            point.put("dateLabel", ym.format(fullFmt));
            point.put("orders", ordersByMonth.getOrDefault(key, 0));
            point.put("revenue", revByMonth.getOrDefault(key, 0L));
            series.add(point);
        }
        return series;
    }

    public Map<String, Integer> getCountsByStore(int storeId) {
        Map<String, Integer> counts = new HashMap<>();
        counts.put("pending", JDBC.executeScalarInt("SELECT COUNT(*) FROM reservations WHERE store_id=? AND status='pending'", storeId));
        counts.put("ready", JDBC.executeScalarInt("SELECT COUNT(*) FROM reservations WHERE store_id=? AND status='ready'", storeId));
        counts.put("completed", JDBC.executeScalarInt("SELECT COUNT(*) FROM reservations WHERE store_id=? AND status='completed'", storeId));
        return counts;
    }

    public int countAll() {
        return JDBC.executeScalarInt("SELECT COUNT(*) FROM reservations");
    }

    public int countActiveAll() {
        return JDBC.executeScalarInt("SELECT COUNT(*) FROM reservations WHERE status IN ('pending', 'ready')");
    }

    @Override
    public int insert(Reservasi r) throws SQLException {
        String sql = "INSERT INTO reservations (kode_reservasi, user_id, store_id, product_id, jumlah, total_harga, durasi_menit, metode_bayar, status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, r.getKodeReservasi());
            ps.setInt(2, r.getUserId());
            ps.setInt(3, r.getStoreId());
            ps.setInt(4, r.getProductId());
            ps.setInt(5, r.getJumlah());
            ps.setInt(6, r.getTotalHarga());
            ps.setInt(7, r.getDurasiMenit());
            ps.setString(8, r.getMetodeBayar());
            ps.setString(9, r.getStatus());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }
        }
        return 0;
    }

    @Override
    public boolean update(Reservasi r) throws SQLException {
        String sql = "UPDATE reservations SET status = ? WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setString(1, r.getStatus());
            ps.setInt(2, r.getId());
            return ps.executeUpdate() > 0;
        }
    }

    @Override
    public boolean delete(int id) throws SQLException {
        String sql = "DELETE FROM reservations WHERE id = ?";
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}
