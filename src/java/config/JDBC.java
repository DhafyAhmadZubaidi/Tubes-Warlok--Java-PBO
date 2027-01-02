package config;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

/**
 * Konfigurasi koneksi JDBC murni ke database MySQL phpMyAdmin: PBO_warlok.
 * Memenuhi rubrik: JDBC / Database, Static, Overloading, & AutoCloseable resource management.
 */
public class JDBC implements AutoCloseable {

    private static final String URL = "jdbc:mysql://localhost:3306/PBO_warlok"
            + "?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Jakarta&characterEncoding=UTF-8";
    private static final String USER = "root";
    private static final String PASS = "";

    private Connection con;
    public boolean isConnected;
    public String message;

    public JDBC() {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
            con = DriverManager.getConnection(URL, USER, PASS);
            isConnected = true;
            message = "DB PBO_warlok connected";
        } catch (ClassNotFoundException | SQLException e) {
            isConnected = false;
            message = e.getMessage();
        }
    }

    public Connection getConnection() throws SQLException {
        if (!isConnected || con == null || con.isClosed()) {
            throw new SQLException("Gagal terhubung ke database PBO_warlok: " + message);
        }
        return con;
    }

    // Method Overloading 1: Hitung jumlah baris tanpa parameter
    public static int executeScalarInt(String sql) {
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    // Method Overloading 2: Hitung jumlah baris dengan parameter dinamis
    public static int executeScalarInt(String sql, Object... params) {
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public static long executeScalarLong(String sql) {
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                return rs.getLong(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0L;
    }

    public static long executeScalarLong(String sql, Object... params) {
        try (JDBC db = new JDBC();
             PreparedStatement ps = db.getConnection().prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return rs.getLong(1);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0L;
    }

    public void disconnect() {
        try {
            if (con != null && !con.isClosed()) {
                con.close();
                isConnected = false;
                message = "DB disconnected";
            }
        } catch (SQLException e) {
            message = e.getMessage();
        }
    }

    @Override
    public void close() {
        disconnect();
    }
}
