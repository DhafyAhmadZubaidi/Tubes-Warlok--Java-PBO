-- ============================================================================
-- WarLok PBO (Java Web Application & Servlet) Database Schema & Seeder
-- Database Name : PBO_warlok (XAMPP MySQL / MariaDB / phpMyAdmin)
-- ============================================================================
-- Daftar Akun Default (Sama dengan Tubes-Warlok--Laravel):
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
  `vote_sesuai` INT NOT NULL DEFAULT 0,
  `vote_kosong` INT NOT NULL DEFAULT 0,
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
  KEY `idx_reservations_store_status_updated` (`store_id`, `status`, `updated_at`),
  CONSTRAINT `fk_reservations_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reservations_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reservations_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. TABEL REVIEWS (Ulasan Pelayanan & Laporan Akurasi Stok)
CREATE TABLE `reviews` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `store_id` INT UNSIGNED NOT NULL,
  `reservation_id` INT UNSIGNED DEFAULT NULL,
  `product_id` INT UNSIGNED DEFAULT NULL,
  `rating` INT NOT NULL DEFAULT 5,
  `rating_produk` TINYINT UNSIGNED DEFAULT NULL,
  `status_akurasi` VARCHAR(255) NOT NULL,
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
  KEY `idx_reviews_store_created` (`store_id`, `created_at`),
  CONSTRAINT `fk_reviews_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_store` FOREIGN KEY (`store_id`) REFERENCES `stores` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_reviews_reservation` FOREIGN KEY (`reservation_id`) REFERENCES `reservations` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_reviews_product` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================================
-- DATA SEEDER AWAL (SHA-256 Password Hash)
-- ============================================================================

INSERT INTO `users` (`id`, `name`, `username`, `email`, `password`, `role`, `status_verifikasi`, `alamat`, `no_identitas`) VALUES
(1, 'Administrator WarLok', 'admin', 'admin@warlok.id', '1fb62ee790e76ecf9d44623490851b9102f2ec6ee8f6da2b56c19cd971ba44a1', 'admin', 'approved', 'Gedung Admin WarLok', 'ADM-001'),
(2, 'Dhafy', 'Dhafy', 'dhafy@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'konsumen', 'approved', 'Jl. Telekomunikasi Bojongsoang', 'NIM-1301220001'),
(3, 'Pemilik Warung Berkah', 'warungberkah', 'warungberkah@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Telekomunikasi No. 1', 'NIB-3204000001'),
(4, 'Pemilik Kios Maju Jaya', 'kiosmajujaya', 'kiosmajujaya@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Buahbatu No. 45', 'NIB-3204000002'),
(5, 'Pemilik Toko Sembako Mandiri', 'sembakomandiri', 'sembakomandiri@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Dayeuhkolot No. 12', 'NIB-3204000003'),
(6, 'Pemilik Warung Bu Hj. Siti', 'warungsiti', 'warungsiti@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Sukapura No. 18', 'NIB-3204000004'),
(7, 'Pemilik Warung Madura 24 Jam PGA', 'warungmadurapga', 'warungmadurapga@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Sukabirus PGA No. 7', 'NIB-3204000005'),
(8, 'Pemilik Kios Barokah Sukabirus', 'kiosbarokah', 'kiosbarokah@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Gg. Radio Sukabirus No. 22', 'NIB-3204000006'),
(9, 'Pemilik Toko Sumber Rezeki', 'sumberrezeki', 'sumberrezeki@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Raya Bojongsoang No. 88', 'NIB-3204000007'),
(10, 'Pemilik Warung Pak Asep Ciganitri', 'warungpakasep', 'warungpakasep@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Ciganitri Raya No. 31', 'NIB-3204000008'),
(11, 'Pemilik Minimarket Lokal Podomoro', 'lokalpodomoro', 'lokalpodomoro@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Terusan Buahbatu No. 112', 'NIB-3204000009'),
(12, 'Pemilik Warung Kang Dedi', 'warungkangdedi', 'warungkangdedi@warlok.id', 'ef797c8118f02dfb649607dd5d3f8c7623048c9c063d532cc95c5ed7a898a64f', 'merchant', 'approved', 'Jl. Raya Dayeuhkolot No. 104', 'NIB-3204000010');

INSERT INTO `stores` (`id`, `user_id`, `nama_toko`, `alamat_koordinat`, `latitude`, `longitude`, `nomor_legalitas`, `jarak_meter`, `sudut_peta`, `is_buka`, `jam_buka`, `jam_tutup`, `hari_operasional`, `target_bulanan`) VALUES
(1, 3, 'Warung Berkah Bojongsoang', 'Jl. Telekomunikasi No. 1 (-6.9740, 107.6308)', -6.9740000, 107.6308000, 'NIB-3204000001', 150, 35, 1, '06:30', '22:00', 'Senin - Minggu', 20000000),
(2, 4, 'Kios Maju Jaya', 'Jl. Buahbatu No. 45 (-6.9712, 107.6338)', -6.9712000, 107.6338000, 'NIB-3204000002', 450, 145, 1, '07:00', '21:30', 'Senin - Sabtu', 18000000),
(3, 5, 'Toko Sembako Mandiri', 'Jl. Dayeuhkolot No. 12 (-6.9776, 107.6272)', -6.9776000, 107.6272000, 'NIB-3204000003', 750, 260, 1, '07:30', '22:30', 'Senin - Minggu', 25000000),
(4, 6, 'Warung Bu Hj. Siti', 'Jl. Sukapura No. 18 (-6.9705, 107.6285)', -6.9705000, 107.6285000, 'NIB-3204000004', 380, 310, 1, '06:00', '22:00', 'Senin - Minggu', 19000000),
(5, 7, 'Warung Madura 24 Jam PGA', 'Jl. Sukabirus PGA No. 7 (-6.9762, 107.6329)', -6.9762000, 107.6329000, 'NIB-3204000005', 420, 115, 1, '00:00', '23:59', 'Setiap Hari (24 Jam)', 28000000),
(6, 8, 'Kios Barokah Sukabirus', 'Gg. Radio Sukabirus No. 22 (-6.9788, 107.6345)', -6.9788000, 107.6345000, 'NIB-3204000006', 750, 130, 1, '06:30', '21:30', 'Senin - Minggu', 16500000),
(7, 9, 'Toko Kelontong Sumber Rezeki', 'Jl. Raya Bojongsoang No. 88 (-6.9685, 107.6378)', -6.9685000, 107.6378000, 'NIB-3204000007', 960, 65, 1, '07:00', '22:00', 'Senin - Sabtu', 22000000),
(8, 10, 'Warung Pak Asep Ciganitri', 'Jl. Ciganitri Raya No. 31 (-6.9795, 107.6415)', -6.9795000, 107.6415000, 'NIB-3204000008', 1400, 105, 1, '06:00', '21:00', 'Senin - Minggu', 17000000),
(9, 11, 'Minimarket Lokal Podomoro', 'Jl. Terusan Buahbatu No. 112 (-6.9652, 107.6392)', -6.9652000, 107.6392000, 'NIB-3204000009', 1310, 48, 1, '07:00', '23:00', 'Senin - Minggu', 32000000),
(10, 12, 'Warung Sembako Kang Dedi', 'Jl. Raya Dayeuhkolot No. 104 (-6.9854, 107.6225)', -6.9854000, 107.6225000, 'NIB-3204000010', 1610, 225, 1, '06:30', '21:30', 'Senin - Minggu', 21000000);

INSERT INTO `products` (`id`, `store_id`, `sku`, `nama_produk`, `kategori`, `satuan`, `harga`, `stok`, `stok_minimum`, `gambar`, `is_aktif`, `vote_sesuai`, `vote_kosong`) VALUES
(1, 1, 'WRK-001', 'Indomie Goreng 85g', 'Makanan instan', 'Bungkus (Satuan)', 3500, 40, 10, 'indomie goreng cabe ijo.jpeg', 1, 24, 0),
(2, 1, 'WRK-002', 'Beras Pandan Wangi', 'Bahan pokok', 'Karung 5kg', 72000, 3, 5, 'beras.jpeg', 1, 15, 0),
(3, 1, 'WRK-003', 'Air Mineral 600ml', 'Minuman', 'Botol', 4000, 0, 10, 'air kemasan.jpeg', 0, 8, 3),
(4, 2, 'KMJ-001', 'Telur Ayam Ras 1kg', 'Bahan pokok', 'Kilogram (kg)', 28000, 15, 5, 'telur.jpeg', 1, 19, 0),
(5, 2, 'KMJ-002', 'Sabun Cuci Piring 400ml', 'Kebersihan', 'Pouch', 12500, 4, 5, 'sabun.jpeg', 1, 11, 0),
(6, 3, 'TSM-001', 'Gas LPG 3kg', 'Bahan pokok', 'Tabung', 21000, 8, 5, 'gas-lpg-3kg.png', 1, 14, 1),
(7, 3, 'TSM-002', 'Kopi Sachet Renceng', 'Minuman', 'Renceng (10 Sachet)', 14000, 20, 5, 'kopi-sachet.jpg', 1, 16, 0),
(8, 1, 'WRK-004', 'Indomie Soto Mie 70g', 'Makanan instan', 'Bungkus (Satuan)', 3300, 55, 12, 'indomie soto.jpeg', 1, 18, 0),
(9, 1, 'WRK-005', 'Kopi Good Day Sachet Mix', 'Minuman', 'Renceng (10 Sachet)', 14500, 16, 5, 'kopi-sachet.jpg', 1, 13, 0),
(10, 2, 'KMJ-003', 'Indomie Goreng Cabe Ijo', 'Makanan instan', 'Bungkus (Satuan)', 3600, 32, 10, 'indomie goreng cabe ijo.jpeg', 1, 12, 0),
(11, 2, 'KMJ-004', 'Gas LPG 3kg Isi Ulang', 'Bahan pokok', 'Tabung', 21500, 6, 4, 'gas-lpg-3kg.png', 1, 10, 0),
(12, 3, 'TSM-003', 'Beras Premium Ramos 5kg', 'Bahan pokok', 'Karung 5kg', 69500, 12, 4, 'beras.jpeg', 1, 21, 0),
(13, 3, 'TSM-004', 'Air Mineral 600ml (Pack 6)', 'Minuman', 'Pack (6 Botol)', 21000, 18, 5, 'air kemasan.jpeg', 1, 15, 0),
(14, 4, 'WHS-001', 'Telur Ayam Negeri 1kg', 'Bahan pokok', 'Kilogram (kg)', 27500, 22, 6, 'telur.jpeg', 1, 25, 0),
(15, 4, 'WHS-002', 'Indomie Soto Mie 70g', 'Makanan instan', 'Bungkus (Satuan)', 3200, 60, 15, 'indomie soto.jpeg', 1, 19, 0),
(16, 4, 'WHS-003', 'Beras Pulen Cianjur 2kg', 'Bahan pokok', 'Plastik 2kg', 29000, 14, 5, 'beras.jpeg', 1, 17, 0),
(17, 4, 'WHS-004', 'Sabun Cuci Piring Jeruk Nipis', 'Kebersihan', 'Pouch 400ml', 11800, 11, 4, 'sabun.jpeg', 1, 12, 0),
(18, 5, 'WMD-001', 'Gas LPG 3kg Ready 24 Jam', 'Bahan pokok', 'Tabung', 22000, 15, 5, 'gas-lpg-3kg.png', 1, 31, 1),
(19, 5, 'WMD-002', 'Kopi Good Day Mocacinno Sachet', 'Minuman', 'Renceng (10 Sachet)', 13800, 28, 6, 'kopi-sachet.jpg', 1, 27, 0),
(20, 5, 'WMD-003', 'Air Mineral 600ml Dingin', 'Minuman', 'Botol 600ml', 3500, 48, 12, 'air kemasan.jpeg', 1, 29, 0),
(21, 5, 'WMD-004', 'Indomie Goreng 85g', 'Makanan instan', 'Bungkus (Satuan)', 3500, 75, 15, 'indomie goreng cabe ijo.jpeg', 1, 33, 0),
(22, 5, 'WMD-005', 'Minyak Goreng Pouch 1L', 'Bahan pokok', 'Pouch 1 Liter', 16500, 19, 5, 'minyak-goreng.png', 1, 14, 0),
(23, 6, 'KBS-001', 'Indomie Soto Mie (1 Dus Isi 40)', 'Makanan instan', 'Dus (40 Bungkus)', 118000, 6, 2, 'indomie soto.jpeg', 1, 16, 0),
(24, 6, 'KBS-002', 'Telur Ayam Ras 1/2 kg', 'Bahan pokok', 'Setengah kg', 14500, 24, 6, 'telur.jpeg', 1, 18, 0),
(25, 6, 'KBS-003', 'Kopi Sachet Chococinno', 'Minuman', 'Renceng (10 Sachet)', 14200, 15, 5, 'kopi-sachet.jpg', 1, 11, 0),
(26, 6, 'KBS-004', 'Gula Pasir Putih 1kg', 'Bahan pokok', 'Bungkus 1kg', 17500, 13, 5, 'gula-pasir.jpg', 1, 9, 0),
(27, 7, 'TSR-001', 'Beras Rojo Lele 5kg', 'Bahan pokok', 'Karung 5kg', 71000, 10, 3, 'beras.jpeg', 1, 20, 0),
(28, 7, 'TSR-002', 'Sabun Cuci Piring Ekonomis 750ml', 'Kebersihan', 'Pouch 750ml', 18500, 9, 4, 'sabun.jpeg', 1, 13, 0),
(29, 7, 'TSR-003', 'Gas LPG 3kg Pertamina', 'Bahan pokok', 'Tabung', 20500, 5, 4, 'gas-lpg-3kg.png', 1, 22, 0),
(30, 7, 'TSR-004', 'Deterjen Bubuk Kos 800g', 'Kebersihan', 'Bungkus 800g', 19000, 14, 5, 'deterjen-bubuk.png', 1, 10, 0),
(31, 8, 'WPA-001', 'Telur Ayam Segar 1kg', 'Bahan pokok', 'Kilogram (kg)', 27000, 18, 5, 'telur.jpeg', 1, 17, 0),
(32, 8, 'WPA-002', 'Indomie Goreng Cabe Ijo', 'Makanan instan', 'Bungkus (Satuan)', 3400, 45, 10, 'indomie goreng cabe ijo.jpeg', 1, 15, 0),
(33, 8, 'WPA-003', 'Air Mineral 1.5 Liter', 'Minuman', 'Botol 1.5L', 6500, 26, 8, 'air kemasan.jpeg', 1, 14, 0),
(34, 8, 'WPA-004', 'Teh Celup Kotak Isi 25', 'Minuman', 'Kotak', 8500, 17, 5, 'teh-celup.png', 1, 8, 0),
(35, 9, 'MLP-001', 'Air Mineral 600ml (1 Dus 24)', 'Minuman', 'Dus (24 Botol)', 52000, 11, 3, 'air kemasan.jpeg', 1, 23, 0),
(36, 9, 'MLP-002', 'Kopi Sachet Varian Lengkap', 'Minuman', 'Renceng (10 Sachet)', 14000, 30, 8, 'kopi-sachet.jpg', 1, 20, 0),
(37, 9, 'MLP-003', 'Sabun Cuci Piring Lime 400ml', 'Kebersihan', 'Pouch', 12000, 16, 5, 'sabun.jpeg', 1, 15, 0),
(38, 9, 'MLP-004', 'Susu UHT Full Cream 1 Liter', 'Minuman', 'Kotak 1L', 19500, 12, 4, 'susu-uht.png', 1, 14, 0),
(39, 10, 'WKD-001', 'Beras Setra Ramos 5kg', 'Bahan pokok', 'Karung 5kg', 68500, 14, 4, 'beras.jpeg', 1, 19, 0),
(40, 10, 'WKD-002', 'Gas LPG 3kg Subsidi', 'Bahan pokok', 'Tabung', 20000, 7, 3, 'gas-lpg-3kg.png', 1, 21, 0),
(41, 10, 'WKD-003', 'Indomie Soto Mie 70g', 'Makanan instan', 'Bungkus (Satuan)', 3250, 50, 10, 'indomie soto.jpeg', 1, 16, 0),
(42, 10, 'WKD-004', 'Tisu Wajah 250 Sheet', 'Kebutuhan Kos', 'Pack', 11000, 20, 5, 'tisu-wajah.png', 1, 12, 0);

INSERT INTO `reservations` (`id`, `kode_reservasi`, `user_id`, `store_id`, `product_id`, `jumlah`, `total_harga`, `durasi_menit`, `metode_bayar`, `status`, `batas_ambil`, `created_at`, `updated_at`) VALUES
(1, 'WLK-8821', 2, 1, 1, 2, 7000, 30, 'Tunai / QRIS di Warung', 'ready', DATE_ADD(NOW(), INTERVAL 30 MINUTE), NOW(), NOW()),
(2, 'WLK-8822', 2, 2, 4, 1, 28000, 30, 'Bayar Tunai di Tempat', 'completed', DATE_SUB(NOW(), INTERVAL 60 MINUTE), DATE_SUB(NOW(), INTERVAL 2 HOUR), DATE_SUB(NOW(), INTERVAL 1 HOUR)),
(3, 'WLK-8823', 2, 1, 2, 1, 72000, 30, 'Tunai / QRIS di Warung', 'completed', DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY), DATE_SUB(NOW(), INTERVAL 1 DAY)),
(4, 'WLK-8824', 2, 1, 8, 5, 16500, 30, 'Bayar Tunai di Tempat', 'completed', DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
(5, 'WLK-8825', 2, 1, 9, 2, 29000, 30, 'Tunai / QRIS di Warung', 'completed', DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY), DATE_SUB(NOW(), INTERVAL 3 DAY)),
(6, 'WLK-8826', 2, 1, 1, 10, 35000, 30, 'Bayar Tunai di Tempat', 'completed', DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY), DATE_SUB(NOW(), INTERVAL 4 DAY)),
(7, 'WLK-8827', 2, 1, 2, 1, 72000, 60, 'Tunai / QRIS di Warung', 'completed', DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY)),
(8, 'WLK-8828', 2, 1, 8, 3, 9900, 15, 'Bayar Tunai di Tempat', 'cancelled', DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY), DATE_SUB(NOW(), INTERVAL 5 DAY)),
(9, 'WLK-8829', 2, 3, 6, 1, 21000, 30, 'Tunai / QRIS di Warung', 'completed', DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY), DATE_SUB(NOW(), INTERVAL 2 DAY)),
(10, 'WLK-8830', 2, 1, 9, 1, 14500, 30, 'Tunai / QRIS di Warung', 'pending', DATE_ADD(NOW(), INTERVAL 45 MINUTE), NOW(), NOW()),
(11, 'WLK-8831', 2, 1, 1, 4, 14000, 30, 'Bayar Tunai di Tempat', 'completed', DATE_SUB(NOW(), INTERVAL 20 MINUTE), DATE_SUB(NOW(), INTERVAL 40 MINUTE), DATE_SUB(NOW(), INTERVAL 15 MINUTE));

INSERT INTO `reviews` (`id`, `user_id`, `store_id`, `rating`, `status_akurasi`, `komentar`, `balasan_merchant`, `dibalas_pada`) VALUES
(1, 2, 1, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Stok Indomie Goreng dan Beras Pandan Wangi di Warung Berkah Bojongsoang sangat akurat sesuai aplikasi.', 'Terima kasih atas ulasannya, ditunggu kunjungan berikutnya di Warung Berkah Bojongsoang.', DATE_SUB(NOW(), INTERVAL 30 MINUTE)),
(2, 2, 2, 4, 'Stok & Harga Akurat Sesuai Aplikasi', 'Telur ayam segar dan sabun cuci piring di Kios Maju Jaya selalu sesuai harga katalog.', NULL, NULL),
(3, 2, 3, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Gas LPG 3kg dan kopi sachet di Toko Sembako Mandiri selalu ready, sangat membantu anak kos.', NULL, NULL),
(4, 2, 4, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Warung Bu Hj. Siti ramah banget, telur dan beras 2kg pas buat kebutuhan kos mingguan.', NULL, NULL),
(5, 2, 5, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Penyelamat tengah malam! Buka 24 jam, air mineral dingin dan kopi sachet selalu tersedia.', NULL, NULL),
(6, 2, 6, 4, 'Stok & Harga Akurat Sesuai Aplikasi', 'Harga Indomie satu dus di Kios Barokah Sukabirus paling hemat di sekitar gang Radio.', NULL, NULL),
(7, 2, 7, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Gas LPG 3kg di Sumber Rezeki harganya bersahabat dan stoknya update.', NULL, NULL),
(8, 2, 8, 4, 'Stok & Harga Akurat Sesuai Aplikasi', 'Telur ayam segar di Warung Pak Asep Ciganitri murah dan pelayanan cepat.', NULL, NULL),
(9, 2, 9, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Minimarket Lokal Podomoro lengkap banget, stok air mineral dus selalu aman.', NULL, NULL),
(10, 2, 10, 5, 'Stok & Harga Akurat Sesuai Aplikasi', 'Beras 5kg dan Gas LPG 3kg di Warung Kang Dedi harganya paling murah di Dayeuhkolot.', NULL, NULL),
(11, 2, 1, 3, 'Stok Kosong Saat Dikunjungi', 'Air Mineral 600ml sempat kosong di etalase saat sore hari, mohon stoknya segera diperbarui.', NULL, NULL),
(12, 2, 3, 3, 'Harga Berbeda di Lokasi', 'Harga Gas LPG 3kg tercatat Rp 21.000 di aplikasi namun di toko Rp 22.000.', 'Terima kasih koreksinya, harga katalog segera kami sesuaikan.', DATE_SUB(NOW(), INTERVAL 10 MINUTE));

SET FOREIGN_KEY_CHECKS = 1;
