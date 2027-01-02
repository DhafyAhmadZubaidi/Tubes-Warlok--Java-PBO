-- ============================================================================
-- WarLok PBO (Java Web Application & Servlet) Database Schema & Seeder
-- Database Name : PBO_warlok (XAMPP MySQL / MariaDB / phpMyAdmin)
-- Branch        : sayyid-ulasan (Rating Produk & Toko Terpisah + Verified Purchase)
-- ============================================================================
-- Daftar Akun Default:
-- 1. Admin      : username = admin          | password = WarlokPro123
-- 2. Konsumen   : username = Dhafy          | password = 12345678
-- 3. Merchant 1 : username = warungberkah   | password = 12345678 (Warung Berkah Bojongsoang)
-- 4. Merchant 2 : username = kiosmajujaya   | password = 12345678 (Kios Maju Jaya)
-- 5. Merchant 3 : username = sembakomandiri | password = 12345678 (Toko Sembako Mandiri)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `PBO_warlok`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `PBO_warlok`;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `cart_items`;
DROP TABLE IF EXISTS `reviews`;
DROP TABLE IF EXISTS `reservations`;
DROP TABLE IF EXISTS `products`;
DROP TABLE IF EXISTS `stores`;
DROP TABLE IF EXISTS `users`;

-- 1. TABEL USERS (Admin, Konsumen, Merchant)
CREATE TABLE `users` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(255) NOT NULL,
  `username` VARCHAR(100) NOT NULL,
  `email` VARCHAR(255) NOT NULL,
  `password` VARCHAR(255) NOT NULL,
  `role` ENUM('admin','merchant','konsumen') NOT NULL DEFAULT 'konsumen',
  `status_verifikasi` ENUM('pending','approved','rejected') NOT NULL DEFAULT 'approved',
  `alamat` VARCHAR(255) DEFAULT NULL,
  `no_identitas` VARCHAR(100) DEFAULT NULL,
  `foto_profil` VARCHAR(500) DEFAULT NULL,
  `catatan_verifikasi` VARCHAR(255) DEFAULT NULL,
  `status_login` VARCHAR(20) NOT NULL DEFAULT 'Offline',
  `last_login` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`),
  UNIQUE KEY `uq_users_email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. TABEL STORES (Toko / Warung Lokal Kampus)
CREATE TABLE `stores` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `nama_toko` VARCHAR(255) NOT NULL,
  `alamat_koordinat` VARCHAR(255) NOT NULL,
  `latitude` DECIMAL(10,7) NOT NULL DEFAULT -6.9740000,
  `longitude` DECIMAL(10,7) NOT NULL DEFAULT 107.6308000,
  `nomor_legalitas` VARCHAR(100) NOT NULL,
  `jarak_meter` INT NOT NULL DEFAULT 250,
  `sudut_peta` INT NOT NULL DEFAULT 45,
  `is_buka` TINYINT(1) NOT NULL DEFAULT 1,
  `jam_buka` VARCHAR(10) NOT NULL DEFAULT '07:00',
  `jam_tutup` VARCHAR(10) NOT NULL DEFAULT '22:00',
  `hari_operasional` VARCHAR(100) NOT NULL DEFAULT 'Senin - Minggu',
  `target_bulanan` BIGINT NOT NULL DEFAULT 20000000,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_stores_user_id` (`user_id`),
  CONSTRAINT `fk_stores_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. TABEL PRODUCTS (Master Katalog & Inventaris Produk Warung)
CREATE TABLE `products` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `store_id` INT UNSIGNED NOT NULL,
  `sku` VARCHAR(100) NOT NULL,
  `nama_produk` VARCHAR(255) NOT NULL,
  `kategori` VARCHAR(100) NOT NULL DEFAULT 'Bahan pokok',
  `satuan` VARCHAR(100) NOT NULL DEFAULT 'Bungkus (Satuan)',
  `harga` INT NOT NULL,
  `stok` INT NOT NULL DEFAULT 0,
  `stok_minimum` INT NOT NULL DEFAULT 5,
  `gambar` VARCHAR(500) DEFAULT NULL,
  `is_aktif` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_products_store_id` (`store_id`),
  CONSTRAINT `fk_products_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. TABEL CART_ITEMS (Keranjang Reservasi Konsumen)
CREATE TABLE `cart_items` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `store_id` INT UNSIGNED NOT NULL,
  `product_id` INT UNSIGNED NOT NULL,
  `jumlah` INT NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_cart_user_product` (`user_id`, `product_id`),
  KEY `idx_cart_store_id` (`store_id`),
  KEY `idx_cart_product_id` (`product_id`),
  CONSTRAINT `fk_cart_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cart_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_cart_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. TABEL RESERVATIONS (Tiket Hold-Stok & Pick-Up di Warung)
CREATE TABLE `reservations` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode_reservasi` VARCHAR(50) NOT NULL,
  `user_id` INT UNSIGNED NOT NULL,
  `store_id` INT UNSIGNED NOT NULL,
  `product_id` INT UNSIGNED NOT NULL,
  `jumlah` INT NOT NULL,
  `total_harga` INT NOT NULL,
  `durasi_menit` INT NOT NULL DEFAULT 30,
  `metode_bayar` VARCHAR(100) NOT NULL DEFAULT 'Tunai / QRIS di Warung',
  `status` ENUM('pending','ready','completed','rejected','cancelled') NOT NULL DEFAULT 'pending',
  `batas_ambil` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_reservations_kode` (`kode_reservasi`),
  KEY `idx_reservations_user_id` (`user_id`),
  KEY `idx_reservations_store_id` (`store_id`),
  KEY `idx_reservations_product_id` (`product_id`),
  CONSTRAINT `fk_reservations_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reservations_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reservations_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. TABEL REVIEWS (Ulasan Pembeli Terverifikasi: Rating Toko Wajib & Rating Produk Opsional Terpisah)
CREATE TABLE `reviews` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `reservation_id` INT UNSIGNED NOT NULL,
  `user_id` INT UNSIGNED NOT NULL,
  `store_id` INT UNSIGNED NOT NULL,
  `product_id` INT UNSIGNED NOT NULL,
  `rating_toko` INT NOT NULL DEFAULT 5,
  `rating_produk` INT NULL DEFAULT NULL,
  `status_akurasi` VARCHAR(255) NOT NULL,
  `komentar_produk` TEXT NULL DEFAULT NULL,
  `komentar` TEXT NOT NULL,
  `balasan_merchant` TEXT DEFAULT NULL,
  `dibalas_pada` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_reviews_reservation` (`reservation_id`),
  KEY `idx_reviews_user_id` (`user_id`),
  KEY `idx_reviews_store_id` (`store_id`),
  KEY `idx_reviews_product_id` (`product_id`),
  CONSTRAINT `fk_reviews_reservation` FOREIGN KEY (`reservation_id`) REFERENCES `reservations` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- DATA SEEDER AWAL (SHA-256 Password Hash)
-- ============================================================================

INSERT INTO `users` (`id`, `name`, `username`, `email`, `password`, `role`, `status_verifikasi`, `alamat`, `no_identitas`) VALUES
(1, 'Administrator WarLok', 'admin', 'admin@warlok.id', '1fb62ee790e76ecf9d44623490851b9102f2ec6ee8f6da2b56c19cd971ba44a1', 'admin', 'approved', 'Gedung Admin WarLok', 'ADM-001'),
(2, 'Dhafy', 'Dhafy', 'dhafy@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'konsumen', 'approved', 'Jl. Telekomunikasi Bojongsoang', 'NIM-1301220001'),
(3, 'Pemilik Warung Berkah', 'warungberkah', 'warungberkah@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Telekomunikasi No. 1', 'NIB-3204000001'),
(4, 'Pemilik Kios Maju Jaya', 'kiosmajujaya', 'kiosmajujaya@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Buahbatu No. 45', 'NIB-3204000002'),
(5, 'Pemilik Toko Sembako Mandiri', 'sembakomandiri', 'sembakomandiri@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Dayeuhkolot No. 12', 'NIB-3204000003');

INSERT INTO `stores` (`id`, `user_id`, `nama_toko`, `alamat_koordinat`, `latitude`, `longitude`, `nomor_legalitas`, `jarak_meter`, `sudut_peta`, `is_buka`, `jam_buka`, `jam_tutup`, `hari_operasional`, `target_bulanan`) VALUES
(1, 3, 'Warung Berkah Bojongsoang', 'Jl. Telekomunikasi No. 1 (-6.9740, 107.6308)', -6.9740000, 107.6308000, 'NIB-3204000001', 150, 35, 1, '06:30', '22:00', 'Senin - Minggu', 20000000),
(2, 4, 'Kios Maju Jaya', 'Jl. Buahbatu No. 45 (-6.9712, 107.6338)', -6.9712000, 107.6338000, 'NIB-3204000002', 450, 145, 1, '07:00', '21:30', 'Senin - Sabtu', 18000000),
(3, 5, 'Toko Sembako Mandiri', 'Jl. Dayeuhkolot No. 12 (-6.9776, 107.6272)', -6.9776000, 107.6272000, 'NIB-3204000003', 750, 260, 1, '07:30', '22:30', 'Senin - Minggu', 25000000);

INSERT INTO `products` (`id`, `store_id`, `sku`, `nama_produk`, `kategori`, `satuan`, `harga`, `stok`, `stok_minimum`, `gambar`, `is_aktif`) VALUES
(1, 1, 'WRK-001', 'Indomie Goreng 85g', 'Makanan instan', 'Bungkus (Satuan)', 3500, 40, 10, 'indomie goreng cabe ijo.jpeg', 1),
(2, 1, 'WRK-002', 'Beras Pandan Wangi', 'Bahan pokok', 'Karung 5kg', 72000, 3, 5, 'beras.jpeg', 1),
(3, 1, 'WRK-003', 'Air Mineral 600ml', 'Minuman', 'Botol', 4000, 0, 10, 'air kemasan.jpeg', 0),
(4, 2, 'KMJ-001', 'Telur Ayam Ras 1kg', 'Bahan pokok', 'Kilogram (kg)', 28000, 15, 5, 'telur.jpeg', 1),
(5, 2, 'KMJ-002', 'Sabun Cuci Piring 400ml', 'Kebersihan', 'Pouch', 12500, 4, 5, 'sabun.jpeg', 1),
(6, 3, 'TSM-001', 'Gas LPG 3kg', 'Bahan pokok', 'Tabung', 21000, 8, 5, NULL, 1),
(7, 3, 'TSM-002', 'Kopi Sachet Renceng', 'Minuman', 'Renceng (10 Sachet)', 14000, 20, 5, NULL, 1);

-- Tiket 1 (ready): belum selesai -> belum bisa diulas
-- Tiket 2 (completed): selesai & belum diulas -> tombol "Beri Ulasan" langsung muncul!
-- Tiket 3 (completed): selesai & sudah diulas -> muncul badge "Sudah Diulas"
INSERT INTO `reservations` (`id`, `kode_reservasi`, `user_id`, `store_id`, `product_id`, `jumlah`, `total_harga`, `durasi_menit`, `metode_bayar`, `status`, `batas_ambil`) VALUES
(1, 'WLK-8821', 2, 1, 1, 2, 7000, 30, 'Tunai / QRIS di Warung', 'ready', DATE_ADD(NOW(), INTERVAL 30 MINUTE)),
(2, 'WLK-8822', 2, 2, 4, 1, 28000, 30, 'Bayar Tunai di Tempat', 'completed', DATE_SUB(NOW(), INTERVAL 60 MINUTE)),
(3, 'WLK-8820', 2, 1, 1, 3, 10500, 30, 'Tunai / QRIS di Warung', 'completed', DATE_SUB(NOW(), INTERVAL 180 MINUTE));

INSERT INTO `reviews` (`id`, `reservation_id`, `user_id`, `store_id`, `product_id`, `rating_toko`, `rating_produk`, `status_akurasi`, `komentar_produk`, `komentar`, `balasan_merchant`, `dibalas_pada`) VALUES
(1, 3, 2, 1, 1, 5, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Kemasan Indomie Goreng masih utuh, tanggal kedaluwarsa panjang, dan kondisi barang sangat baik.', 'Pelayanan Warung Berkah Bojongsoang ramah, stok dan harga sangat akurat sesuai aplikasi.', 'Terima kasih atas ulasannya, ditunggu kunjungan berikutnya di Warung Berkah Bojongsoang.', DATE_SUB(NOW(), INTERVAL 30 MINUTE));

SET FOREIGN_KEY_CHECKS = 1;
