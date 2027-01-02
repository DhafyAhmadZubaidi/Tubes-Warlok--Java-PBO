<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.util.Map" %>
<%@ page import="model.Store" %>
<%@ page import="model.Ulasan" %>
<%@ page import="model.User" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Dashboard Administrator");
    String ctx = request.getContextPath();
    Map<String, Integer> stats = (Map<String, Integer>) request.getAttribute("stats");
    Long totalGmvObj = (Long) request.getAttribute("totalGmv");
    long totalGmv = totalGmvObj != null ? totalGmvObj : 0L;
    Long todayGmvObj = (Long) request.getAttribute("todayGmv");
    long todayGmv = todayGmvObj != null ? todayGmvObj : 0L;
    List<User> penggunaTerbaru = (List<User>) request.getAttribute("penggunaTerbaru");
    List<Ulasan> ulasanLaporan = (List<Ulasan>) request.getAttribute("ulasanLaporan");
    List<Store> tokoTerdaftar = (List<Store>) request.getAttribute("tokoTerdaftar");
    String lastLoadedWib = (String) request.getAttribute("lastLoadedWib");

    int totalUser = stats != null ? stats.getOrDefault("total_user", 0) : 0;
    int approvedMerchant = stats != null ? stats.getOrDefault("approved_merchant", 0) : 0;
    int approvedKonsumen = stats != null ? stats.getOrDefault("approved_konsumen", 0) : 0;
    int totalProduk = stats != null ? stats.getOrDefault("total_produk", 0) : 0;
    int totalReservasi = stats != null ? stats.getOrDefault("total_reservasi", 0) : 0;
    int reservasiAktif = stats != null ? stats.getOrDefault("reservasi_aktif", 0) : 0;
    int reservasiSelesai = stats != null ? stats.getOrDefault("reservasi_selesai", 0) : 0;
    int reservasiGagal = stats != null ? stats.getOrDefault("reservasi_gagal", 0) : 0;
    int totalUlasan = stats != null ? stats.getOrDefault("total_ulasan", 0) : 0;
    int ulasanTidakAkurat = stats != null ? stats.getOrDefault("ulasan_tidak_akurat", 0) : 0;
    int tokoBeroperasi = stats != null ? stats.getOrDefault("toko_beroperasi", 0) : 0;
    int totalStore = stats != null ? stats.getOrDefault("total_store", tokoTerdaftar != null ? tokoTerdaftar.size() : 0) : 0;

    String trend7HariJson = (String) request.getAttribute("trend7HariJson");
    if (trend7HariJson == null || trend7HariJson.isEmpty()) trend7HariJson = "[]";

    int countInaccurateDisplayed = 0;
    if (ulasanLaporan != null) {
        for (Ulasan uCheck : ulasanLaporan) {
            if (!uCheck.isAkuratSesuai()) {
                countInaccurateDisplayed++;
            }
        }
    }

    int closedTotal = reservasiSelesai + reservasiGagal;
    double completionRate = closedTotal > 0 ? (reservasiSelesai * 100.0) / closedTotal : 0.0;
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<div class="space-y-5">

    <!-- ================= 1. GOVERNANCE HEADER STRIP ================= -->
    <section class="rounded-2xl bg-[#2C3E50] text-white p-5 sm:p-6 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <h1 class="text-lg sm:text-xl font-extrabold tracking-tight">Pusat Tata Kelola Ekosistem WarLok</h1>
            <p class="text-xs text-slate-200 mt-1">
                Ringkasan transaksi, pengguna, operasional toko, dan laporan akurasi &bull; Terakhir dimuat: <b class="text-white"><%= lastLoadedWib != null ? FormatUtil.esc(lastLoadedWib) : "-" %></b>
            </p>
        </div>
        <div class="flex flex-wrap items-center gap-2.5 shrink-0">
            <button type="button" onclick="window.location.reload()"
                    class="px-4 py-2 rounded-xl bg-white/15 hover:bg-white/25 text-white text-xs font-bold transition cursor-pointer inline-flex items-center gap-1.5">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-3.5 h-3.5">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M16.023 9.348h4.992v-.001M2.985 19.644v-4.992m0 0h4.992m-4.993 0 3.181 3.183a8.25 8.25 0 0 0 13.803-3.7M4.031 9.865a8.25 8.25 0 0 1 13.803-3.7l3.181 3.182m0-4.991v4.99" />
                </svg>
                <span>Muat Ulang Data</span>
            </button>
            <a href="<%= ctx %>/admin/verifikasi"
               class="px-4 py-2 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white text-xs font-bold transition">
                Kelola Akun &amp; Role
            </a>
        </div>
    </section>

    <!-- ================= 2. 4 KPI EKOSISTEM (TANPA DUPLIKASI) ================= -->
    <section class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
        <div class="card-bubble p-4 sm:p-5 flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Total GMV Selesai</p>
            <p class="text-2xl font-extrabold text-[#2C3E50] tracking-tight" data-countup="<%= totalGmv %>" data-countup-prefix="Rp ">Rp <%= FormatUtil.rupiahNumber(totalGmv) %></p>
            <p class="text-[11px] font-semibold text-emerald-700">Hari ini: <span data-countup="<%= todayGmv %>" data-countup-prefix="Rp ">Rp <%= FormatUtil.rupiahNumber(todayGmv) %></span></p>
        </div>

        <a href="<%= ctx %>/admin/verifikasi" class="card-bubble p-4 sm:p-5 hover:border-[#E74C3C] transition flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Pengguna &amp; Katalog</p>
            <p class="text-2xl font-extrabold text-[#2C3E50] tracking-tight"><span data-countup="<%= totalUser %>"><%= totalUser %></span> <span class="text-sm font-bold text-slate-500">Akun</span></p>
            <p class="text-[11px] text-slate-500"><%= approvedMerchant %> Merchant &bull; <%= approvedKonsumen %> Konsumen &bull; <%= totalProduk %> SKU</p>
        </a>

        <div class="card-bubble p-4 sm:p-5 flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Kesehatan Reservasi</p>
            <div class="flex items-baseline justify-between gap-2">
                <p class="text-2xl font-extrabold text-[#2C3E50] tracking-tight"><span data-countup="<%= totalReservasi %>"><%= totalReservasi %></span> <span class="text-sm font-bold text-slate-500">Tiket</span></p>
                <% if (closedTotal > 0) { %>
                    <span class="px-2 py-0.5 rounded-full text-[11px] font-bold <%= completionRate >= 80 ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-amber bg-amber-100 text-amber-800" %>">
                        <%= String.format(Locale.US, "%.0f", completionRate) %>% tuntas
                    </span>
                <% } else { %>
                    <span class="px-2 py-0.5 rounded-full text-[11px] font-bold badge-slate bg-slate-200 text-slate-700">
                        Belum ada data
                    </span>
                <% } %>
            </div>
            <p class="text-[11px] text-slate-500"><%= reservasiAktif %> aktif &bull; <%= reservasiSelesai %> selesai &bull; <%= reservasiGagal %> batal/tolak</p>
        </div>

        <div class="card-bubble p-4 sm:p-5 flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Laporan &amp; Operasional</p>
            <div class="flex items-baseline justify-between gap-2">
                <p class="text-2xl font-extrabold <%= ulasanTidakAkurat > 0 ? "text-[#E74C3C]" : "text-[#2C3E50]" %> tracking-tight"><span data-countup="<%= ulasanTidakAkurat %>"><%= ulasanTidakAkurat %></span> <span class="text-sm font-bold text-slate-500">Laporan</span></p>
                <span class="px-2 py-0.5 rounded-full text-[11px] font-bold <%= tokoBeroperasi > 0 ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-slate bg-slate-200 text-slate-700" %>">
                    <%= tokoBeroperasi %> buka
                </span>
            </div>
            <p class="text-[11px] text-slate-500">Ketidaksesuaian dari <%= totalUlasan %> ulasan</p>
        </div>
    </section>

    <!-- ================= 3. TREN GMV & RESERVASI EKOSISTEM (7 HARI REAL DB) ================= -->
    <section class="card-bubble p-5 sm:p-6 flex flex-col gap-4">
        <div class="flex flex-wrap items-start justify-between gap-3">
            <div>
                <h3 class="font-extrabold text-[#2C3E50] text-base">Tren GMV &amp; Reservasi Ekosistem (7 Hari Terakhir)</h3>
                <p class="text-xs text-slate-500 mt-0.5">Akumulasi transaksi lintas seluruh mitra warung WarLok</p>
            </div>
            <div class="bg-slate-100 p-1 rounded-xl inline-flex text-xs font-bold shrink-0">
                <button type="button" id="btnAdminMetricGmv" onclick="renderAdminTrend('revenue')"
                        class="px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer">
                    GMV (Rp)
                </button>
                <button type="button" id="btnAdminMetricOrd" onclick="renderAdminTrend('orders')"
                        class="px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer">
                    Reservasi
                </button>
            </div>
        </div>

        <div class="flex flex-wrap items-baseline gap-x-6 gap-y-1">
            <div>
                <span id="adminTrendTotalGmv" class="text-2xl font-extrabold text-[#2C3E50]">Rp 0</span>
                <span class="text-xs font-semibold text-slate-500 ml-1">GMV selesai (7 hari)</span>
            </div>
            <div>
                <span id="adminTrendTotalOrders" class="text-lg font-extrabold text-emerald-600">0</span>
                <span class="text-xs font-semibold text-slate-500 ml-1">Reservasi</span>
            </div>
        </div>

        <div id="adminTrendChart" class="h-44 flex items-end justify-between gap-2 sm:gap-4 pt-6 px-1"></div>
        <div id="adminTrendEmpty" class="hidden h-44 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex items-center justify-center text-center px-4">
            <div>
                <p class="text-xs font-bold text-[#2C3E50]">Belum ada transaksi ekosistem dalam 7 hari terakhir</p>
                <p class="text-[11px] text-slate-500 mt-1">Grafik otomatis terisi saat mahasiswa membuat reservasi di mitra warung.</p>
            </div>
        </div>

        <div class="pt-3 border-t border-slate-100 flex flex-wrap items-center justify-between gap-2 text-xs text-slate-500">
            <span id="adminTrendPeakNote">Memuat ringkasan 7 hari...</span>
            <span>Data diperbarui otomatis dari seluruh mitra warung</span>
        </div>
    </section>

    <!-- ================= 4. MITRA WARUNG (COL-7) & AKUN TERBARU (COL-5) ================= -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-stretch">

        <!-- CARD A: DAFTAR MITRA TOKO -->
        <section class="card-bubble p-5 sm:p-6 lg:col-span-7 lg:h-[480px] flex flex-col justify-between min-h-0">
            <div class="flex flex-col flex-1 min-h-0">
                <div class="flex flex-wrap items-center justify-between gap-3 mb-4 shrink-0">
                    <div>
                        <h3 class="font-extrabold text-[#2C3E50] text-base">Daftar Mitra Warung &amp; Jam Operasional</h3>
                        <p class="text-xs text-slate-500 mt-0.5">Status efektif berdasarkan sakelar merchant dan jam kerja WIB</p>
                    </div>
                    <span class="px-2.5 py-1 rounded-full text-[11px] font-bold badge-slate bg-slate-200 text-slate-700 shrink-0">
                        Menampilkan <%= tokoTerdaftar != null ? tokoTerdaftar.size() : 0 %> dari <%= totalStore %>
                    </span>
                </div>

                <div class="space-y-3 flex-1 overflow-y-auto pr-1 warlok-scroll">
                    <% if (tokoTerdaftar != null && !tokoTerdaftar.isEmpty()) {
                           for (Store toko : tokoTerdaftar) { %>
                        <a href="<%= ctx %>/admin/verifikasi?role=merchant"
                           class="block p-3.5 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] hover:border-[#E74C3C] hover:bg-white hover:shadow-sm transition text-xs">
                            <div class="flex flex-wrap items-center justify-between gap-3">
                                <div class="flex items-center gap-3 min-w-0">
                                    <div class="w-9 h-9 rounded-lg icon-box-neutral bg-slate-200/80 text-[#2C3E50] flex items-center justify-center shrink-0">
                                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                                            <path stroke-linecap="round" stroke-linejoin="round" d="M13.5 21v-7.5a.75.75 0 0 1 .75-.75h3a.75.75 0 0 1 .75.75V21m-4.5 0H2.36m11.14 0H18m0 0h3.64m-1.39 0V9.349M3.75 21V9.349m0 0a3.001 3.001 0 0 0 3.75-.615A2.993 2.993 0 0 0 9.75 9.75c.896 0 1.7-.393 2.25-1.016a2.993 2.993 0 0 0 2.25 1.016c.896 0 1.7-.393 2.25-1.015a3.001 3.001 0 0 0 3.75.614m-16.5 0a3.004 3.004 0 0 1-.621-4.72l1.189-1.19A1.5 1.5 0 0 1 5.378 3h13.243a1.5 1.5 0 0 1 1.06.44l1.19 1.189a3 3 0 0 1-.621 4.72" />
                                        </svg>
                                    </div>
                                    <div class="min-w-0">
                                        <p class="font-bold text-sm text-[#2C3E50] truncate"><%= FormatUtil.esc(toko.getNama()) %></p>
                                        <p class="text-slate-500 mt-0.5 flex flex-wrap items-center gap-x-1.5 gap-y-0.5">
                                            <span class="truncate"><%= toko.getPemilik() != null ? FormatUtil.esc(toko.getPemilik().getNama()) : "-" %></span>
                                            <span>&bull;</span>
                                            <span><%= FormatUtil.esc(toko.getJamKerjaLabel()) %></span>
                                            <span>&bull;</span>
                                            <span><%= FormatUtil.esc(FormatUtil.formatJarak(toko.getJarakMeter())) %></span>
                                            <span>&bull;</span>
                                            <span class="inline-flex items-center gap-0.5 font-semibold <%= toko.hasReviews() ? "text-amber-600" : "text-slate-400" %>">
                                                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5">
                                                    <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                                </svg>
                                                <span><%= FormatUtil.esc(toko.getRatingDisplay()) %></span>
                                            </span>
                                        </p>
                                    </div>
                                </div>
                                <div class="flex items-center gap-2 shrink-0">
                                    <span class="px-2.5 py-1 rounded-full font-bold text-[11px] <%= toko.isOperatingNow() ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-slate bg-slate-200 text-slate-700" %>">
                                        <%= toko.isOperatingNow() ? "Beroperasi" : "Tutup" %>
                                    </span>
                                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4 text-slate-400">
                                        <path stroke-linecap="round" stroke-linejoin="round" d="m8.25 4.5 7.5 7.5-7.5 7.5" />
                                    </svg>
                                </div>
                            </div>
                        </a>
                    <%     }
                       } else { %>
                        <div class="h-full min-h-[220px] p-8 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex items-center justify-center text-center text-xs text-slate-500">
                            Belum ada mitra warung yang terdaftar di sistem.
                        </div>
                    <% } %>
                </div>
            </div>

            <a href="<%= ctx %>/admin/verifikasi?role=merchant" class="mt-4 shrink-0 w-full py-2.5 rounded-xl bg-slate-100 hover:bg-slate-200 text-[#2C3E50] font-bold text-xs text-center transition block">
                Kelola Semua Mitra Warung (<%= totalStore %>)
            </a>
        </section>

        <!-- CARD B: AKUN TERDAFTAR TERBARU -->
        <section class="card-bubble p-5 sm:p-6 lg:col-span-5 lg:h-[480px] flex flex-col justify-between min-h-0">
            <div class="flex flex-col flex-1 min-h-0">
                <div class="flex items-center justify-between gap-3 mb-4 shrink-0">
                    <div>
                        <h3 class="font-extrabold text-[#2C3E50] text-base">Akun Terdaftar Terbaru</h3>
                        <p class="text-xs text-slate-500 mt-0.5">Klik akun untuk mengelola peran atau status</p>
                    </div>
                    <span class="px-2.5 py-1 rounded-full text-[11px] font-bold badge-slate bg-slate-200 text-slate-700 shrink-0">
                        <%= penggunaTerbaru != null ? penggunaTerbaru.size() : 0 %> Terbaru
                    </span>
                </div>

                <div class="space-y-3 flex-1 overflow-y-auto pr-1 warlok-scroll">
                    <% if (penggunaTerbaru != null && !penggunaTerbaru.isEmpty()) {
                           for (User p : penggunaTerbaru) {
                               String dispName = (p.isMerchant() && p.getStore() != null) ? p.getStore().getNama() : p.getNama();
                               String statusRaw = p.getStatusVerifikasi() != null ? p.getStatusVerifikasi() : "approved";
                               boolean isActive = "approved".equalsIgnoreCase(statusRaw);
                    %>
                        <a href="<%= ctx %>/admin/verifikasi?role=<%= FormatUtil.esc(p.getRole()) %>"
                           class="p-3.5 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] hover:border-[#E74C3C] hover:bg-white hover:shadow-sm transition text-xs flex items-center justify-between gap-2">
                            <div class="min-w-0">
                                <p class="font-bold text-[#2C3E50] truncate"><%= FormatUtil.esc(dispName) %></p>
                                <p class="text-slate-500 truncate">@<%= FormatUtil.esc(p.getUsername()) %></p>
                            </div>
                            <div class="flex items-center gap-1.5 shrink-0">
                                <span class="px-2 py-0.5 rounded-full text-[10px] font-bold uppercase <%= p.isMerchant() ? "bg-[#2C3E50] text-white" : "badge-blue bg-blue-100 text-blue-800" %>">
                                    <%= FormatUtil.esc(p.getRole()) %>
                                </span>
                                <span class="px-2 py-0.5 rounded-full text-[10px] font-bold <%= isActive ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-red bg-red-100 text-red-700" %>">
                                    <%= isActive ? "Aktif" : "Nonaktif" %>
                                </span>
                                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-3.5 h-3.5 text-slate-400">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="m8.25 4.5 7.5 7.5-7.5 7.5" />
                                </svg>
                            </div>
                        </a>
                    <%     }
                       } else { %>
                        <div class="h-full min-h-[220px] p-8 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex items-center justify-center text-center text-xs text-slate-500">
                            Belum ada akun pengguna terdaftar.
                        </div>
                    <% } %>
                </div>
            </div>

            <a href="<%= ctx %>/admin/verifikasi" class="mt-4 shrink-0 w-full py-2.5 rounded-xl bg-[#2C3E50] hover:bg-slate-700 text-white font-bold text-xs text-center transition block">
                Kelola Semua Pengguna &amp; Role
            </a>
        </section>

    </div>

    <!-- ================= 5. PEMANTAUAN LAPORAN AKURASI (EXCEPTION-FIRST) ================= -->
    <section class="card-bubble p-5 sm:p-6">
        <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
            <div>
                <h3 class="font-extrabold text-[#2C3E50] text-base">Pemantauan Laporan Akurasi Komunitas</h3>
                <p class="text-xs text-slate-500 mt-0.5">Laporan ketidaksesuaian stok/harga diprioritaskan paling atas untuk tindak lanjut cepat</p>
            </div>
            <div class="flex flex-wrap items-center gap-3 shrink-0">
                <div class="inline-flex bg-slate-100 border border-slate-200 p-1 rounded-xl text-xs font-bold gap-1">
                    <button type="button" id="btnFilterLaporanSemua" onclick="filterLaporan('all')"
                            class="px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer">
                        Semua (<%= ulasanLaporan != null ? ulasanLaporan.size() : 0 %>)
                    </button>
                    <button type="button" id="btnFilterLaporanIssue" onclick="filterLaporan('issue')"
                            class="px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer">
                        Perlu Perhatian (<%= countInaccurateDisplayed %>)
                    </button>
                </div>
                <a href="<%= ctx %>/admin/verifikasi?role=merchant" class="text-xs font-bold text-[#E74C3C] hover:underline shrink-0">
                    Tinjau Akun Merchant
                </a>
            </div>
        </div>

        <div id="laporanGrid" class="grid grid-cols-1 md:grid-cols-2 gap-3 text-xs">
            <% if (ulasanLaporan != null && !ulasanLaporan.isEmpty()) {
                   for (Ulasan ul : ulasanLaporan) {
                       boolean akurat = ul.isAkuratSesuai();
                       boolean sudahDibalas = ul.getBalasanMerchant() != null && !ul.getBalasanMerchant().trim().isEmpty();
            %>
                <div data-laporan-akurat="<%= akurat ? "true" : "false" %>"
                     class="p-4 rounded-xl surface-muted bg-slate-50/90 border <%= akurat ? "border-slate-200" : "border-red-300" %> shadow-[0_1px_2px_rgba(15,23,42,0.04)] space-y-2">
                    <div class="flex flex-wrap items-center justify-between gap-2">
                        <span class="font-bold text-sm text-[#2C3E50]"><%= ul.getStore() != null ? FormatUtil.esc(ul.getStore().getNama()) : "-" %></span>
                        <span class="px-2.5 py-0.5 rounded-full text-[11px] font-bold <%= akurat ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-red bg-red-100 text-red-700" %>">
                            <%= akurat ? "Akurat" : "Perlu Perhatian" %>
                        </span>
                    </div>
                    <p class="text-[11px] font-semibold <%= akurat ? "text-emerald-700" : "text-red-600" %>">
                        <%= FormatUtil.esc(ul.getStatusAkurasi()) %> &bull; Rating <%= ul.getRating() %>.0/5.0
                    </p>
                    <p class="text-slate-600">"<%= FormatUtil.esc(ul.getKomentar()) %>"</p>
                    <div class="flex flex-wrap items-center justify-between gap-2 pt-1 text-[11px] text-slate-400">
                        <span>Oleh <%= ul.getUser() != null ? FormatUtil.esc(ul.getUser().getNama()) : "Mahasiswa" %> &bull; <%= FormatUtil.esc(ul.getWaktuRelatif()) %></span>
                        <span class="font-semibold <%= sudahDibalas ? "text-emerald-600" : "text-amber-600" %>">
                            <%= sudahDibalas ? "Sudah dibalas merchant" : "Belum dibalas merchant" %>
                        </span>
                    </div>
                </div>
            <%     }
               } else { %>
                <div class="md:col-span-2 p-8 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 text-center text-slate-500">
                    Belum ada ulasan atau laporan akurasi komunitas yang masuk.
                </div>
            <% } %>
            <div id="laporanFilterEmpty" class="hidden md:col-span-2 p-8 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 text-center text-slate-500">
                Tidak ada laporan ketidaksesuaian pada daftar terbaru.
            </div>
        </div>
    </section>

</div>

<script>
const ADMIN_TREND_7D = <%= trend7HariJson %>;
let adminTrendMetric = "revenue";

function formatAdminRupiah(val) {
    return "Rp " + Number(val || 0).toLocaleString("id-ID");
}

function formatAdminCompact(val) {
    const num = Number(val || 0);
    if (num >= 1000000) {
        return (num / 1000000).toFixed(1).replace(/\.0$/, "").replace(".", ",") + "jt";
    }
    if (num >= 1000) {
        return Math.round(num / 1000) + "rb";
    }
    return String(num);
}

function renderAdminTrend(metric) {
    adminTrendMetric = metric || adminTrendMetric;
    const useRev = adminTrendMetric === "revenue";
    const btnGmv = document.getElementById("btnAdminMetricGmv");
    const btnOrd = document.getElementById("btnAdminMetricOrd");
    const chartEl = document.getElementById("adminTrendChart");
    const emptyEl = document.getElementById("adminTrendEmpty");
    const totalGmvEl = document.getElementById("adminTrendTotalGmv");
    const totalOrdEl = document.getElementById("adminTrendTotalOrders");
    const peakNoteEl = document.getElementById("adminTrendPeakNote");

    const activeCls = "px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer";
    const idleCls = "px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer";
    if (btnGmv && btnOrd) {
        btnGmv.className = useRev ? activeCls : idleCls;
        btnOrd.className = useRev ? idleCls : activeCls;
    }

    let totalGmv = 0;
    let totalOrders = 0;
    let maxVal = 0;
    let peak = null;

    ADMIN_TREND_7D.forEach((pt) => {
        const r = Number(pt.revenue || 0);
        const o = Number(pt.orders || 0);
        totalGmv += r;
        totalOrders += o;
        const v = useRev ? r : o;
        if (v > maxVal) {
            maxVal = v;
            peak = pt;
        }
    });

    if (totalGmvEl) {
        if (window.animateWarlokNumber) window.animateWarlokNumber(totalGmvEl, totalGmv, { prefix: "Rp ", duration: 600 });
        else totalGmvEl.textContent = formatAdminRupiah(totalGmv);
    }
    if (totalOrdEl) {
        if (window.animateWarlokNumber) window.animateWarlokNumber(totalOrdEl, totalOrders, { duration: 550 });
        else totalOrdEl.textContent = totalOrders.toLocaleString("id-ID");
    }

    if (!chartEl || !emptyEl) return;

    if (totalGmv === 0 && totalOrders === 0) {
        chartEl.classList.add("hidden");
        emptyEl.classList.remove("hidden");
        if (peakNoteEl) peakNoteEl.textContent = "Belum ada aktivitas ekosistem pada 7 hari terakhir.";
        return;
    }

    chartEl.classList.remove("hidden");
    emptyEl.classList.add("hidden");
    chartEl.innerHTML = "";

    const scaleMax = Math.max(1, maxVal);
    ADMIN_TREND_7D.forEach((pt) => {
        const r = Number(pt.revenue || 0);
        const o = Number(pt.orders || 0);
        const val = useRev ? r : o;
        const isPeak = peak && pt.dateLabel === peak.dateLabel && val > 0;
        const pct = val > 0 ? Math.max(10, Math.round((val / scaleMax) * 100)) : 4;

        const col = document.createElement("div");
        col.className = "flex-1 flex flex-col items-center justify-end gap-2 h-full min-w-0";

        const valTag = document.createElement("span");
        valTag.className = "text-[10px] font-bold truncate max-w-full " + (isPeak ? "text-[#E74C3C]" : "text-slate-400");
        valTag.textContent = val > 0 ? (useRev ? formatAdminCompact(r) : (o + " ord")) : "-";

        const barWrap = document.createElement("div");
        barWrap.className = "w-full flex-1 flex items-end justify-center";

        const bar = document.createElement("div");
        bar.className = "w-full max-w-[48px] rounded-t-lg transition-all " + (val > 0 ? (isPeak ? "bg-[#E74C3C]" : "bg-[#2C3E50] dark:bg-slate-400 hover:opacity-90") : "bg-slate-200");
        bar.style.height = pct + "%";
        bar.title = pt.dateLabel + ": " + o + " reservasi, " + formatAdminRupiah(r);

        const lbl = document.createElement("span");
        lbl.className = "text-[10px] font-bold uppercase " + (isPeak ? "text-[#E74C3C]" : "text-slate-500");
        lbl.textContent = pt.label;

        barWrap.appendChild(bar);
        col.appendChild(valTag);
        col.appendChild(barWrap);
        col.appendChild(lbl);
        chartEl.appendChild(col);
    });

    if (peakNoteEl) {
        if (peak && maxVal > 0) {
            peakNoteEl.textContent = "Hari tertinggi: " + peak.dateLabel + " (" + peak.orders + " reservasi, " + formatAdminRupiah(peak.revenue) + ")";
        } else {
            peakNoteEl.textContent = useRev
                ? "Belum ada GMV selesai dalam 7 hari terakhir. Coba beralih ke tampilan Reservasi."
                : "Belum ada reservasi dalam 7 hari terakhir.";
        }
    }
}

function filterLaporan(mode) {
    const isIssue = mode === "issue";
    const btnAll = document.getElementById("btnFilterLaporanSemua");
    const btnIssue = document.getElementById("btnFilterLaporanIssue");
    const emptyEl = document.getElementById("laporanFilterEmpty");
    const cards = document.querySelectorAll("[data-laporan-akurat]");

    const activeCls = "px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer";
    const idleCls = "px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer";
    if (btnAll && btnIssue) {
        btnAll.className = isIssue ? idleCls : activeCls;
        btnIssue.className = isIssue ? activeCls : idleCls;
    }

    let visibleCount = 0;
    cards.forEach((card) => {
        const akurat = card.getAttribute("data-laporan-akurat") === "true";
        const show = !isIssue || !akurat;
        card.classList.toggle("hidden", !show);
        if (show) visibleCount++;
    });

    if (emptyEl) {
        emptyEl.classList.toggle("hidden", !(isIssue && visibleCount === 0));
    }
}

document.addEventListener("DOMContentLoaded", () => {
    const hasRev = ADMIN_TREND_7D.some((pt) => Number(pt.revenue || 0) > 0);
    const hasOrd = ADMIN_TREND_7D.some((pt) => Number(pt.orders || 0) > 0);
    renderAdminTrend((!hasRev && hasOrd) ? "orders" : "revenue");
});
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
