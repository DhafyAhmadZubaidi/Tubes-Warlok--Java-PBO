# WarLok PBO — Ekosistem Warung Lokal Kampus (Java Web Application & Servlet)

Proyek Tugas Besar **Pemrograman Berorientasi Objek (PBO)** berbasis **Java Web Application & Java Servlet (Tanpa Framework)** di **Apache NetBeans**, mengadaptasi penuh UI/UX **Tailwind CSS** dan multi-peran pengguna dari [Tubes-Warlok--Laravel](https://github.com/DhafyAhmadZubaidi/Tubes-Warlok--Laravel.git) dengan database MySQL **`PBO_warlok`** di phpMyAdmin.

## Pembagian Role & Fitur

1. **Admin (`admin`)**
   - **Dashboard Governance**: Statistik ekosistem real-time, daftar toko kelontong & jam operasional, serta pemantauan laporan akurasi komunitas.
   - **Kelola Akun & User Role**: Filter akun, ubah role pengguna (`Konsumen` <-> `Merchant`), serta aktifkan/nonaktifkan akun dengan verifikasi 2 tahap.
2. **Konsumen (`konsumen`)**
   - **Dashboard**: Kartu member digital, ringkasan reservasi aktif, warung terdekat, dan aktivitas komunitas.
   - **Showcase & Peta Leaflet**: Pencarian barang berdasarkan radius Haversine, filter kategori & jam operasional warung, peta interaktif Leaflet.js, komparasi harga hingga 3 produk, dan tambah keranjang asynchronous via **JavaScript ES6 OOP** ke REST API Java (`/api/cart/add`).
   - **Keranjang & Reservasi Barang**: Pengelompokan keranjang per warung, checkout 2-tahap untuk kunci (*hold*) stok 15/30/60 menit dalam transaksi JDBC atomik, serta penyelesaian/pembatalan tiket.
   - **Ulasan Pembeli Terverifikasi & Profil**: Tombol **Beri Ulasan** muncul otomatis seperti e-commerce setelah transaksi reservasi selesai diambil, dengan penilaian terpisah untuk **Rating Toko** (wajib) dan **Rating Produk** (opsional / bebas diisi atau dikosongkan, anti-rating sembarangan), upload foto profil, serta beralih role menjadi Merchant.
3. **Merchant (`merchant`)**
   - **Dashboard**: Digital Merchant Card, quick-toggle Buka/Tutup warung, grafik interaktif tren kunjungan mahasiswa, antrean reservasi masuk, ringkasan rating produk & toko, dan peringatan stok menipis.
   - **Kelola Toko**: Pengaturan jam kerja WIB, pemilih koordinat peta Leaflet *drag-and-drop*, serta CRUD master produk dengan foto hybrid (upload JPG/PNG, link URL, atau katalog bawaan) dan quick-toggle status etalase.
   - **Reservasi Masuk, Review Ulasan & Profil**: Terima/Selesai Ambil/Tolak tiket reservasi, balas ulasan pembeli terverifikasi, pantau rekap **Rating Produk** dan **Rating Toko** secara terpisah, serta pengaturan profil & peralihan role.

## Daftar Akun Default (`PBO_warlok`)

| Role | Username | Password | Status / Toko |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin` | `WarlokPro123` | Aktif |
| **Konsumen** | `Dhafy` | `12345678` | Aktif |
| **Merchant 1** | `warungberkah` | `12345678` | Aktif (Warung Berkah Bojongsoang) |
| **Merchant 2** | `kiosmajujaya` | `12345678` | Aktif (Kios Maju Jaya) |
| **Merchant 3** | `sembakomandiri` | `12345678` | Aktif (Toko Sembako Mandiri) |

## Cara Menjalankan di Apache NetBeans

1. Pastikan **MySQL** dan **Tomcat** pada **XAMPP Control Panel** aktif.
2. Import file `database/PBO_warlok.sql` ke phpMyAdmin (`http://localhost/phpmyadmin`) agar database `PBO_warlok` beserta data awal terbentuk.
3. Buka **Apache NetBeans** -> klik **File > Open Project...** -> pilih folder hasil clone `Tubes-Warlok--Java-PBO`.
   *(Driver `mysql-connector-java-8.0.27.jar` sudah dibundel otomatis di folder `lib/`, jadi tidak perlu tambah JAR manual.)*
4. Klik kanan project **`WarlokPBO`** -> pilih **Run** (atau tekan `F6`).
5. Browser akan terbuka otomatis di `http://localhost:8080/WarlokPBO/login`.

## Pembagian Branch Tim (Kolaborasi GitHub)

| Anggota Tim | Fitur | Nama Branch |
| :--- | :--- | :--- |
| **Dhafy Ahmad Zubaidi** | Inventaris Barang | `dhafy-inventaris` |
| **Rayfito Krisan Widjaya** | Showcase Barang | `rayfito-showcase` |
| **I Putu Gede Agastya Krisna Widharta** | Dashboard | `agastya-dashboard` |
| **Muhammad Sayyid** | Ulasan | `sayyid-ulasan` |
| **William Peter Vanx Najoan** | Authentikasi User | `william-auth` |
| **Rakha Abdillah Alkautsar** | Reservasi Barang / Keranjang | `rakha-reservasi` |

### Cara Clone & Edit di Branch Masing-Masing

```bash
# 1. Clone repository
git clone https://github.com/DhafyAhmadZubaidi/Tubes-Warlok--Java-PBO.git
cd Tubes-Warlok--Java-PBO

# 2. Pindah ke branch masing-masing (contoh: rayfito-showcase)
git checkout rayfito-showcase

# 3. Setelah selesai edit kode, simpan dan push ke branch masing-masing
git add .
git commit -m "Update fitur showcase"
git push origin rayfito-showcase
```

> **Catatan:** Jangan langsung push perubahan ke `main`. Kerjakan di branch masing-masing lalu buat **Pull Request** ke `main` di GitHub.

## Endpoint REST JSON Backend API

- `GET /WarlokPBO/api/showcase` — JSON daftar warung aktif beserta katalog produk.
- `GET /WarlokPBO/api/stores` — JSON daftar warung, jam kerja, dan koordinat Leaflet.
- `GET /WarlokPBO/api/stats` — JSON ringkasan metrik ekosistem WarLok.
- `GET /WarlokPBO/api/cart` — JSON ringkasan keranjang konsumen aktif.
- `POST /WarlokPBO/api/cart/add` — JSON tambah barang ke keranjang reservasi (dipanggil oleh kelas ES6 OOP `WarlokApiClient` di `web/assets/js/warlok-oop.js`).
