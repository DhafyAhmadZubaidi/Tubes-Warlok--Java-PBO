<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.util.Map" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Reservasi" %>
<%@ page import="model.Store" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Dashboard Pemilik Warung");
    String ctx = request.getContextPath();
    Store store = (Store) request.getAttribute("store");
    if (store == null) store = new Store();

    Long omzetBulanObj = (Long) request.getAttribute("omzetBulanIni");
    long omzetBulanIni = omzetBulanObj != null ? omzetBulanObj : 0L;
    Long omzetObj = (Long) request.getAttribute("omzetSelesai");
    long omzetSelesai = omzetObj != null ? omzetObj : 0L;
    Long hariIniObj = (Long) request.getAttribute("pendapatanHariIni");
    long pendapatanHariIni = hariIniObj != null ? hariIniObj : 0L;
    Long kemarinObj = (Long) request.getAttribute("pendapatanKemarin");
    long pendapatanKemarin = kemarinObj != null ? kemarinObj : 0L;

    Map<String, Integer> counts = (Map<String, Integer>) request.getAttribute("counts");
    int countPending = counts != null ? counts.getOrDefault("pending", 0) : 0;
    int countReady = counts != null ? counts.getOrDefault("ready", 0) : 0;
    Integer unrepliedObj = (Integer) request.getAttribute("unrepliedReviews");
    int unrepliedReviews = unrepliedObj != null ? unrepliedObj : 0;

    List<Reservasi> antreanReservasi = (List<Reservasi>) request.getAttribute("antreanReservasi");
    Long estObj = (Long) request.getAttribute("estimasiAntrean");
    long estimasiAntrean = estObj != null ? estObj : 0L;

    List<Produk> stokUrgent = (List<Produk>) request.getAttribute("stokUrgent");
    List<Produk> produkValidasi = (List<Produk>) request.getAttribute("produkValidasi");

    int[] productCounts = (int[]) request.getAttribute("productCounts");
    int produkAktif = productCounts != null && productCounts.length > 1 ? productCounts[1] : 0;
    int produkNonaktif = productCounts != null && productCounts.length > 2 ? productCounts[2] : 0;

    List<Map<String, Object>> topProducts = (List<Map<String, Object>>) request.getAttribute("topProducts");
    String topProductsPeriod = (String) request.getAttribute("topProductsPeriod");
    if (topProductsPeriod == null || topProductsPeriod.isEmpty()) topProductsPeriod = "Bulan Ini";

    Integer skorObj = (Integer) request.getAttribute("skorAkurasi");
    int skorAkurasi = skorObj != null ? skorObj : 100;
    Integer votesObj = (Integer) request.getAttribute("totalVotes");
    int totalVotes = votesObj != null ? votesObj : 0;

    String trend7HariJson = (String) request.getAttribute("trend7HariJson");
    String trend6BulanJson = (String) request.getAttribute("trend6BulanJson");
    if (trend7HariJson == null || trend7HariJson.isEmpty()) trend7HariJson = "[]";
    if (trend6BulanJson == null || trend6BulanJson.isEmpty()) trend6BulanJson = "[]";

    double persenTarget = store.getTargetBulanan() > 0
            ? Math.min(100.0, Math.round((omzetBulanIni * 10000.0) / store.getTargetBulanan()) / 100.0)
            : 0.0;
    String paddedStoreId = String.format("%04d", store.getId());

    boolean manualOpen = store.isBuka();
    boolean operatingNow = store.isOperatingNow();
    String statusBadgeText;
    String statusBadgeClass;
    String statusDotClass;
    if (operatingNow) {
        statusBadgeText = "Sedang Buka";
        statusBadgeClass = "badge-emerald bg-emerald-100 text-emerald-800";
        statusDotClass = "bg-emerald-500";
    } else if (manualOpen) {
        statusBadgeText = "Tutup Otomatis (Di Luar Jam Kerja)";
        statusBadgeClass = "badge-amber bg-amber-100 text-amber-800";
        statusDotClass = "bg-amber-500";
    } else {
        statusBadgeText = "Tutup Sementara";
        statusBadgeClass = "badge-red bg-red-100 text-red-700";
        statusDotClass = "bg-red-500";
    }

    String deltaText;
    String deltaClass;
    if (pendapatanKemarin > 0) {
        long diffPct = Math.round(((pendapatanHariIni - pendapatanKemarin) * 100.0) / pendapatanKemarin);
        if (diffPct > 0) {
            deltaText = "+" + diffPct + "% vs kemarin";
            deltaClass = "badge-emerald bg-emerald-100 text-emerald-800";
        } else if (diffPct < 0) {
            deltaText = diffPct + "% vs kemarin";
            deltaClass = "badge-red bg-red-100 text-red-700";
        } else {
            deltaText = "Sama dengan kemarin";
            deltaClass = "badge-slate bg-slate-200 text-slate-700";
        }
    } else if (pendapatanHariIni > 0) {
        deltaText = "Transaksi baru hari ini";
        deltaClass = "badge-emerald bg-emerald-100 text-emerald-800";
    } else {
        deltaText = "Belum ada transaksi hari ini";
        deltaClass = "badge-slate bg-slate-200 text-slate-700";
    }
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<div class="space-y-5">

    <!-- ================= 1. STORE OPERATIONAL CONTROL BAR ================= -->
    <section class="rounded-2xl bg-[#2C3E50] text-white p-5 sm:p-6 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div class="min-w-0">
            <div class="flex flex-wrap items-center gap-2.5">
                <h1 class="text-lg sm:text-xl font-extrabold tracking-tight truncate"><%= store.getNama() != null ? FormatUtil.esc(store.getNama()) : "Warung Anda" %></h1>
                <span class="font-mono text-[11px] font-bold px-2 py-0.5 rounded bg-white/15 text-slate-100 shrink-0">WLK-<%= paddedStoreId %></span>
            </div>
            <p class="text-xs text-slate-200 mt-1.5 flex flex-wrap items-center gap-x-3 gap-y-1">
                <span>Jam Kerja: <b class="text-white"><%= FormatUtil.esc(store.getJamKerjaLabel()) %></b></span>
                <span>&bull;</span>
                <span>Jarak: <b class="text-white"><%= FormatUtil.esc(FormatUtil.formatJarak(store.getJarakMeter())) %></b> dari kampus</span>
                <span>&bull;</span>
                <span class="inline-flex items-center gap-1">
                    Rating:
                    <% if (store.hasReviews()) { %>
                        <b class="text-amber-300 inline-flex items-center gap-0.5">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5">
                                <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                            </svg>
                            <span><%= FormatUtil.esc(store.getRatingDisplay()) %></span>
                        </b>
                    <% } else { %>
                        <b class="text-white"><%= FormatUtil.esc(store.getRatingDisplay()) %></b>
                    <% } %>
                </span>
                <span>&bull;</span>
                <span>Etalase: <b class="text-white"><%= produkAktif %> Aktif</b><% if (produkNonaktif > 0) { %> / <%= produkNonaktif %> Nonaktif<% } %></span>
            </p>
        </div>

        <div class="flex flex-wrap items-center gap-2.5 shrink-0">
            <span class="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full text-xs font-bold <%= statusBadgeClass %>">
                <span class="w-1.5 h-1.5 rounded-full <%= statusDotClass %>"></span>
                <span><%= FormatUtil.esc(statusBadgeText) %></span>
            </span>

            <% if (manualOpen) { %>
                <form action="<%= ctx %>/merchant/toko/toggle-buka" method="POST"
                      data-verify-title="Tutup Warung Sementara?"
                      data-verify-message="Selama toko ditutup manual, pembeli tidak dapat melakukan checkout reservasi di warung Anda."
                      data-verify-summary="Toko: <%= FormatUtil.esc(store.getNama()) %>"
                      data-verify-button="Ya, Tutup Toko">
                    <button type="submit" class="px-4 py-2 rounded-xl bg-white/15 hover:bg-[#E74C3C] text-white text-xs font-bold transition cursor-pointer">
                        Tutup Toko
                    </button>
                </form>
            <% } else { %>
                <form action="<%= ctx %>/merchant/toko/toggle-buka" method="POST">
                    <button type="submit" class="px-4 py-2 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white text-xs font-bold transition cursor-pointer">
                        Buka Kembali Toko
                    </button>
                </form>
            <% } %>
        </div>
    </section>

    <!-- ================= 2. ACTION STRIP: YANG PERLU DILAKUKAN (SELLER STANDARD) ================= -->
    <section class="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <a href="<%= ctx %>/merchant/reservasi?status=pending"
           class="card-bubble p-4 hover:border-[#E74C3C] transition flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Perlu Dikonfirmasi</p>
            <div class="flex items-end justify-between">
                <span class="text-2xl sm:text-3xl font-extrabold <%= countPending > 0 ? "text-[#E74C3C]" : "text-[#2C3E50]" %>" data-countup="<%= countPending %>"><%= countPending %></span>
                <span class="px-2 py-0.5 rounded-full text-[11px] font-bold <%= countPending > 0 ? "badge-amber bg-amber-100 text-amber-800" : "badge-slate bg-slate-200 text-slate-700" %>">
                    <%= countPending > 0 ? "Tindak lanjuti" : "Aman" %>
                </span>
            </div>
        </a>

        <a href="<%= ctx %>/merchant/reservasi?status=ready"
           class="card-bubble p-4 hover:border-[#E74C3C] transition flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Siap Diambil</p>
            <div class="flex items-end justify-between">
                <span class="text-2xl sm:text-3xl font-extrabold text-[#2C3E50]" data-countup="<%= countReady %>"><%= countReady %></span>
                <span class="px-2 py-0.5 rounded-full text-[11px] font-bold <%= countReady > 0 ? "badge-blue bg-blue-100 text-blue-800" : "badge-slate bg-slate-200 text-slate-700" %>">
                    <%= countReady > 0 ? "Menunggu pembeli" : "Kosong" %>
                </span>
            </div>
        </a>

        <a href="#stokUrgentSection"
           class="card-bubble p-4 hover:border-[#E74C3C] transition flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Stok Menipis / Habis</p>
            <div class="flex items-end justify-between">
                <span class="text-2xl sm:text-3xl font-extrabold <%= (stokUrgent != null && !stokUrgent.isEmpty()) ? "text-[#E74C3C]" : "text-[#2C3E50]" %>" data-countup="<%= stokUrgent != null ? stokUrgent.size() : 0 %>"><%= stokUrgent != null ? stokUrgent.size() : 0 %></span>
                <span class="px-2 py-0.5 rounded-full text-[11px] font-bold <%= (stokUrgent != null && !stokUrgent.isEmpty()) ? "badge-red bg-red-100 text-red-700" : "badge-emerald bg-emerald-100 text-emerald-800" %>">
                    <%= (stokUrgent != null && !stokUrgent.isEmpty()) ? "Perlu restock" : "Aman" %>
                </span>
            </div>
        </a>

        <a href="<%= ctx %>/merchant/ulasan"
           class="card-bubble p-4 hover:border-[#E74C3C] transition flex flex-col justify-between gap-2">
            <p class="text-xs font-semibold text-slate-500">Ulasan Belum Dibalas</p>
            <div class="flex items-end justify-between">
                <span class="text-2xl sm:text-3xl font-extrabold text-[#2C3E50]" data-countup="<%= unrepliedReviews %>"><%= unrepliedReviews %></span>
                <span class="px-2 py-0.5 rounded-full text-[11px] font-bold <%= unrepliedReviews > 0 ? "badge-brand bg-[#FDEAEA] text-[#C0392B]" : "badge-emerald bg-emerald-100 text-emerald-800" %>">
                    <%= unrepliedReviews > 0 ? "Balas sekarang" : "Lengkap" %>
                </span>
            </div>
        </a>
    </section>

    <!-- ================= 3. KEUANGAN & TARGET (COL-5) + TREN REAL DB (COL-7) ================= -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-5">

        <!-- CARD A: RINGKASAN KEUANGAN & TARGET BULANAN -->
        <section class="card-bubble p-5 sm:p-6 lg:col-span-5 flex flex-col justify-between gap-5">
            <div class="space-y-5">
                <div class="flex items-start justify-between gap-3">
                    <div>
                        <h3 class="font-extrabold text-[#2C3E50] text-base">Pendapatan Hari Ini</h3>
                        <p class="text-3xl font-extrabold text-[#2C3E50] tracking-tight mt-1" data-countup="<%= pendapatanHariIni %>" data-countup-prefix="Rp ">Rp <%= FormatUtil.rupiahNumber(pendapatanHariIni) %></p>
                    </div>
                    <span class="px-2.5 py-1 rounded-full text-[11px] font-bold shrink-0 <%= deltaClass %>">
                        <%= FormatUtil.esc(deltaText) %>
                    </span>
                </div>

                <!-- Target Penjualan Bulan Ini (Query Real Bulan Berjalan) -->
                <div class="p-4 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] space-y-2.5">
                    <div class="flex items-center justify-between gap-2">
                        <span class="text-xs font-bold text-[#2C3E50]">Capaian Omzet Bulan Ini</span>
                        <button type="button" onclick="document.getElementById('editTargetModal').showModal()"
                                class="text-xs font-bold text-[#E74C3C] hover:underline cursor-pointer">
                            Ubah Target
                        </button>
                    </div>
                    <div class="flex items-baseline justify-between gap-2">
                        <span class="text-xl font-extrabold text-[#2C3E50]" data-countup="<%= omzetBulanIni %>" data-countup-prefix="Rp ">Rp <%= FormatUtil.rupiahNumber(omzetBulanIni) %></span>
                        <span class="text-xs font-semibold text-slate-500">dari Rp <%= FormatUtil.rupiahNumber(store.getTargetBulanan()) %></span>
                    </div>
                    <div class="w-full h-2.5 rounded-full bg-slate-200 overflow-hidden" role="progressbar"
                         aria-valuenow="<%= String.format(Locale.US, "%.0f", persenTarget) %>" aria-valuemin="0" aria-valuemax="100">
                        <div class="h-full rounded-full bg-[#E74C3C] transition-all" style="width: <%= String.format(Locale.US, "%.2f", persenTarget) %>%"></div>
                    </div>
                    <p class="text-[11px] text-slate-500">
                        Tercapai <b class="text-[#2C3E50]"><%= String.format(Locale.US, "%.1f", persenTarget) %>%</b> dari target bulan berjalan
                    </p>
                </div>
            </div>

            <div class="pt-4 border-t border-slate-100 grid grid-cols-2 gap-3 text-xs">
                <div>
                    <p class="text-slate-500">Total Omzet Selesai</p>
                    <p class="font-extrabold text-[#2C3E50] text-sm mt-0.5" data-countup="<%= omzetSelesai %>" data-countup-prefix="Rp ">Rp <%= FormatUtil.rupiahNumber(omzetSelesai) %></p>
                </div>
                <div>
                    <p class="text-slate-500">Nilai Antrean Aktif</p>
                    <p class="font-extrabold text-[#2C3E50] text-sm mt-0.5" data-countup="<%= estimasiAntrean %>" data-countup-prefix="Rp ">Rp <%= FormatUtil.rupiahNumber(estimasiAntrean) %></p>
                </div>
            </div>
        </section>

        <!-- CARD B: TREN RESERVASI & OMZET (100% DATA REAL DB) -->
        <section class="card-bubble p-5 sm:p-6 lg:col-span-7 flex flex-col justify-between gap-4">
            <div class="flex flex-wrap items-start justify-between gap-3">
                <div>
                    <h3 class="font-extrabold text-[#2C3E50] text-base">Tren Reservasi &amp; Omzet</h3>
                    <p class="text-xs text-slate-500 mt-0.5">Dihitung langsung dari riwayat transaksi toko di database</p>
                </div>
                <div class="flex flex-wrap items-center gap-2">
                    <div class="bg-slate-100 p-1 rounded-xl inline-flex text-xs font-bold">
                        <button type="button" id="btnMetricRev" onclick="setMerchantMetric('revenue')"
                                class="px-2.5 py-1.5 rounded-lg bg-[#2C3E50] text-white transition cursor-pointer">
                            Omzet (Rp)
                        </button>
                        <button type="button" id="btnMetricOrd" onclick="setMerchantMetric('orders')"
                                class="px-2.5 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer">
                            Pesanan
                        </button>
                    </div>
                    <div class="bg-slate-100 p-1 rounded-xl inline-flex text-xs font-bold">
                        <button type="button" id="btnTrend7" onclick="setMerchantRange('7d')"
                                class="px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer">
                            7 Hari
                        </button>
                        <button type="button" id="btnTrend6m" onclick="setMerchantRange('6m')"
                                class="px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer">
                            6 Bulan
                        </button>
                    </div>
                </div>
            </div>

            <div class="flex flex-wrap items-baseline gap-x-6 gap-y-1">
                <div>
                    <span id="trendTotalOrders" class="text-2xl font-extrabold text-[#2C3E50]">0</span>
                    <span id="trendOrdersLabel" class="text-xs font-semibold text-slate-500 ml-1">Reservasi</span>
                </div>
                <div>
                    <span id="trendTotalRevenue" class="text-lg font-extrabold text-emerald-600">Rp 0</span>
                    <span class="text-xs font-semibold text-slate-500 ml-1">Omzet selesai</span>
                </div>
            </div>

            <div id="trendChartContainer" class="h-48 flex items-end justify-between gap-2 sm:gap-3 pt-6 px-1"></div>
            <div id="trendEmptyState" class="hidden h-48 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex items-center justify-center text-center px-4">
                <div>
                    <p class="text-xs font-bold text-[#2C3E50]">Belum ada transaksi pada periode ini</p>
                    <p class="text-[11px] text-slate-500 mt-1">Grafik akan terisi otomatis begitu pembeli membuat reservasi di warung Anda.</p>
                </div>
            </div>

            <div class="pt-3 border-t border-slate-100 flex flex-wrap items-center justify-between gap-2 text-xs text-slate-500">
                <span id="trendPeakNote">Memuat ringkasan periode...</span>
                <span>Data diperbarui otomatis dari transaksi toko</span>
            </div>
        </section>

    </div>

    <!-- ================= 4. ANTREAN RESERVASI (COL-7) & STOK URGENT RESTOCK CEPAT (COL-5) ================= -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-stretch">

        <!-- CARD C: ANTREAN RESERVASI AKTIF (2-STAGE SAFE FULFILLMENT) -->
        <section class="card-bubble p-5 sm:p-6 lg:col-span-7 lg:h-[480px] flex flex-col justify-between min-h-0">
            <div class="flex flex-col flex-1 min-h-0">
                <div class="flex items-center justify-between gap-3 mb-4 shrink-0">
                    <div>
                        <h3 class="font-extrabold text-[#2C3E50] text-base">Antrean Reservasi Aktif</h3>
                        <p class="text-xs text-slate-500 mt-0.5">Terima pesanan baru lalu selesaikan saat pembeli mengambil barang</p>
                    </div>
                    <span class="text-xs font-bold px-2.5 py-1 rounded-full shrink-0 <%= (antreanReservasi != null && !antreanReservasi.isEmpty()) ? "badge-brand bg-[#FDEAEA] text-[#C0392B]" : "badge-slate bg-slate-200 text-slate-700" %>">
                        <%= antreanReservasi != null ? antreanReservasi.size() : 0 %> Aktif
                    </span>
                </div>

                <div class="space-y-3 flex-1 overflow-y-auto pr-1 warlok-scroll">
                    <% if (antreanReservasi != null && !antreanReservasi.isEmpty()) {
                           for (Reservasi res : antreanReservasi) {
                               boolean isPending = "pending".equalsIgnoreCase(res.getStatus());
                               boolean expired = FormatUtil.isExpired(res.getBatasAmbil());
                               String sisaLabel = FormatUtil.sisaWaktuLabel(res.getBatasAmbil());
                               String namaPembeli = res.getUser() != null ? res.getUser().getNama() : "Pembeli";
                               String namaProduk = res.getProduct() != null ? res.getProduct().getNama() : "Produk";
                    %>
                        <div class="p-3.5 rounded-xl surface-muted bg-slate-50/90 border <%= expired ? "border-red-300" : "border-slate-200" %> shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs">
                            <div class="min-w-0 space-y-1">
                                <div class="flex flex-wrap items-center gap-2">
                                    <span class="px-2.5 py-0.5 rounded-full font-bold <%= FormatUtil.statusReservasiBadgeClass(res.getStatus()) %>">
                                        <%= FormatUtil.esc(FormatUtil.statusReservasiLabel(res.getStatus())) %>
                                    </span>
                                    <span class="warlok-deadline-badge px-2.5 py-0.5 rounded-full font-bold <%= expired ? "badge-red bg-red-100 text-red-700" : "badge-amber bg-amber-100 text-amber-800" %>"
                                          data-deadline-ms="<%= res.getBatasAmbil() != null ? res.getBatasAmbil().getTime() : 0L %>"
                                          data-deadline-jam="<%= FormatUtil.esc(res.getBatasAmbilJamWib()) %>">
                                        Batas <%= FormatUtil.esc(res.getBatasAmbilJamWib()) %> WIB &bull; <%= FormatUtil.esc(sisaLabel) %>
                                    </span>
                                </div>
                                <p class="font-bold text-sm text-[#2C3E50] truncate"><%= FormatUtil.esc(namaProduk) %> (x<%= res.getJumlah() %>)</p>
                                <p class="text-slate-500">
                                    <%= FormatUtil.esc(namaPembeli) %> &bull; <b class="text-[#2C3E50]">Rp <%= FormatUtil.rupiahNumber(res.getTotalHarga()) %></b>
                                </p>
                            </div>

                            <div class="flex flex-wrap items-center gap-1.5 shrink-0">
                                <% if (isPending) { %>
                                    <form action="<%= ctx %>/merchant/reservasi/status" method="POST">
                                        <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                                        <input type="hidden" name="aksi" value="terima">
                                        <button type="submit" class="px-3.5 py-2 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white font-bold cursor-pointer transition">
                                            Terima &amp; Siapkan
                                        </button>
                                    </form>
                                    <form action="<%= ctx %>/merchant/reservasi/status" method="POST"
                                          data-verify-title="Tolak Reservasi &amp; Kembalikan Stok?"
                                          data-verify-message="Stok produk akan dikembalikan otomatis ke etalase toko Anda."
                                          data-verify-summary="<%= FormatUtil.esc(namaProduk) %> (x<%= res.getJumlah() %>)"
                                          data-verify-button="Ya, Tolak &amp; Kembalikan Stok">
                                        <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                                        <input type="hidden" name="aksi" value="tolak">
                                        <button type="submit" class="px-3 py-2 rounded-xl border border-red-200 hover:border-red-400 hover:bg-red-50 text-red-700 font-bold cursor-pointer transition">
                                            Tolak
                                        </button>
                                    </form>
                                <% } else { %>
                                    <form action="<%= ctx %>/merchant/reservasi/status" method="POST"
                                          data-verify-title="Selesaikan Pengambilan Pesanan?"
                                          data-verify-message="Pastikan pembeli sudah mengambil barang dan menyelesaikan pembayaran di warung."
                                          data-verify-summary="<%= FormatUtil.esc(namaProduk) %> (x<%= res.getJumlah() %>) &bull; Rp <%= FormatUtil.rupiahNumber(res.getTotalHarga()) %>"
                                          data-verify-button="Ya, Pesanan Selesai">
                                        <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                                        <input type="hidden" name="aksi" value="selesai">
                                        <button type="submit" class="px-3.5 py-2 rounded-xl bg-emerald-600 hover:bg-emerald-700 text-white font-bold cursor-pointer transition">
                                            Selesaikan Ambil
                                        </button>
                                    </form>
                                    <% if (expired) { %>
                                        <form action="<%= ctx %>/merchant/reservasi/status" method="POST"
                                              data-verify-title="Tolak Reservasi &amp; Kembalikan Stok?"
                                              data-verify-message="Batas ambil sudah lewat. Tolak tiket ini agar stok yang terkunci kembali ke etalase."
                                              data-verify-summary="<%= FormatUtil.esc(namaProduk) %> (x<%= res.getJumlah() %>)"
                                              data-verify-button="Ya, Batalkan &amp; Kembalikan Stok">
                                            <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                                            <input type="hidden" name="aksi" value="tolak">
                                            <button type="submit" class="px-3 py-2 rounded-xl border border-red-200 hover:border-red-400 hover:bg-red-50 text-red-700 font-bold cursor-pointer transition">
                                                Tolak
                                            </button>
                                        </form>
                                    <% } %>
                                <% } %>
                            </div>
                        </div>
                    <%     }
                       } else { %>
                        <div class="h-full min-h-[220px] p-8 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex flex-col items-center justify-center text-center space-y-2">
                            <p class="text-sm font-bold text-[#2C3E50]">Tidak ada antrean reservasi saat ini</p>
                            <p class="text-xs text-slate-500">Pesanan baru dari mahasiswa sekitar kampus akan otomatis tampil di sini.</p>
                        </div>
                    <% } %>
                </div>
            </div>

            <a href="<%= ctx %>/merchant/reservasi" class="mt-4 shrink-0 w-full py-2.5 rounded-xl bg-slate-100 hover:bg-slate-200 text-[#2C3E50] font-bold text-xs text-center transition block">
                Kelola Semua Antrean &amp; Riwayat Reservasi
            </a>
        </section>

        <!-- CARD D: PERINGATAN STOK & RESTOCK CEPAT -->
        <section id="stokUrgentSection" class="card-bubble p-5 sm:p-6 lg:col-span-5 lg:h-[480px] flex flex-col justify-between min-h-0">
            <div class="flex flex-col flex-1 min-h-0">
                <div class="flex items-center justify-between gap-3 mb-4 shrink-0">
                    <div>
                        <h3 class="font-extrabold text-[#2C3E50] text-base">Peringatan Stok &amp; Restock Cepat</h3>
                        <p class="text-xs text-slate-500 mt-0.5">Produk di bawah atau sama dengan batas minimum</p>
                    </div>
                    <span class="px-2.5 py-1 rounded-full text-xs font-bold shrink-0 <%= (stokUrgent != null && !stokUrgent.isEmpty()) ? "badge-red bg-red-100 text-red-700" : "badge-emerald bg-emerald-100 text-emerald-800" %>">
                        <%= stokUrgent != null ? stokUrgent.size() : 0 %> Item
                    </span>
                </div>

                <div class="space-y-3 flex-1 overflow-y-auto pr-1 warlok-scroll">
                    <% if (stokUrgent != null && !stokUrgent.isEmpty()) {
                           for (Produk urgent : stokUrgent) {
                               boolean habis = urgent.getStok() == 0;
                    %>
                        <div class="p-3.5 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex items-center justify-between gap-2 text-xs">
                            <div class="min-w-0 space-y-1">
                                <p class="font-bold text-[#2C3E50] truncate"><%= FormatUtil.esc(urgent.getNama()) %></p>
                                <div class="flex flex-wrap items-center gap-1.5">
                                    <span class="px-2 py-0.5 rounded-full text-[10px] font-bold <%= habis ? "badge-red bg-red-100 text-red-700" : "badge-amber bg-amber-100 text-amber-800" %>">
                                        <%= FormatUtil.esc(urgent.getStatusStok()) %>
                                    </span>
                                    <span class="font-semibold <%= habis ? "text-red-600" : "text-amber-600" %>">
                                        Sisa <%= urgent.getStok() %> / Min <%= urgent.getStokMinimum() %>
                                    </span>
                                </div>
                            </div>
                            <div class="flex items-center gap-1.5 shrink-0">
                                <form action="<%= ctx %>/merchant/dashboard/restock" method="POST">
                                    <input type="hidden" name="product_id" value="<%= urgent.getId() %>">
                                    <input type="hidden" name="tambah_stok" value="5">
                                    <button type="submit" class="px-2.5 py-1.5 rounded-lg border border-slate-300 hover:border-[#2C3E50] text-[#2C3E50] font-bold cursor-pointer transition" title="Tambah 5 stok">
                                        +5
                                    </button>
                                </form>
                                <form action="<%= ctx %>/merchant/dashboard/restock" method="POST">
                                    <input type="hidden" name="product_id" value="<%= urgent.getId() %>">
                                    <input type="hidden" name="tambah_stok" value="10">
                                    <button type="submit" class="px-2.5 py-1.5 rounded-lg bg-[#2C3E50] hover:bg-slate-700 text-white font-bold cursor-pointer transition" title="Tambah 10 stok">
                                        +10
                                    </button>
                                </form>
                            </div>
                        </div>
                    <%     }
                       } else { %>
                        <div class="h-full min-h-[220px] p-6 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex flex-col items-center justify-center text-center space-y-1.5">
                            <p class="text-xs font-bold text-emerald-700">Seluruh stok produk dalam kondisi aman</p>
                            <p class="text-[11px] text-slate-500">Tidak ada barang yang menyentuh batas stok minimum saat ini.</p>
                        </div>
                    <% } %>
                </div>
            </div>

            <a href="<%= ctx %>/merchant/kelola-toko" class="mt-4 shrink-0 w-full py-2.5 rounded-xl bg-[#2C3E50] hover:bg-slate-700 text-white font-bold text-xs text-center transition block">
                Buka Kelola Toko &amp; Inventaris
            </a>
        </section>

    </div>

    <!-- ================= 5. PRODUK TERLARIS ================= -->
    <section class="card-bubble p-5 sm:p-6">
        <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
            <div>
                <h3 class="font-extrabold text-[#2C3E50] text-base">Produk Terlaris</h3>
                <p class="text-xs text-slate-500 mt-0.5">Peringkat berdasarkan jumlah unit terjual pada transaksi selesai</p>
            </div>
            <span class="px-2.5 py-1 rounded-full text-[11px] font-bold badge-slate bg-slate-200 text-slate-700 shrink-0">
                <%= FormatUtil.esc(topProductsPeriod) %>
            </span>
        </div>

        <% if (topProducts != null && !topProducts.isEmpty()) { %>
            <div class="grid grid-cols-1 md:grid-cols-3 gap-3 text-xs">
                <% for (int i = 0; i < topProducts.size(); i++) {
                       Map<String, Object> tp = topProducts.get(i);
                       int rank = i + 1;
                       String rankCls = rank == 1
                               ? "bg-[#E74C3C] text-white"
                               : (rank == 2 ? "bg-[#2C3E50] text-white" : "badge-slate bg-slate-200 text-slate-700");
                       long revVal = tp.get("revenue") instanceof Number ? ((Number) tp.get("revenue")).longValue() : 0L;
                       int qtyVal = tp.get("qty") instanceof Number ? ((Number) tp.get("qty")).intValue() : 0;
                       int stokVal = tp.get("stok") instanceof Number ? ((Number) tp.get("stok")).intValue() : 0;
                       String satuanVal = tp.get("satuan") != null ? String.valueOf(tp.get("satuan")) : "pcs";
                %>
                    <div class="p-4 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex items-start gap-3">
                        <span class="w-8 h-8 rounded-lg font-extrabold text-xs flex items-center justify-center shrink-0 <%= rankCls %>">
                            #<%= rank %>
                        </span>
                        <div class="min-w-0 flex-1 space-y-1">
                            <p class="font-bold text-sm text-[#2C3E50] truncate"><%= FormatUtil.esc(String.valueOf(tp.get("nama"))) %></p>
                            <p class="text-slate-600 font-semibold">
                                <%= qtyVal %> <%= FormatUtil.esc(satuanVal) %> terjual &bull; <span class="text-[#E74C3C]">Rp <%= FormatUtil.rupiahNumber(revVal) %></span>
                            </p>
                            <p class="text-[11px] text-slate-400">Sisa stok: <b class="text-[#2C3E50]"><%= stokVal %></b> <%= FormatUtil.esc(satuanVal) %></p>
                        </div>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="p-6 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 text-center text-xs text-slate-500">
                Belum ada transaksi selesai untuk menampilkan peringkat produk terlaris.
            </div>
        <% } %>
    </section>

    <!-- ================= 6. VALIDASI STOK KOMUNITAS ================= -->
    <section class="card-bubble p-5 sm:p-6">
        <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
            <div>
                <h3 class="font-extrabold text-[#2C3E50] text-base">Validasi Stok oleh Komunitas</h3>
                <p class="text-xs text-slate-500 mt-0.5">Skor akurasi: <b class="text-[#2C3E50]" data-countup="<%= skorAkurasi %>" data-countup-suffix="%"><%= skorAkurasi %>%</b> dari <%= totalVotes %> voting mahasiswa</p>
            </div>
            <a href="<%= ctx %>/merchant/ulasan" class="text-xs font-bold text-[#E74C3C] hover:underline flex items-center gap-1 shrink-0">
                <span>Lihat Semua Ulasan</span>
                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                    <polyline points="9 18 15 12 9 6"></polyline>
                </svg>
            </a>
        </div>

        <% if (produkValidasi != null && !produkValidasi.isEmpty()) { %>
            <div class="grid grid-cols-1 md:grid-cols-2 gap-3">
                <% for (Produk pv : produkValidasi) {
                       boolean dilaporkanKosong = pv.isDilaporkanKosong();
                %>
                    <div class="p-3.5 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex items-center justify-between gap-3 text-xs">
                        <div class="flex items-center gap-3 min-w-0">
                            <div class="w-9 h-9 rounded-lg flex items-center justify-center shrink-0 <%= dilaporkanKosong ? "badge-red bg-red-100 text-red-700" : "icon-box-neutral bg-slate-200/80 text-[#2C3E50]" %>">
                                <% if (dilaporkanKosong) { %>
                                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                                        <path stroke-linecap="round" stroke-linejoin="round" d="M12 9v3.75m-9.303 3.376c-.866 1.5.217 3.374 1.948 3.374h14.71c1.73 0 2.813-1.874 1.948-3.374L13.949 3.378c-.866-1.5-3.032-1.5-3.898 0L2.697 16.126ZM12 15.75h.007v.008H12v-.008Z" />
                                    </svg>
                                <% } else { %>
                                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                                        <path stroke-linecap="round" stroke-linejoin="round" d="m20.25 7.5-.625 10.632a2.25 2.25 0 0 1-2.247 2.118H6.622a2.25 2.25 0 0 1-2.247-2.118L3.75 7.5M10 11.25h4M3.375 7.5h17.25c.621 0 1.125-.504 1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125Z" />
                                    </svg>
                                <% } %>
                            </div>
                            <div class="min-w-0">
                                <p class="font-bold text-[#2C3E50] truncate"><%= FormatUtil.esc(pv.getNama()) %></p>
                                <p class="text-slate-500 mt-0.5"><%= pv.getVoteSesuai() %> Sesuai &bull; <%= pv.getVoteKosong() %> Kosong &bull; Stok <%= pv.getStok() %></p>
                            </div>
                        </div>
                        <span class="px-2.5 py-1 rounded-full font-bold shrink-0 <%= dilaporkanKosong ? "badge-red bg-red-100 text-red-700" : "badge-emerald bg-emerald-100 text-emerald-800" %>">
                            <%= dilaporkanKosong ? "Dilaporkan Kosong" : "Sesuai" %>
                        </span>
                    </div>
                <% } %>
            </div>
        <% } else { %>
            <div class="p-6 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 text-center text-xs text-slate-500">
                Belum ada produk terdaftar untuk divalidasi komunitas.
            </div>
        <% } %>
    </section>

</div>

<!-- MODAL UBAH TARGET BULANAN -->
<dialog id="editTargetModal" class="w-[calc(100%-24px)] max-w-md rounded-2xl bg-white p-0 text-[#2C3E50] backdrop:bg-black/60 shadow-2xl border border-gray-200">
    <div class="px-5 py-4 bg-[#2C3E50] text-white rounded-t-2xl flex items-center justify-between">
        <div>
            <h3 class="text-sm font-extrabold">Ubah Target Penjualan Bulanan</h3>
            <p class="text-[11px] text-slate-300">Sesuaikan target omzet untuk memantau progres bulanan</p>
        </div>
        <button type="button" onclick="document.getElementById('editTargetModal').close()" aria-label="Tutup dialog" class="text-slate-300 hover:text-white cursor-pointer">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 18 18 6M6 6l12 12" />
            </svg>
        </button>
    </div>
    <form action="<%= ctx %>/merchant/dashboard/target" method="POST" class="p-5 space-y-4 text-xs">
        <div>
            <label for="inputTargetBulanan" class="block font-bold text-[#2C3E50] mb-1.5">Target Omzet (Rupiah)</label>
            <input id="inputTargetBulanan" type="number" name="target_bulanan" min="100000" max="1000000000" step="50000" required
                   value="<%= store.getTargetBulanan() %>"
                   class="w-full px-3.5 py-2.5 rounded-xl border border-slate-300 text-sm font-bold text-[#2C3E50]" />
            <p class="text-[11px] text-slate-500 mt-1">Minimal Rp 100.000, maksimal Rp 1.000.000.000.</p>
        </div>
        <div class="flex items-center justify-end gap-2">
            <button type="button" onclick="document.getElementById('editTargetModal').close()"
                    class="px-4 py-2 rounded-xl border border-slate-300 font-bold text-[#2C3E50] hover:bg-slate-100 cursor-pointer transition">
                Batal
            </button>
            <button type="submit"
                    class="px-4 py-2 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white font-bold cursor-pointer transition">
                Simpan Target
            </button>
        </div>
    </form>
</dialog>

<script>
const MERCHANT_TRENDS = {
    "7d": <%= trend7HariJson %>,
    "6m": <%= trend6BulanJson %>
};

const merchantTrendState = {
    range: "7d",
    metric: "revenue"
};

function formatRupiahId(val) {
    return "Rp " + Number(val || 0).toLocaleString("id-ID");
}

function formatRupiahCompact(val) {
    const num = Number(val || 0);
    if (num >= 1000000) {
        return (num / 1000000).toFixed(1).replace(/\.0$/, "").replace(".", ",") + "jt";
    }
    if (num >= 1000) {
        return Math.round(num / 1000) + "rb";
    }
    return String(num);
}

function setMerchantRange(range) {
    merchantTrendState.range = range;
    renderMerchantTrend();
}

function setMerchantMetric(metric) {
    merchantTrendState.metric = metric;
    renderMerchantTrend();
}

function renderMerchantTrend() {
    const mode = merchantTrendState.range;
    const metric = merchantTrendState.metric;
    const series = MERCHANT_TRENDS[mode] || [];
    const btn7 = document.getElementById("btnTrend7");
    const btn6m = document.getElementById("btnTrend6m");
    const btnRev = document.getElementById("btnMetricRev");
    const btnOrd = document.getElementById("btnMetricOrd");
    const container = document.getElementById("trendChartContainer");
    const emptyEl = document.getElementById("trendEmptyState");
    const totalOrdEl = document.getElementById("trendTotalOrders");
    const ordLabelEl = document.getElementById("trendOrdersLabel");
    const totalRevEl = document.getElementById("trendTotalRevenue");
    const peakNoteEl = document.getElementById("trendPeakNote");

    const rangeActiveCls = "px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer";
    const rangeIdleCls = "px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer";
    if (btn7 && btn6m) {
        btn7.className = mode === "7d" ? rangeActiveCls : rangeIdleCls;
        btn6m.className = mode === "6m" ? rangeActiveCls : rangeIdleCls;
    }

    const metricActiveCls = "px-2.5 py-1.5 rounded-lg bg-[#2C3E50] text-white transition cursor-pointer";
    const metricIdleCls = "px-2.5 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer";
    if (btnRev && btnOrd) {
        btnRev.className = metric === "revenue" ? metricActiveCls : metricIdleCls;
        btnOrd.className = metric === "orders" ? metricActiveCls : metricIdleCls;
    }

    let totalOrders = 0;
    let totalRevenue = 0;
    let maxVal = 0;
    let peak = null;

    series.forEach((pt) => {
        const o = Number(pt.orders || 0);
        const r = Number(pt.revenue || 0);
        totalOrders += o;
        totalRevenue += r;
        const v = metric === "revenue" ? r : o;
        if (v > maxVal) {
            maxVal = v;
            peak = pt;
        }
    });

    if (totalOrdEl) {
        if (window.animateWarlokNumber) window.animateWarlokNumber(totalOrdEl, totalOrders, { duration: 550 });
        else totalOrdEl.textContent = totalOrders.toLocaleString("id-ID");
    }
    if (ordLabelEl) ordLabelEl.textContent = mode === "7d" ? "Reservasi (7 hari)" : "Reservasi (6 bulan)";
    if (totalRevEl) {
        if (window.animateWarlokNumber) window.animateWarlokNumber(totalRevEl, totalRevenue, { prefix: "Rp ", duration: 600 });
        else totalRevEl.textContent = formatRupiahId(totalRevenue);
    }

    if (!container || !emptyEl) return;

    if (totalOrders === 0 && totalRevenue === 0) {
        container.classList.add("hidden");
        emptyEl.classList.remove("hidden");
        if (peakNoteEl) peakNoteEl.textContent = "Belum ada aktivitas pada rentang ini.";
        return;
    }

    container.classList.remove("hidden");
    emptyEl.classList.add("hidden");
    container.innerHTML = "";

    const useRevenue = metric === "revenue";
    const scaleMax = Math.max(1, maxVal);

    series.forEach((pt) => {
        const o = Number(pt.orders || 0);
        const r = Number(pt.revenue || 0);
        const val = useRevenue ? r : o;
        const isPeak = peak && pt.dateLabel === peak.dateLabel && val > 0;
        const pct = val > 0 ? Math.max(10, Math.round((val / scaleMax) * 100)) : 4;

        const col = document.createElement("div");
        col.className = "flex-1 flex flex-col items-center justify-end gap-2 h-full min-w-0";

        const valTag = document.createElement("span");
        valTag.className = "text-[10px] font-bold truncate max-w-full " + (isPeak ? "text-[#E74C3C]" : "text-slate-400");
        valTag.textContent = val > 0 ? (useRevenue ? formatRupiahCompact(r) : (o + " ord")) : "-";

        const barWrap = document.createElement("div");
        barWrap.className = "w-full flex-1 flex items-end justify-center";

        const bar = document.createElement("div");
        bar.className = "w-full max-w-[44px] rounded-t-lg transition-all " + (val > 0 ? (isPeak ? "bg-[#E74C3C]" : "bg-[#2C3E50] dark:bg-slate-400 hover:opacity-90") : "bg-slate-200");
        bar.style.height = pct + "%";
        bar.title = pt.dateLabel + ": " + o + " reservasi, " + formatRupiahId(r);

        const lbl = document.createElement("span");
        lbl.className = "text-[10px] font-bold uppercase " + (isPeak ? "text-[#E74C3C]" : "text-slate-500");
        lbl.textContent = pt.label;

        barWrap.appendChild(bar);
        col.appendChild(valTag);
        col.appendChild(barWrap);
        col.appendChild(lbl);
        container.appendChild(col);
    });

    if (peakNoteEl) {
        if (peak && maxVal > 0) {
            peakNoteEl.textContent = "Puncak: " + peak.dateLabel + " (" + peak.orders + " reservasi, " + formatRupiahId(peak.revenue) + ")";
        } else {
            peakNoteEl.textContent = useRevenue
                ? "Belum ada omzet selesai pada rentang ini. Coba beralih ke tampilan Pesanan."
                : "Belum ada reservasi pada rentang ini.";
        }
    }
}

function updateLiveDeadlines() {
    const nowMs = Date.now();
    document.querySelectorAll(".warlok-deadline-badge").forEach((el) => {
        const deadlineMs = Number(el.dataset.deadlineMs || 0);
        const jam = el.dataset.deadlineJam || "-";
        if (deadlineMs <= 0) return;
        const diffMin = Math.ceil((deadlineMs - nowMs) / 60000);
        if (diffMin <= 0) {
            el.className = "warlok-deadline-badge px-2.5 py-0.5 rounded-full font-bold badge-red bg-red-100 text-red-700";
            el.textContent = "Batas " + jam + " WIB • Batas ambil lewat";
        } else {
            const sisa = diffMin < 60
                ? ("Sisa " + diffMin + " mnt")
                : ("Sisa " + Math.floor(diffMin / 60) + "j " + (diffMin % 60) + "m");
            el.className = "warlok-deadline-badge px-2.5 py-0.5 rounded-full font-bold badge-amber bg-amber-100 text-amber-800";
            el.textContent = "Batas " + jam + " WIB • " + sisa;
        }
    });
}

document.addEventListener("DOMContentLoaded", () => {
    const initialSeries = MERCHANT_TRENDS["7d"] || [];
    const hasRev = initialSeries.some((pt) => Number(pt.revenue || 0) > 0);
    const hasOrd = initialSeries.some((pt) => Number(pt.orders || 0) > 0);
    if (!hasRev && hasOrd) {
        merchantTrendState.metric = "orders";
    }
    renderMerchantTrend();
    updateLiveDeadlines();
    setInterval(updateLiveDeadlines, 30000);
});
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
