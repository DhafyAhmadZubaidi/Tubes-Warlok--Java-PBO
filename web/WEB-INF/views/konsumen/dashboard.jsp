<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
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
    List<Ulasan> ulasanTerbaru = (List<Ulasan>) request.getAttribute("ulasanTerbaru");
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-12 gap-5">

    <!-- CARD 1: KARTU DIGITAL KONSUMEN (COL-SPAN-4) -->
    <section class="card-bubble p-6 lg:col-span-4 flex flex-col justify-between hover:shadow-lg transition-shadow">
        <div>
            <div class="flex items-center justify-between mb-4">
                <span class="text-xs font-bold tracking-wider text-slate-400 uppercase">Kartu Konsumen WarLok</span>
                <span class="text-xs font-semibold px-2.5 py-0.5 rounded-full bg-emerald-100 text-emerald-700">Terverifikasi</span>
            </div>

            <div class="rounded-3xl p-6 bg-gradient-to-br from-[#2C3E50] via-[#243342] to-[#1A252F] text-white shadow-lg relative overflow-hidden">
                <div class="absolute -right-8 -bottom-8 w-40 h-40 rounded-full bg-white/5 pointer-events-none"></div>
                <div class="flex justify-between items-start mb-6">
                    <div>
                        <p class="text-[10px] font-semibold text-slate-300 uppercase tracking-widest">Digital Member Card</p>
                        <p class="text-base font-extrabold tracking-tight"><%= user != null ? FormatUtil.esc(user.getNama()) : "-" %></p>
                    </div>
                    <div class="flex items-center gap-1.5 opacity-90">
                        <div class="w-8 h-6 rounded-md bg-amber-300/85 border border-amber-200/50 flex items-center justify-center">
                            <div class="w-4 h-3 border border-amber-900/40 rounded-sm"></div>
                        </div>
                    </div>
                </div>

                <div class="mb-4">
                    <p class="text-xs text-slate-300 font-medium mb-1">Total Transaksi Reservasi Selesai</p>
                    <div class="text-2xl font-extrabold tracking-tight">Rp <%= FormatUtil.rupiahNumber(totalBelanjaSelesai) %></div>
                    <div class="text-xs text-slate-300/90 font-medium mt-1 truncate"><%= (user != null && user.getAlamat() != null) ? FormatUtil.esc(user.getAlamat()) : "Sekitar Kampus" %></div>
                </div>

                <div class="flex justify-between items-center text-[11px] font-semibold tracking-wider text-slate-300 pt-2 border-t border-white/10">
                    <span><%= (user != null && user.getUsername() != null) ? FormatUtil.esc(user.getUsername().toUpperCase()) : "-" %></span>
                    <span><%= (user != null && user.getNoIdentitas() != null) ? FormatUtil.esc(user.getNoIdentitas()) : "KONSUMEN" %></span>
                </div>
            </div>
        </div>

        <div class="mt-5 pt-4 border-t border-slate-100 grid grid-cols-2 gap-2.5">
            <a href="<%= ctx %>/konsumen/showcase" class="py-2.5 px-3 rounded-full bg-[#E74C3C] hover:bg-red-700 text-white font-bold text-xs text-center transition inline-flex items-center justify-center gap-1.5">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-3.5 h-3.5">
                    <path stroke-linecap="round" stroke-linejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607Z" />
                </svg>
                <span>Cari Barang</span>
            </a>
            <a href="<%= ctx %>/konsumen/reservasi" class="py-2.5 px-3 rounded-full bg-[#2C3E50] hover:bg-slate-700 text-white font-bold text-xs text-center transition inline-flex items-center justify-center gap-1.5">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-3.5 h-3.5">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M16.5 10.5V6.75a4.5 4.5 0 1 0-9 0v3.75m-.75 11.25h10.5a2.25 2.25 0 0 0 2.25-2.25v-6.75a2.25 2.25 0 0 0-2.25-2.25H6.75a2.25 2.25 0 0 0-2.25 2.25v6.75a2.25 2.25 0 0 0 2.25 2.25Z" />
                </svg>
                <span>Hold Stok</span>
            </a>
        </div>
    </section>

    <!-- CARD 2: ANTREAN RESERVASI AKTIF SAYA (COL-SPAN-4) -->
    <section class="card-bubble p-6 lg:col-span-4 flex flex-col justify-between hover:shadow-lg transition-shadow">
        <div>
            <div class="flex items-center justify-between mb-2">
                <h3 class="font-extrabold text-[#2C3E50] text-base">Reservasi Aktif Saya</h3>
                <span class="text-xs font-bold px-2.5 py-1 rounded-full bg-[#fdecea] text-[#E74C3C]">
                    <%= reservasiAktif != null ? reservasiAktif.size() : 0 %> Tiket
                </span>
            </div>
            <p class="text-xs text-slate-400 font-medium mb-4">Barang yang sedang dikunci &amp; menunggu diambil di warung</p>

            <div class="space-y-2.5">
                <% if (reservasiAktif != null && !reservasiAktif.isEmpty()) {
                       int maxShow = Math.min(3, reservasiAktif.size());
                       for (int i = 0; i < maxShow; i++) {
                           Reservasi res = reservasiAktif.get(i);
                %>
                    <div class="p-3.5 rounded-2xl bg-slate-50 border border-slate-200/80 text-xs space-y-1">
                        <div class="flex items-center justify-between">
                            <span class="font-mono font-bold bg-[#2C3E50] text-white px-2 py-0.5 rounded"><%= FormatUtil.esc(res.getKodeReservasi()) %></span>
                            <% if ("ready".equalsIgnoreCase(res.getStatus())) { %>
                                <span class="bg-green-100 text-green-700 font-bold px-2 py-0.5 rounded">Siap Ambil</span>
                            <% } else { %>
                                <span class="bg-yellow-100 text-yellow-800 font-bold px-2 py-0.5 rounded">Menunggu Toko</span>
                            <% } %>
                        </div>
                        <p class="font-bold text-[#2C3E50]"><%= res.getProduct() != null ? FormatUtil.esc(res.getProduct().getNama()) : "-" %> (x<%= res.getJumlah() %>)</p>
                        <p class="text-gray-500"><%= res.getStore() != null ? FormatUtil.esc(res.getStore().getNama()) : "-" %> &bull; <b class="text-[#E74C3C]">Rp <%= FormatUtil.rupiahNumber(res.getTotalHarga()) %></b></p>
                    </div>
                <%     }
                   } else { %>
                    <div class="p-6 rounded-2xl bg-slate-50 text-center text-xs text-gray-500">
                        Belum ada reservasi aktif saat ini.
                    </div>
                <% } %>
            </div>
        </div>

        <a href="<%= ctx %>/konsumen/reservasi" class="mt-4 w-full py-3 rounded-full bg-slate-100 hover:bg-slate-200 text-[#2C3E50] font-bold text-xs text-center transition block">
            Kelola Semua Reservasi
        </a>
    </section>

    <!-- CARD 3: WARUNG TERDEKAT TERVERIFIKASI (COL-SPAN-4) -->
    <section class="card-bubble p-6 lg:col-span-4 flex flex-col justify-between hover:shadow-lg transition-shadow">
        <div>
            <div class="flex items-center justify-between mb-3">
                <div>
                    <h3 class="font-extrabold text-[#2C3E50] text-base">Warung Terdekat</h3>
                    <p class="text-xs text-slate-400 font-medium">Mitra warung terverifikasi sekitar kos</p>
                </div>
                <span class="w-8 h-8 rounded-full bg-slate-100 text-[#2C3E50] flex items-center justify-center">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M15 10.5a3 3 0 1 1-6 0 3 3 0 0 1 6 0Z" />
                        <path stroke-linecap="round" stroke-linejoin="round" d="M19.5 10.5c0 7.142-7.5 11.25-7.5 11.25S4.5 17.642 4.5 10.5a7.5 7.5 0 1 1 15 0Z" />
                    </svg>
                </span>
            </div>

            <div class="space-y-2.5">
                <% if (tokoTerdekat != null) {
                       for (Store t : tokoTerdekat) { %>
                    <div class="p-3 rounded-2xl bg-slate-50 border border-slate-100 flex items-center justify-between text-xs">
                        <div>
                            <p class="font-bold text-[#2C3E50]"><%= FormatUtil.esc(t.getNama()) %></p>
                            <p class="text-gray-500 flex flex-wrap items-center gap-1.5 mt-0.5">
                                <span><%= FormatUtil.esc(t.getJamKerjaLabel()) %></span>
                                <span>&bull;</span>
                                <span class="inline-flex items-center gap-0.5 text-amber-600 font-semibold">
                                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3.5 h-3.5">
                                        <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                    </svg>
                                    <span><%= t.getAverageRating() > 0 ? ("Toko " + t.getAverageRating()) : "Baru" %></span>
                                </span>
                            </p>
                        </div>
                        <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full font-bold <%= t.isOperatingNow() ? "bg-emerald-100 text-emerald-700" : "bg-red-100 text-red-600" %>">
                            <span class="w-1.5 h-1.5 rounded-full <%= t.isOperatingNow() ? "bg-emerald-600" : "bg-red-500" %>"></span>
                            <span><%= t.isOperatingNow() ? "Buka" : "Tutup" %></span>
                        </span>
                    </div>
                <%     }
                   } %>
            </div>
        </div>

        <a href="<%= ctx %>/konsumen/showcase" class="mt-4 w-full py-3 rounded-full bg-[#2C3E50] hover:bg-slate-700 text-white font-bold text-xs text-center transition block">
            Buka Showcase &amp; Peta Radius
        </a>
    </section>

    <!-- CARD 4: RIWAYAT RESERVASI TERAKHIR (COL-SPAN-7) -->
    <section class="card-bubble p-6 lg:col-span-7 hover:shadow-lg transition-shadow">
        <div class="flex items-center justify-between mb-4">
            <div>
                <h3 class="font-extrabold text-[#2C3E50] text-base">Riwayat Reservasi Barang Terakhir</h3>
                <p class="text-xs text-slate-400 font-medium">Pantau status pengambilan barang di warung lokal</p>
            </div>
            <a href="<%= ctx %>/konsumen/reservasi" class="text-xs font-bold text-[#E74C3C] hover:underline flex items-center gap-1">
                <span>Lihat Semua</span>
                <svg class="w-3.5 h-3.5" fill="none" stroke="currentColor" stroke-width="2.5" viewBox="0 0 24 24">
                    <polyline points="9 18 15 12 9 6"></polyline>
                </svg>
            </a>
        </div>

        <div class="space-y-2.5">
            <% if (riwayatReservasi != null && !riwayatReservasi.isEmpty()) {
                   for (Reservasi item : riwayatReservasi) {
                       String badgeCls = "completed".equalsIgnoreCase(item.getStatus())
                               ? "bg-emerald-100 text-emerald-700"
                               : ("ready".equalsIgnoreCase(item.getStatus())
                                       ? "bg-blue-100 text-blue-700"
                                       : ("pending".equalsIgnoreCase(item.getStatus())
                                               ? "bg-amber-100 text-amber-800" : "bg-gray-200 text-gray-600"));
            %>
                <div class="p-3.5 rounded-2xl bg-slate-50/80 border border-slate-100 flex flex-wrap items-center justify-between gap-3 text-xs">
                    <div>
                        <span class="font-mono font-bold text-[#2C3E50]"><%= FormatUtil.esc(item.getKodeReservasi()) %></span>
                        <span class="font-bold text-[#2C3E50] ml-2"><%= item.getProduct() != null ? FormatUtil.esc(item.getProduct().getNama()) : "-" %></span>
                        <p class="text-gray-500 mt-0.5"><%= item.getStore() != null ? FormatUtil.esc(item.getStore().getNama()) : "-" %> &bull; x<%= item.getJumlah() %> &bull; Rp <%= FormatUtil.rupiahNumber(item.getTotalHarga()) %></p>
                    </div>
                    <div class="flex items-center gap-2 shrink-0">
                        <span class="px-3 py-1 rounded-full font-bold uppercase text-[10px] <%= badgeCls %>">
                            <%= FormatUtil.esc(item.getStatus()) %>
                        </span>
                        <% if (item.isBisaDiulas()) { %>
                            <a href="<%= ctx %>/konsumen/ulasan?reservation_id=<%= item.getId() %>"
                               class="px-2.5 py-1 rounded-full bg-amber-500 hover:bg-amber-600 text-white font-bold text-[10px] inline-flex items-center gap-1 transition">
                                <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-3 h-3">
                                    <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                                </svg>
                                <span>Beri Ulasan</span>
                            </a>
                        <% } else if ("completed".equalsIgnoreCase(item.getStatus()) && item.isSudahDiulas()) { %>
                            <span class="px-2.5 py-1 rounded-full bg-slate-200 text-slate-600 font-bold text-[10px]">
                                Sudah Diulas
                            </span>
                        <% } %>
                    </div>
                </div>
            <%     }
               } else { %>
                <p class="text-xs text-gray-500 py-4 text-center">Belum ada riwayat reservasi barang.</p>
            <% } %>
        </div>
    </section>

    <!-- CARD 5: ULASAN KOMUNITAS TERBARU (COL-SPAN-5) -->
    <section class="card-bubble p-6 lg:col-span-5 flex flex-col justify-between hover:shadow-lg transition-shadow">
        <div>
            <div class="flex items-center justify-between mb-4">
                <div>
                    <h3 class="font-extrabold text-[#2C3E50] text-base">Suara Komunitas</h3>
                    <p class="text-xs text-slate-400 font-medium">Rating produk &amp; pelayanan warung pembeli terverifikasi</p>
                </div>
                <span class="w-8 h-8 rounded-full bg-[#fdecea] text-[#E74C3C] flex items-center justify-center">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M7.5 8.25h9m-9 3H12m-9.75 1.51c0 1.6 1.123 2.994 2.707 3.227 1.129.166 2.27.293 3.423.379.35.026.67.21.865.501L12 21l2.755-4.133a1.14 1.14 0 0 1 .865-.501 48.172 48.172 0 0 0 3.423-.379c1.584-.233 2.707-1.626 2.707-3.228V6.741c0-1.602-1.123-2.995-2.707-3.228A48.394 48.394 0 0 0 12 3c-2.392 0-4.744.175-7.043.513C3.373 3.746 2.25 5.14 2.25 6.741v6.018Z" />
                    </svg>
                </span>
            </div>

            <div class="space-y-3 text-xs">
                <% if (ulasanTerbaru != null && !ulasanTerbaru.isEmpty()) {
                       for (Ulasan rev : ulasanTerbaru) { %>
                    <div class="p-3.5 rounded-2xl bg-slate-50 border border-slate-100 space-y-1.5">
                        <div class="flex flex-wrap items-center justify-between gap-1.5 font-bold">
                            <span class="text-[#2C3E50]"><%= rev.getStore() != null ? FormatUtil.esc(rev.getStore().getNama()) : "-" %></span>
                            <div class="flex items-center gap-1.5 text-[11px]">
                                <% if (rev.hasRatingProduk()) { %>
                                    <span class="px-2 py-0.5 rounded-full bg-amber-100 text-amber-800 font-bold">Produk &#9733; <%= rev.getRatingProduk() %>.0</span>
                                <% } %>
                                <span class="px-2 py-0.5 rounded-full bg-slate-200 text-[#2C3E50] font-bold">Toko &#9733; <%= rev.getRatingToko() %>.0</span>
                            </div>
                        </div>
                        <% if ((rev.hasRatingProduk() || rev.hasKomentarProduk()) && rev.getProduct() != null) { %>
                            <p class="text-[11px] font-bold text-[#E74C3C]">Produk: <%= FormatUtil.esc(rev.getProduct().getNama()) %></p>
                        <% } %>
                        <p class="text-gray-600 line-clamp-2">"<%= FormatUtil.esc(rev.getKomentar()) %>"</p>
                        <p class="text-[11px] text-gray-400">Pembeli Terverifikasi &bull; <%= rev.getUser() != null ? FormatUtil.esc(rev.getUser().getNama()) : "Mahasiswa" %></p>
                    </div>
                <%     }
                   } else { %>
                    <p class="text-gray-500 text-center py-4">Belum ada ulasan pembeli terverifikasi.</p>
                <% } %>
            </div>
        </div>

        <a href="<%= ctx %>/konsumen/ulasan" class="mt-4 w-full py-3 rounded-full bg-[#E74C3C] hover:bg-red-700 text-white font-bold text-xs text-center transition block">
            Lihat &amp; Beri Ulasan Pesanan
        </a>
    </section>

</div>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
