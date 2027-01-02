<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Reservasi" %>
<%@ page import="model.Ulasan" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Ulasan & Rating Toko dan Produk");
    String ctx = request.getContextPath();
    List<Reservasi> pesananBelumDiulas = (List<Reservasi>) request.getAttribute("pesananBelumDiulas");
    List<Ulasan> reviews = (List<Ulasan>) request.getAttribute("reviews");
    Integer selectedStoreObj = (Integer) request.getAttribute("selectedStoreId");
    int selectedStoreId = selectedStoreObj != null ? selectedStoreObj : 0;
    Integer selectedResObj = (Integer) request.getAttribute("selectedReservationId");
    int selectedReservationId = selectedResObj != null ? selectedResObj : 0;
    boolean hasPendingReviews = pesananBelumDiulas != null && !pesananBelumDiulas.isEmpty();
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Ulasan Pembeli Terverifikasi -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
            <div class="flex flex-wrap items-center gap-2 mb-1">
                <span class="px-2.5 py-0.5 rounded-full bg-emerald-100 text-emerald-700 text-[10px] font-extrabold uppercase tracking-wider">
                    Verified Purchase Only
                </span>
                <span class="px-2.5 py-0.5 rounded-full bg-amber-100 text-amber-800 text-[10px] font-extrabold uppercase tracking-wider">
                    Rating Toko &amp; Rating Produk (Opsional) Terpisah
                </span>
            </div>
            <h2 class="text-2xl font-extrabold text-[#2C3E50]">Ulasan &amp; Rating Pembeli Terverifikasi</h2>
            <p class="text-sm text-gray-500">
                Ulasan hanya dapat diberikan setelah transaksi reservasi selesai diambil. <b>Rating Toko</b> dinilai tersendiri, sedangkan <b>Rating Produk</b> bersifat bebas (opsional) sesuai barang yang Anda beli.
            </p>
        </div>
        <div class="flex items-center gap-2 shrink-0">
            <% if (selectedStoreId > 0) { %>
                <a href="<%= ctx %>/konsumen/ulasan" class="px-3.5 py-2 bg-[#F5F5F5] hover:bg-gray-200 rounded-xl text-xs font-bold text-[#2C3E50]">
                    Tampilkan Semua Toko
                </a>
            <% } %>
            <a href="<%= ctx %>/konsumen/reservasi" class="px-3.5 py-2 bg-[#2C3E50] hover:bg-slate-700 text-white rounded-xl text-xs font-bold transition">
                Lihat Reservasi Saya
            </a>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">

        <!-- ================= KOLOM KIRI (7 COL): PESANAN SELESAI MENUNGGU ULASAN & DAFTAR ULASAN ================= -->
        <div class="lg:col-span-7 space-y-6">

            <!-- Kartu 1: Daftar Transaksi Selesai yang Belum Diulas -->
            <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-3.5">
                <div class="flex flex-wrap items-center justify-between gap-2">
                    <div>
                        <h3 class="text-base font-extrabold text-[#2C3E50]">Pesanan Selesai Menunggu Ulasan Anda</h3>
                        <p class="text-xs text-gray-500">Pilih transaksi reservasi selesai di bawah untuk memberi ulasan toko (dan rating produk jika berkenan).</p>
                    </div>
                    <span class="px-3 py-1 rounded-full text-xs font-bold <%= hasPendingReviews ? "bg-amber-100 text-amber-800" : "bg-emerald-100 text-emerald-700" %>">
                        <%= hasPendingReviews ? (pesananBelumDiulas.size() + " Belum Diulas") : "Semua Sudah Diulas" %>
                    </span>
                </div>

                <% if (hasPendingReviews) { %>
                    <div class="space-y-3">
                        <% for (Reservasi pes : pesananBelumDiulas) {
                               Produk prod = pes.getProduct();
                               String imgUrl = prod != null ? prod.getImageUrl(ctx) : "";
                               boolean isChosen = (pes.getId() == selectedReservationId);
                        %>
                            <div class="p-4 rounded-xl border transition flex flex-col sm:flex-row sm:items-center justify-between gap-3 text-xs <%= isChosen ? "bg-amber-50/70 border-amber-400 ring-1 ring-amber-300" : "bg-[#F5F5F5] border-gray-200" %>">
                                <div class="flex items-center gap-3">
                                    <div class="w-14 h-14 rounded-xl bg-white border border-gray-200 flex items-center justify-center overflow-hidden shrink-0">
                                        <% if (imgUrl != null && !imgUrl.isEmpty()) { %>
                                            <img src="<%= FormatUtil.esc(imgUrl) %>" alt="<%= prod != null ? FormatUtil.esc(prod.getNama()) : "Produk" %>" class="w-full h-full object-contain p-1">
                                        <% } else { %>
                                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.8" stroke="currentColor" class="w-6 h-6 text-slate-300">
                                                <path stroke-linecap="round" stroke-linejoin="round" d="m20.25 7.5-.625 10.632a2.25 2.25 0 0 1-2.247 2.118H6.622a2.25 2.25 0 0 1-2.247-2.118L3.75 7.5M10 11.25h4M3.375 7.5h17.25c.621 0 1.125-.504 1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125Z" />
                                            </svg>
                                        <% } %>
                                    </div>
                                    <div class="space-y-0.5">
                                        <div class="flex flex-wrap items-center gap-1.5">
                                            <span class="font-mono font-bold px-2 py-0.5 rounded bg-[#2C3E50] text-white text-[10px]"><%= FormatUtil.esc(pes.getKodeReservasi()) %></span>
                                            <span class="px-2 py-0.5 rounded bg-emerald-100 text-emerald-700 font-bold text-[10px]">Selesai Diambil</span>
                                        </div>
                                        <p class="font-extrabold text-sm text-[#2C3E50]"><%= prod != null ? FormatUtil.esc(prod.getNama()) : "Produk" %> (x<%= pes.getJumlah() %>)</p>
                                        <p class="text-gray-500">
                                            Toko: <b class="text-[#2C3E50]"><%= pes.getStore() != null ? FormatUtil.esc(pes.getStore().getNama()) : "-" %></b>
                                            &bull; Total <b class="text-[#E74C3C]">Rp <%= FormatUtil.rupiahNumber(pes.getTotalHarga()) %></b>
                                        </p>
                                    </div>
                                </div>
                                <button type="button" onclick="pilihPesananUlasan(<%= pes.getId() %>)"
                                        class="px-4 py-2 rounded-xl font-bold cursor-pointer transition shrink-0 inline-flex items-center justify-center gap-1.5 <%= isChosen ? "bg-[#E74C3C] text-white shadow-sm" : "bg-amber-500 hover:bg-amber-600 text-white" %>">
                                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5">
                                        <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                    </svg>
                                    <span><%= isChosen ? "Sedang Dipilih" : "Beri Ulasan" %></span>
                                </button>
                            </div>
                        <% } %>
                    </div>
                <% } else { %>
                    <div class="p-5 bg-[#F5F5F5] rounded-xl border border-dashed border-gray-300 text-xs text-gray-600 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                        <div>
                            <p class="font-bold text-[#2C3E50]">Tidak ada pesanan selesai yang menunggu ulasan.</p>
                            <p class="mt-0.5 text-gray-500">Selesaikan pengambilan barang pada halaman Reservasi Barang agar tombol <b>Beri Ulasan</b> aktif untuk transaksi Anda.</p>
                        </div>
                        <a href="<%= ctx %>/konsumen/reservasi" class="px-4 py-2 rounded-xl bg-[#2C3E50] hover:bg-slate-700 text-white font-bold shrink-0 text-center transition">
                            Ke Reservasi Barang
                        </a>
                    </div>
                <% } %>
            </div>

            <!-- Kartu 2: Daftar Ulasan Pembeli Terverifikasi -->
            <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-4 text-xs">
                <div class="flex items-center justify-between">
                    <div>
                        <h3 class="text-base font-extrabold text-[#2C3E50]">Ulasan &amp; Rating Komunitas</h3>
                        <p class="text-gray-500 mt-0.5">Seluruh ulasan di bawah berasal dari transaksi reservasi yang benar-benar selesai diambil.</p>
                    </div>
                    <span class="px-2.5 py-1 rounded-full bg-slate-100 text-[#2C3E50] font-bold">
                        <%= reviews != null ? reviews.size() : 0 %> Ulasan
                    </span>
                </div>

                <% if (reviews != null && !reviews.isEmpty()) {
                       for (Ulasan rev : reviews) { %>
                    <div class="p-4 bg-[#F5F5F5] rounded-2xl border border-gray-200/80 space-y-3">
                        <!-- Header Pembeli Terverifikasi -->
                        <div class="flex flex-wrap justify-between items-center gap-2">
                            <div class="flex flex-wrap items-center gap-2">
                                <span class="font-extrabold text-sm text-[#2C3E50]"><%= rev.getUser() != null ? FormatUtil.esc(rev.getUser().getNama()) : "Konsumen" %></span>
                                <span class="inline-flex items-center gap-1 px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-700 font-bold text-[10px]">
                                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" class="w-3 h-3">
                                        <path fill-rule="evenodd" d="M10 18a8 8 0 1 0 0-16 8 8 0 0 0 0 16Zm3.857-9.809a.75.75 0 0 0-1.214-.882l-3.483 4.79-1.88-1.88a.75.75 0 1 0-1.06 1.061l2.5 2.5a.75.75 0 0 0 1.137-.089l4-5.5Z" clip-rule="evenodd" />
                                    </svg>
                                    <span>Pembeli Terverifikasi<% if (rev.getReservasi() != null && rev.getReservasi().getKodeReservasi() != null) { %> (<%= FormatUtil.esc(rev.getReservasi().getKodeReservasi()) %>)<% } %></span>
                                </span>
                            </div>
                            <span class="text-[11px] text-gray-400 font-medium"><%= rev.getWaktuRelatif() %></span>
                        </div>

                        <!-- Dua Kotak Terpisah: Rating Toko & Rating Produk (Opsional) -->
                        <div class="grid grid-cols-1 md:grid-cols-2 gap-3">
                            <!-- Kotak Rating Toko -->
                            <div class="p-3.5 bg-white rounded-xl border border-slate-200 space-y-1.5">
                                <div class="flex items-center justify-between gap-2">
                                    <span class="text-[10px] font-extrabold uppercase tracking-wider text-[#2C3E50]">Rating Toko</span>
                                    <div class="flex items-center gap-0.5 text-amber-500">
                                        <% for (int i = 1; i <= 5; i++) { %>
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="<%= i <= rev.getRatingToko() ? "currentColor" : "none" %>" stroke="currentColor" stroke-width="1.8" class="w-3.5 h-3.5">
                                                <path stroke-linecap="round" stroke-linejoin="round" d="M11.48 3.499a.562.562 0 0 1 1.04 0l2.125 5.111a.563.563 0 0 0 .475.345l5.518.442c.499.04.701.663.321.988l-4.204 3.602a.563.563 0 0 0-.182.557l1.285 5.385a.562.562 0 0 1-.84.61l-4.725-2.885a.562.562 0 0 0-.586 0L6.982 20.54a.562.562 0 0 1-.84-.61l1.285-5.386a.562.562 0 0 0-.182-.557l-4.204-3.602a.562.562 0 0 1 .321-.988l5.518-.442a.563.563 0 0 0 .475-.345L11.48 3.5Z" />
                                            </svg>
                                        <% } %>
                                        <span class="ml-1 font-extrabold text-[#2C3E50]"><%= rev.getRatingToko() %>.0</span>
                                    </div>
                                </div>
                                <p class="font-extrabold text-[#E74C3C]"><%= rev.getStore() != null ? FormatUtil.esc(rev.getStore().getNama()) : "-" %></p>
                                <span class="inline-block px-2 py-0.5 rounded text-[10px] font-semibold <%= rev.isAkuratSesuai() ? "bg-emerald-100 text-emerald-700" : "bg-amber-100 text-amber-800" %>">
                                    <%= FormatUtil.esc(rev.getStatusAkurasi()) %>
                                </span>
                                <p class="text-gray-600 leading-relaxed">"<%= FormatUtil.esc(rev.getKomentar()) %>"</p>
                            </div>

                            <!-- Kotak Rating Produk (Opsional) -->
                            <div class="p-3.5 bg-white rounded-xl border <%= rev.hasRatingProduk() ? "border-amber-200/80" : "border-slate-200" %> space-y-1.5">
                                <div class="flex items-center justify-between gap-2">
                                    <span class="text-[10px] font-extrabold uppercase tracking-wider <%= rev.hasRatingProduk() ? "text-amber-700" : "text-slate-400" %>">Rating Produk</span>
                                    <% if (rev.hasRatingProduk()) { %>
                                        <div class="flex items-center gap-0.5 text-amber-500">
                                            <% for (int i = 1; i <= 5; i++) { %>
                                                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="<%= i <= rev.getRatingProduk() ? "currentColor" : "none" %>" stroke="currentColor" stroke-width="1.8" class="w-3.5 h-3.5">
                                                    <path stroke-linecap="round" stroke-linejoin="round" d="M11.48 3.499a.562.562 0 0 1 1.04 0l2.125 5.111a.563.563 0 0 0 .475.345l5.518.442c.499.04.701.663.321.988l-4.204 3.602a.563.563 0 0 0-.182.557l1.285 5.385a.562.562 0 0 1-.84.61l-4.725-2.885a.562.562 0 0 0-.586 0L6.982 20.54a.562.562 0 0 1-.84-.61l1.285-5.386a.562.562 0 0 0-.182-.557l-4.204-3.602a.562.562 0 0 1 .321-.988l5.518-.442a.563.563 0 0 0 .475-.345L11.48 3.5Z" />
                                                </svg>
                                            <% } %>
                                            <span class="ml-1 font-extrabold text-[#2C3E50]"><%= rev.getRatingProduk() %>.0</span>
                                        </div>
                                    <% } else { %>
                                        <span class="px-2 py-0.5 rounded bg-slate-100 text-slate-500 font-semibold text-[10px]">Tidak Diisi (Opsional)</span>
                                    <% } %>
                                </div>
                                <p class="font-extrabold text-[#2C3E50]">
                                    <%= rev.getProduct() != null ? FormatUtil.esc(rev.getProduct().getNama()) : "Produk Terbeli" %>
                                    <% if (rev.getReservasi() != null && rev.getReservasi().getJumlah() > 0) { %>
                                        <span class="font-normal text-gray-400">(x<%= rev.getReservasi().getJumlah() %>)</span>
                                    <% } %>
                                </p>
                                <% if (rev.hasKomentarProduk()) { %>
                                    <p class="text-gray-600 leading-relaxed">"<%= FormatUtil.esc(rev.getKomentarProduk()) %>"</p>
                                <% } else if (rev.hasRatingProduk()) { %>
                                    <p class="text-gray-400 italic">Pembeli memberi rating produk tanpa komentar tambahan.</p>
                                <% } else { %>
                                    <p class="text-gray-400 italic">Pembeli hanya memberikan ulasan untuk toko.</p>
                                <% } %>
                            </div>
                        </div>

                        <% if (rev.getBalasanMerchant() != null && !rev.getBalasanMerchant().isEmpty()) { %>
                            <div class="p-3 bg-white rounded-xl border-l-4 border-[#2C3E50]">
                                <p class="font-bold text-[11px] text-[#2C3E50]">Tanggapan <%= rev.getStore() != null ? FormatUtil.esc(rev.getStore().getNama()) : "Merchant" %>:</p>
                                <p class="text-gray-600 mt-0.5"><%= FormatUtil.esc(rev.getBalasanMerchant()) %></p>
                            </div>
                        <% } %>
                    </div>
                <%     }
                   } else { %>
                    <p class="text-gray-500 text-center py-6">Belum ada ulasan pembeli terverifikasi.</p>
                <% } %>
            </div>
        </div>

        <!-- ================= KOLOM KANAN (5 COL): FORM RATING TOKO (WAJIB) & RATING PRODUK (OPSIONAL) ================= -->
        <div id="panelFormUlasan" class="lg:col-span-5">
            <div class="bg-white p-6 rounded-2xl border border-gray-200 lg:sticky lg:top-20 space-y-4">
                <div>
                    <h3 class="text-base font-extrabold text-[#2C3E50]">Form Rating Toko &amp; Rating Produk</h3>
                    <p class="text-xs text-gray-500 mt-0.5">Isi rating pelayanan warung. Bagian <b>Rating Produk bersifat opsional</b> — bebas diisi atau dilewati.</p>
                </div>

                <% if (hasPendingReviews) { %>
                    <form action="<%= ctx %>/konsumen/ulasan/store" method="POST" class="space-y-4 text-xs">
                        <!-- Pilih Transaksi Selesai Milik Sendiri -->
                        <div>
                            <label class="block font-bold text-[#2C3E50] mb-1">Pilih Transaksi Reservasi Selesai</label>
                            <select id="resSelect" name="reservation_id" required onchange="syncSelectedOrderPreview()"
                                    class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl font-semibold text-[#2C3E50] focus:border-[#E74C3C] focus:outline-none">
                                <% for (Reservasi pes : pesananBelumDiulas) {
                                       String namaProd = pes.getProduct() != null ? pes.getProduct().getNama() : "Produk";
                                       String namaStore = pes.getStore() != null ? pes.getStore().getNama() : "Warung";
                                %>
                                    <option value="<%= pes.getId() %>"
                                            data-kode="<%= FormatUtil.esc(pes.getKodeReservasi()) %>"
                                            data-produk="<%= FormatUtil.esc(namaProd) %>"
                                            data-toko="<%= FormatUtil.esc(namaStore) %>"
                                            data-qty="<%= pes.getJumlah() %>"
                                            data-total="Rp <%= FormatUtil.rupiahNumber(pes.getTotalHarga()) %>"
                                            <%= selectedReservationId == pes.getId() ? "selected" : "" %>>
                                        [<%= FormatUtil.esc(pes.getKodeReservasi()) %>] <%= FormatUtil.esc(namaProd) %> (x<%= pes.getJumlah() %>) — <%= FormatUtil.esc(namaStore) %>
                                    </option>
                                <% } %>
                            </select>

                            <!-- Banner Info Terkunci (Anti Rating Sembarangan) -->
                            <div id="orderLockPreview" class="mt-2.5 p-3 rounded-xl bg-slate-50 border border-slate-200 space-y-1">
                                <div class="flex items-center justify-between">
                                    <span id="prevKode" class="font-mono font-bold text-[10px] px-2 py-0.5 rounded bg-[#2C3E50] text-white"></span>
                                    <span class="text-[10px] font-bold text-emerald-700">Transaksi Selesai Terverifikasi</span>
                                </div>
                                <p class="font-extrabold text-[#2C3E50]">Produk: <span id="prevProduk"></span> (<span id="prevQty"></span>)</p>
                                <p class="text-gray-500">Warung: <b id="prevToko" class="text-[#E74C3C]"></b> &bull; <span id="prevTotal"></span></p>
                            </div>
                        </div>

                        <!-- BAGIAN 1: RATING & ULASAN TOKO (WAJIB) -->
                        <div class="p-4 rounded-2xl bg-slate-50 border border-slate-200 space-y-3">
                            <div class="flex items-center justify-between gap-2">
                                <span class="font-extrabold text-[#2C3E50] text-xs uppercase tracking-wider">1. Rating Pelayanan Toko</span>
                                <span id="labelRatingToko" class="px-2 py-0.5 rounded-full bg-[#2C3E50] text-white font-bold text-[11px]">5.0 - Sangat Memuaskan</span>
                            </div>

                            <input type="hidden" name="rating_toko" id="inputRatingToko" value="5">
                            <div class="flex items-center gap-1.5" id="starsToko" role="radiogroup" aria-label="Rating Toko">
                                <% for (int s = 1; s <= 5; s++) { %>
                                    <button type="button" data-star="<%= s %>" onclick="setStarRating('toko', <%= s %>)"
                                            class="p-1 text-amber-500 hover:scale-110 transition cursor-pointer" title="<%= s %> Bintang untuk Toko">
                                        <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" stroke="currentColor" stroke-width="1.5" class="w-7 h-7">
                                            <path stroke-linecap="round" stroke-linejoin="round" d="M11.48 3.499a.562.562 0 0 1 1.04 0l2.125 5.111a.563.563 0 0 0 .475.345l5.518.442c.499.04.701.663.321.988l-4.204 3.602a.563.563 0 0 0-.182.557l1.285 5.385a.562.562 0 0 1-.84.61l-4.725-2.885a.562.562 0 0 0-.586 0L6.982 20.54a.562.562 0 0 1-.84-.61l1.285-5.386a.562.562 0 0 0-.182-.557l-4.204-3.602a.562.562 0 0 1 .321-.988l5.518-.442a.563.563 0 0 0 .475-.345L11.48 3.5Z" />
                                        </svg>
                                    </button>
                                <% } %>
                            </div>

                            <div>
                                <label class="block font-bold text-[#2C3E50] mb-1">Kesesuaian Stok &amp; Harga di Warung</label>
                                <select name="status_akurasi" required class="w-full p-2.5 bg-white border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                                    <option value="Stok & Harga Akurat Sesuai Aplikasi">Stok &amp; Harga Akurat Sesuai Aplikasi</option>
                                    <option value="Laporan: Harga di Kasir Berbeda dengan Aplikasi">Laporan: Harga di Kasir Berbeda dengan Aplikasi</option>
                                    <option value="Laporan: Stok di Warung Kurang Sesuai dengan Aplikasi">Laporan: Stok di Warung Kurang Sesuai dengan Aplikasi</option>
                                </select>
                            </div>

                            <div>
                                <label class="block font-bold text-[#2C3E50] mb-1">Ulasan Pelayanan Toko</label>
                                <textarea name="komentar" rows="3" required
                                          placeholder="Bagaimana keramahan penjual, kecepatan penyiapan pesanan, dan akurasi harga di kasir?"
                                          class="w-full p-2.5 bg-white border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none"></textarea>
                            </div>
                        </div>

                        <!-- BAGIAN 2: RATING & ULASAN PRODUK (OPSIONAL / BEBAS DIISI ATAU TIDAK) -->
                        <div class="p-4 rounded-2xl bg-amber-50/40 border border-dashed border-amber-300 space-y-3">
                            <div class="flex flex-wrap items-center justify-between gap-2">
                                <div class="flex items-center gap-1.5">
                                    <span class="font-extrabold text-[#2C3E50] text-xs uppercase tracking-wider">2. Rating Produk</span>
                                    <span class="px-2 py-0.5 rounded-full bg-slate-200 text-slate-600 font-bold text-[10px]">Opsional</span>
                                </div>
                                <span id="labelRatingProduk" class="px-2 py-0.5 rounded-full bg-slate-100 text-slate-500 font-bold text-[11px]">Tidak Diisi (Opsional)</span>
                            </div>

                            <input type="hidden" name="rating_produk" id="inputRatingProduk" value="">
                            <div class="flex items-center justify-between gap-2">
                                <div class="flex items-center gap-1.5" id="starsProduk" role="radiogroup" aria-label="Rating Produk (Opsional)">
                                    <% for (int s = 1; s <= 5; s++) { %>
                                        <button type="button" data-star="<%= s %>" onclick="setStarRating('produk', <%= s %>)"
                                                class="p-1 text-slate-300 hover:scale-110 transition cursor-pointer" title="Pilih <%= s %> Bintang untuk Produk (klik lagi untuk batal)">
                                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.5" class="w-7 h-7">
                                                <path stroke-linecap="round" stroke-linejoin="round" d="M11.48 3.499a.562.562 0 0 1 1.04 0l2.125 5.111a.563.563 0 0 0 .475.345l5.518.442c.499.04.701.663.321.988l-4.204 3.602a.563.563 0 0 0-.182.557l1.285 5.385a.562.562 0 0 1-.84.61l-4.725-2.885a.562.562 0 0 0-.586 0L6.982 20.54a.562.562 0 0 1-.84-.61l1.285-5.386a.562.562 0 0 0-.182-.557l-4.204-3.602a.562.562 0 0 1 .321-.988l5.518-.442a.563.563 0 0 0 .475-.345L11.48 3.5Z" />
                                            </svg>
                                        </button>
                                    <% } %>
                                </div>
                                <button type="button" id="btnResetRatingProduk" onclick="clearProductRating()"
                                        class="hidden px-2.5 py-1 rounded-lg bg-white border border-gray-300 hover:bg-gray-100 text-gray-600 font-bold text-[11px] cursor-pointer transition">
                                    Kosongkan
                                </button>
                            </div>

                            <div>
                                <label class="block font-bold text-[#2C3E50] mb-1">Ulasan Produk <span class="font-normal text-gray-400">(Opsional)</span></label>
                                <textarea name="komentar_produk" rows="2"
                                          placeholder="Bebas diisi atau dikosongkan — ceritakan kondisi barang, kemasan, atau kualitas produk jika ingin menilai..."
                                          class="w-full p-2.5 bg-white border border-amber-200 rounded-xl focus:border-[#E74C3C] focus:outline-none"></textarea>
                            </div>
                        </div>

                        <button type="submit" class="w-full py-3 bg-[#E74C3C] hover:bg-red-700 text-white font-bold rounded-xl cursor-pointer transition shadow-sm">
                            Kirim Ulasan Pembeli Terverifikasi
                        </button>
                    </form>
                <% } else { %>
                    <!-- Status Terkunci: Belum Ada Transaksi Selesai yang Bisa Diulas -->
                    <div class="p-6 rounded-2xl bg-slate-50 border-2 border-dashed border-slate-300 text-center space-y-3 text-xs">
                        <div class="w-12 h-12 rounded-2xl bg-slate-200 text-[#2C3E50] flex items-center justify-center mx-auto">
                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-6 h-6">
                                <path stroke-linecap="round" stroke-linejoin="round" d="M16.5 10.5V6.75a4.5 4.5 0 1 0-9 0v3.75m-.75 11.25h10.5a2.25 2.25 0 0 0 2.25-2.25v-6.75a2.25 2.25 0 0 0-2.25-2.25H6.75a2.25 2.25 0 0 0-2.25 2.25v6.75a2.25 2.25 0 0 0 2.25 2.25Z" />
                            </svg>
                        </div>
                        <h4 class="font-extrabold text-sm text-[#2C3E50]">Form Ulasan Terkunci</h4>
                        <p class="text-gray-500 leading-relaxed">
                            Untuk menjaga objektivitas dan mencegah rating sembarangan, Anda hanya bisa memberi ulasan toko dan rating produk pada barang yang benar-benar telah Anda reservasi dan selesaikan pengambilannya.
                        </p>
                        <div class="flex flex-col sm:flex-row gap-2 pt-1">
                            <a href="<%= ctx %>/konsumen/reservasi" class="flex-1 py-2.5 px-3 rounded-xl bg-[#2C3E50] hover:bg-slate-700 text-white font-bold transition">
                                Cek Tiket Reservasi
                            </a>
                            <a href="<%= ctx %>/konsumen/showcase" class="flex-1 py-2.5 px-3 rounded-xl bg-[#E74C3C] hover:bg-red-700 text-white font-bold transition">
                                Belanja di Showcase
                            </a>
                        </div>
                    </div>
                <% } %>
            </div>
        </div>

    </div>

</section>

<script>
const RATING_LABELS_PRODUK = {
    1: "1.0 - Sangat Buruk",
    2: "2.0 - Kurang Baik",
    3: "3.0 - Cukup",
    4: "4.0 - Baik",
    5: "5.0 - Sangat Baik"
};
const RATING_LABELS_TOKO = {
    1: "1.0 - Mengecewakan",
    2: "2.0 - Kurang Akurat",
    3: "3.0 - Cukup",
    4: "4.0 - Baik",
    5: "5.0 - Sangat Memuaskan"
};

function clearProductRating() {
    const inputEl = document.getElementById("inputRatingProduk");
    const labelEl = document.getElementById("labelRatingProduk");
    const container = document.getElementById("starsProduk");
    const resetBtn = document.getElementById("btnResetRatingProduk");
    if (inputEl) inputEl.value = "";
    if (labelEl) {
        labelEl.textContent = "Tidak Diisi (Opsional)";
        labelEl.className = "px-2 py-0.5 rounded-full bg-slate-100 text-slate-500 font-bold text-[11px]";
    }
    if (resetBtn) resetBtn.classList.add("hidden");
    if (container) {
        container.querySelectorAll("button[data-star]").forEach((btn) => {
            btn.classList.remove("text-amber-500");
            btn.classList.add("text-slate-300");
            const svg = btn.querySelector("svg");
            if (svg) svg.setAttribute("fill", "none");
        });
    }
}

function setStarRating(target, val) {
    const isProduk = target === "produk";
    const inputEl = document.getElementById(isProduk ? "inputRatingProduk" : "inputRatingToko");
    const labelEl = document.getElementById(isProduk ? "labelRatingProduk" : "labelRatingToko");
    const container = document.getElementById(isProduk ? "starsProduk" : "starsToko");
    if (!inputEl || !container) return;

    // Untuk rating produk (opsional): klik ulang bintang yang sama akan mengosongkannya kembali
    if (isProduk && inputEl.value === String(val)) {
        clearProductRating();
        return;
    }

    inputEl.value = String(val);
    if (labelEl) {
        labelEl.textContent = isProduk ? RATING_LABELS_PRODUK[val] : RATING_LABELS_TOKO[val];
        if (isProduk) {
            labelEl.className = "px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 font-bold text-[11px]";
        }
    }
    if (isProduk) {
        const resetBtn = document.getElementById("btnResetRatingProduk");
        if (resetBtn) resetBtn.classList.remove("hidden");
    }

    container.querySelectorAll("button[data-star]").forEach((btn) => {
        const starNum = parseInt(btn.dataset.star, 10);
        const svg = btn.querySelector("svg");
        if (starNum <= val) {
            btn.classList.add("text-amber-500");
            btn.classList.remove("text-slate-300");
            if (svg) svg.setAttribute("fill", "currentColor");
        } else {
            btn.classList.remove("text-amber-500");
            btn.classList.add("text-slate-300");
            if (svg) svg.setAttribute("fill", "none");
        }
    });
}

function syncSelectedOrderPreview() {
    const sel = document.getElementById("resSelect");
    if (!sel || sel.selectedIndex < 0) return;
    const opt = sel.options[sel.selectedIndex];
    const kodeEl = document.getElementById("prevKode");
    const prodEl = document.getElementById("prevProduk");
    const qtyEl = document.getElementById("prevQty");
    const tokoEl = document.getElementById("prevToko");
    const totalEl = document.getElementById("prevTotal");
    if (kodeEl) kodeEl.textContent = opt.dataset.kode || "-";
    if (prodEl) prodEl.textContent = opt.dataset.produk || "-";
    if (qtyEl) qtyEl.textContent = "x" + (opt.dataset.qty || "1");
    if (tokoEl) tokoEl.textContent = opt.dataset.toko || "-";
    if (totalEl) totalEl.textContent = opt.dataset.total || "";
}

function pilihPesananUlasan(resId) {
    const sel = document.getElementById("resSelect");
    if (sel) {
        sel.value = String(resId);
        syncSelectedOrderPreview();
    }
    const panel = document.getElementById("panelFormUlasan");
    if (panel) {
        panel.scrollIntoView({ behavior: "smooth", block: "start" });
    }
}

document.addEventListener("DOMContentLoaded", function () {
    syncSelectedOrderPreview();
    setStarRating("toko", 5);
    clearProductRating();
});
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
