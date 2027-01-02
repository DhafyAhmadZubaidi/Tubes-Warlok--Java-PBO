<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="model.Reservasi" %>
<%@ page import="model.Store" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Antrean Reservasi Masuk");
    String ctx = request.getContextPath();
    Store store = (Store) request.getAttribute("store");
    List<Reservasi> reservations = (List<Reservasi>) request.getAttribute("reservations");
    String filterStatus = (String) request.getAttribute("filterStatus");
    if (filterStatus == null) filterStatus = "all";
    Map<String, Integer> counts = (Map<String, Integer>) request.getAttribute("counts");
    int cntPending = counts != null ? counts.getOrDefault("pending", 0) : 0;
    int cntReady = counts != null ? counts.getOrDefault("ready", 0) : 0;
    int cntCompleted = counts != null ? counts.getOrDefault("completed", 0) : 0;
    int cntRejected = counts != null ? counts.getOrDefault("rejected", 0) : 0;
    int cntCancelled = counts != null ? counts.getOrDefault("cancelled", 0) : 0;
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Antrean Reservasi -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
            <h2 class="text-2xl font-extrabold text-[#2C3E50]">Daftar Antrean Reservasi Pick-Up — <%= store != null ? FormatUtil.esc(store.getNama()) : "Warung" %></h2>
            <p class="text-sm text-gray-500">Pemilik toko dapat menerima atau menolak reservasi masuk, dan menandai pesanan selesai saat konsumen membayar di lokasi.</p>
        </div>
        <div class="bg-[#2C3E50] text-white px-4 py-2.5 rounded-xl text-xs font-bold shrink-0 inline-flex items-center gap-2">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4 text-[#ff8a7e]">
                <path stroke-linecap="round" stroke-linejoin="round" d="M12 6v6h4.5m4.5 0a9 9 0 1 1-18 0 9 9 0 0 1 18 0Z" />
            </svg>
            <span>Durasi Hold Fleksibel:</span>
            <span class="text-[#E74C3C] bg-white px-2 py-0.5 rounded">15 / 30 / 60 Menit</span>
        </div>
    </div>

    <!-- Filter Status Reservasi -->
    <div class="bg-white p-4 rounded-2xl border border-gray-200 flex flex-wrap items-center gap-2 text-xs">
        <span class="font-bold text-gray-400 uppercase mr-2">Filter Status:</span>
        <a href="<%= ctx %>/merchant/reservasi?status=all"
           class="px-3.5 py-1.5 rounded-lg font-bold transition <%= "all".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
            Semua Tiket
        </a>
        <a href="<%= ctx %>/merchant/reservasi?status=pending"
           class="px-3.5 py-1.5 rounded-lg font-bold transition <%= "pending".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
            Menunggu Konfirmasi (<%= cntPending %>)
        </a>
        <a href="<%= ctx %>/merchant/reservasi?status=ready"
           class="px-3.5 py-1.5 rounded-lg font-bold transition <%= "ready".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
            Siap Diambil (<%= cntReady %>)
        </a>
        <a href="<%= ctx %>/merchant/reservasi?status=completed"
           class="px-3.5 py-1.5 rounded-lg font-bold transition <%= "completed".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
            Selesai (<%= cntCompleted %>)
        </a>
        <a href="<%= ctx %>/merchant/reservasi?status=rejected"
           class="px-3.5 py-1.5 rounded-lg font-bold transition <%= "rejected".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
            Ditolak (<%= cntRejected %>)
        </a>
        <a href="<%= ctx %>/merchant/reservasi?status=cancelled"
           class="px-3.5 py-1.5 rounded-lg font-bold transition <%= "cancelled".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
            Dibatalkan (<%= cntCancelled %>)
        </a>
    </div>

    <!-- Daftar Tiket Reservasi Masuk -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-3 text-xs">
        <% if (reservations != null && !reservations.isEmpty()) {
               for (Reservasi res : reservations) {
                   String pemesanNama = (res.getUser() != null && res.getUser().getNama() != null) ? res.getUser().getNama() : "Konsumen";
                   String pemesanAlamat = (res.getUser() != null && res.getUser().getAlamat() != null) ? res.getUser().getAlamat() : "Sekitar Kampus";
        %>
            <div class="p-4 bg-[#F5F5F5] rounded-xl border border-gray-200/80 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div class="space-y-1">
                    <div class="flex flex-wrap items-center gap-2">
                        <span class="bg-[#2C3E50] text-white font-mono font-bold px-2.5 py-0.5 rounded"><%= FormatUtil.esc(res.getKodeReservasi()) %></span>
                        <span class="font-extrabold text-sm text-[#2C3E50]"><%= res.getProduct() != null ? FormatUtil.esc(res.getProduct().getNama()) : "Produk" %> (<%= res.getJumlah() %> item)</span>

                        <% if ("ready".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-green-100 text-green-700 font-bold px-2.5 py-0.5 rounded">Siap Ambil</span>
                        <% } else if ("pending".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-yellow-100 text-yellow-800 font-bold px-2.5 py-0.5 rounded">Menunggu Konfirmasi Toko</span>
                        <% } else if ("completed".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-emerald-600 text-white font-bold px-2.5 py-0.5 rounded">Selesai Diambil</span>
                        <% } else if ("rejected".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-red-100 text-red-700 font-bold px-2.5 py-0.5 rounded">Ditolak</span>
                        <% } else { %>
                            <span class="bg-gray-200 text-gray-600 font-bold px-2.5 py-0.5 rounded">Dibatalkan Konsumen</span>
                        <% } %>

                        <% if ("completed".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-emerald-100 text-emerald-800 border border-emerald-200 font-bold px-2.5 py-0.5 rounded">Lunas di Warung</span>
                        <% } else { %>
                            <span class="bg-slate-200 text-[#2C3E50] font-bold px-2.5 py-0.5 rounded">Bayar di Warung</span>
                        <% } %>
                    </div>

                    <p class="text-gray-700">
                        Pemesan: <b><%= FormatUtil.esc(pemesanNama) %></b> (<%= FormatUtil.esc(pemesanAlamat) %>)
                        <% if (res.getBatasAmbil() != null && res.isAktif()) { %>
                            &bull; Batas Ambil: <b><%= res.getBatasAmbilJamWib() %> WIB</b>
                        <% } %>
                    </p>
                    <p class="text-gray-600">
                        Total Bayar di Lokasi: <b class="text-[#E74C3C] text-sm">Rp <%= FormatUtil.rupiahNumber(res.getTotalHarga()) %></b> (<%= FormatUtil.esc(res.getMetodeBayar()) %>)
                    </p>
                </div>

                <!-- Tombol Aksi Merchant -->
                <div class="flex flex-wrap gap-2 shrink-0">
                    <% if ("pending".equalsIgnoreCase(res.getStatus())) { %>
                        <form action="<%= ctx %>/merchant/reservasi/status" method="POST">
                            <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                            <input type="hidden" name="aksi" value="terima">
                            <button type="submit" class="px-3.5 py-2 bg-[#2C3E50] hover:bg-slate-700 text-white font-bold rounded-lg cursor-pointer transition">
                                Terima
                            </button>
                        </form>
                        <form action="<%= ctx %>/merchant/reservasi/status" method="POST"
                              data-verify-title="Verifikasi Penolakan Reservasi"
                              data-verify-message="Reservasi <%= FormatUtil.esc(res.getKodeReservasi()) %> milik <%= FormatUtil.esc(pemesanNama) %> akan ditolak dan stok dikembalikan ke toko."
                              data-verify-button="Ya, Tolak Reservasi">
                            <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                            <input type="hidden" name="aksi" value="tolak">
                            <button type="submit" class="px-3.5 py-2 bg-[#E74C3C] hover:bg-red-700 text-white font-bold rounded-lg cursor-pointer transition">
                                Tolak
                            </button>
                        </form>
                    <% } else if ("ready".equalsIgnoreCase(res.getStatus())) { %>
                        <form action="<%= ctx %>/merchant/reservasi/status" method="POST">
                            <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                            <input type="hidden" name="aksi" value="selesai">
                            <button type="submit" class="px-3.5 py-2 bg-green-600 hover:bg-green-700 text-white font-bold rounded-lg cursor-pointer transition inline-flex items-center gap-1.5">
                                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.5" stroke="currentColor" class="w-3.5 h-3.5">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="m4.5 12.75 6 6 9-13.5" />
                                </svg>
                                <span>Selesai Ambil</span>
                            </button>
                        </form>
                        <form action="<%= ctx %>/merchant/reservasi/status" method="POST"
                              data-verify-title="Verifikasi Pembatalan Reservasi"
                              data-verify-message="Reservasi <%= FormatUtil.esc(res.getKodeReservasi()) %> milik <%= FormatUtil.esc(pemesanNama) %> akan dibatalkan/ditolak dan stok dikembalikan ke etalase warung."
                              data-verify-button="Ya, Batalkan Reservasi">
                            <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                            <input type="hidden" name="aksi" value="tolak">
                            <button type="submit" class="px-3.5 py-2 bg-gray-300 hover:bg-gray-400 text-[#2C3E50] font-bold rounded-lg cursor-pointer transition">
                                Batalkan
                            </button>
                        </form>
                    <% } %>
                </div>
            </div>
        <%     }
           } else { %>
            <div class="p-8 text-center bg-[#F5F5F5] rounded-xl text-gray-500">
                Belum ada tiket reservasi pada filter ini.
            </div>
        <% } %>
    </div>

</section>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
