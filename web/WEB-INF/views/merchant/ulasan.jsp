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
    Double avgObj = (Double) request.getAttribute("avgRating");
    double avgRating = avgObj != null ? avgObj : 0.0;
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
            <h2 class="text-2xl font-extrabold text-[#2C3E50] mt-2">Review Ulasan Konsumen — <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %></h2>
            <p class="text-sm text-gray-500">
                Pantau dan tinjau ulasan pelayanan serta laporan akurasi stok yang diberikan konsumen terhadap toko Anda.
            </p>
        </div>
        <div class="flex items-center gap-3 shrink-0">
            <div class="bg-[#2C3E50] text-white px-4 py-3 rounded-xl text-center">
                <p class="text-[10px] uppercase text-gray-300 font-bold">Rating Toko</p>
                <div class="flex items-center justify-center gap-1 mt-0.5">
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-4 h-4 text-amber-400">
                        <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                    </svg>
                    <span class="text-lg font-extrabold text-amber-400"><%= String.format(Locale.US, "%.1f", avgRating) %></span>
                </div>
            </div>
            <div class="bg-white border border-gray-200 px-4 py-3 rounded-xl text-center">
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
                <p class="text-xs text-gray-500 mt-0.5">Merchant hanya dapat me-review dan menanggapi ulasan konsumen untuk tokonya sendiri.</p>
            </div>

            <% if (reviews != null && !reviews.isEmpty()) {
                   for (Ulasan rev : reviews) {
                       boolean sudahDibalas = rev.getBalasanMerchant() != null && !rev.getBalasanMerchant().isEmpty();
            %>
                <div class="p-4 bg-[#F5F5F5] rounded-2xl border border-gray-200/80 space-y-3 text-xs">
                    <div class="flex flex-wrap justify-between items-center gap-2">
                        <div>
                            <span class="font-extrabold text-sm text-[#2C3E50]"><%= rev.getUser() != null ? FormatUtil.esc(rev.getUser().getNama()) : "Konsumen" %></span>
                            <span class="text-gray-400 ml-1">&bull; <%= rev.getWaktuRelatif() %></span>
                        </div>
                        <div class="flex items-center gap-1 text-amber-500 font-bold">
                            <% for (int i = 1; i <= 5; i++) { %>
                                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="<%= i <= rev.getRating() ? "currentColor" : "none" %>" stroke="currentColor" stroke-width="1.8" class="w-3.5 h-3.5">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="M11.48 3.499a.562.562 0 0 1 1.04 0l2.125 5.111a.563.563 0 0 0 .475.345l5.518.442c.499.04.701.663.321.988l-4.204 3.602a.563.563 0 0 0-.182.557l1.285 5.385a.562.562 0 0 1-.84.61l-4.725-2.885a.562.562 0 0 0-.586 0L6.982 20.54a.562.562 0 0 1-.84-.61l1.285-5.386a.562.562 0 0 0-.182-.557l-4.204-3.602a.562.562 0 0 1 .321-.988l5.518-.442a.563.563 0 0 0 .475-.345L11.48 3.5Z" />
                                </svg>
                            <% } %>
                            <span class="ml-1 text-[#2C3E50]">(<%= rev.getRating() %>.0)</span>
                        </div>
                    </div>

                    <div>
                        <span class="inline-block px-2.5 py-0.5 rounded font-bold text-[11px] <%= rev.isAkuratSesuai() ? "bg-emerald-100 text-emerald-700" : "bg-red-100 text-[#E74C3C]" %>">
                            <%= FormatUtil.esc(rev.getStatusAkurasi()) %>
                        </span>
                    </div>

                    <p class="text-gray-700 leading-relaxed bg-white p-3 rounded-xl border border-gray-200">
                        "<%= FormatUtil.esc(rev.getKomentar()) %>"
                    </p>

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

        <!-- Kolom Kanan (5 Col): Rekap Voting Ketersediaan Produk Toko Ini -->
        <div class="lg:col-span-5 bg-white p-6 rounded-2xl border border-gray-200 space-y-4 h-fit">
            <div>
                <h3 class="text-base font-extrabold text-[#2C3E50]">Hasil Voting Stok Produk Anda</h3>
                <p class="text-xs text-gray-500 mt-0.5">Rekap penilaian konsumen terhadap akurasi stok barang di <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %>.</p>
            </div>

            <div class="space-y-2.5 text-xs">
                <% if (products != null && !products.isEmpty()) {
                       for (Produk prod : products) { %>
                    <div class="p-3.5 bg-[#F5F5F5] rounded-xl flex items-center justify-between gap-3">
                        <div>
                            <p class="font-bold text-[#2C3E50]"><%= FormatUtil.esc(prod.getNama()) %></p>
                            <p class="text-gray-500">Stok sistem saat ini: <b><%= prod.getStok() %></b></p>
                        </div>
                        <div class="flex items-center gap-1.5 shrink-0">
                            <span class="px-2.5 py-1 rounded-lg bg-emerald-100 text-emerald-700 font-bold">
                                Sesuai (<%= prod.getVoteSesuai() %>)
                            </span>
                            <span class="px-2.5 py-1 rounded-lg <%= prod.getVoteKosong() > 0 ? "bg-red-100 text-[#E74C3C]" : "bg-gray-200 text-gray-600" %> font-bold">
                                Kosong (<%= prod.getVoteKosong() %>)
                            </span>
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
