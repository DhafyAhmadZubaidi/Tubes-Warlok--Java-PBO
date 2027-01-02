<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Set" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Showcase & Peta Warung Lokal");
    String leafletHead
            = "<link rel=\"stylesheet\" href=\"https://unpkg.com/leaflet@1.9.4/dist/leaflet.css\" crossorigin=\"\" />"
            + "<style>"
            + "article.showcase-card, button.store-pill { transition: box-shadow .18s ease, transform .18s ease, border-color .18s ease; }"
            + "article.showcase-card:hover { box-shadow: 0 8px 24px rgba(44,62,80,.10); transform: translateY(-2px); }"
            + "button.store-pill:hover { transform: translateY(-1px); }"
            + ".chip-active { background:#E74C3C !important; color:#fff !important; border-color:#E74C3C !important; }"
            + ".store-slider::-webkit-scrollbar { height: 5px; }"
            + ".store-slider::-webkit-scrollbar-track { background: transparent; }"
            + ".store-slider::-webkit-scrollbar-thumb { background: #cbd5e1; border-radius: 9999px; }"
            + ".store-slider:hover::-webkit-scrollbar-thumb { background: #94a3b8; }"
            + ".legend-scroll::-webkit-scrollbar { width: 5px; }"
            + ".legend-scroll::-webkit-scrollbar-track { background: #f8fafc; }"
            + ".legend-scroll::-webkit-scrollbar-thumb { background: #cbd5e1; border-radius: 9999px; }"
            + "#leafletShowcaseMap { height: 320px; width: 100%; border-radius: 16px; z-index: 10; }"
            + "#showcaseRoot[data-view=\"map\"] #catalogCol { display: none; }"
            + "#showcaseRoot[data-view=\"map\"] #mapAside { display: block; }"
            + "@media (min-width: 1024px) {"
            + "  #showcaseRoot[data-view=\"map\"] #catalogCol { display: block; }"
            + "  #mapAside { display: block !important; }"
            + "}"
            + "</style>";
    request.setAttribute("extraHeadHtml", leafletHead);

    String ctx = request.getContextPath();
    String storesJson = (String) request.getAttribute("storesJson");
    String showcaseJson = (String) request.getAttribute("showcaseJson");
    Set<String> categories = (Set<String>) request.getAttribute("categories");
    Integer cartTotalQtyObj = (Integer) request.getAttribute("cartTotalQty");
    int cartTotalQty = cartTotalQtyObj != null ? cartTotalQtyObj : 0;
    Integer cartTotalPriceObj = (Integer) request.getAttribute("cartTotalPrice");
    int cartTotalPrice = cartTotalPriceObj != null ? cartTotalPriceObj : 0;
    String cartByProductJson = (String) request.getAttribute("cartByProductJson");
    Integer initialStoreIdObj = (Integer) request.getAttribute("initialStoreId");
    int initialStoreId = initialStoreIdObj != null ? initialStoreIdObj : 0;
    String initialQuery = (String) request.getAttribute("initialQuery");
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<div id="showcaseRoot" data-view="list" class="space-y-5">

    <!-- ===== NOTIFIKASI SIMPLE KERANJANG RESERVASI AKTIF ===== -->
    <div id="showcaseCartBanner"
         class="<%= cartTotalQty > 0 ? "flex" : "hidden" %> bg-[#2C3E50] text-white px-5 py-3.5 rounded-2xl flex-wrap items-center justify-between gap-3 shadow-md">
        <div class="flex items-center gap-3 text-xs">
            <span class="relative w-9 h-9 rounded-xl bg-[#E74C3C] flex items-center justify-center shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 10.5V6a3.75 3.75 0 1 0-7.5 0v4.5m11.356-1.993 1.263 12c.07.665-.45 1.243-1.119 1.243H4.25a1.125 1.125 0 0 1-1.12-1.243l1.264-12A1.125 1.125 0 0 1 5.513 7.5h12.974c.576 0 1.059.435 1.119 1.007Z" />
                </svg>
                <span class="absolute -top-1 -right-1 w-2.5 h-2.5 rounded-full bg-amber-300 ring-2 ring-[#2C3E50]"></span>
            </span>
            <div>
                <p class="font-bold text-sm">
                    <span id="bannerCartQty"><%= cartTotalQty %></span> Barang Tersimpan di Keranjang Reservasi
                </p>
                <p class="text-slate-300 text-[11px]">
                    Estimasi Total: <b id="bannerCartTotal" class="text-white">Rp <%= FormatUtil.rupiahNumber(cartTotalPrice) %></b> &bull; Siap dikunci stoknya untuk diambil di warung
                </p>
            </div>
        </div>
        <a href="<%= ctx %>/konsumen/reservasi" class="px-4 py-2 rounded-xl bg-[#E74C3C] hover:bg-red-600 text-white text-xs font-bold transition shrink-0">
            Lihat &amp; Checkout Reservasi
        </a>
    </div>

    <!-- ===== CARI BARANG & FILTER RADIUS ===== -->
    <div class="bg-white p-5 rounded-2xl border border-gray-200 space-y-4">
        <div class="flex flex-wrap items-center gap-3">
            <div class="relative flex-1 min-w-[240px]">
                <span class="absolute inset-y-0 left-0 flex items-center pl-3.5 pointer-events-none text-gray-400">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                        <path stroke-linecap="round" stroke-linejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607Z" />
                    </svg>
                </span>
                <input id="q" type="search" value="<%= FormatUtil.esc(initialQuery) %>" placeholder="Cari kebutuhan harian (indomie, beras, telur, gas)..."
                       class="w-full rounded-xl border-2 border-[#2C3E50]/15 bg-[#F5F5F5] focus:bg-white pl-10 pr-4 py-2.5 text-xs sm:text-sm text-[#2C3E50] placeholder-gray-400 focus:border-[#E74C3C] focus:outline-none transition-colors">
            </div>
            <button id="loc" type="button" class="rounded-xl border-2 border-[#2C3E50]/15 bg-white px-4 py-2.5 text-xs sm:text-sm font-bold text-[#2C3E50] hover:border-[#E74C3C] hover:text-[#E74C3C] flex items-center gap-2 transition-colors cursor-pointer">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4 text-[#E74C3C]">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M15 10.5a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z" />
                    <path stroke-linecap="round" stroke-linejoin="round" d="M19.5 10.5c0 7.142-7.5 11.25-7.5 11.25S4.5 17.642 4.5 10.5a7.5 7.5 0 1 1 15 0Z" />
                </svg>
                <span id="locBtnLabel">Lokasi GPS Device Saya</span>
            </button>
        </div>

        <div class="flex flex-wrap items-center gap-x-4 gap-y-2 text-xs">
            <div class="flex items-center gap-2">
                <span class="font-bold text-gray-400 uppercase">Radius:</span>
                <div id="radius" class="flex flex-wrap gap-1.5" role="group" aria-label="Radius"></div>
            </div>
            <select id="cat" class="rounded-lg border border-gray-300 bg-[#F5F5F5] px-2.5 py-1.5 font-semibold text-[#2C3E50] focus:border-[#E74C3C] focus:outline-none">
                <option value="">Semua Kategori</option>
                <% if (categories != null) {
                       for (String c : categories) { %>
                    <option value="<%= FormatUtil.esc(c) %>"><%= FormatUtil.esc(c) %></option>
                <%     }
                   } %>
            </select>
            <select id="sort" class="rounded-lg border border-gray-300 bg-[#F5F5F5] px-2.5 py-1.5 font-semibold text-[#2C3E50] focus:border-[#E74C3C] focus:outline-none">
                <option value="dist">Warung Terdekat</option>
                <option value="price">Harga Termurah</option>
                <option value="product_rate">Rating Produk Tertinggi</option>
                <option value="store_rate">Rating Toko Tertinggi</option>
            </select>
            <label class="flex items-center gap-1.5 cursor-pointer select-none font-semibold">
                <input type="checkbox" id="onlyStock" class="accent-[#E74C3C] w-4 h-4"> Stok tersedia
            </label>
            <label class="flex items-center gap-1.5 cursor-pointer select-none font-semibold">
                <input type="checkbox" id="onlyOpen" class="accent-[#E74C3C] w-4 h-4"> Warung sedang buka
            </label>
        </div>
    </div>

    <!-- ===== SLIDE SEARCH & HORIZONTAL CAROUSEL PEMILIHAN WARUNG LOKAL ===== -->
    <section class="bg-white p-4 sm:p-5 rounded-2xl border border-gray-200 space-y-3.5">
        <div class="flex flex-col sm:flex-row sm:items-center justify-between gap-3">
            <div>
                <div class="flex items-center gap-2">
                    <h2 class="text-xs sm:text-sm font-extrabold text-[#2C3E50] uppercase tracking-wider">Pilih Warung Lokal &amp; Jam Operasional</h2>
                    <span id="storeCountBadge" class="px-2 py-0.5 rounded-full bg-slate-100 text-[#2C3E50] text-[11px] font-bold"></span>
                </div>
                <p class="text-xs text-gray-500 mt-0.5">Geser kartu ke samping, cari nama warung, atau klik titik lokasi warung di Peta Leaflet.</p>
            </div>

            <div class="flex items-center gap-2">
                <div class="relative flex-1 sm:w-56">
                    <span class="absolute inset-y-0 left-0 flex items-center pl-3 pointer-events-none text-gray-400">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-3.5 h-3.5">
                            <path stroke-linecap="round" stroke-linejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607Z" />
                        </svg>
                    </span>
                    <input id="storeSearchInput" type="text" placeholder="Cari nama / jalan warung..."
                           class="w-full pl-8 pr-7 py-1.5 bg-[#F5F5F5] focus:bg-white border border-gray-300 rounded-xl text-xs text-[#2C3E50] focus:border-[#E74C3C] focus:outline-none transition">
                    <button type="button" id="clearStoreSearchBtn" class="hidden absolute inset-y-0 right-0 pr-2.5 items-center text-gray-400 hover:text-[#E74C3C] cursor-pointer">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-3.5 h-3.5">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M6 18 18 6M6 6l12 12" />
                        </svg>
                    </button>
                </div>

                <div class="flex items-center gap-1 shrink-0">
                    <button type="button" id="slideLeftBtn" class="w-8 h-8 rounded-xl border border-gray-300 bg-white hover:bg-[#F5F5F5] text-[#2C3E50] flex items-center justify-center cursor-pointer transition" title="Geser ke kiri">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 19.5 8.25 12l7.5-7.5" />
                        </svg>
                    </button>
                    <button type="button" id="slideRightBtn" class="w-8 h-8 rounded-xl border border-gray-300 bg-white hover:bg-[#F5F5F5] text-[#2C3E50] flex items-center justify-center cursor-pointer transition" title="Geser ke kanan">
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                            <path stroke-linecap="round" stroke-linejoin="round" d="m8.25 4.5 7.5 7.5-7.5 7.5" />
                        </svg>
                    </button>
                </div>

                <div class="seg flex overflow-hidden rounded-xl border border-gray-300 bg-white lg:hidden shrink-0">
                    <button type="button" data-v="list" id="btnViewList" class="px-3 py-1.5 text-xs font-bold bg-[#E74C3C] text-white cursor-pointer">Etalase</button>
                    <button type="button" data-v="map" id="btnViewMap" class="px-3 py-1.5 text-xs font-bold text-[#2C3E50] cursor-pointer">Peta</button>
                </div>
            </div>
        </div>

        <div id="storeCards" class="store-slider flex flex-nowrap gap-3 overflow-x-auto scroll-smooth snap-x snap-mandatory pb-2 pt-0.5"></div>
    </section>

    <!-- ===== LAYOUT UTAMA: ETALASE BARANG (KIRI) & PETA AKURAT LEAFLET (KANAN) ===== -->
    <div class="gap-5 lg:grid lg:grid-cols-[minmax(0,1fr)_23rem] lg:items-start">

        <!-- Kolom Katalog Barang & Header Etalase Warung Terpilih -->
        <div id="catalogCol" class="space-y-4 pb-20 min-w-0">
            <div id="selectedStoreBanner" class="hidden"></div>

            <div class="flex items-center justify-between">
                <h3 id="count" aria-live="polite" class="text-base font-extrabold text-[#2C3E50]"></h3>
            </div>

            <div id="list" class="grid grid-cols-1 md:grid-cols-2 gap-4"></div>
        </div>

        <!-- Panel Peta Akurat Leaflet.js -->
        <aside id="mapAside" class="hidden rounded-2xl border border-gray-200 bg-white p-4 shadow-sm lg:sticky lg:top-20 lg:block space-y-3">
            <div class="flex items-center justify-between gap-2">
                <div>
                    <h3 class="text-xs font-extrabold text-[#2C3E50] uppercase tracking-wider">Peta Akurat Leaflet</h3>
                    <p class="text-[11px] text-gray-400">Klik marker warung untuk melihat jam kerja &amp; etalase</p>
                </div>
                <div class="flex items-center gap-2 shrink-0">
                    <button type="button" id="fitStoresBtn" class="text-[11px] font-bold text-[#2C3E50] hover:text-[#E74C3C] cursor-pointer" title="Lihat semua warung di peta">
                        Area Warung
                    </button>
                    <button type="button" id="resetMapStoreBtn" onclick="pilihToko(0)" class="hidden text-[11px] font-bold text-[#E74C3C] hover:underline cursor-pointer">
                        Semua Warung
                    </button>
                </div>
            </div>

            <div id="gpsStatusBadge" class="flex items-center gap-2 px-2.5 py-1.5 rounded-xl bg-slate-50 border border-slate-200 text-[11px] text-slate-600">
                <span id="gpsStatusDot" class="w-2 h-2 rounded-full bg-amber-400 shrink-0 animate-pulse"></span>
                <span id="gpsStatusText" class="truncate">Mendeteksi lokasi GPS asli device...</span>
            </div>

            <div id="leafletShowcaseMap" class="border border-gray-200"></div>

            <div>
                <p class="text-[10px] font-bold uppercase tracking-wider text-gray-400 mb-1.5 px-1">Daftar Warung di Peta</p>
                <div id="mapLegend" class="legend-scroll max-h-44 overflow-y-auto pr-1 space-y-1 text-[11px] text-gray-600"></div>
            </div>
        </aside>

    </div>

</div>

<!-- ===== BAR BANDINGKAN HARGA ===== -->
<div id="cmpbar" class="fixed inset-x-0 lg:left-64 bottom-0 z-20 flex translate-y-full items-center justify-center gap-3 bg-[#2C3E50] px-4 py-3 text-white transition-transform shadow-lg">
    <span id="cmpn" class="font-bold text-xs sm:text-sm"></span>
    <button id="cmpgo" type="button" class="rounded-lg bg-[#E74C3C] px-4 py-1.5 text-xs sm:text-sm font-bold text-white disabled:opacity-40 hover:opacity-90 cursor-pointer">Bandingkan Harga</button>
    <button id="cmpclr" type="button" class="rounded-lg border border-white/30 px-3 py-1.5 text-xs sm:text-sm hover:bg-white/10 cursor-pointer">Reset</button>
</div>

<!-- ===== DIALOG TABEL BANDINGKAN ===== -->
<dialog id="dlg" class="w-[calc(100%-24px)] max-w-3xl rounded-2xl bg-white p-0 text-[#2C3E50] backdrop:bg-black/50 shadow-2xl">
    <div class="flex items-center justify-between border-b border-[#2C3E50]/10 px-5 py-4 bg-[#2C3E50] rounded-t-2xl">
        <h2 class="text-base font-bold text-white">Bandingkan Harga Antar Warung Lokal</h2>
        <button id="dclose" type="button" class="rounded-lg border border-white/30 px-3 py-1 text-xs text-white hover:bg-white/10 cursor-pointer">Tutup</button>
    </div>
    <div id="ctable" class="overflow-x-auto px-5 pb-5 pt-3"></div>
</dialog>

<div id="toast" hidden class="fixed right-5 bottom-16 z-30 max-w-sm rounded-xl bg-[#2C3E50] px-4 py-3 text-xs font-semibold text-white shadow-xl border border-white/10"></div>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js" crossorigin=""></script>
<script>
document.addEventListener("DOMContentLoaded", function () {
    const CTX = "<%= ctx %>";
    const apiClient = new window.WarlokApiClient(CTX);
    const STORES = <%= storesJson != null ? storesJson : "[]" %>;
    const DATA = <%= showcaseJson != null ? showcaseJson : "[]" %>;
    const CART_BY_PRODUCT = Object.assign({}, <%= cartByProductJson != null ? cartByProductJson : "{}" %>);
    const RESERVASI_URL = CTX + "/konsumen/reservasi";
    const ULASAN_URL = CTX + "/konsumen/ulasan";

    const SVG_STORE = '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4"><path stroke-linecap="round" stroke-linejoin="round" d="M13.5 21v-7.5a.75.75 0 0 1 .75-.75h3a.75.75 0 0 1 .75.75V21m-4.5 0H2.36m11.14 0H18m0 0h3.64m-1.39 0V9.349M3.75 21V9.349m0 0a3.001 3.001 0 0 0 3.75-.615A2.993 2.993 0 0 0 9.75 9.75c.896 0 1.7-.393 2.25-1.016a2.993 2.993 0 0 0 2.25 1.016c.896 0 1.7-.393 2.25-1.015a3.001 3.001 0 0 0 3.75.614m-16.5 0a3.004 3.004 0 0 1-.621-4.72l1.189-1.19A1.5 1.5 0 0 1 5.378 3h13.243a1.5 1.5 0 0 1 1.06.44l1.19 1.189a3 3 0 0 1-.621 4.72" /></svg>';
    const SVG_BOX = '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.8" stroke="currentColor" class="w-10 h-10 text-slate-300"><path stroke-linecap="round" stroke-linejoin="round" d="m20.25 7.5-.625 10.632a2.25 2.25 0 0 1-2.247 2.118H6.622a2.25 2.25 0 0 1-2.247-2.118L3.75 7.5M10 11.25h4M3.375 7.5h17.25c.621 0 1.125-.504 1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125Z" /></svg>';
    const SVG_STAR = '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5 text-amber-500 inline"><path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" /></svg>';
    const SVG_PIN = '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-3.5 h-3.5 inline"><path stroke-linecap="round" stroke-linejoin="round" d="M15 10.5a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z" /><path stroke-linecap="round" stroke-linejoin="round" d="M19.5 10.5c0 7.142-7.5 11.25-7.5 11.25S4.5 17.642 4.5 10.5a7.5 7.5 0 1 1 15 0Z" /></svg>';
    const SVG_CLOCK = '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-3.5 h-3.5 inline"><path stroke-linecap="round" stroke-linejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" /></svg>';
    const SVG_BAG = '<svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-3.5 h-3.5"><path stroke-linecap="round" stroke-linejoin="round" d="M12 4.5v15m7.5-7.5h-15" /></svg>';

    const $ = (i) => document.getElementById(i);
    let userPos = { lat: -6.9733, lng: 107.6305, accuracy: null, isRealGps: false };

    let S = {
        q: $("q") ? $("q").value : "",
        storeQuery: "",
        radius: 0,
        storeId: Number(<%= initialStoreId %>) || 0,
        cat: "",
        sort: "dist",
        onlyStock: false,
        onlyOpen: false,
        cmp: [],
        qtyDraft: {}
    };

    const rp = (n) => "Rp " + Number(n).toLocaleString("id-ID");
    const km = (m) => m < 1000 ? m + " m" : (m / 1000).toFixed(1).replace(".", ",") + " km";
    const stk = (n) => {
        if (n === 0) return ["Stok Habis", "bg-red-100 text-red-700"];
        if (n <= 5) return ["Sisa " + n, "bg-amber-100 text-amber-800"];
        return ["Stok " + n, "bg-emerald-50 text-emerald-700"];
    };

    function haversineMeters(lat1, lng1, lat2, lng2) {
        const R = 6371000;
        const toRad = (deg) => deg * Math.PI / 180;
        const dLat = toRad(lat2 - lat1);
        const dLng = toRad(lng2 - lng1);
        const a = Math.sin(dLat / 2) * Math.sin(dLat / 2) +
                  Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) *
                  Math.sin(dLng / 2) * Math.sin(dLng / 2);
        return Math.round(R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a)));
    }

    function esc(val) {
        return String(val ?? '')
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    function parseUnitNormalization(name, unit, price) {
        const text = (String(name || '') + ' ' + String(unit || '')).toLowerCase();
        const m = text.match(/(\d+(?:[.,]\d+)?)\s*(kg|kilogram|g|gr|gram|l|liter|ml)\b/);
        if (!m) return null;
        const qty = parseFloat(m[1].replace(',', '.'));
        if (!qty || qty <= 0) return null;
        const u = m[2];
        if (u === 'kg' || u === 'kilogram') return { perBase: price / qty, label: 'kg', group: 'mass' };
        if (u === 'g' || u === 'gr' || u === 'gram') return { perBase: (price / qty) * 1000, label: 'kg', group: 'mass' };
        if (u === 'l' || u === 'liter') return { perBase: price / qty, label: 'L', group: 'vol' };
        if (u === 'ml') return { perBase: (price / qty) * 1000, label: 'L', group: 'vol' };
        return null;
    }

    function recalculateDistances() {
        STORES.forEach((st) => {
            st.dist = haversineMeters(userPos.lat, userPos.lng, st.lat, st.lng);
        });
        DATA.forEach((d) => {
            const st = STORES.find((s) => s.id === d.store_id);
            if (st) d.dist = st.dist;
        });
    }
    recalculateDistances();

    function toast(t) {
        const el = $("toast");
        if (!el) return;
        el.textContent = t;
        el.hidden = false;
        clearTimeout(toast.t);
        toast.t = setTimeout(() => { el.hidden = true; }, 2800);
    }

    const leafletMap = L.map('leafletShowcaseMap').setView([userPos.lat, userPos.lng], 15);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap'
    }).addTo(leafletMap);

    const userMarkerIcon = L.divIcon({
        className: 'user-kos-marker',
        html: '<div style="width:18px;height:18px;border-radius:9999px;background:#E74C3C;border:3px solid #fff;box-shadow:0 0 0 4px rgba(231,76,60,.28);"></div>',
        iconSize: [18, 18],
        iconAnchor: [9, 9]
    });

    let userMarker = L.marker([userPos.lat, userPos.lng], { icon: userMarkerIcon })
        .addTo(leafletMap)
        .bindPopup('<b>Lokasi Acuan Awal</b><br>Menunggu izin GPS device Anda');

    let gpsAccuracyCircle = null;
    let radiusCircle = null;
    const storeMarkersLayer = L.layerGroup().addTo(leafletMap);
    let storeMarkerById = {};

    function updateLeafletMap(visibleStores) {
        storeMarkersLayer.clearLayers();
        storeMarkerById = {};

        if (radiusCircle) {
            leafletMap.removeLayer(radiusCircle);
            radiusCircle = null;
        }

        if (S.radius > 0) {
            radiusCircle = L.circle([userPos.lat, userPos.lng], {
                radius: S.radius,
                color: '#E74C3C',
                weight: 1.8,
                fillColor: '#E74C3C',
                fillOpacity: 0.08,
                dashArray: '5 5'
            }).addTo(leafletMap);
        }

        let legendHtml = "";

        visibleStores.forEach((st, idx) => {
            const isSelected = S.storeId === st.id;
            const pinColor = !st.open ? '#94a3b8' : (isSelected ? '#E74C3C' : '#2C3E50');
            const size = isSelected ? 32 : 26;

            const icon = L.divIcon({
                className: 'warung-pin-icon',
                html: '<div style="width:' + size + 'px;height:' + size + 'px;border-radius:9999px;background:' + pinColor + ';color:#fff;font-weight:800;font-size:11px;display:flex;align-items:center;justify-content:center;border:2.5px solid #fff;box-shadow:0 3px 10px rgba(0,0,0,.28);">' + (idx + 1) + '</div>',
                iconSize: [size, size],
                iconAnchor: [size / 2, size / 2]
            });

            const popupHtml =
                '<div style="min-width:210px;max-width:250px;font-family:\'Plus Jakarta Sans\',sans-serif;font-size:12px;line-height:1.45;">' +
                    '<div style="font-weight:800;font-size:13px;margin-bottom:3px;">' + esc(st.name) + '</div>' +
                    '<div style="font-size:11px;margin-bottom:5px;opacity:0.85;"><b>Alamat:</b> ' + esc(st.address || '-') + '</div>' +
                    '<div style="font-weight:700;color:' + (st.open ? '#059669' : '#dc2626') + ';font-size:11px;">' +
                        (st.open ? 'Sedang Buka' : 'Sedang Tutup') + ' &bull; ' + esc(st.jam_kerja) +
                    '</div>' +
                    '<div style="font-size:11px;margin-top:2px;">' + esc(st.hari_operasional) + ' &bull; Jarak <b>' + esc(km(st.dist)) + '</b> &bull; ' + Number(st.ready_products) + ' produk</div>' +
                    '<div style="font-size:11px;margin-top:2px;color:#b45309;font-weight:700;">' +
                        (st.review_count > 0
                            ? ('Rating Toko &#9733; ' + Number(st.rate).toFixed(1) + (Number(st.product_rate) > 0 ? ' &bull; Produk &#9733; ' + Number(st.product_rate).toFixed(1) : ''))
                            : 'Belum ada ulasan pembeli') +
                    '</div>' +
                    '<button type="button" onclick="pilihToko(' + Number(st.id) + ', true)" style="margin-top:8px;width:100%;padding:6px 10px;border-radius:8px;background:#E74C3C;color:#fff;font-weight:700;font-size:11px;border:0;cursor:pointer;">' +
                        (isSelected ? 'Tampilkan Semua Warung' : 'Buka Etalase Warung Ini') +
                    '</button>' +
                '</div>';

            const marker = L.marker([st.lat, st.lng], { icon: icon })
                .bindPopup(popupHtml, {
                    maxWidth: 245,
                    autoPanPaddingTopLeft: L.point(50, 14),
                    autoPanPaddingBottomRight: L.point(14, 14)
                })
                .addTo(storeMarkersLayer);

            storeMarkerById[st.id] = marker;

            legendHtml += '<button type="button" onclick="pilihToko(' + Number(st.id) + ', true)" class="w-full flex items-start justify-between gap-2 px-2.5 py-2 rounded-lg text-left cursor-pointer transition ' +
                (isSelected ? 'bg-[#fdecea] text-[#E74C3C] font-bold' : 'hover:bg-slate-100 text-[#2C3E50]') + '">' +
                '<span class="flex items-start gap-2 min-w-0 flex-1">' +
                    '<span class="w-4 h-4 mt-0.5 rounded-full text-[10px] font-bold text-white flex items-center justify-center shrink-0" style="background:' + pinColor + '">' + (idx + 1) + '</span>' +
                    '<span class="min-w-0 flex-1">' +
                        '<span class="block truncate font-bold">' + esc(st.name) + '</span>' +
                        '<span class="block truncate text-[10px] font-normal ' + (isSelected ? 'text-[#E74C3C]/80' : 'text-gray-400') + '" title="' + esc(st.address || '') + '">' + esc(st.address || '-') + '</span>' +
                    '</span>' +
                '</span>' +
                '<span class="text-[10px] shrink-0 font-semibold mt-0.5">' + esc(km(st.dist)) + '</span>' +
            '</button>';
        });

        $("mapLegend").innerHTML = legendHtml || '<p class="text-center text-gray-400 py-2">Tidak ada warung dalam filter radius ini.</p>';
    }

    function updateGlobalCartIndicators(totalQty, totalPrice) {
        const sbBadge = $("sidebarCartBadge");
        const sbCount = $("sidebarCartCount");
        if (sbBadge && sbCount) {
            sbCount.textContent = totalQty;
            sbBadge.classList.toggle("hidden", totalQty <= 0);
            sbBadge.classList.toggle("inline-flex", totalQty > 0);
        }

        const hdLink = $("headerCartLink");
        const hdText = $("headerCartText");
        const hdDot = $("headerCartDot");
        if (hdLink && hdText && hdDot) {
            hdText.textContent = totalQty > 0 ? (totalQty + " di Reservasi") : "Reservasi";
            hdDot.classList.toggle("hidden", totalQty <= 0);
            hdDot.classList.toggle("block", totalQty > 0);
        }

        const banner = $("showcaseCartBanner");
        const bQty = $("bannerCartQty");
        const bTotal = $("bannerCartTotal");
        if (banner && bQty && bTotal) {
            bQty.textContent = totalQty;
            bTotal.textContent = rp(totalPrice);
            banner.classList.toggle("hidden", totalQty <= 0);
            banner.classList.toggle("flex", totalQty > 0);
        }
    }

    function filteredStores() {
        const sq = S.storeQuery.trim().toLowerCase();
        return STORES.filter((st) => {
            const matchDist = !S.radius || st.dist <= S.radius;
            const matchOpen = !S.onlyOpen || st.open;
            const matchSq = !sq || st.name.toLowerCase().includes(sq) || (st.address && st.address.toLowerCase().includes(sq));
            return matchDist && matchOpen && matchSq;
        }).sort((a, b) => a.dist - b.dist);
    }

    function filteredProducts() {
        const q = S.q.trim().toLowerCase();
        const visibleStoreIds = new Set(filteredStores().map((st) => st.id));

        const r = DATA.filter((d) => {
            const matchStore = S.storeId ? d.store_id === S.storeId : visibleStoreIds.has(d.store_id);
            const matchQ = !q || d.name.toLowerCase().includes(q) || d.store.toLowerCase().includes(q) || d.cat.toLowerCase().includes(q);
            const matchDist = !S.radius || d.dist <= S.radius;
            const matchCat = !S.cat || d.cat === S.cat;
            const matchStock = !S.onlyStock || d.stock > 0;
            const matchOpen = !S.onlyOpen || d.open;
            return matchStore && matchQ && matchDist && matchCat && matchStock && matchOpen;
        });

        r.sort((a, b) => {
            if (S.sort === "price") return a.price - b.price;
            if (S.sort === "product_rate") return (b.product_rate - a.product_rate) || (b.product_review_count - a.product_review_count);
            if (S.sort === "store_rate") return b.store_rate - a.store_rate;
            return a.dist - b.dist;
        });
        return r;
    }

    window.pilihToko = function (storeId, focusMapAndSlider = false) {
        S.storeId = (S.storeId === storeId && storeId !== 0) ? 0 : storeId;
        render();

        if (S.storeId && storeMarkerById[S.storeId]) {
            const st = STORES.find((x) => x.id === S.storeId);
            if (st) {
                leafletMap.flyTo([st.lat, st.lng], 16, { duration: 0.5 });
                storeMarkerById[S.storeId].openPopup();
            }
        } else if (S.storeId === 0) {
            leafletMap.flyTo([userPos.lat, userPos.lng], 15, { duration: 0.5 });
        }

        if (focusMapAndSlider) {
            const cardEl = document.querySelector('[data-store-card-id="' + S.storeId + '"]');
            if (cardEl) {
                cardEl.scrollIntoView({ behavior: "smooth", inline: "center", block: "nearest" });
            }
        }
    };

    function renderStoreCards() {
        const visibleStores = filteredStores();
        const badge = $("storeCountBadge");
        if (badge) {
            badge.textContent = visibleStores.length + " Warung Tersedia";
        }

        let html = '<button type="button" data-store-card-id="0" onclick="pilihToko(0)" class="store-pill snap-start shrink-0 w-[13.25rem] sm:w-[14.25rem] text-left p-3.5 rounded-2xl border-2 cursor-pointer ' +
            (S.storeId === 0 ? 'bg-[#2C3E50] text-white border-[#2C3E50] shadow-md' : 'bg-[#F5F5F5]/70 text-[#2C3E50] border-gray-200 hover:bg-white hover:border-[#E74C3C]') + '">' +
            '<div class="flex items-center justify-between mb-1">' +
                '<span class="text-xs font-extrabold uppercase tracking-wider">Semua Warung</span>' +
                '<span class="px-2 py-0.5 rounded-full text-[10px] font-bold ' + (S.storeId === 0 ? 'bg-[#E74C3C] text-white' : 'bg-white text-[#2C3E50] border border-gray-200') + '">' + visibleStores.length + ' Toko</span>' +
            '</div>' +
            '<p class="text-[11px] truncate ' + (S.storeId === 0 ? 'text-slate-300' : 'text-gray-500') + '">Seluruh barang dalam radius</p>' +
            '<p class="text-[10px] mt-1.5 font-semibold ' + (S.storeId === 0 ? 'text-[#ff8a7e]' : 'text-gray-400') + '">Peta & Etalase Gabungan</p>' +
        '</button>';

        visibleStores.forEach((st, index) => {
            const active = S.storeId === st.id;
            html += '<button type="button" data-store-card-id="' + Number(st.id) + '" onclick="pilihToko(' + Number(st.id) + ')" class="store-pill snap-start shrink-0 w-[15.5rem] sm:w-[16.5rem] text-left p-3.5 rounded-2xl border-2 cursor-pointer ' +
                (active ? 'bg-[#2C3E50] text-white border-[#E74C3C] ring-2 ring-[#E74C3C]/25 shadow-md' : 'bg-white text-[#2C3E50] border-gray-200 hover:border-[#E74C3C]') + '">' +
                '<div class="flex items-center justify-between gap-2 mb-1">' +
                    '<span class="inline-flex items-center gap-2 font-extrabold text-xs min-w-0">' +
                        '<span class="w-5 h-5 rounded-full ' + (active ? 'bg-[#E74C3C] text-white' : 'bg-[#2C3E50] text-white') + ' text-[10px] flex items-center justify-center shrink-0">' + (index + 1) + '</span>' +
                        '<span class="truncate">' + esc(st.name) + '</span>' +
                    '</span>' +
                    '<span class="inline-flex items-center gap-1 text-[10px] font-bold shrink-0 ' + (st.open ? (active ? 'text-emerald-300' : 'text-emerald-600') : 'text-red-500') + '">' +
                        '<span class="w-2 h-2 rounded-full ' + (st.open ? 'bg-emerald-400' : 'bg-red-500') + '"></span>' +
                        '<span>' + (st.open ? 'Buka' : 'Tutup') + '</span>' +
                    '</span>' +
                '</div>' +
                '<p class="text-[11px] flex items-center gap-1 ' + (active ? 'text-slate-300' : 'text-gray-500') + '">' +
                    SVG_CLOCK + '<span>' + esc(st.jam_kerja) + '</span>' +
                '</p>' +
                '<p class="text-[10px] flex items-center gap-1 mt-0.5 ' + (active ? 'text-slate-300' : 'text-gray-400') + '" title="' + esc(st.address || '') + '">' +
                    '<span class="shrink-0">' + SVG_PIN + '</span><span class="truncate">' + esc(st.address || '-') + '</span>' +
                '</p>' +
                '<div class="flex items-center justify-between text-[11px] ' + (active ? 'text-slate-200' : 'text-gray-600') + ' mt-2 pt-1.5 border-t ' + (active ? 'border-white/10' : 'border-slate-100') + '">' +
                    '<span class="inline-flex items-center gap-1">' + esc(km(st.dist)) + ' &bull; ' + SVG_STAR + ' ' + (st.review_count > 0 ? ('Toko ' + Number(st.rate).toFixed(1)) : 'Baru') + '</span>' +
                    '<span class="font-bold ' + (active ? 'text-[#ff8a7e]' : 'text-[#E74C3C]') + '">' + Number(st.ready_products) + ' produk</span>' +
                '</div>' +
            '</button>';
        });

        $("storeCards").innerHTML = html;
        $("resetMapStoreBtn").classList.toggle("hidden", S.storeId === 0);
    }

    function renderSelectedStoreBanner() {
        const box = $("selectedStoreBanner");
        if (!S.storeId) {
            box.classList.add("hidden");
            box.innerHTML = "";
            return;
        }
        const st = STORES.find((x) => x.id === S.storeId);
        if (!st) {
            box.classList.add("hidden");
            return;
        }

        box.classList.remove("hidden");
        box.innerHTML =
            '<div class="bg-white p-5 rounded-2xl border-2 border-[#E74C3C]/30 shadow-sm flex flex-col sm:flex-row sm:items-center justify-between gap-4">' +
                '<div class="flex items-start gap-3.5">' +
                    '<div class="w-11 h-11 rounded-2xl bg-[#2C3E50] text-white flex items-center justify-center shrink-0">' + SVG_STORE + '</div>' +
                    '<div class="space-y-1 text-xs">' +
                        '<div class="flex flex-wrap items-center gap-2">' +
                            '<span class="px-2 py-0.5 rounded bg-[#fdecea] text-[#E74C3C] text-[10px] font-extrabold uppercase">Etalase Warung Terpilih</span>' +
                            '<span class="inline-flex items-center gap-1 font-bold ' + (st.open ? 'text-emerald-600' : 'text-red-600') + '">' +
                                '<span class="w-2 h-2 rounded-full ' + (st.open ? 'bg-emerald-500' : 'bg-red-500') + '"></span>' +
                                '<span>' + (st.open ? 'Sedang Beroperasi' : 'Sedang Tutup') + '</span>' +
                            '</span>' +
                        '</div>' +
                        '<h3 class="text-lg font-extrabold text-[#2C3E50]">' + esc(st.name) + '</h3>' +
                        '<p class="text-gray-600 font-semibold">Jam Kerja: ' + esc(st.hari_operasional) + ' &bull; ' + esc(st.jam_kerja) + '</p>' +
                        '<p class="text-gray-600 flex items-start gap-1"><span class="text-[#E74C3C] mt-0.5 shrink-0">' + SVG_PIN + '</span><span><b>Alamat Lengkap:</b> ' + esc(st.address || '-') + '</span></p>' +
                        '<p class="text-gray-500">Jarak <b>' + esc(km(st.dist)) + '</b> &bull; Rating Toko <b>' + (st.review_count > 0 ? Number(st.rate).toFixed(1) : 'Baru') + '</b>' + (Number(st.product_rate) > 0 ? ' &bull; Rating Produk <b>' + Number(st.product_rate).toFixed(1) + '</b>' : '') + ' &bull; ' + Number(st.ready_products) + ' produk siap dipesan</p>' +
                    '</div>' +
                '</div>' +
                '<div class="flex flex-wrap gap-2 text-xs shrink-0">' +
                    '<a href="' + ULASAN_URL + '?store_id=' + st.id + '" class="px-3.5 py-2 rounded-xl border border-gray-300 hover:bg-gray-50 font-bold text-[#2C3E50]">Ulasan Warung</a>' +
                    '<button type="button" onclick="pilihToko(0)" class="px-3.5 py-2 rounded-xl bg-slate-100 hover:bg-slate-200 font-bold text-[#2C3E50] cursor-pointer">Semua Warung</button>' +
                '</div>' +
            '</div>';
    }

    function productCard(d) {
        const s = stk(d.stock);
        const onCmp = S.cmp.indexOf(d.id) > -1;
        const savedQty = CART_BY_PRODUCT[d.id] || 0;
        const draftQty = S.qtyDraft[d.id] || 1;
        const disabledBuy = d.stock === 0 || !d.open;

        return '<article data-id="' + d.id + '" class="showcase-card rounded-2xl border bg-white p-4 flex flex-col justify-between gap-3 ' +
            (onCmp ? 'border-[#E74C3C] ring-1 ring-[#E74C3C]' : 'border-gray-200') + '">' +
            '<div>' +
                '<div class="flex gap-3.5">' +
                    '<div class="h-24 w-24 rounded-xl overflow-hidden border border-slate-200/80 bg-[#F5F5F5] flex-shrink-0 flex items-center justify-center relative">' +
                        (d.img ? '<img src="' + d.img + '" alt="' + d.name + '" class="h-full w-full object-contain p-1.5">' : SVG_BOX) +
                        (savedQty > 0 ? '<span class="absolute top-1 left-1 px-1.5 py-0.5 rounded-md bg-[#2C3E50] text-white text-[10px] font-extrabold">Di Keranjang: ' + savedQty + '</span>' : '') +
                    '</div>' +
                    '<div class="min-w-0 flex-1 space-y-1">' +
                        '<div class="flex items-start justify-between gap-2">' +
                            '<span class="text-[10px] bg-slate-100 text-slate-600 px-2 py-0.5 rounded font-bold uppercase">' + d.cat + '</span>' +
                            '<span class="rounded-md px-2 py-0.5 text-[11px] font-bold ' + s[1] + '">' + s[0] + '</span>' +
                        '</div>' +
                        '<h4 class="font-extrabold text-[#2C3E50] text-sm sm:text-base leading-snug">' + d.name + '</h4>' +
                        '<button type="button" onclick="pilihToko(' + d.store_id + ', true)" class="text-xs font-bold text-[#E74C3C] hover:underline text-left cursor-pointer block truncate">' +
                            d.store +
                        '</button>' +
                        '<div class="flex flex-wrap items-center gap-x-2 gap-y-1 text-[11px] text-gray-500">' +
                            '<span class="inline-flex items-center gap-0.5 font-semibold text-[#2C3E50]">' + SVG_PIN + '<span>' + km(d.dist) + '</span></span>' +
                            '<span class="inline-flex items-center gap-1 font-bold ' + (d.open ? 'text-emerald-600' : 'text-red-500') + '">' +
                                '<span class="w-1.5 h-1.5 rounded-full ' + (d.open ? 'bg-emerald-500' : 'bg-red-500') + '"></span>' +
                                '<span>' + (d.open ? 'Buka' : 'Tutup') + '</span>' +
                            '</span>' +
                        '</div>' +
                        '<div class="flex flex-wrap items-center gap-1.5 text-[10px]">' +
                            (d.product_review_count > 0
                                ? '<span class="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded bg-amber-50 border border-amber-200 text-amber-800 font-bold" title="Rating khusus produk ini">' + SVG_STAR + '<span>Produk ' + Number(d.product_rate).toFixed(1) + ' (' + d.product_review_count + ')</span></span>'
                                : '<span class="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded bg-slate-100 text-slate-500 font-semibold" title="Belum ada ulasan pembeli untuk produk ini">Produk: Baru</span>') +
                            (d.store_rate > 0
                                ? '<span class="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded bg-slate-100 text-[#2C3E50] font-bold" title="Rating pelayanan toko">' + SVG_STAR + '<span>Toko ' + Number(d.store_rate).toFixed(1) + '</span></span>'
                                : '<span class="inline-flex items-center gap-0.5 px-1.5 py-0.5 rounded bg-slate-100 text-slate-500 font-semibold">Toko: Baru</span>') +
                        '</div>' +
                        '<p class="text-[11px] text-gray-500 flex items-center gap-1">' + SVG_CLOCK + '<span>Jam Kerja: ' + d.jam_kerja + '</span></p>' +
                    '</div>' +
                '</div>' +
            '</div>' +

            '<div class="pt-3 border-t border-slate-100 space-y-2.5">' +
                '<div class="flex items-baseline justify-between">' +
                    '<div>' +
                        '<span class="text-lg font-extrabold text-[#2C3E50]">' + rp(d.price) + '</span>' +
                        '<span class="text-[11px] text-gray-400 ml-1">/ ' + d.unit + '</span>' +
                    '</div>' +
                    '<button type="button" data-a="cmp" data-id="' + d.id + '" class="text-[11px] font-bold px-2.5 py-1 rounded-lg border cursor-pointer ' +
                        (onCmp ? 'border-[#E74C3C] text-[#E74C3C] bg-[#fdecea]' : 'border-gray-200 text-gray-600 hover:bg-gray-50') + '">' +
                        (onCmp ? 'Dibandingkan' : 'Bandingkan') +
                    '</button>' +
                '</div>' +

                '<div class="flex items-center gap-2">' +
                    '<div class="inline-flex items-center border border-gray-300 rounded-xl bg-[#F5F5F5] overflow-hidden">' +
                        '<button type="button" data-a="dec" data-id="' + d.id + '" class="px-2.5 py-1.5 text-xs font-extrabold text-[#2C3E50] hover:bg-gray-200 cursor-pointer"' + (disabledBuy ? ' disabled' : '') + '>-</button>' +
                        '<span id="qty-' + d.id + '" class="px-2.5 text-xs font-extrabold text-[#2C3E50]">' + draftQty + '</span>' +
                        '<button type="button" data-a="inc" data-id="' + d.id + '" class="px-2.5 py-1.5 text-xs font-extrabold text-[#2C3E50] hover:bg-gray-200 cursor-pointer"' + (disabledBuy ? ' disabled' : '') + '>+</button>' +
                    '</div>' +
                    '<button type="button" data-a="cart" data-id="' + d.id + '" class="flex-1 py-2 px-3 rounded-xl bg-[#2C3E50] hover:bg-slate-700 text-white text-xs font-bold inline-flex items-center justify-center gap-1.5 cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed transition"' + (disabledBuy ? ' disabled' : '') + '>' +
                        SVG_BAG +
                        '<span>Simpan Reservasi</span>' +
                    '</button>' +
                    '<button type="button" data-a="buy" data-id="' + d.id + '" class="py-2 px-3 rounded-xl bg-[#E74C3C] hover:bg-red-700 text-white text-xs font-bold cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed transition"' + (disabledBuy ? ' disabled' : '') + '>' +
                        'Beli' +
                    '</button>' +
                '</div>' +
            '</div>' +
        '</article>';
    }

    const pendingCartProducts = new Set();

    async function tambahKeReservasi(productId, langsungBeli = false, triggerBtn = null) {
        if (pendingCartProducts.has(productId)) return;
        pendingCartProducts.add(productId);

        const qty = S.qtyDraft[productId] || 1;
        const prevHtml = triggerBtn ? triggerBtn.innerHTML : null;
        if (triggerBtn) {
            triggerBtn.disabled = true;
            triggerBtn.classList.add("opacity-60", "cursor-wait");
            if (!langsungBeli) {
                triggerBtn.textContent = "Menyimpan...";
            }
        }

        try {
            // Memanggil Backend REST JSON API Java (/api/cart/add) melalui kelas ES6 OOP WarlokApiClient
            const resp = await apiClient.addToCart(productId, qty);
            const payload = resp.data || {};
            if (!resp.ok) {
                toast(payload.message || "Gagal menambahkan barang ke reservasi.");
                return;
            }

            if (langsungBeli) {
                window.location.href = RESERVASI_URL;
                return;
            }

            CART_BY_PRODUCT[productId] = payload.product_qty;
            S.qtyDraft[productId] = 1;
            updateGlobalCartIndicators(payload.total_qty, payload.total_price);
            render();
            toast(payload.message);
        } catch (err) {
            toast("Terjadi kendala jaringan saat menyimpan barang.");
        } finally {
            pendingCartProducts.delete(productId);
            if (triggerBtn && document.body.contains(triggerBtn)) {
                triggerBtn.disabled = false;
                triggerBtn.classList.remove("opacity-60", "cursor-wait");
                if (prevHtml !== null) {
                    triggerBtn.innerHTML = prevHtml;
                }
            }
        }
    }

    function render() {
        const visStores = filteredStores();
        renderStoreCards();
        renderSelectedStoreBanner();

        const r = filteredProducts();
        const activeStore = S.storeId ? STORES.find((s) => s.id === S.storeId) : null;
        const labelToko = activeStore ? activeStore.name : "Semua Warung Lokal";

        $("count").textContent = r.length
            ? "Katalog Barang — " + labelToko + " (" + r.length + " produk)"
            : "Tidak ada produk ditemukan pada " + labelToko;

        const emptyDesc = (activeStore && activeStore.total_products === 0)
            ? 'Warung ini sudah terdaftar di peta, namun pemilik warung belum menambahkan produk ke etalase.'
            : 'Coba pilih Semua Warung, perbesar radius jarak, atau hapus kata kunci pencarian.';

        $("list").innerHTML = r.length ? r.map(productCard).join("") :
            '<div class="md:col-span-2 rounded-2xl border-2 border-dashed border-gray-300 bg-white p-8 text-center space-y-2">' +
                '<h4 class="text-base font-bold text-[#2C3E50]">' + (activeStore && activeStore.total_products === 0 ? 'Belum ada produk di warung ini' : 'Tidak ada barang pada filter ini') + '</h4>' +
                '<p class="text-xs text-gray-500">' + emptyDesc + '</p>' +
                '<button type="button" id="widen" class="mt-2 px-4 py-2 rounded-xl bg-[#E74C3C] text-white text-xs font-bold cursor-pointer">Reset Filter & Tampilkan Semua</button>' +
            '</div>';

        updateLeafletMap(visStores);

        const n = S.cmp.length;
        $("cmpbar").classList.toggle("translate-y-full", n === 0);
        $("cmpn").textContent = "Bandingkan (" + n + "/3)";
        $("cmpgo").disabled = n < 2;
    }

    function compare() {
        const items = S.cmp.map((id) => DATA.find((d) => d.id === id)).filter(Boolean);
        const norms = items.map((d) => parseUnitNormalization(d.name, d.unit, d.price));
        const canCompareNormalized = norms.every(Boolean) && new Set(norms.map((n) => n.group)).size === 1;
        const comparePrices = canCompareNormalized ? norms.map((n) => Math.round(n.perBase)) : items.map((d) => d.price);
        const minP = Math.min.apply(null, comparePrices);
        const minD = Math.min.apply(null, items.map((d) => d.dist));
        const maxProdR = Math.max.apply(null, items.map((d) => d.product_rate || 0));
        const maxStoreR = Math.max.apply(null, items.map((d) => d.store_rate || 0));
        const TD = "border-b border-[#2C3E50]/10 px-3 py-2.5 text-xs ";
        const BEST = "bg-[#fdecea] font-bold ";
        const row = (label, f) => '<tr><th scope="row" class="' + TD + 'w-28 text-left font-semibold text-[#2C3E50]/60">' + label + '</th>' + items.map(f).join("") + '</tr>';

        $("ctable").innerHTML = '<table class="w-full min-w-[500px] border-collapse"><tr><th></th>' +
            items.map((d) => '<th scope="col" class="' + TD + 'text-left font-bold text-[#2C3E50]">' +
                (d.img ? '<img src="' + esc(d.img) + '" alt="' + esc(d.name) + '" class="w-10 h-10 object-contain mb-1 rounded">' : '') +
                esc(d.name) + '<div class="text-[11px] font-normal text-gray-500">' + esc(d.store) + '</div></th>').join("") + '</tr>' +
            row("Harga", (d, idx) => {
                const norm = norms[idx];
                const isBest = comparePrices[idx] === minP;
                const normText = norm ? '<div class="text-[10px] text-gray-500 font-normal">(' + esc(rp(Math.round(norm.perBase))) + ' / ' + esc(norm.label) + ')</div>' : '';
                return '<td class="' + TD + (isBest ? BEST : '') + '">' + esc(rp(d.price)) + (isBest ? (canCompareNormalized ? ' (Hemat / ' + esc(norm.label) + ')' : ' (Termurah)') : '') + normText + '</td>';
            }) +
            row("Jarak", (d) => '<td class="' + TD + (d.dist === minD ? BEST : '') + '">' + esc(km(d.dist)) + (d.dist === minD ? ' (Terdekat)' : '') + '</td>') +
            row("Jam Kerja", (d) => '<td class="' + TD + '">' + esc(d.jam_kerja) + '</td>') +
            row("Stok", (d) => { const s = stk(d.stock); return '<td class="' + TD + '"><span class="rounded-md px-2 py-0.5 text-xs font-bold ' + s[1] + '">' + esc(s[0]) + '</span></td>'; }) +
            row("Rating Produk", (d) => '<td class="' + TD + (maxProdR > 0 && d.product_rate === maxProdR ? BEST : '') + '">' +
                (d.product_review_count > 0
                    ? '<span class="inline-flex items-center gap-1">' + SVG_STAR + '<span>' + Number(d.product_rate).toFixed(1) + ' (' + d.product_review_count + ')</span></span>'
                    : '<span class="text-gray-400">Belum diulas</span>') + '</td>') +
            row("Rating Toko", (d) => '<td class="' + TD + (maxStoreR > 0 && d.store_rate === maxStoreR ? BEST : '') + '">' +
                (d.store_rate > 0
                    ? '<span class="inline-flex items-center gap-1">' + SVG_STAR + '<span>' + Number(d.store_rate).toFixed(1) + '</span></span>'
                    : '<span class="text-gray-400">Baru</span>') + '</td>') +
            row("Aksi", (d) => '<td class="' + TD + '"><button type="button" data-a="modal-cart" data-id="' + Number(d.id) + '" class="px-3 py-1.5 rounded-lg bg-[#E74C3C] text-white font-bold cursor-pointer"' + (d.stock === 0 || !d.open ? ' disabled' : '') + '>Simpan Reservasi</button></td>') +
            '</table>';
        $("dlg").showModal();
    }

    const CHIP = "rounded-full border border-gray-300 bg-[#F5F5F5] px-3 py-1 text-xs font-bold text-[#2C3E50] hover:border-[#E74C3C] hover:text-[#E74C3C] transition-colors cursor-pointer";
    const RADIUS_OPTIONS = [
        { val: 0, label: "Semua" },
        { val: 500, label: "500 m" },
        { val: 1000, label: "1 km" },
        { val: 2000, label: "2 km" },
        { val: 5000, label: "5 km" },
        { val: 10000, label: "10 km" }
    ];

    function buildChips() {
        $("radius").innerHTML = RADIUS_OPTIONS.map((opt) => {
            const active = opt.val === S.radius;
            return '<button type="button" data-r="' + opt.val + '" class="' + CHIP + (active ? ' chip-active' : '') + '">' + opt.label + '</button>';
        }).join("");
    }

    function setRadius(v) {
        S.radius = (S.radius === v && v !== 0) ? 0 : v;
        buildChips();
        render();
        if (radiusCircle) {
            leafletMap.fitBounds(radiusCircle.getBounds(), { padding: [15, 15] });
        }
    }

    buildChips();

    $("storeSearchInput").oninput = (e) => {
        S.storeQuery = e.target.value;
        $("clearStoreSearchBtn").classList.toggle("hidden", !S.storeQuery);
        $("clearStoreSearchBtn").classList.toggle("flex", Boolean(S.storeQuery));
        render();
    };

    $("clearStoreSearchBtn").onclick = () => {
        S.storeQuery = "";
        $("storeSearchInput").value = "";
        $("clearStoreSearchBtn").classList.add("hidden");
        $("clearStoreSearchBtn").classList.remove("flex");
        render();
    };

    $("slideLeftBtn").onclick = () => {
        $("storeCards").scrollBy({ left: -520, behavior: "smooth" });
    };

    $("slideRightBtn").onclick = () => {
        $("storeCards").scrollBy({ left: 520, behavior: "smooth" });
    };

    $("radius").onclick = (e) => {
        const b = e.target.closest("[data-r]");
        if (b) setRadius(+b.dataset.r);
    };
    $("q").oninput = (e) => { S.q = e.target.value; render(); };
    $("cat").onchange = (e) => { S.cat = e.target.value; render(); };
    $("sort").onchange = (e) => { S.sort = e.target.value; render(); };
    $("onlyStock").onchange = (e) => { S.onlyStock = e.target.checked; render(); };
    $("onlyOpen").onchange = (e) => { S.onlyOpen = e.target.checked; render(); };

    function updateGpsUi(status, message) {
        const dot = $("gpsStatusDot");
        const text = $("gpsStatusText");
        if (text) text.textContent = message;
        if (!dot) return;
        dot.className = "w-2 h-2 rounded-full shrink-0 " + (
            status === "ok" ? "bg-emerald-500" :
            status === "loading" ? "bg-amber-400 animate-pulse" :
            "bg-slate-400"
        );
    }

    function applyRealDevicePosition(pos, showToastMsg, flyToUser) {
        const lat = pos.coords.latitude;
        const lng = pos.coords.longitude;
        const acc = Math.round(pos.coords.accuracy || 0);

        userPos = { lat: lat, lng: lng, accuracy: acc, isRealGps: true };
        userMarker.setLatLng([lat, lng]);
        userMarker.bindPopup(
            '<div style="font-family:\'Plus Jakarta Sans\',sans-serif;font-size:12px;line-height:1.45;">' +
                '<b>Lokasi Asli Device Anda (GPS)</b><br>' +
                'Lat: <code>' + lat.toFixed(6) + '</code><br>' +
                'Lng: <code>' + lng.toFixed(6) + '</code>' +
                (acc > 0 ? '<br>Akurasi: &plusmn;' + acc + ' m' : '') +
            '</div>'
        );

        if (gpsAccuracyCircle) {
            leafletMap.removeLayer(gpsAccuracyCircle);
            gpsAccuracyCircle = null;
        }
        if (acc > 0) {
            gpsAccuracyCircle = L.circle([lat, lng], {
                radius: Math.min(acc, 500),
                color: '#2563EB',
                weight: 1.2,
                fillColor: '#3B82F6',
                fillOpacity: 0.12
            }).addTo(leafletMap);
        }

        recalculateDistances();
        render();

        updateGpsUi(
            "ok",
            "GPS Asli Aktif (" + lat.toFixed(5) + ", " + lng.toFixed(5) + ")" + (acc > 0 ? " ±" + acc + " m" : "")
        );

        if (flyToUser) {
            leafletMap.flyTo([lat, lng], 15, { duration: 0.6 });
            userMarker.openPopup();
        }
        if (showToastMsg) {
            toast("Lokasi GPS asli device terdeteksi (" + lat.toFixed(5) + ", " + lng.toFixed(5) + "). Jarak warung diperbarui.");
        }
    }

    function detectDeviceGps(showToastMsg, flyToUser) {
        if (!navigator.geolocation) {
            updateGpsUi("error", "Browser ini tidak mendukung Geolocation GPS.");
            if (showToastMsg) toast("Browser Anda tidak mendukung fitur GPS Geolocation.");
            return;
        }
        if (!window.isSecureContext) {
            updateGpsUi("error", "GPS butuh akses HTTPS atau localhost.");
            if (showToastMsg) toast("Akses GPS browser memerlukan localhost atau HTTPS.");
            return;
        }

        const labelEl = $("locBtnLabel");
        if (labelEl) labelEl.textContent = "Mendeteksi GPS...";
        updateGpsUi("loading", "Mencari lokasi GPS asli device...");

        navigator.geolocation.getCurrentPosition(
            (pos) => {
                if (labelEl) labelEl.textContent = "Lokasi GPS Device Saya";
                applyRealDevicePosition(pos, showToastMsg, flyToUser);
            },
            (err) => {
                if (labelEl) labelEl.textContent = "Lokasi GPS Device Saya";
                let msg = "Gagal membaca GPS device. Menggunakan titik acuan awal.";
                if (err && err.code === 1) {
                    msg = "Izin lokasi ditolak browser. Aktifkan izin GPS di browser Anda.";
                } else if (err && err.code === 2) {
                    msg = "Sinyal lokasi device tidak tersedia saat ini.";
                } else if (err && err.code === 3) {
                    msg = "Waktu deteksi GPS habis. Coba klik tombol Lokasi GPS lagi.";
                }
                updateGpsUi("error", msg);
                if (showToastMsg) {
                    toast(msg);
                    leafletMap.flyTo([userPos.lat, userPos.lng], 15, { duration: 0.6 });
                }
            },
            {
                enableHighAccuracy: true,
                timeout: 12000,
                maximumAge: 0
            }
        );
    }

    $("loc").onclick = () => {
        detectDeviceGps(true, true);
    };

    const fitStoresBtn = $("fitStoresBtn");
    if (fitStoresBtn) {
        fitStoresBtn.onclick = () => {
            const vis = filteredStores();
            if (!vis.length) return;
            const bounds = L.latLngBounds(vis.map((st) => [st.lat, st.lng]));
            leafletMap.fitBounds(bounds, { padding: [24, 24], maxZoom: 15 });
        };
    }

    const segEl = document.querySelector(".seg");
    if (segEl) {
        segEl.onclick = (e) => {
            const b = e.target.closest("[data-v]");
            if (!b) return;
            $("showcaseRoot").dataset.view = b.dataset.v;
            $("btnViewList").className = b.dataset.v === 'list'
                ? "px-3 py-1.5 text-xs font-bold bg-[#E74C3C] text-white cursor-pointer"
                : "px-3 py-1.5 text-xs font-bold text-[#2C3E50] cursor-pointer";
            $("btnViewMap").className = b.dataset.v === 'map'
                ? "px-3 py-1.5 text-xs font-bold bg-[#E74C3C] text-white cursor-pointer"
                : "px-3 py-1.5 text-xs font-bold text-[#2C3E50] cursor-pointer";
            if (b.dataset.v === 'map') {
                setTimeout(() => leafletMap.invalidateSize(), 150);
            }
        };
    }

    $("list").onclick = (e) => {
        if (e.target.id === "widen") {
            S.q = ""; $("q").value = "";
            S.storeQuery = ""; $("storeSearchInput").value = "";
            $("clearStoreSearchBtn").classList.add("hidden");
            S.cat = ""; $("cat").value = "";
            S.storeId = 0;
            setRadius(0);
            return;
        }
        const b = e.target.closest("[data-a]");
        if (!b) return;
        const id = +b.dataset.id;
        const item = DATA.find((x) => x.id === id);
        if (!item) return;

        if (b.dataset.a === "inc") {
            const cur = S.qtyDraft[id] || 1;
            if (cur < item.stock) {
                S.qtyDraft[id] = cur + 1;
                const span = $("qty-" + id);
                if (span) span.textContent = S.qtyDraft[id];
            } else {
                toast("Jumlah mencapai batas stok tersedia di warung.");
            }
        }
        if (b.dataset.a === "dec") {
            const cur = S.qtyDraft[id] || 1;
            if (cur > 1) {
                S.qtyDraft[id] = cur - 1;
                const span = $("qty-" + id);
                if (span) span.textContent = S.qtyDraft[id];
            }
        }
        if (b.dataset.a === "cmp") {
            const i = S.cmp.indexOf(id);
            if (i > -1) S.cmp.splice(i, 1);
            else if (S.cmp.length < 3) S.cmp.push(id);
            else toast("Maksimal 3 barang untuk dibandingkan.");
            render();
        }
        if (b.dataset.a === "cart") {
            tambahKeReservasi(id, false, b);
        }
        if (b.dataset.a === "buy") {
            const qty = S.qtyDraft[id] || 1;
            const estTotal = rp(item.price * qty);
            window.warlokConfirm2Step({
                title: "Verifikasi Pembelian & Reservasi Barang",
                message: "Barang ini akan dimasukkan ke Keranjang Reservasi dan Anda akan diarahkan ke halaman Checkout untuk mengunci stok.",
                summaryRows: [
                    { label: "Produk", value: item.name + " (x" + qty + ")" },
                    { label: "Warung", value: item.store + " (" + item.jam_kerja + ")" },
                    { label: "Estimasi Bayar", value: estTotal, className: "text-[#E74C3C]" }
                ],
                confirmText: "Ya, Lanjut ke Checkout Reservasi",
                onConfirm: function () {
                    tambahKeReservasi(id, true, b);
                }
            });
        }
    };

    $("ctable").onclick = (e) => {
        const b = e.target.closest("[data-a=modal-cart]");
        if (b) {
            $("dlg").close();
            tambahKeReservasi(+b.dataset.id, false, b);
        }
    };
    $("cmpgo").onclick = compare;
    $("cmpclr").onclick = () => { S.cmp = []; render(); };
    $("dclose").onclick = () => $("dlg").close();

    render();
    setTimeout(() => {
        leafletMap.invalidateSize();
        if (S.storeId && storeMarkerById[S.storeId]) {
            const st = STORES.find((x) => x.id === S.storeId);
            if (st) {
                leafletMap.flyTo([st.lat, st.lng], 16, { duration: 0.4 });
                storeMarkerById[S.storeId].openPopup();
            }
        }
    }, 200);
    detectDeviceGps(false, S.storeId === 0);
});
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
