<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.net.URLEncoder" %>
<%@ page import="java.util.Collections" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Set" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Reservasi" %>
<%@ page import="model.Store" %>
<%@ page import="model.Ulasan" %>
<%@ page import="model.User" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Dashboard Konsumen");
    String ctx = request.getContextPath();
    User user = (User) request.getAttribute("user");
    List<Reservasi> reservasiAktif = (List<Reservasi>) request.getAttribute("reservasiAktif");
    List<Reservasi> riwayatReservasi = (List<Reservasi>) request.getAttribute("riwayatReservasi");
    Long totalBelanjaObj = (Long) request.getAttribute("totalBelanjaSelesai");
    long totalBelanjaSelesai = totalBelanjaObj != null ? totalBelanjaObj : 0L;
    List<Store> tokoTerdekat = (List<Store>) request.getAttribute("tokoTerdekat");
    Integer totalTokoBukaObj = (Integer) request.getAttribute("totalTokoBuka");
    int totalTokoBuka = totalTokoBukaObj != null ? totalTokoBukaObj : 0;
    Set<String> categories = (Set<String>) request.getAttribute("categories");
    List<Produk> produkTerdekat = (List<Produk>) request.getAttribute("produkTerdekat");
    List<Ulasan> ulasanTerbaru = (List<Ulasan>) request.getAttribute("ulasanTerbaru");
    Integer navCartObj = (Integer) request.getAttribute("navCartQty");
    int navCartQty = navCartObj != null ? navCartObj : 0;
    int jumlahAktif = reservasiAktif != null ? reservasiAktif.size() : 0;
    int jumlahRiwayat = riwayatReservasi != null ? riwayatReservasi.size() : 0;
    Integer totalRiwayatObj = (Integer) request.getAttribute("totalRiwayat");
    int totalRiwayat = totalRiwayatObj != null ? totalRiwayatObj : jumlahRiwayat;
    String lokasiUser = (user != null && user.getAlamat() != null && !user.getAlamat().trim().isEmpty())
            ? user.getAlamat().trim() : "Sekitar Kampus";
    String semuaTokoJson = (String) request.getAttribute("semuaTokoJson");
    if (semuaTokoJson == null || semuaTokoJson.isEmpty()) semuaTokoJson = "[]";
    Set<Integer> reviewedReservationIds = (Set<Integer>) request.getAttribute("reviewedReservationIds");
    if (reviewedReservationIds == null) reviewedReservationIds = Collections.emptySet();
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<div class="space-y-5">

    <!-- ================= 1. HERO DISCOVERY & QUICK SEARCH (E-COMMERCE STANDARD) ================= -->
    <section class="rounded-2xl bg-[#2C3E50] text-white p-5 sm:p-7">
        <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
            <div class="inline-flex items-center gap-2 text-xs text-slate-200 font-medium">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4 text-[#ff8a7e] shrink-0">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M15 10.5a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z" />
                    <path stroke-linecap="round" stroke-linejoin="round" d="M19.5 10.5c0 7.142-7.5 11.25-7.5 11.25S4.5 17.642 4.5 10.5a7.5 7.5 0 1 1 15 0Z" />
                </svg>
                <span class="truncate max-w-xs sm:max-w-md"><%= FormatUtil.esc(lokasiUser) %></span>
                <span id="heroGpsChip" class="hidden inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-500/20 text-emerald-200 text-[10px] font-bold">
                    <span class="w-1.5 h-1.5 rounded-full bg-emerald-400"></span>
                    <span>GPS Aktif</span>
                </span>
            </div>
            <span class="inline-flex items-center gap-1.5 px-3 py-1 rounded-full bg-emerald-500/20 text-emerald-200 text-xs font-bold">
                <span class="w-1.5 h-1.5 rounded-full bg-emerald-400"></span>
                <span><%= totalTokoBuka %> Warung Buka Sekarang</span>
            </span>
        </div>

        <h1 class="text-xl sm:text-2xl font-extrabold tracking-tight mb-4">Mau beli apa di sekitar kos hari ini?</h1>

        <form action="<%= ctx %>/konsumen/showcase" method="GET" class="flex flex-col sm:flex-row gap-2.5">
            <div class="relative flex-1">
                <span class="absolute inset-y-0 left-0 pl-3.5 flex items-center pointer-events-none text-slate-400">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                        <path stroke-linecap="round" stroke-linejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607Z" />
                    </svg>
                </span>
                <input type="search" name="q"
                       placeholder="Cari indomie, beras, telur, gas LPG, kopi, atau nama warung..."
                       class="w-full pl-10 pr-4 py-3 rounded-xl bg-white text-[#2C3E50] placeholder:text-slate-400 text-sm font-medium border-0 focus:ring-2 focus:ring-[#E74C3C]" />
            </div>
            <button type="submit"
                    class="px-6 py-3 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white text-sm font-bold transition cursor-pointer shrink-0 inline-flex items-center justify-center gap-2">
                <span>Cari Barang</span>
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M13.5 4.5 21 12m0 0-7.5 7.5M21 12H3" />
                </svg>
            </button>
        </form>

        <!-- Shortcut Kategori Dinamis -->
        <div class="mt-3.5 flex flex-wrap items-center gap-2">
            <a href="<%= ctx %>/konsumen/showcase"
               class="px-3 py-1.5 rounded-full bg-white/15 hover:bg-white/25 text-white text-xs font-semibold transition">
                Semua Katalog
            </a>
            <% if (categories != null) {
                   for (String cat : categories) {
                       String encodedCat = URLEncoder.encode(cat, "UTF-8");
            %>
                <a href="<%= ctx %>/konsumen/showcase?q=<%= encodedCat %>"
                   class="px-3 py-1.5 rounded-full bg-white/10 hover:bg-white/20 text-slate-100 text-xs font-medium transition">
                    <%= FormatUtil.esc(cat) %>
                </a>
            <%     }
               } %>
        </div>
    </section>

    <!-- ================= 2. RINGKASAN RINGKAS (3 STAT STRIP) ================= -->
    <section class="grid grid-cols-1 sm:grid-cols-3 gap-4">
        <a href="<%= ctx %>/konsumen/reservasi"
           class="card-bubble p-4 flex items-center justify-between gap-3 hover:border-[#E74C3C] transition">
            <div>
                <p class="text-xs font-semibold text-slate-500">Pesanan Aktif</p>
                <p class="text-2xl font-extrabold text-[#2C3E50] mt-0.5"><%= jumlahAktif %> <span class="text-sm font-bold text-slate-500">Tiket</span></p>
                <p class="text-[11px] text-slate-400 mt-0.5">Menunggu konfirmasi atau diambil</p>
            </div>
            <span class="w-10 h-10 rounded-xl badge-amber bg-amber-100 text-amber-800 flex items-center justify-center shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-5 h-5">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
                </svg>
            </span>
        </a>

        <a href="<%= ctx %>/konsumen/reservasi"
           class="card-bubble p-4 flex items-center justify-between gap-3 hover:border-[#E74C3C] transition">
            <div>
                <p class="text-xs font-semibold text-slate-500">Keranjang Saat Ini</p>
                <p class="text-2xl font-extrabold text-[#2C3E50] mt-0.5"><span id="statCartQty"><%= navCartQty %></span> <span class="text-sm font-bold text-slate-500">Item</span></p>
                <p class="text-[11px] text-slate-400 mt-0.5">Siap dikunci stoknya untuk pickup</p>
            </div>
            <span class="w-10 h-10 rounded-xl badge-brand bg-[#FDEAEA] text-[#C0392B] flex items-center justify-center shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-5 h-5">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 10.5V6a3.75 3.75 0 1 0-7.5 0v4.5m11.356-1.993 1.263 12c.07.665-.45 1.243-1.119 1.243H4.25a1.125 1.125 0 0 1-1.12-1.243l1.264-12A1.125 1.125 0 0 1 5.513 7.5h12.974c.576 0 1.059.435 1.119 1.007Z" />
                </svg>
            </span>
        </a>

        <a href="<%= ctx %>/konsumen/reservasi"
           class="card-bubble p-4 flex items-center justify-between gap-3 hover:border-[#E74C3C] transition">
            <div>
                <p class="text-xs font-semibold text-slate-500">Akumulasi Belanja Selesai</p>
                <p class="text-2xl font-extrabold text-[#2C3E50] mt-0.5">Rp <%= FormatUtil.rupiahNumber(totalBelanjaSelesai) %></p>
                <p class="text-[11px] text-slate-400 mt-0.5">Total nilai reservasi tuntas</p>
            </div>
            <span class="w-10 h-10 rounded-xl badge-emerald bg-emerald-100 text-emerald-800 flex items-center justify-center shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-5 h-5">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75M21 12a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
                </svg>
            </span>
        </a>
    </section>

    <!-- ================= 3. DUA KOLOM PROPORSIONAL (KIRI: PESANAN SAYA BERTAB, KANAN: WARUNG TERDEKAT — TINGGI 540px) ================= -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-stretch">

        <!-- CARD A: PESANAN SAYA (1 CARD BERTAB: AKTIF | RIWAYAT) -->
        <section class="card-bubble p-5 sm:p-6 lg:col-span-7 lg:h-[540px] flex flex-col justify-between min-h-0">
            <div class="flex flex-col flex-1 min-h-0">
                <div class="flex flex-wrap items-center justify-between gap-3 mb-4 shrink-0">
                    <div>
                        <h3 class="font-extrabold text-[#2C3E50] text-base">Pesanan Saya</h3>
                        <p class="text-xs text-slate-500 mt-0.5">Pantau reservasi aktif dan riwayat transaksi dalam satu tempat</p>
                    </div>
                    <div role="tablist" aria-label="Filter pesanan"
                         class="inline-flex bg-slate-100 border border-slate-200 p-1 rounded-xl text-xs font-bold gap-1 shrink-0">
                        <button type="button" id="btnTabAktif" role="tab" aria-selected="true" aria-controls="panelPesananAktif"
                                onclick="switchPesananTab('aktif')"
                                class="px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer">
                            Aktif (<%= jumlahAktif %>)
                        </button>
                        <button type="button" id="btnTabRiwayat" role="tab" aria-selected="false" aria-controls="panelPesananRiwayat"
                                onclick="switchPesananTab('riwayat')"
                                class="px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer">
                            Riwayat (<%= totalRiwayat %>)
                        </button>
                    </div>
                </div>

                <!-- Panel Tab: Reservasi Aktif -->
                <div id="panelPesananAktif" role="tabpanel" aria-labelledby="btnTabAktif"
                     class="space-y-3 flex-1 overflow-y-auto pr-1 warlok-scroll">
                    <% if (reservasiAktif != null && !reservasiAktif.isEmpty()) {
                           for (Reservasi res : reservasiAktif) {
                               boolean expired = FormatUtil.isExpired(res.getBatasAmbil());
                               String sisaLabel = FormatUtil.sisaWaktuLabel(res.getBatasAmbil());
                    %>
                        <a href="<%= ctx %>/konsumen/reservasi"
                           class="block p-4 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] hover:border-[#E74C3C] hover:bg-white hover:shadow-sm transition space-y-2 text-xs">
                            <div class="flex flex-wrap items-center justify-between gap-2">
                                <div class="flex items-center gap-2">
                                    <span class="font-mono font-bold bg-[#2C3E50] text-white px-2 py-0.5 rounded-md"><%= FormatUtil.esc(res.getKodeReservasi()) %></span>
                                    <span class="px-2.5 py-0.5 rounded-full font-bold <%= FormatUtil.statusReservasiBadgeClass(res.getStatus()) %>">
                                        <%= FormatUtil.esc(FormatUtil.statusReservasiLabel(res.getStatus())) %>
                                    </span>
                                </div>
                                <span class="warlok-deadline-badge font-bold px-2.5 py-0.5 rounded-full <%= expired ? "badge-red bg-red-100 text-red-700" : "badge-amber bg-amber-100 text-amber-800" %>"
                                      data-deadline-ms="<%= res.getBatasAmbil() != null ? res.getBatasAmbil().getTime() : 0L %>"
                                      data-deadline-jam="<%= FormatUtil.esc(res.getBatasAmbilJamWib()) %>">
                                    Batas <%= FormatUtil.esc(res.getBatasAmbilJamWib()) %> WIB &bull; <%= FormatUtil.esc(sisaLabel) %>
                                </span>
                            </div>
                            <div class="flex flex-wrap items-end justify-between gap-2">
                                <div class="min-w-0">
                                    <p class="font-bold text-sm text-[#2C3E50] truncate"><%= res.getProduct() != null ? FormatUtil.esc(res.getProduct().getNama()) : "-" %> (x<%= res.getJumlah() %>)</p>
                                    <p class="text-slate-500 mt-0.5 truncate"><%= res.getStore() != null ? FormatUtil.esc(res.getStore().getNama()) : "-" %></p>
                                </div>
                                <div class="flex items-center gap-2 shrink-0">
                                    <p class="font-extrabold text-sm text-[#2C3E50]">Rp <%= FormatUtil.rupiahNumber(res.getTotalHarga()) %></p>
                                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4 text-slate-400">
                                        <path stroke-linecap="round" stroke-linejoin="round" d="m8.25 4.5 7.5 7.5-7.5 7.5" />
                                    </svg>
                                </div>
                            </div>
                        </a>
                    <%     }
                       } else { %>
                        <div class="h-full min-h-[260px] p-6 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex flex-col items-center justify-center text-center space-y-2.5">
                            <div class="w-11 h-11 rounded-full icon-box-neutral bg-slate-200/80 text-[#2C3E50] flex items-center justify-center">
                                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.8" stroke="currentColor" class="w-5 h-5">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 10.5V6a3.75 3.75 0 1 0-7.5 0v4.5m11.356-1.993 1.263 12c.07.665-.45 1.243-1.119 1.243H4.25a1.125 1.125 0 0 1-1.12-1.243l1.264-12A1.125 1.125 0 0 1 5.513 7.5h12.974c.576 0 1.059.435 1.119 1.007Z" />
                                </svg>
                            </div>
                            <div>
                                <p class="text-sm font-bold text-[#2C3E50]">Belum ada reservasi aktif</p>
                                <p class="text-xs text-slate-500 mt-1">Cari kebutuhan harian di warung terdekat dan kunci stok sebelum datang mengambil.</p>
                            </div>
                            <a href="<%= ctx %>/konsumen/showcase" class="inline-flex items-center gap-1.5 px-4 py-2 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white text-xs font-bold transition">
                                <span>Mulai Cari Barang</span>
                            </a>
                        </div>
                    <% } %>
                </div>

                <!-- Panel Tab: Riwayat Transaksi & Beli Lagi -->
                <div id="panelPesananRiwayat" role="tabpanel" aria-labelledby="btnTabRiwayat"
                     class="hidden space-y-3 flex-1 overflow-y-auto pr-1 warlok-scroll">
                    <% if (riwayatReservasi != null && !riwayatReservasi.isEmpty()) {
                           for (Reservasi item : riwayatReservasi) {
                               boolean isCompleted = "completed".equalsIgnoreCase(item.getStatus());
                    %>
                        <div class="p-4 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex flex-wrap items-center justify-between gap-3 text-xs">
                            <div class="min-w-0 flex-1 space-y-1">
                                <div class="flex flex-wrap items-center gap-2">
                                    <span class="font-mono font-bold text-[#2C3E50]"><%= FormatUtil.esc(item.getKodeReservasi()) %></span>
                                    <span class="font-bold text-sm text-[#2C3E50] truncate"><%= item.getProduct() != null ? FormatUtil.esc(item.getProduct().getNama()) : "-" %></span>
                                </div>
                                <p class="text-slate-500">
                                    <%= item.getStore() != null ? FormatUtil.esc(item.getStore().getNama()) : "-" %> &bull; x<%= item.getJumlah() %> &bull; Rp <%= FormatUtil.rupiahNumber(item.getTotalHarga()) %> &bull; <%= FormatUtil.esc(FormatUtil.formatTanggalSingkatWib(item.getUpdatedAt())) %>
                                </p>
                            </div>
                            <div class="flex flex-wrap items-center gap-2 shrink-0">
                                <span class="px-2.5 py-1 rounded-full font-bold text-[11px] <%= FormatUtil.statusReservasiBadgeClass(item.getStatus()) %>">
                                    <%= FormatUtil.esc(FormatUtil.statusReservasiLabel(item.getStatus())) %>
                                </span>
                                <% if (isCompleted) {
                                       boolean sudahDiulas = reviewedReservationIds.contains(item.getId());
                                       String storeNm = item.getStore() != null ? item.getStore().getNama() : "Warung Lokal";
                                       String prodNm = item.getProduct() != null ? item.getProduct().getNama() : "Produk";
                                       if (!sudahDiulas) { %>
                                    <button type="button"
                                            data-res-id="<%= item.getId() %>"
                                            data-res-kode="<%= FormatUtil.esc(item.getKodeReservasi()) %>"
                                            data-store-id="<%= item.getStoreId() %>"
                                            data-store-name="<%= FormatUtil.esc(storeNm) %>"
                                            data-product-id="<%= item.getProductId() %>"
                                            data-product-name="<%= FormatUtil.esc(prodNm) %>"
                                            onclick="openRatingModal(this)"
                                            class="px-3 py-1 rounded-lg badge-amber bg-amber-100 hover:bg-amber-200 text-amber-900 font-bold transition cursor-pointer inline-flex items-center gap-1">
                                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5 text-amber-500">
                                            <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                        </svg>
                                        <span>Beri Rating</span>
                                    </button>
                                <%     } else { %>
                                    <span class="px-2.5 py-1 rounded-full badge-emerald bg-emerald-100 text-emerald-800 font-bold text-[11px] inline-flex items-center gap-1">
                                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3 h-3">
                                            <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                        </svg>
                                        <span>Diulas</span>
                                    </span>
                                <%     }
                                   } %>
                                <% if (isCompleted && item.getProductId() > 0) {
                                       boolean produkTersedia = item.getProduct() != null && item.getProduct().isAktif() && item.getProduct().getStok() > 0;
                                       boolean tokoSedangBuka = item.getStore() != null && item.getStore().isOperatingNow();
                                       if (produkTersedia && tokoSedangBuka) { %>
                                    <button type="button"
                                            data-product-id="<%= item.getProductId() %>"
                                            data-product-name="<%= FormatUtil.esc(item.getProduct().getNama()) %>"
                                            onclick="tambahKeranjangCepat(this)"
                                            class="px-3 py-1 rounded-lg border border-[#2C3E50]/20 hover:border-[#E74C3C] hover:text-[#E74C3C] text-[#2C3E50] font-bold transition cursor-pointer">
                                        Beli Lagi
                                    </button>
                                <%     } else if (!produkTersedia) { %>
                                    <span class="px-2.5 py-1 rounded-lg badge-red bg-red-100 text-red-700 font-bold text-[11px] cursor-not-allowed">
                                        Stok Habis
                                    </span>
                                <%     } else { %>
                                    <span class="px-2.5 py-1 rounded-lg badge-slate bg-slate-200 text-slate-500 font-bold text-[11px] cursor-not-allowed">
                                        Toko Tutup
                                    </span>
                                <%     }
                                   } %>
                            </div>
                        </div>
                    <%     }
                       } else { %>
                        <div class="h-full min-h-[260px] p-6 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 flex flex-col items-center justify-center text-center space-y-2">
                            <p class="text-sm font-bold text-[#2C3E50]">Belum ada riwayat transaksi selesai</p>
                            <p class="text-xs text-slate-500">Setelah pesanan diambil di warung, riwayat dan pintasan Beli Lagi akan muncul di sini.</p>
                        </div>
                    <% } %>
                </div>
            </div>

            <a id="pesananFooterCta" href="<%= ctx %>/konsumen/reservasi"
               class="mt-4 shrink-0 w-full py-2.5 rounded-xl bg-slate-100 hover:bg-slate-200 text-[#2C3E50] font-bold text-xs text-center transition block">
                Kelola Semua Reservasi (<%= jumlahAktif %>)
            </a>
        </section>

        <!-- CARD B: WARUNG TERDEKAT (COL-5, TINGGI 540px SEJAJAR DENGAN PESANAN SAYA) -->
        <section class="card-bubble p-5 sm:p-6 lg:col-span-5 lg:h-[540px] flex flex-col justify-between min-h-0">
            <div class="flex flex-col flex-1 min-h-0">
                <div class="flex items-center justify-between gap-3 mb-4 shrink-0">
                    <div class="min-w-0">
                        <h3 class="font-extrabold text-[#2C3E50] text-base">Warung Terdekat</h3>
                        <p id="warungTerdekatSub" class="text-xs text-slate-500 mt-0.5 truncate">Urut jarak dari sekitar kampus &bull; Klik warung untuk lihat stok</p>
                    </div>
                    <button type="button" id="btnRefreshGps" onclick="detectDashboardGps(true)"
                            title="Perbarui jarak dari GPS perangkat Anda" aria-label="Perbarui lokasi GPS"
                            class="inline-flex items-center gap-1.5 px-2.5 py-1.5 rounded-lg icon-box-neutral bg-slate-200/80 hover:bg-slate-300 text-[#2C3E50] text-[11px] font-bold transition cursor-pointer shrink-0">
                        <span id="dashGpsDot" class="w-2 h-2 rounded-full bg-amber-400 animate-pulse shrink-0"></span>
                        <span id="dashGpsLabel">GPS</span>
                    </button>
                </div>

                <div id="warungTerdekatList" class="space-y-3 flex-1 overflow-y-auto pr-1 warlok-scroll">
                    <% if (tokoTerdekat != null && !tokoTerdekat.isEmpty()) {
                           for (Store t : tokoTerdekat) {
                               int jalanMnt = FormatUtil.estimasiJalanMenit(t.getJarakMeter());
                               int readyCount = t.countReadyProducts();
                    %>
                        <a href="<%= ctx %>/konsumen/showcase?store_id=<%= t.getId() %>"
                           class="block p-3.5 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] hover:border-[#E74C3C] hover:bg-white hover:shadow-sm transition text-xs">
                            <div class="flex items-center justify-between gap-3">
                                <div class="min-w-0 flex-1">
                                    <p class="font-bold text-sm text-[#2C3E50] truncate"><%= FormatUtil.esc(t.getNama()) %></p>
                                    <p class="text-slate-500 mt-0.5">
                                        <%= FormatUtil.esc(FormatUtil.formatJarak(t.getJarakMeter())) %> &bull; ~<%= jalanMnt %> mnt jalan &bull; <%= readyCount %> produk siap
                                    </p>
                                    <p class="text-slate-400 flex flex-wrap items-center gap-1.5 mt-1">
                                        <span><%= FormatUtil.esc(t.getJamKerjaLabel()) %></span>
                                        <span>&bull;</span>
                                        <span class="inline-flex items-center gap-0.5 font-semibold <%= t.hasReviews() ? "text-amber-600" : "text-slate-400" %>">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5">
                                                <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                            </svg>
                                            <span><%= FormatUtil.esc(t.getRatingDisplay()) %></span>
                                        </span>
                                    </p>
                                </div>
                                <div class="flex items-center gap-2 shrink-0">
                                    <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full font-bold <%= t.isOperatingNow() ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-red bg-red-100 text-red-700" %>">
                                        <span class="w-1.5 h-1.5 rounded-full <%= t.isOperatingNow() ? "bg-emerald-500" : "bg-red-500" %>"></span>
                                        <span><%= t.isOperatingNow() ? "Buka" : "Tutup" %></span>
                                    </span>
                                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4 text-slate-400">
                                        <path stroke-linecap="round" stroke-linejoin="round" d="m8.25 4.5 7.5 7.5-7.5 7.5" />
                                    </svg>
                                </div>
                            </div>
                        </a>
                    <%     }
                       } else { %>
                        <div class="p-6 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 text-center text-xs text-slate-500">
                            Belum ada warung mitra terdaftar di sekitar Anda.
                        </div>
                    <% } %>
                </div>
            </div>

            <a href="<%= ctx %>/konsumen/showcase" class="mt-4 shrink-0 w-full py-2.5 rounded-xl bg-[#2C3E50] hover:bg-slate-700 text-white font-bold text-xs text-center transition block">
                Buka Showcase &amp; Peta Radius
            </a>
        </section>

    </div>

    <!-- ================= 4. PRODUK SIAP DI WARUNG TERDEKAT (FULL-WIDTH 4 KOLOM) ================= -->
    <section class="card-bubble p-5 sm:p-6">
        <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
            <div>
                <h3 class="font-extrabold text-[#2C3E50] text-base">Produk Siap di Warung Terdekat</h3>
                <p class="text-xs text-slate-500 mt-0.5">Langsung tambah ke keranjang reservasi tanpa pindah halaman</p>
            </div>
            <a href="<%= ctx %>/konsumen/showcase" class="text-xs font-bold text-[#E74C3C] hover:underline flex items-center gap-1 shrink-0">
                <span>Lihat Semua Katalog</span>
                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                    <polyline points="9 18 15 12 9 6"></polyline>
                </svg>
            </a>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4">
            <% if (produkTerdekat != null && !produkTerdekat.isEmpty()) {
                   for (Produk p : produkTerdekat) {
                       Store st = p.getStore();
                       String imgUrl = p.getImageUrl(ctx);
                       boolean tokoBuka = st != null && st.isOperatingNow();
                       String jarakLabel = st != null ? FormatUtil.formatJarak(st.getJarakMeter()) : "-";
                       String namaToko = st != null ? st.getNama() : "Warung Lokal";
                       int storeId = st != null ? st.getId() : p.getStoreId();
            %>
                <article class="rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] hover:border-[#E74C3C] hover:bg-white hover:shadow-sm transition overflow-hidden flex flex-col justify-between">
                    <div>
                        <a href="<%= ctx %>/konsumen/showcase?store_id=<%= storeId %>" class="block h-36 w-full bg-white border-b border-slate-200 relative overflow-hidden">
                            <% if (imgUrl != null && !imgUrl.isEmpty()) { %>
                                <img src="<%= FormatUtil.esc(imgUrl) %>" alt="<%= FormatUtil.esc(p.getNama()) %>" loading="lazy"
                                     class="w-full h-full object-contain p-2.5" />
                            <% } else { %>
                                <div class="w-full h-full flex items-center justify-center text-slate-300">
                                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.5" stroke="currentColor" class="w-10 h-10">
                                        <path stroke-linecap="round" stroke-linejoin="round" d="m20.25 7.5-.625 10.632a2.25 2.25 0 0 1-2.247 2.118H6.622a2.25 2.25 0 0 1-2.247-2.118L3.75 7.5M10 11.25h4M3.375 7.5h17.25c.621 0 1.125-.504 1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125Z" />
                                    </svg>
                                </div>
                            <% } %>
                            <span class="warlok-prod-dist absolute top-2.5 left-2.5 px-2 py-0.5 rounded-full text-[10px] font-bold bg-[#2C3E50] text-white"
                                  data-store-lat="<%= st != null ? String.format(java.util.Locale.US, "%.7f", st.getLatitude()) : "" %>"
                                  data-store-lng="<%= st != null ? String.format(java.util.Locale.US, "%.7f", st.getLongitude()) : "" %>">
                                <%= FormatUtil.esc(jarakLabel) %>
                            </span>
                            <span class="absolute top-2.5 right-2.5 px-2 py-0.5 rounded-full text-[10px] font-bold <%= tokoBuka ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-red bg-red-100 text-red-700" %>">
                                <%= tokoBuka ? "Buka" : "Tutup" %>
                            </span>
                        </a>

                        <div class="p-3.5 space-y-1.5 text-xs">
                            <span class="inline-block px-2 py-0.5 rounded-full text-[10px] font-bold badge-slate bg-slate-200 text-slate-700">
                                <%= FormatUtil.esc(p.getKategori()) %>
                            </span>
                            <a href="<%= ctx %>/konsumen/showcase?store_id=<%= storeId %>" class="block font-bold text-sm text-[#2C3E50] hover:text-[#E74C3C] line-clamp-1 transition">
                                <%= FormatUtil.esc(p.getNama()) %>
                            </a>
                            <p class="text-[11px] text-slate-500 truncate">
                                <%= FormatUtil.esc(namaToko) %> &bull; Stok <b class="text-[#2C3E50]"><%= p.getStok() %></b>
                            </p>
                            <div class="pt-1 flex items-baseline gap-1">
                                <span class="text-base font-extrabold text-[#E74C3C]">Rp <%= FormatUtil.rupiahNumber(p.getHarga()) %></span>
                                <span class="text-[10px] text-slate-400 truncate">/ <%= FormatUtil.esc(p.getSatuan()) %></span>
                            </div>
                        </div>
                    </div>

                    <div class="px-3.5 pb-3.5">
                        <% if (tokoBuka) { %>
                            <button type="button"
                                    data-product-id="<%= p.getId() %>"
                                    data-product-name="<%= FormatUtil.esc(p.getNama()) %>"
                                    onclick="tambahKeranjangCepat(this)"
                                    class="w-full py-2 px-3 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white text-xs font-bold text-center transition inline-flex items-center justify-center gap-1.5 cursor-pointer disabled:opacity-60 disabled:cursor-wait">
                                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-3.5 h-3.5 shrink-0">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="M12 4.5v15m7.5-7.5h-15" />
                                </svg>
                                <span>Keranjang</span>
                            </button>
                        <% } else { %>
                            <a href="<%= ctx %>/konsumen/showcase?store_id=<%= storeId %>"
                               class="w-full py-2 px-3 rounded-xl bg-slate-200 hover:bg-slate-300 text-[#2C3E50] text-xs font-bold text-center transition block">
                                Lihat di Toko
                            </a>
                        <% } %>
                    </div>
                </article>
            <%     }
               } else { %>
                <div class="sm:col-span-2 lg:col-span-4 p-8 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 text-center text-xs text-slate-500">
                    Belum ada produk siap ambil di warung sekitar saat ini.
                </div>
            <% } %>
        </div>
    </section>

    <!-- ================= 5. SUARA KOMUNITAS (FULL-WIDTH 3 KOLOM) ================= -->
    <section class="card-bubble p-5 sm:p-6">
        <div class="flex flex-wrap items-center justify-between gap-3 mb-4">
            <div class="flex items-center gap-3">
                <span class="w-9 h-9 rounded-lg badge-brand bg-[#FDEAEA] text-[#C0392B] flex items-center justify-center shrink-0">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M7.5 8.25h9m-9 3H12m-9.75 1.51c0 1.6 1.123 2.994 2.707 3.227 1.129.166 2.27.293 3.423.379.35.026.67.21.865.501L12 21l2.755-4.133a1.14 1.14 0 0 1 .865-.501 48.172 48.172 0 0 0 3.423-.379c1.584-.233 2.707-1.626 2.707-3.228V6.741c0-1.602-1.123-2.995-2.707-3.228A48.394 48.394 0 0 0 12 3c-2.392 0-4.744.175-7.043.513C3.373 3.746 2.25 5.14 2.25 6.741v6.018Z" />
                    </svg>
                </span>
                <div>
                    <h3 class="font-extrabold text-[#2C3E50] text-base">Suara Komunitas</h3>
                    <p class="text-xs text-slate-500 mt-0.5">Laporan stok &amp; ulasan terbaru mahasiswa</p>
                </div>
            </div>
            <a href="<%= ctx %>/konsumen/ulasan" class="px-4 py-2 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white font-bold text-xs transition shrink-0">
                Tulis Ulasan &amp; Voting Stok
            </a>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-3 gap-3 text-xs">
            <% if (ulasanTerbaru != null && !ulasanTerbaru.isEmpty()) {
                   for (Ulasan rev : ulasanTerbaru) { %>
                <div class="p-4 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] flex flex-col justify-between gap-2">
                    <div class="space-y-1.5">
                        <div class="flex items-center justify-between gap-2 font-bold">
                            <span class="text-[#2C3E50] truncate"><%= rev.getStore() != null ? FormatUtil.esc(rev.getStore().getNama()) : "-" %></span>
                            <span class="inline-flex items-center gap-1 text-amber-600 shrink-0">
                                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5">
                                    <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                </svg>
                                <span><%= rev.getRating() %>.0</span>
                            </span>
                        </div>
                        <div class="flex flex-wrap items-center gap-1.5">
                            <span class="inline-block px-2 py-0.5 rounded-full text-[10px] font-bold <%= rev.isAkuratSesuai() ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-red bg-red-100 text-red-700" %>">
                                <%= rev.isAkuratSesuai() ? "Stok Akurat" : "Laporan Ketidaksesuaian" %>
                            </span>
                            <% if (rev.getProduct() != null) { %>
                                <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full text-[10px] font-bold badge-slate bg-slate-200 text-slate-700 max-w-full">
                                    <span class="truncate max-w-[140px]">Produk: <%= FormatUtil.esc(rev.getProduct().getNama()) %></span>
                                    <% if (rev.getRatingProduk() != null) { %>
                                        <span class="text-amber-600 shrink-0">&starf; <%= rev.getRatingProduk() %>.0</span>
                                    <% } %>
                                </span>
                            <% } %>
                        </div>
                        <p class="text-slate-600 line-clamp-2">"<%= FormatUtil.esc(rev.getKomentar()) %>"</p>
                    </div>
                    <p class="text-[11px] text-slate-400">
                        <%= rev.getUser() != null ? FormatUtil.esc(rev.getUser().getNama()) : "Mahasiswa" %> &bull; <%= FormatUtil.esc(rev.getWaktuRelatif()) %>
                    </p>
                </div>
            <%     }
               } else { %>
                <div class="md:col-span-3 p-6 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 text-center text-slate-500">
                    Belum ada ulasan komunitas terbaru.
                </div>
            <% } %>
        </div>
    </section>

</div>

<div id="warlokCartToast" role="status" aria-live="polite"
     class="hidden fixed bottom-5 right-5 z-50 max-w-sm rounded-xl bg-[#2C3E50] text-white shadow-xl border border-slate-700 px-4 py-3 text-xs flex items-center justify-between gap-3">
    <span id="warlokCartToastText" class="font-semibold leading-snug"></span>
    <a id="warlokCartToastLink" href="<%= ctx %>/konsumen/reservasi"
       class="shrink-0 font-bold text-[#ff8a7e] hover:underline whitespace-nowrap">
        Buka Keranjang &rarr;
    </a>
</div>

<!-- MODAL BERI RATING TOKO & PRODUK DARI RIWAYAT TRANSAKSI -->
<dialog id="ratingTransaksiModal" class="w-[calc(100%-24px)] max-w-lg max-h-[90vh] overflow-y-auto rounded-2xl bg-white p-0 text-[#2C3E50] backdrop:bg-black/60 shadow-2xl border border-gray-200 warlok-scroll">
    <div class="sticky top-0 z-10 px-5 py-4 bg-[#2C3E50] text-white rounded-t-2xl flex items-center justify-between gap-3">
        <div>
            <h3 class="text-sm font-extrabold">Beri Rating Toko &amp; Produk</h3>
            <p class="text-[11px] text-slate-300">Penilaian terverifikasi berdasarkan riwayat transaksi selesai Anda</p>
        </div>
        <button type="button" onclick="document.getElementById('ratingTransaksiModal').close()" aria-label="Tutup dialog" class="text-slate-300 hover:text-white cursor-pointer">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 18 18 6M6 6l12 12" />
            </svg>
        </button>
    </div>

    <form id="ratingModalForm" action="<%= ctx %>/konsumen/ulasan/store" method="POST" onsubmit="return validateRatingModalForm()" class="p-5 space-y-4 text-xs">
        <input type="hidden" name="redirect_to" value="dashboard">
        <input type="hidden" name="reservation_id" id="rmReservationId" value="">
        <input type="hidden" name="store_id" id="rmStoreId" value="">
        <input type="hidden" name="rating_target" id="rmRatingTarget" value="toko_produk">
        <input type="hidden" name="rating" id="rmRatingToko" value="5">
        <input type="hidden" name="rating_produk" id="rmRatingProduk" value="5">

        <div class="p-3 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 space-y-0.5">
            <p class="font-mono font-bold text-[#2C3E50]" id="rmKodeLabel">-</p>
            <p class="font-bold text-sm text-[#2C3E50]" id="rmProdukLabel">-</p>
            <p class="text-slate-500" id="rmStoreLabel">-</p>
        </div>

        <div class="space-y-2.5">
            <div class="flex items-center justify-between gap-2">
                <p class="font-bold text-[#2C3E50]">Centang bagian yang ingin Anda nilai</p>
                <span id="rmTargetHint" class="hidden text-[11px] font-semibold text-red-600">Minimal pilih salah satu</span>
            </div>

            <!-- Checkbox Card 1: Pelayanan Toko -->
            <div class="p-3 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 space-y-2">
                <label class="flex items-center gap-2.5 cursor-pointer select-none">
                    <input type="checkbox" id="rmCheckToko" checked onchange="syncRatingTargets('toko')"
                           class="w-4 h-4 rounded accent-[#E74C3C] cursor-pointer shrink-0">
                    <span class="min-w-0 flex-1">
                        <span class="font-bold text-[#2C3E50]">Nilai Pelayanan Toko</span>
                        <span id="rmStoreInline" class="text-[11px] text-slate-500 ml-1"></span>
                    </span>
                </label>
                <div id="rmWrapToko" class="pl-6 space-y-1">
                    <div class="flex items-center justify-between gap-2">
                        <div class="flex items-center gap-1" id="rmStarsToko"></div>
                        <span id="rmTokoText" class="text-[11px] font-semibold text-amber-600 shrink-0">5.0 - Sangat Memuaskan</span>
                    </div>
                </div>
            </div>

            <!-- Checkbox Card 2: Kualitas Produk -->
            <div class="p-3 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 space-y-2">
                <label class="flex items-center gap-2.5 cursor-pointer select-none">
                    <input type="checkbox" id="rmCheckProduk" checked onchange="syncRatingTargets('produk')"
                           class="w-4 h-4 rounded accent-[#E74C3C] cursor-pointer shrink-0">
                    <span class="min-w-0 flex-1">
                        <span class="font-bold text-[#2C3E50]">Nilai Kualitas Produk</span>
                        <span id="rmProdukInline" class="text-[11px] text-slate-500 ml-1"></span>
                    </span>
                </label>
                <div id="rmWrapProduk" class="pl-6 space-y-1">
                    <div class="flex items-center justify-between gap-2">
                        <div class="flex items-center gap-1" id="rmStarsProduk"></div>
                        <span id="rmProdukText" class="text-[11px] font-semibold text-amber-600 shrink-0">5.0 - Sangat Memuaskan</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Dynamic Multi-Select Checkbox Tags (Tokopedia/Shopee/GoFood/Amazon pattern) -->
        <div id="rmTagsSection" class="space-y-2">
            <p id="rmTagsTitle" class="font-bold text-[#2C3E50]">Apa yang bikin kamu puas?</p>
            <div id="rmTagsContainer" class="flex flex-wrap gap-2"></div>
        </div>

        <input type="hidden" id="rmAkurasi" name="status_akurasi" value="Stok &amp; Harga Akurat Sesuai Aplikasi">

        <div>
            <label for="rmKomentar" class="block font-bold text-[#2C3E50] mb-1">Ulasan Tambahan <span class="font-normal text-slate-400">(opsional jika sudah centang tag)</span></label>
            <textarea id="rmKomentar" name="komentar" rows="3"
                      placeholder="Ceritakan pengalaman pelayanan warung atau kualitas produk..."
                      class="w-full p-2.5 bg-slate-50 border border-slate-300 rounded-xl focus:border-[#E74C3C] focus:bg-white focus:outline-none"></textarea>
            <p id="rmFormError" class="hidden text-[11px] font-semibold text-red-600 mt-1">Pilih minimal 1 tag checkbox di atas atau tulis ulasan singkat.</p>
        </div>

        <div class="flex items-center justify-end gap-2 pt-1">
            <button type="button" onclick="document.getElementById('ratingTransaksiModal').close()"
                    class="px-4 py-2 rounded-xl border border-slate-300 font-bold text-[#2C3E50] hover:bg-slate-100 cursor-pointer transition">
                Batal
            </button>
            <button type="submit"
                    class="px-4 py-2 rounded-xl bg-[#E74C3C] hover:bg-[#D63031] text-white font-bold cursor-pointer transition">
                Kirim Rating &amp; Ulasan
            </button>
        </div>
    </form>
</dialog>

<script>
const WARLOK_CTX = "<%= ctx %>";
const WARLOK_ALL_STORES = <%= semuaTokoJson %>;
let cartToastTimer = null;

function switchPesananTab(tab) {
    const isAktif = tab === "aktif";
    const btnAktif = document.getElementById("btnTabAktif");
    const btnRiwayat = document.getElementById("btnTabRiwayat");
    const panelAktif = document.getElementById("panelPesananAktif");
    const panelRiwayat = document.getElementById("panelPesananRiwayat");
    const footerCta = document.getElementById("pesananFooterCta");

    const activeCls = "px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white transition cursor-pointer";
    const idleCls = "px-3 py-1.5 rounded-lg text-slate-500 hover:text-[#2C3E50] transition cursor-pointer";

    if (btnAktif && btnRiwayat) {
        btnAktif.className = isAktif ? activeCls : idleCls;
        btnAktif.setAttribute("aria-selected", String(isAktif));
        btnRiwayat.className = isAktif ? idleCls : activeCls;
        btnRiwayat.setAttribute("aria-selected", String(!isAktif));
    }
    if (panelAktif && panelRiwayat) {
        panelAktif.classList.toggle("hidden", !isAktif);
        panelRiwayat.classList.toggle("hidden", isAktif);
    }
    if (footerCta) {
        footerCta.textContent = isAktif
            ? "Kelola Semua Reservasi (<%= jumlahAktif %>)"
            : "Lihat Semua Riwayat Transaksi (<%= totalRiwayat %>)";
    }
}

function showCartToast(message, isError) {
    const toast = document.getElementById("warlokCartToast");
    const textEl = document.getElementById("warlokCartToastText");
    const linkEl = document.getElementById("warlokCartToastLink");
    if (!toast || !textEl) return;

    textEl.textContent = message;
    toast.className = "fixed bottom-5 right-5 z-50 max-w-sm rounded-xl shadow-xl border px-4 py-3 text-xs flex items-center justify-between gap-3 "
        + (isError ? "bg-red-700 text-white border-red-800" : "bg-[#2C3E50] text-white border-slate-700");
    if (linkEl) linkEl.classList.toggle("hidden", Boolean(isError));

    if (cartToastTimer) clearTimeout(cartToastTimer);
    cartToastTimer = setTimeout(() => {
        toast.classList.add("hidden");
    }, 4500);
}

function syncCartCounters(totalQty) {
    const qty = Number(totalQty || 0);
    const statQty = document.getElementById("statCartQty");
    if (statQty) statQty.textContent = String(qty);

    const sidebarBadge = document.getElementById("sidebarCartBadge");
    const sidebarCount = document.getElementById("sidebarCartCount");
    if (sidebarCount) sidebarCount.textContent = String(qty);
    if (sidebarBadge) {
        sidebarBadge.classList.toggle("hidden", qty <= 0);
        sidebarBadge.classList.toggle("inline-flex", qty > 0);
    }

    const headerLink = document.getElementById("headerCartLink");
    const headerText = document.getElementById("headerCartText");
    const headerDot = document.getElementById("headerCartDot");
    if (headerText) headerText.textContent = qty > 0 ? (qty + " di Keranjang") : "Keranjang";
    if (headerDot) {
        headerDot.classList.toggle("hidden", qty <= 0);
        headerDot.classList.toggle("block", qty > 0);
    }
    if (headerLink && qty > 0) {
        headerLink.className = "relative px-3 py-1.5 rounded-xl border text-xs font-bold inline-flex items-center gap-1.5 transition badge-brand bg-[#FDEAEA] text-[#C0392B] border-[#E74C3C]/30";
    }
}

async function tambahKeranjangCepat(btn) {
    if (!btn || btn.disabled) return;
    const productId = Number(btn.dataset.productId || 0);
    const productName = btn.dataset.productName || "Produk";
    if (productId <= 0) return;

    const origHtml = btn.innerHTML;
    btn.disabled = true;
    btn.textContent = "Menambahkan...";

    try {
        const client = new WarlokApiClient(WARLOK_CTX);
        const res = await client.addToCart(productId, 1);
        if (res && res.ok && res.data) {
            syncCartCounters(res.data.total_qty);
            btn.textContent = "✓ Ditambahkan";
            showCartToast(res.data.message || (productName + " ditambahkan ke keranjang."), false);
            setTimeout(() => {
                btn.innerHTML = origHtml;
                btn.disabled = false;
            }, 1500);
        } else {
            const errMsg = (res && res.data && res.data.message) ? res.data.message : "Gagal menambahkan produk ke keranjang.";
            showCartToast(errMsg, true);
            btn.innerHTML = origHtml;
            btn.disabled = false;
        }
    } catch (err) {
        showCartToast("Koneksi gagal saat menambahkan " + productName + ".", true);
        btn.innerHTML = origHtml;
        btn.disabled = false;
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
            el.className = "warlok-deadline-badge font-bold px-2.5 py-0.5 rounded-full badge-red bg-red-100 text-red-700";
            el.textContent = "Batas " + jam + " WIB • Batas ambil lewat";
        } else {
            const sisa = diffMin < 60
                ? ("Sisa " + diffMin + " mnt")
                : ("Sisa " + Math.floor(diffMin / 60) + "j " + (diffMin % 60) + "m");
            el.className = "warlok-deadline-badge font-bold px-2.5 py-0.5 rounded-full badge-amber bg-amber-100 text-amber-800";
            el.textContent = "Batas " + jam + " WIB • " + sisa;
        }
    });
}

function haversineMeters(lat1, lng1, lat2, lng2) {
    const R = 6371000;
    const toRad = (deg) => (deg * Math.PI) / 180;
    const dLat = toRad(lat2 - lat1);
    const dLng = toRad(lng2 - lng1);
    const a = Math.sin(dLat / 2) * Math.sin(dLat / 2)
        + Math.cos(toRad(lat1)) * Math.cos(toRad(lat2))
        * Math.sin(dLng / 2) * Math.sin(dLng / 2);
    return Math.max(0, Math.round(R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))));
}

function formatJarakId(meter) {
    const safe = Math.max(0, Math.round(meter));
    if (safe < 1000) return safe + " m";
    if (safe < 100000) return (safe / 1000).toFixed(1).replace(".", ",") + " km";
    return Math.round(safe / 1000).toLocaleString("id-ID") + " km";
}

function formatEstimasiTempuh(meter) {
    const safe = Math.max(0, Math.round(meter));
    if (safe <= 4000) return "~" + Math.max(1, Math.ceil(safe / 80)) + " mnt jalan";
    if (safe <= 30000) return "~" + Math.max(1, Math.ceil(safe / 500)) + " mnt motor";
    return "di luar area kampus";
}

function createSvgIcon(viewBox, pathD, className, isFill) {
    const ns = "http://www.w3.org/2000/svg";
    const svg = document.createElementNS(ns, "svg");
    svg.setAttribute("xmlns", ns);
    svg.setAttribute("viewBox", viewBox);
    svg.setAttribute("class", className);
    if (isFill) {
        svg.setAttribute("fill", "currentColor");
    } else {
        svg.setAttribute("fill", "none");
        svg.setAttribute("stroke", "currentColor");
        svg.setAttribute("stroke-width", "2.2");
    }
    const path = document.createElementNS(ns, "path");
    path.setAttribute("d", pathD);
    if (isFill) {
        path.setAttribute("fill-rule", "evenodd");
        path.setAttribute("clip-rule", "evenodd");
    } else {
        path.setAttribute("stroke-linecap", "round");
        path.setAttribute("stroke-linejoin", "round");
    }
    svg.appendChild(path);
    return svg;
}

function renderNearestStoresByGps(userLat, userLng, accuracy) {
    const listEl = document.getElementById("warungTerdekatList");
    const subEl = document.getElementById("warungTerdekatSub");
    const dotEl = document.getElementById("dashGpsDot");
    const labelEl = document.getElementById("dashGpsLabel");
    const heroChip = document.getElementById("heroGpsChip");

    if (listEl && Array.isArray(WARLOK_ALL_STORES) && WARLOK_ALL_STORES.length > 0) {
        const sorted = WARLOK_ALL_STORES.map((s) => ({
            ...s,
            dist: haversineMeters(userLat, userLng, Number(s.lat), Number(s.lng))
        })).sort((a, b) => (a.dist - b.dist) || (a.id - b.id)).slice(0, 4);

        listEl.innerHTML = "";
        sorted.forEach((t) => {
            const link = document.createElement("a");
            link.href = WARLOK_CTX + "/konsumen/showcase?store_id=" + t.id;
            link.className = "block p-3.5 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 shadow-[0_1px_2px_rgba(15,23,42,0.04)] hover:border-[#E74C3C] hover:bg-white hover:shadow-sm transition text-xs";

            const row = document.createElement("div");
            row.className = "flex items-center justify-between gap-3";

            const left = document.createElement("div");
            left.className = "min-w-0 flex-1";

            const nameP = document.createElement("p");
            nameP.className = "font-bold text-sm text-[#2C3E50] truncate";
            nameP.textContent = t.nama || "Warung Lokal";

            const metaP = document.createElement("p");
            metaP.className = "text-slate-500 mt-0.5";
            metaP.textContent = formatJarakId(t.dist) + " • " + formatEstimasiTempuh(t.dist) + " • " + t.readyCount + " produk siap";

            const subP = document.createElement("p");
            subP.className = "text-slate-400 flex flex-wrap items-center gap-1.5 mt-1";

            const jamSpan = document.createElement("span");
            jamSpan.textContent = t.jamKerja || "-";

            const bulletSpan = document.createElement("span");
            bulletSpan.textContent = "•";

            const ratingWrap = document.createElement("span");
            ratingWrap.className = "inline-flex items-center gap-0.5 font-semibold " + (t.hasReviews ? "text-amber-600" : "text-slate-400");
            ratingWrap.appendChild(createSvgIcon(
                "0 0 24 24",
                "M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z",
                "w-3.5 h-3.5",
                true
            ));
            const ratingTxt = document.createElement("span");
            ratingTxt.textContent = t.ratingDisplay || "Baru";
            ratingWrap.appendChild(ratingTxt);

            subP.appendChild(jamSpan);
            subP.appendChild(bulletSpan);
            subP.appendChild(ratingWrap);

            left.appendChild(nameP);
            left.appendChild(metaP);
            left.appendChild(subP);

            const right = document.createElement("div");
            right.className = "flex items-center gap-2 shrink-0";

            const badge = document.createElement("span");
            badge.className = "inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full font-bold " + (t.isOpen ? "badge-emerald bg-emerald-100 text-emerald-800" : "badge-red bg-red-100 text-red-700");

            const statusDot = document.createElement("span");
            statusDot.className = "w-1.5 h-1.5 rounded-full " + (t.isOpen ? "bg-emerald-500" : "bg-red-500");

            const statusTxt = document.createElement("span");
            statusTxt.textContent = t.isOpen ? "Buka" : "Tutup";

            badge.appendChild(statusDot);
            badge.appendChild(statusTxt);
            right.appendChild(badge);
            right.appendChild(createSvgIcon("0 0 24 24", "m8.25 4.5 7.5 7.5-7.5 7.5", "w-4 h-4 text-slate-400", false));

            row.appendChild(left);
            row.appendChild(right);
            link.appendChild(row);
            listEl.appendChild(link);
        });
    }

    document.querySelectorAll(".warlok-prod-dist").forEach((el) => {
        const sLat = parseFloat(el.dataset.storeLat);
        const sLng = parseFloat(el.dataset.storeLng);
        if (Number.isFinite(sLat) && Number.isFinite(sLng)) {
            el.textContent = formatJarakId(haversineMeters(userLat, userLng, sLat, sLng));
        }
    });

    if (subEl) {
        const accTxt = accuracy > 0 ? (" (±" + accuracy + " m)") : "";
        subEl.textContent = "Urut jarak dari posisi GPS Anda" + accTxt + " • Klik warung untuk lihat stok";
    }
    if (dotEl) dotEl.className = "w-2 h-2 rounded-full bg-emerald-500 shrink-0";
    if (labelEl) labelEl.textContent = "GPS Aktif";
    if (heroChip) heroChip.classList.remove("hidden");
}

function setGpsFallbackUi(message, showToastMsg) {
    const subEl = document.getElementById("warungTerdekatSub");
    const dotEl = document.getElementById("dashGpsDot");
    const labelEl = document.getElementById("dashGpsLabel");
    if (dotEl) dotEl.className = "w-2 h-2 rounded-full bg-slate-400 shrink-0";
    if (labelEl) labelEl.textContent = "Aktifkan GPS";
    if (subEl) subEl.textContent = "Urut jarak dari sekitar kampus • Izinkan GPS untuk jarak akurat";
    if (showToastMsg && message) {
        showCartToast(message, true);
    }
}

function detectDashboardGps(showToastFeedback) {
    const dotEl = document.getElementById("dashGpsDot");
    const labelEl = document.getElementById("dashGpsLabel");

    if (!navigator.geolocation) {
        setGpsFallbackUi("Browser tidak mendukung Geolocation GPS.", showToastFeedback);
        return;
    }
    if (!window.isSecureContext) {
        setGpsFallbackUi("Akses GPS memerlukan HTTPS atau localhost.", showToastFeedback);
        return;
    }

    if (dotEl) dotEl.className = "w-2 h-2 rounded-full bg-amber-400 animate-pulse shrink-0";
    if (labelEl) labelEl.textContent = "Mencari...";

    navigator.geolocation.getCurrentPosition(
        (pos) => {
            const lat = pos.coords.latitude;
            const lng = pos.coords.longitude;
            const acc = Math.round(pos.coords.accuracy || 0);
            try {
                localStorage.setItem("warlok_user_gps", JSON.stringify({ lat, lng, accuracy: acc, ts: Date.now() }));
            } catch (e) {}
            renderNearestStoresByGps(lat, lng, acc);
            if (showToastFeedback) {
                showCartToast("Jarak warung diperbarui sesuai titik GPS Anda.", false);
            }
        },
        (err) => {
            let msg = "Gagal membaca GPS device. Menggunakan jarak dari sekitar kampus.";
            if (err && err.code === 1) {
                msg = "Izin lokasi ditolak browser. Aktifkan izin GPS untuk jarak akurat.";
            } else if (err && err.code === 3) {
                msg = "Waktu deteksi GPS habis. Coba klik tombol Aktifkan GPS lagi.";
            }
            setGpsFallbackUi(msg, showToastFeedback);
        },
        { enableHighAccuracy: true, timeout: 12000, maximumAge: 60000 }
    );
}

const RATING_LABELS = {
    1: "1.0 - Mengecewakan",
    2: "2.0 - Kurang Baik",
    3: "3.0 - Cukup",
    4: "4.0 - Baik",
    5: "5.0 - Sangat Memuaskan"
};

const QUICK_TAGS_POSITIVE = [
    "Pelayanan ramah",
    "Stok sesuai aplikasi",
    "Harga pas & jujur",
    "Proses ambil cepat",
    "Kualitas produk baik",
    "Kemasan rapi & aman"
];

const QUICK_TAGS_IMPROVE = [
    "Stok tidak sesuai aplikasi",
    "Harga berbeda di kasir",
    "Respon / antrean lambat",
    "Kualitas produk kurang baik",
    "Kemasan rusak / kurang rapi",
    "Pelayanan kurang ramah"
];

let rmTagSentiment = null;

function renderQuickTagCheckboxes(forceReset) {
    const chkToko = document.getElementById("rmCheckToko");
    const chkProduk = document.getElementById("rmCheckProduk");
    const rToko = Number(document.getElementById("rmRatingToko")?.value || 5);
    const rProd = Number(document.getElementById("rmRatingProduk")?.value || 5);
    const activeScores = [];
    if (chkToko && chkToko.checked) activeScores.push(rToko);
    if (chkProduk && chkProduk.checked) activeScores.push(rProd);
    const minScore = activeScores.length > 0 ? Math.min(...activeScores) : 5;
    const isPositive = minScore >= 4;

    if (!forceReset && rmTagSentiment === isPositive) return;
    rmTagSentiment = isPositive;

    const titleEl = document.getElementById("rmTagsTitle");
    const boxEl = document.getElementById("rmTagsContainer");
    if (titleEl) {
        titleEl.textContent = isPositive ? "Apa yang bikin kamu puas?" : "Apa yang perlu diperbaiki?";
    }
    if (!boxEl) return;

    boxEl.innerHTML = "";
    const akurasiEl = document.getElementById("rmAkurasi");
    if (akurasiEl) akurasiEl.value = "Stok & Harga Akurat Sesuai Aplikasi";
    const tags = isPositive ? QUICK_TAGS_POSITIVE : QUICK_TAGS_IMPROVE;
    tags.forEach((tag) => {
        const lbl = document.createElement("label");
        lbl.className = "inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full border border-slate-300 bg-white hover:border-[#E74C3C] text-[11px] font-semibold text-[#2C3E50] cursor-pointer transition select-none";

        const cb = document.createElement("input");
        cb.type = "checkbox";
        cb.name = "review_tags";
        cb.value = tag;
        cb.className = "w-3.5 h-3.5 rounded accent-[#E74C3C] cursor-pointer";
        cb.onchange = () => {
            if (cb.checked) {
                lbl.className = "inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full border border-[#E74C3C] badge-brand bg-[#FDEAEA] text-[#C0392B] text-[11px] font-bold cursor-pointer transition select-none";
            } else {
                lbl.className = "inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full border border-slate-300 bg-white hover:border-[#E74C3C] text-[11px] font-semibold text-[#2C3E50] cursor-pointer transition select-none";
            }
            const errEl = document.getElementById("rmFormError");
            if (errEl) errEl.classList.add("hidden");
            syncAkurasiFromTags("ratingModalForm", "rmAkurasi");
        };

        const txt = document.createElement("span");
        txt.textContent = tag;

        lbl.appendChild(cb);
        lbl.appendChild(txt);
        boxEl.appendChild(lbl);
    });
}

function syncAkurasiFromTags(formId, selectId) {
    const form = document.getElementById(formId);
    const sel = document.getElementById(selectId);
    if (!form || !sel) return;
    const checked = Array.from(form.querySelectorAll('input[name="review_tags"]:checked')).map((el) => el.value);
    if (checked.includes("Stok tidak sesuai aplikasi")) {
        sel.value = "Laporan: Tertulis Tersedia tapi Barang Habis (Stok Fiktif)";
    } else if (checked.includes("Harga berbeda di kasir")) {
        sel.value = "Laporan: Harga di Kasir Berbeda dengan Aplikasi";
    } else {
        sel.value = "Stok & Harga Akurat Sesuai Aplikasi";
    }
}

function renderStarButtons(containerId, inputId, labelId, currentVal) {
    const wrap = document.getElementById(containerId);
    const input = document.getElementById(inputId);
    const lbl = document.getElementById(labelId);
    if (!wrap || !input) return;
    input.value = String(currentVal);
    if (lbl) lbl.textContent = RATING_LABELS[currentVal] || (currentVal + ".0");
    wrap.innerHTML = "";
    for (let i = 1; i <= 5; i++) {
        const btn = document.createElement("button");
        btn.type = "button";
        btn.setAttribute("aria-label", "Beri " + i + " bintang");
        btn.className = "p-0.5 rounded-lg hover:bg-amber-50 transition cursor-pointer " + (i <= currentVal ? "text-amber-500" : "text-slate-300");
        btn.appendChild(createSvgIcon(
            "0 0 24 24",
            "M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z",
            "w-6 h-6",
            true
        ));
        btn.onclick = () => {
            renderStarButtons(containerId, inputId, labelId, i);
            renderQuickTagCheckboxes(false);
        };
        wrap.appendChild(btn);
    }
}

function syncRatingTargets(lastClicked) {
    const chkToko = document.getElementById("rmCheckToko");
    const chkProduk = document.getElementById("rmCheckProduk");
    const targetInput = document.getElementById("rmRatingTarget");
    const wrapToko = document.getElementById("rmWrapToko");
    const wrapProduk = document.getElementById("rmWrapProduk");
    const hintEl = document.getElementById("rmTargetHint");
    if (!chkToko || !chkProduk) return;

    if (!chkToko.checked && !chkProduk.checked) {
        if (lastClicked === "produk") chkProduk.checked = true;
        else chkToko.checked = true;
        if (hintEl) hintEl.classList.remove("hidden");
    } else if (hintEl) {
        hintEl.classList.add("hidden");
    }

    const mode = (chkToko.checked && chkProduk.checked)
        ? "toko_produk"
        : (chkToko.checked ? "toko" : "produk");
    if (targetInput) targetInput.value = mode;
    if (wrapToko) wrapToko.classList.toggle("hidden", !chkToko.checked);
    if (wrapProduk) wrapProduk.classList.toggle("hidden", !chkProduk.checked);
    renderQuickTagCheckboxes(false);
}

function validateRatingModalForm() {
    const form = document.getElementById("ratingModalForm");
    const komentar = document.getElementById("rmKomentar");
    const errEl = document.getElementById("rmFormError");
    if (!form) return true;
    const checkedCount = form.querySelectorAll('input[name="review_tags"]:checked').length;
    const textVal = komentar ? komentar.value.trim() : "";
    if (checkedCount === 0 && textVal === "") {
        if (errEl) errEl.classList.remove("hidden");
        if (komentar) komentar.focus();
        return false;
    }
    if (errEl) errEl.classList.add("hidden");
    return true;
}

function openRatingModal(btn) {
    const dlg = document.getElementById("ratingTransaksiModal");
    if (!dlg || !btn) return;
    document.getElementById("rmReservationId").value = btn.dataset.resId || "";
    document.getElementById("rmStoreId").value = btn.dataset.storeId || "";
    document.getElementById("rmKodeLabel").textContent = btn.dataset.resKode || "-";
    const pName = btn.dataset.productName || "Produk";
    const sName = btn.dataset.storeName || "Warung Lokal";
    document.getElementById("rmProdukLabel").textContent = pName;
    document.getElementById("rmStoreLabel").textContent = sName;
    const storeInline = document.getElementById("rmStoreInline");
    const prodInline = document.getElementById("rmProdukInline");
    if (storeInline) storeInline.textContent = "(" + sName + ")";
    if (prodInline) prodInline.textContent = "(" + pName + ")";

    document.getElementById("rmKomentar").value = "";
    document.getElementById("rmAkurasi").value = "Stok & Harga Akurat Sesuai Aplikasi";
    const errEl = document.getElementById("rmFormError");
    if (errEl) errEl.classList.add("hidden");
    const hintEl = document.getElementById("rmTargetHint");
    if (hintEl) hintEl.classList.add("hidden");

    document.getElementById("rmCheckToko").checked = true;
    document.getElementById("rmCheckProduk").checked = true;
    renderStarButtons("rmStarsToko", "rmRatingToko", "rmTokoText", 5);
    renderStarButtons("rmStarsProduk", "rmRatingProduk", "rmProdukText", 5);
    syncRatingTargets("toko");
    renderQuickTagCheckboxes(true);
    dlg.showModal();
}

document.addEventListener("DOMContentLoaded", () => {
    updateLiveDeadlines();
    setInterval(updateLiveDeadlines, 30000);

    try {
        const cachedRaw = localStorage.getItem("warlok_user_gps");
        if (cachedRaw) {
            const cached = JSON.parse(cachedRaw);
            if (cached && Number.isFinite(cached.lat) && Number.isFinite(cached.lng) && (Date.now() - Number(cached.ts || 0)) < 15 * 60 * 1000) {
                renderNearestStoresByGps(cached.lat, cached.lng, Number(cached.accuracy || 0));
            }
        }
    } catch (e) {}
    detectDashboardGps(false);
});
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
