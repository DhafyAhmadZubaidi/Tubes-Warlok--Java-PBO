<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Store" %>
<%@ page import="model.Ulasan" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Ulasan Komunitas & Voting Stok");
    String ctx = request.getContextPath();
    List<Store> stores = (List<Store>) request.getAttribute("stores");
    List<Produk> productsForVote = (List<Produk>) request.getAttribute("productsForVote");
    List<Ulasan> reviews = (List<Ulasan>) request.getAttribute("reviews");
    Integer selectedStoreObj = (Integer) request.getAttribute("selectedStoreId");
    int selectedStoreId = selectedStoreObj != null ? selectedStoreObj : 0;
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Ulasan -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
        <div>
            <h2 class="text-2xl font-extrabold text-[#2C3E50]">Ulasan Toko, Voting Ketersediaan &amp; Laporan Stok</h2>
            <p class="text-sm text-gray-500">Pelaporan stok toko yang tidak akurat, voting ketersediaan barang oleh pengguna, serta ulasan dan rating pelayanan toko.</p>
        </div>
        <% if (selectedStoreId > 0) { %>
            <a href="<%= ctx %>/konsumen/ulasan" class="px-3.5 py-2 bg-[#F5F5F5] hover:bg-gray-200 rounded-xl text-xs font-bold text-[#2C3E50] shrink-0">
                Tampilkan Semua Toko
            </a>
        <% } %>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">

        <!-- Kolom Kiri: Voting Ketersediaan Barang & Daftar Ulasan -->
        <div class="space-y-6">
            <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-3">
                <h3 class="text-base font-extrabold text-[#2C3E50]">Voting Ketersediaan Barang oleh Pengguna</h3>
                <p class="text-xs text-gray-500">Apakah stok barang di warung sesuai dengan yang tertulis di aplikasi?</p>

                <% if (productsForVote != null) {
                       for (Produk prod : productsForVote) { %>
                    <div class="p-3.5 bg-[#F5F5F5] rounded-xl flex flex-wrap justify-between items-center gap-3 text-xs">
                        <div>
                            <p class="font-bold text-[#2C3E50]"><%= FormatUtil.esc(prod.getNama()) %> — <%= prod.getStore() != null ? FormatUtil.esc(prod.getStore().getNama()) : "-" %></p>
                            <p class="text-gray-500">
                                Tertulis:
                                <% if (prod.isAktif() && prod.getStok() > 0) { %>
                                    <span class="text-emerald-700 font-semibold">Tersedia (<%= prod.getStok() %> <%= FormatUtil.esc(prod.getSatuan()) %>)</span>
                                <% } else { %>
                                    <span class="text-red-600 font-semibold">Habis (0)</span>
                                <% } %>
                            </p>
                        </div>
                        <div class="flex gap-2">
                            <form action="<%= ctx %>/konsumen/ulasan/vote" method="POST">
                                <input type="hidden" name="product_id" value="<%= prod.getId() %>">
                                <input type="hidden" name="tipe" value="sesuai">
                                <button type="submit" class="px-3 py-1.5 bg-green-600 hover:bg-green-700 text-white font-bold rounded-lg cursor-pointer transition">
                                    Sesuai (<%= prod.getVoteSesuai() %>)
                                </button>
                            </form>
                            <form action="<%= ctx %>/konsumen/ulasan/vote" method="POST">
                                <input type="hidden" name="product_id" value="<%= prod.getId() %>">
                                <input type="hidden" name="tipe" value="kosong">
                                <button type="submit" class="px-3 py-1.5 bg-[#E74C3C] hover:bg-red-700 text-white font-bold rounded-lg cursor-pointer transition">
                                    Kosong (<%= prod.getVoteKosong() %>)
                                </button>
                            </form>
                        </div>
                    </div>
                <%     }
                   } %>
            </div>

            <!-- Daftar Ulasan Komunitas -->
            <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-3 text-xs">
                <h3 class="text-base font-extrabold text-[#2C3E50]">Ulasan &amp; Rating Pelayanan Toko</h3>

                <% if (reviews != null && !reviews.isEmpty()) {
                       for (Ulasan rev : reviews) { %>
                    <div class="p-4 bg-[#F5F5F5] rounded-xl space-y-2">
                        <div class="flex flex-wrap justify-between items-center gap-2 font-bold">
                            <span class="text-[#2C3E50]"><%= rev.getUser() != null ? FormatUtil.esc(rev.getUser().getNama()) : "Konsumen" %> — <span class="text-[#E74C3C]"><%= rev.getStore() != null ? FormatUtil.esc(rev.getStore().getNama()) : "-" %></span></span>
                            <div class="flex items-center gap-0.5 text-amber-500">
                                <% for (int i = 1; i <= 5; i++) { %>
                                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="<%= i <= rev.getRating() ? "currentColor" : "none" %>" stroke="currentColor" stroke-width="1.8" class="w-3.5 h-3.5">
                                        <path stroke-linecap="round" stroke-linejoin="round" d="M11.48 3.499a.562.562 0 0 1 1.04 0l2.125 5.111a.563.563 0 0 0 .475.345l5.518.442c.499.04.701.663.321.988l-4.204 3.602a.563.563 0 0 0-.182.557l1.285 5.385a.562.562 0 0 1-.84.61l-4.725-2.885a.562.562 0 0 0-.586 0L6.982 20.54a.562.562 0 0 1-.84-.61l1.285-5.386a.562.562 0 0 0-.182-.557l-4.204-3.602a.562.562 0 0 1 .321-.988l5.518-.442a.563.563 0 0 0 .475-.345L11.48 3.5Z" />
                                    </svg>
                                <% } %>
                                <span class="ml-1 text-[#2C3E50]">(<%= rev.getRating() %>.0)</span>
                            </div>
                        </div>
                        <div>
                            <span class="inline-block px-2 py-0.5 rounded text-[11px] font-semibold <%= rev.isAkuratSesuai() ? "bg-emerald-100 text-emerald-700" : "bg-amber-100 text-amber-800" %>">
                                <%= FormatUtil.esc(rev.getStatusAkurasi()) %>
                            </span>
                        </div>
                        <p class="text-gray-700 leading-relaxed">"<%= FormatUtil.esc(rev.getKomentar()) %>"</p>

                        <% if (rev.getBalasanMerchant() != null && !rev.getBalasanMerchant().isEmpty()) { %>
                            <div class="mt-2 p-3 bg-white rounded-lg border-l-4 border-[#2C3E50]">
                                <p class="font-bold text-[11px] text-[#2C3E50]">Tanggapan <%= rev.getStore() != null ? FormatUtil.esc(rev.getStore().getNama()) : "Merchant" %>:</p>
                                <p class="text-gray-600 mt-0.5"><%= FormatUtil.esc(rev.getBalasanMerchant()) %></p>
                            </div>
                        <% } %>
                    </div>
                <%     }
                   } else { %>
                    <p class="text-gray-500 text-center py-4">Belum ada ulasan komunitas.</p>
                <% } %>
            </div>
        </div>

        <!-- Kolom Kanan: Form Kirim Ulasan & Lapor Stok Tidak Akurat -->
        <div class="bg-white p-6 rounded-2xl border border-gray-200 h-fit">
            <h3 class="text-base font-extrabold text-[#2C3E50] mb-4">Form Ulasan &amp; Pelaporan Stok Tidak Akurat</h3>
            <form action="<%= ctx %>/konsumen/ulasan/store" method="POST" class="space-y-3.5 text-xs">
                <div>
                    <label class="block font-bold mb-1">Pilih Nama Toko / Warung</label>
                    <select name="store_id" required class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                        <% if (stores != null) {
                               for (Store st : stores) { %>
                            <option value="<%= st.getId() %>" <%= selectedStoreId == st.getId() ? "selected" : "" %>>
                                <%= FormatUtil.esc(st.getNama()) %> (Radius <%= st.getJarakMeter() %>m)
                            </option>
                        <%     }
                           } %>
                    </select>
                </div>

                <div>
                    <label class="block font-bold mb-1">Status Akurasi Stok Saat Didatangi</label>
                    <select name="status_akurasi" required class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                        <option value="Stok & Harga Akurat Sesuai Aplikasi">Stok &amp; Harga Akurat Sesuai Aplikasi</option>
                        <option value="Laporan: Tertulis Tersedia tapi Barang Habis (Stok Fiktif)">Laporan: Tertulis Tersedia tapi Barang Habis (Stok Fiktif)</option>
                        <option value="Laporan: Harga di Kasir Berbeda dengan Aplikasi">Laporan: Harga di Kasir Berbeda dengan Aplikasi</option>
                    </select>
                </div>

                <div>
                    <label class="block font-bold mb-1">Rating Pelayanan Toko</label>
                    <select name="rating" required class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                        <option value="5">5.0 - Sangat Memuaskan</option>
                        <option value="4">4.0 - Baik</option>
                        <option value="3">3.0 - Cukup</option>
                        <option value="2">2.0 - Kurang Akurat</option>
                        <option value="1">1.0 - Mengecewakan</option>
                    </select>
                </div>

                <div>
                    <label class="block font-bold mb-1">Tulis Ulasan / Keterangan Laporan</label>
                    <textarea name="komentar" rows="4" placeholder="Tuliskan ulasan pelayanan warung atau detail laporan stok..." required
                              class="w-full p-3 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:bg-white focus:outline-none"></textarea>
                </div>

                <button type="submit" class="w-full py-3 bg-[#E74C3C] hover:bg-red-700 text-white font-bold rounded-xl cursor-pointer transition shadow-sm">
                    Kirim Ulasan / Laporan Stok
                </button>
            </form>
        </div>

    </div>

</section>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
