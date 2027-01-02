<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Store" %>
<%@ page import="model.Ulasan" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Review Ulasan Konsumen & Rating Produk");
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
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Khusus Merchant -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
            <span class="px-2.5 py-1 rounded-full bg-[#fdecea] text-[#E74C3C] text-[11px] font-bold uppercase tracking-wider">
                Mode Review Merchant
            </span>
            <h2 class="text-2xl font-extrabold text-[#2C3E50] mt-2">Ulasan Pembeli Terverifikasi — <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %></h2>
            <p class="text-sm text-gray-500">
                Pantau penilaian terpisah untuk <b>Rating Toko</b> dan <b>Rating Produk</b> yang masuk dari konsumen setelah menyelesaikan transaksi reservasi.
            </p>
        </div>
        <div class="flex flex-wrap items-center gap-2.5 shrink-0">
            <div class="bg-[#2C3E50] text-white px-4 py-3 rounded-xl text-center min-w-[110px]">
                <p class="text-[10px] uppercase text-gray-300 font-bold">Rating Toko</p>
                <div class="flex items-center justify-center gap-1 mt-0.5">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-4 h-4 text-amber-400">
                        <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                    </svg>
                    <span class="text-lg font-extrabold text-amber-400"><%= avgRatingToko > 0 ? String.format(Locale.US, "%.1f", avgRatingToko) : "-" %></span>
                </div>
            </div>
            <div class="bg-amber-50 border border-amber-200 px-4 py-3 rounded-xl text-center min-w-[110px]">
                <p class="text-[10px] uppercase text-amber-700 font-bold">Rating Produk</p>
                <div class="flex items-center justify-center gap-1 mt-0.5">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-4 h-4 text-amber-500">
                        <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                    </svg>
                    <span class="text-lg font-extrabold text-amber-700"><%= avgRatingProduk > 0 ? String.format(Locale.US, "%.1f", avgRatingProduk) : "-" %></span>
                </div>
            </div>
            <div class="bg-white border border-gray-200 px-4 py-3 rounded-xl text-center min-w-[100px]">
                <p class="text-[10px] uppercase text-gray-400 font-bold">Laporan Stok</p>
                <p class="text-lg font-extrabold text-[#E74C3C]"><%= laporanTidakAkurat %></p>
            </div>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6">

        <!-- Kolom Kiri (7 Col): Daftar Ulasan Konsumen Terhadap Toko Ini -->
        <div class="lg:col-span-7 bg-white p-6 rounded-2xl border border-gray-200 space-y-4">
            <div>
                <h3 class="text-base font-extrabold text-[#2C3E50]">Ulasan Konsumen Masuk ke <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %> (<%= reviews != null ? reviews.size() : 0 %>)</h3>
                <p class="text-xs text-gray-500 mt-0.5">Hanya pembeli dengan transaksi reservasi selesai yang dapat mengirim ulasan produk &amp; toko.</p>
            </div>

            <% if (reviews != null && !reviews.isEmpty()) {
                   for (Ulasan rev : reviews) {
                       boolean sudahDibalas = rev.getBalasanMerchant() != null && !rev.getBalasanMerchant().isEmpty();
            %>
                <div class="p-4 bg-[#F5F5F5] rounded-2xl border border-gray-200/80 space-y-3 text-xs">
                    <div class="flex flex-wrap justify-between items-center gap-2">
                        <div class="flex flex-wrap items-center gap-2">
                            <span class="font-extrabold text-sm text-[#2C3E50]"><%= rev.getUser() != null ? FormatUtil.esc(rev.getUser().getNama()) : "Konsumen" %></span>
                            <span class="px-2 py-0.5 rounded-full bg-emerald-100 text-emerald-700 font-bold text-[10px]">
                                Pembeli Terverifikasi<% if (rev.getReservasi() != null && rev.getReservasi().getKodeReservasi() != null) { %> &bull; <%= FormatUtil.esc(rev.getReservasi().getKodeReservasi()) %><% } %>
                            </span>
                        </div>
                        <span class="text-gray-400"><%= rev.getWaktuRelatif() %></span>
                    </div>

                    <!-- Pemisahan Rating Toko & Rating Produk (Opsional) -->
                    <div class="grid grid-cols-1 md:grid-cols-2 gap-2.5">
                        <div class="p-3 bg-white rounded-xl border border-gray-200 space-y-1">
                            <div class="flex items-center justify-between">
                                <span class="text-[10px] font-extrabold uppercase text-[#2C3E50]">Rating Toko</span>
                                <span class="font-extrabold text-[#2C3E50]">&#9733; <%= rev.getRatingToko() %>.0 / 5.0</span>
                            </div>
                            <span class="inline-block px-2 py-0.5 rounded font-bold text-[10px] <%= rev.isAkuratSesuai() ? "bg-emerald-100 text-emerald-700" : "bg-red-100 text-[#E74C3C]" %>">
                                <%= FormatUtil.esc(rev.getStatusAkurasi()) %>
                            </span>
                            <p class="text-gray-600 leading-relaxed">"<%= FormatUtil.esc(rev.getKomentar()) %>"</p>
                        </div>

                        <div class="p-3 bg-white rounded-xl border <%= rev.hasRatingProduk() ? "border-amber-200/80" : "border-gray-200" %> space-y-1">
                            <div class="flex items-center justify-between">
                                <span class="text-[10px] font-extrabold uppercase <%= rev.hasRatingProduk() ? "text-amber-700" : "text-slate-400" %>">Rating Produk</span>
                                <% if (rev.hasRatingProduk()) { %>
                                    <span class="font-extrabold text-amber-600">&#9733; <%= rev.getRatingProduk() %>.0 / 5.0</span>
                                <% } else { %>
                                    <span class="text-[10px] font-semibold text-slate-400">Tidak Diisi (Opsional)</span>
                                <% } %>
                            </div>
                            <p class="font-bold text-[#2C3E50]">
                                <%= rev.getProduct() != null ? FormatUtil.esc(rev.getProduct().getNama()) : "Produk Terbeli" %>
                                <% if (rev.getReservasi() != null && rev.getReservasi().getJumlah() > 0) { %>
                                    <span class="text-gray-400 font-normal">(x<%= rev.getReservasi().getJumlah() %>)</span>
                                <% } %>
                            </p>
                            <% if (rev.hasKomentarProduk()) { %>
                                <p class="text-gray-600 leading-relaxed">"<%= FormatUtil.esc(rev.getKomentarProduk()) %>"</p>
                            <% } else if (rev.hasRatingProduk()) { %>
                                <p class="text-gray-400 italic">Tanpa komentar tambahan untuk produk.</p>
                            <% } else { %>
                                <p class="text-gray-400 italic">Konsumen tidak mengisi rating produk.</p>
                            <% } %>
                        </div>
                    </div>

                    <% if (sudahDibalas) { %>
                        <div class="p-3 bg-emerald-50 border border-emerald-200 rounded-xl space-y-1">
                            <p class="font-bold text-emerald-900">Hasil Review / Tanggapan Toko Anda:</p>
                            <p class="text-emerald-800"><%= FormatUtil.esc(rev.getBalasanMerchant()) %></p>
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
                        <button type="submit" class="px-4 py-2.5 bg-[#2C3E50] hover:bg-slate-700 text-white font-bold rounded-xl cursor-pointer transition shrink-0">
                            <%= sudahDibalas ? "Perbarui Tanggapan" : "Kirim Tanggapan" %>
                        </button>
                    </form>
                </div>
            <%     }
               } else { %>
                <div class="p-8 text-center bg-[#F5F5F5] rounded-xl text-xs text-gray-500">
                    Belum ada ulasan dari konsumen untuk <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %>.
                </div>
            <% } %>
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

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
