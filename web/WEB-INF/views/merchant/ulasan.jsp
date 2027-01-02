<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Store" %>
<%@ page import="model.Ulasan" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Review Ulasan Konsumen Toko");
    String ctx = request.getContextPath();
    Store store = (Store) request.getAttribute("store");
    List<Ulasan> reviews = (List<Ulasan>) request.getAttribute("reviews");
    List<Produk> products = (List<Produk>) request.getAttribute("products");
    Double avgTokoObj = (Double) request.getAttribute("avgRatingToko");
    double avgRatingToko = avgTokoObj != null ? avgTokoObj : 0.0;
    Double avgProdukObj = (Double) request.getAttribute("avgRatingProduk");
    double avgRatingProduk = avgProdukObj != null ? avgProdukObj : 0.0;
    Integer lapObj = (Integer) request.getAttribute("laporanTidakAkurat");
    int laporanTidakAkurat = lapObj != null ? lapObj : 0;

    int totalUlasan = reviews != null ? reviews.size() : 0;
    int belumDibalas = 0;
    int ulasanDenganProdukCount = 0;
    int ulasanHanyaTokoCount = 0;
    if (reviews != null) {
        for (Ulasan rv : reviews) {
            if (rv.getBalasanMerchant() == null || rv.getBalasanMerchant().trim().isEmpty()) {
                belumDibalas++;
            }
            if (rv.hasRatingProduk() || rv.hasKomentarProduk()) {
                ulasanDenganProdukCount++;
            } else {
                ulasanHanyaTokoCount++;
            }
        }
    }
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Khusus Merchant -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
            <span class="px-2.5 py-1 rounded-full bg-[#fdecea] text-[#E74C3C] text-[11px] font-bold uppercase tracking-wider">
                Mode Review Merchant
            </span>
            <h2 class="text-2xl font-extrabold text-[#2C3E50] mt-2">Review Ulasan Konsumen — <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %></h2>
            <p class="text-sm text-gray-500">
                Pantau, saring, dan tanggapi penilaian terpisah untuk <b>Rating Toko</b> dan <b>Rating Produk</b> dari pembeli terverifikasi.
            </p>
        </div>
        <a href="<%= ctx %>/merchant/kelola-toko"
           class="px-4 py-2.5 bg-[#2C3E50] hover:bg-slate-700 text-white text-xs font-bold rounded-xl shrink-0 inline-flex items-center gap-2 transition">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4 text-[#ff8a7e]">
                <path stroke-linecap="round" stroke-linejoin="round" d="M13.5 21v-7.5a.75.75 0 0 1 .75-.75h3a.75.75 0 0 1 .75.75V21m-4.5 0H2.36m11.14 0H18m0 0h3.64m-1.39 0V9.349M3.75 21V9.349m0 0a3.001 3.001 0 0 0 3.75-.615A2.993 2.993 0 0 0 9.75 9.75c.896 0 1.7-.393 2.25-1.016a2.993 2.993 0 0 0 2.25 1.016c.896 0 1.7-.393 2.25-1.015a3.001 3.001 0 0 0 3.75.614m-16.5 0a3.004 3.004 0 0 1-.621-4.72l1.189-1.19A1.5 1.5 0 0 1 5.378 3h13.243a1.5 1.5 0 0 1 1.06.44l1.19 1.189a3 3 0 0 1-.621 4.72" />
            </svg>
            <span>Buka Kelola Toko</span>
        </a>
    </div>

    <!-- Ringkasan Metrik Ulasan Toko (4 Kartu KPI) -->
    <div class="grid grid-cols-2 lg:grid-cols-4 gap-4">
        <div class="bg-white p-5 rounded-2xl border border-gray-200">
            <p class="text-xs text-gray-400 font-bold uppercase">Rating Toko</p>
            <div class="flex items-center gap-1.5 mt-1">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-5 h-5 text-amber-400 shrink-0">
                    <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                </svg>
                <p class="text-2xl font-extrabold text-[#2C3E50]">
                    <%= avgRatingToko > 0 ? String.format(Locale.US, "%.1f", avgRatingToko) : "-" %>
                </p>
            </div>
            <p class="text-[11px] text-gray-500 mt-0.5">Rata-rata pelayanan toko (<%= totalUlasan %> ulasan)</p>
        </div>

        <div class="bg-white p-5 rounded-2xl border border-gray-200">
            <p class="text-xs text-gray-400 font-bold uppercase">Rating Produk</p>
            <div class="flex items-center gap-1.5 mt-1">
                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-5 h-5 text-amber-500 shrink-0">
                    <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                </svg>
                <p class="text-2xl font-extrabold text-[#2C3E50]">
                    <%= avgRatingProduk > 0 ? String.format(Locale.US, "%.1f", avgRatingProduk) : "-" %>
                </p>
            </div>
            <p class="text-[11px] text-gray-500 mt-0.5"><%= ulasanDenganProdukCount %> ulasan produk &bull; <%= ulasanHanyaTokoCount %> hanya toko</p>
        </div>

        <div class="bg-white p-5 rounded-2xl border border-gray-200">
            <p class="text-xs text-gray-400 font-bold uppercase">Menunggu Tanggapan</p>
            <p class="text-2xl font-extrabold <%= belumDibalas > 0 ? "text-amber-500" : "text-emerald-600" %> mt-1"><%= belumDibalas %></p>
            <p class="text-[11px] text-gray-500 mt-0.5"><%= totalUlasan - belumDibalas %> sudah ditanggapi</p>
        </div>

        <div class="bg-white p-5 rounded-2xl border border-gray-200">
            <p class="text-xs text-gray-400 font-bold uppercase">Laporan / Keluhan</p>
            <p class="text-2xl font-extrabold <%= laporanTidakAkurat > 0 ? "text-[#E74C3C]" : "text-emerald-600" %> mt-1"><%= laporanTidakAkurat %></p>
            <p class="text-[11px] text-gray-500 mt-0.5">Laporan stok atau keluhan layanan</p>
        </div>
    </div>

    <!-- Filter Bar Ulasan -->
    <div class="bg-white p-4 rounded-2xl border border-gray-200 flex flex-wrap items-center justify-between gap-3 text-xs">
        <div class="flex flex-wrap items-center gap-2" id="merchantReviewFilterGroup" role="group" aria-label="Filter Ulasan">
            <span class="font-bold text-gray-400 uppercase mr-1">Filter Ulasan:</span>
            <button type="button" data-review-filter="all" class="px-3 py-1.5 rounded-lg font-bold bg-[#2C3E50] text-white cursor-pointer transition">
                Semua (<%= totalUlasan %>)
            </button>
            <button type="button" data-review-filter="unreplied" class="px-3 py-1.5 rounded-lg font-semibold bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200 cursor-pointer transition">
                Belum Dibalas (<%= belumDibalas %>)
            </button>
            <button type="button" data-review-filter="produk" class="px-3 py-1.5 rounded-lg font-semibold bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200 cursor-pointer transition">
                Ada Rating Produk (<%= ulasanDenganProdukCount %>)
            </button>
            <button type="button" data-review-filter="toko" class="px-3 py-1.5 rounded-lg font-semibold bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200 cursor-pointer transition">
                Hanya Rating Toko (<%= ulasanHanyaTokoCount %>)
            </button>
            <button type="button" data-review-filter="laporan" class="px-3 py-1.5 rounded-lg font-semibold bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200 cursor-pointer transition">
                Laporan / Keluhan (<%= laporanTidakAkurat %>)
            </button>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">

        <!-- Kolom Kiri (7 Col): Daftar Ulasan Konsumen Masuk -->
        <div class="lg:col-span-7 bg-white p-6 rounded-2xl border border-gray-200 space-y-4">
            <div>
                <h3 class="text-base font-extrabold text-[#2C3E50]">Daftar Ulasan Konsumen Masuk (<%= totalUlasan %>)</h3>
                <p class="text-xs text-gray-500 mt-0.5">Hanya pembeli dengan transaksi reservasi selesai yang dapat mengirim ulasan produk &amp; toko.</p>
            </div>

            <% if (reviews != null && !reviews.isEmpty()) {
                   for (Ulasan rev : reviews) {
                       boolean sudahDibalas = rev.getBalasanMerchant() != null && !rev.getBalasanMerchant().trim().isEmpty();
                       boolean adaUlasanProduk = rev.hasRatingProduk() || rev.hasKomentarProduk();
            %>
                <article data-review-card
                         data-jenis="<%= adaUlasanProduk ? "produk" : "toko" %>"
                         data-replied="<%= sudahDibalas ? "1" : "0" %>"
                         data-laporan="<%= rev.isAkuratSesuai() ? "0" : "1" %>"
                         class="p-5 bg-[#F5F5F5] rounded-2xl border border-gray-200/80 space-y-3.5 text-xs">
                    <div class="flex flex-wrap justify-between items-center gap-2">
                        <div class="flex flex-wrap items-center gap-2">
                            <span class="font-extrabold text-sm text-[#2C3E50]"><%= rev.getUser() != null ? FormatUtil.esc(rev.getUser().getNama()) : "Konsumen" %></span>
                            <span class="px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-700 font-bold text-[10px]">
                                Pembeli Terverifikasi<% if (rev.getReservasi() != null && rev.getReservasi().getKodeReservasi() != null) { %> &bull; <%= FormatUtil.esc(rev.getReservasi().getKodeReservasi()) %><% } %>
                            </span>
                            <% if (sudahDibalas) { %>
                                <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-700 text-[10px] font-bold">
                                    Sudah Ditanggapi
                                </span>
                            <% } else { %>
                                <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 text-[10px] font-bold">
                                    Menunggu Tanggapan
                                </span>
                            <% } %>
                        </div>
                        <span class="text-gray-400"><%= rev.getWaktuRelatif() %></span>
                    </div>

                    <!-- Rating Toko (selalu tampil) & Rating Produk (hanya tampil jika diisi konsumen) -->
                    <div class="grid grid-cols-1 <%= adaUlasanProduk ? "md:grid-cols-2" : "" %> gap-2.5">
                        <div class="p-3.5 bg-white rounded-xl border border-gray-200 space-y-1">
                            <div class="flex items-center justify-between">
                                <span class="text-[10px] font-extrabold uppercase text-[#2C3E50]">Rating Toko</span>
                                <span class="font-extrabold text-[#2C3E50]">&#9733; <%= rev.getRatingToko() %>.0 / 5.0</span>
                            </div>
                            <span class="inline-block px-2 py-0.5 rounded font-bold text-[10px] <%= rev.isAkuratSesuai() ? "bg-emerald-100 text-emerald-700" : "bg-red-100 text-[#E74C3C]" %>">
                                <%= FormatUtil.esc(rev.getStatusAkurasi()) %>
                            </span>
                            <p class="text-gray-700 leading-relaxed">"<%= FormatUtil.esc(rev.getKomentar()) %>"</p>
                        </div>

                        <% if (adaUlasanProduk) { %>
                            <div class="p-3.5 bg-white rounded-xl border border-amber-200/80 space-y-1">
                                <div class="flex items-center justify-between">
                                    <span class="text-[10px] font-extrabold uppercase text-amber-700">Rating Produk</span>
                                    <% if (rev.hasRatingProduk()) { %>
                                        <span class="font-extrabold text-amber-600">&#9733; <%= rev.getRatingProduk() %>.0 / 5.0</span>
                                    <% } %>
                                </div>
                                <p class="font-bold text-[#2C3E50]">
                                    <%= rev.getProduct() != null ? FormatUtil.esc(rev.getProduct().getNama()) : "Produk Terbeli" %>
                                    <% if (rev.getReservasi() != null && rev.getReservasi().getJumlah() > 0) { %>
                                        <span class="text-gray-400 font-normal">(x<%= rev.getReservasi().getJumlah() %>)</span>
                                    <% } %>
                                </p>
                                <% if (rev.hasKomentarProduk()) { %>
                                    <p class="text-gray-700 leading-relaxed">"<%= FormatUtil.esc(rev.getKomentarProduk()) %>"</p>
                                <% } %>
                            </div>
                        <% } %>
                    </div>

                    <% if (sudahDibalas) { %>
                        <div class="p-3.5 bg-white border border-gray-200 border-l-4 border-l-emerald-500 rounded-xl space-y-1">
                            <p class="font-bold text-[#2C3E50]">Tanggapan Toko Anda:</p>
                            <p class="text-gray-600"><%= FormatUtil.esc(rev.getBalasanMerchant()) %></p>
                        </div>
                    <% } %>

                    <!-- Form Tanggapan / Review Merchant atas Ulasan Konsumen -->
                    <form action="<%= ctx %>/merchant/ulasan/balas" method="POST" class="flex flex-col sm:flex-row gap-2 pt-1">
                        <input type="hidden" name="review_id" value="<%= rev.getId() %>">
                        <input
                            type="text"
                            name="balasan_merchant"
                            value="<%= FormatUtil.esc(rev.getBalasanMerchant()) %>"
                            placeholder="Tulis tanggapan atau tindak lanjut review toko..."
                            required
                            class="flex-1 p-2.5 bg-white border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none"
                        />
                        <button type="submit" class="px-5 py-2.5 bg-[#2C3E50] hover:bg-slate-700 text-white font-bold rounded-xl cursor-pointer transition shrink-0">
                            <%= sudahDibalas ? "Perbarui Tanggapan" : "Kirim Tanggapan" %>
                        </button>
                    </form>
                </article>
            <%     }
               } else { %>
                <div class="p-8 text-center bg-[#F5F5F5] rounded-xl text-xs text-gray-500">
                    Belum ada ulasan dari konsumen untuk <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %>.
                </div>
            <% } %>

            <div id="emptyFilterReviewMsg" class="hidden p-8 text-center bg-[#F5F5F5] rounded-xl text-xs text-gray-500">
                Tidak ada ulasan yang cocok dengan filter yang dipilih.
            </div>
        </div>

        <!-- Kolom Kanan (5 Col): Rekap Rating Per Produk -->
        <div class="lg:col-span-5 bg-white p-6 rounded-2xl border border-gray-200 space-y-4 h-fit">
            <div>
                <h3 class="text-base font-extrabold text-[#2C3E50]">Rekap Rating Produk Anda</h3>
                <p class="text-xs text-gray-500 mt-0.5">Nilai rating khusus tiap barang dari pembeli terverifikasi di <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %>.</p>
            </div>

            <div class="space-y-2.5 text-xs">
                <% if (products != null && !products.isEmpty()) {
                       for (Produk prod : products) { %>
                    <div class="p-3.5 bg-[#F5F5F5] rounded-xl flex items-center justify-between gap-3">
                        <div class="min-w-0">
                            <p class="font-bold text-[#2C3E50] truncate"><%= FormatUtil.esc(prod.getNama()) %></p>
                            <p class="text-gray-500">Stok saat ini: <b><%= prod.getStok() %></b> &bull; Rp <%= FormatUtil.rupiahNumber(prod.getHarga()) %></p>
                        </div>
                        <div class="shrink-0 text-right">
                            <% if (prod.getJumlahUlasanProduk() > 0) { %>
                                <span class="inline-flex items-center gap-1 px-2.5 py-1 rounded-lg bg-amber-100 text-amber-800 font-extrabold">
                                    &#9733; <%= String.format(Locale.US, "%.1f", prod.getRatingProduk()) %>
                                </span>
                                <p class="text-[10px] text-gray-500 mt-0.5"><%= prod.getJumlahUlasanProduk() %> ulasan pembeli</p>
                            <% } else { %>
                                <span class="inline-block px-2.5 py-1 rounded-lg bg-slate-200 text-slate-600 font-bold">
                                    Belum Diulas
                                </span>
                            <% } %>
                        </div>
                    </div>
                <%     }
                   } else { %>
                    <p class="text-gray-500 text-center py-4">Belum ada produk di inventaris toko.</p>
                <% } %>
            </div>

            <a href="<%= ctx %>/merchant/kelola-toko" class="block w-full py-3 bg-[#E74C3C] hover:bg-red-700 text-white text-xs font-bold rounded-xl text-center transition">
                Perbarui Data di Menu Kelola Toko
            </a>
        </div>

    </div>

</section>

<script>
(() => {
    const group = document.getElementById('merchantReviewFilterGroup');
    const cards = [...document.querySelectorAll('[data-review-card]')];
    const emptyMsg = document.getElementById('emptyFilterReviewMsg');
    if (!group || !cards.length) return;

    const buttons = [...group.querySelectorAll('[data-review-filter]')];

    buttons.forEach((btn) => {
        btn.addEventListener('click', () => {
            const mode = btn.getAttribute('data-review-filter');

            buttons.forEach((b) => {
                const active = b === btn;
                b.className = active
                    ? 'px-3 py-1.5 rounded-lg font-bold bg-[#2C3E50] text-white cursor-pointer transition'
                    : 'px-3 py-1.5 rounded-lg font-semibold bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200 cursor-pointer transition';
            });

            let shown = 0;
            cards.forEach((card) => {
                let match = true;
                if (mode === 'unreplied') match = card.dataset.replied === '0';
                else if (mode === 'toko') match = card.dataset.jenis === 'toko';
                else if (mode === 'produk') match = card.dataset.jenis === 'produk';
                else if (mode === 'laporan') match = card.dataset.laporan === '1';

                card.classList.toggle('hidden', !match);
                if (match) shown++;
            });

            if (emptyMsg) {
                emptyMsg.classList.toggle('hidden', shown > 0);
            }
        });
    });
})();
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
