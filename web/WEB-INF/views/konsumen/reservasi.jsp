<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="model.CartItem" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Reservasi" %>
<%@ page import="model.Store" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Keranjang & Pembelian Reservasi Barang");
    String ctx = request.getContextPath();
    Map<Integer, List<CartItem>> cartGroupedByStore = (Map<Integer, List<CartItem>>) request.getAttribute("cartGroupedByStore");
    Integer cartTotalQtyObj = (Integer) request.getAttribute("cartTotalQty");
    int cartTotalQty = cartTotalQtyObj != null ? cartTotalQtyObj : 0;
    Integer cartTotalHargaObj = (Integer) request.getAttribute("cartTotalHarga");
    int cartTotalHarga = cartTotalHargaObj != null ? cartTotalHargaObj : 0;
    List<Reservasi> reservations = (List<Reservasi>) request.getAttribute("reservations");
    int groupCount = cartGroupedByStore != null ? cartGroupedByStore.size() : 0;

    boolean hasClosedStoreInCart = false;
    if (cartGroupedByStore != null) {
        for (List<CartItem> grpItems : cartGroupedByStore.values()) {
            Store stCheck = (grpItems != null && !grpItems.isEmpty()) ? grpItems.get(0).getStore() : null;
            if (stCheck == null || !stCheck.isOperatingNow()) {
                hasClosedStoreInCart = true;
                break;
            }
        }
    }

    int menungguUlasanCount = 0;
    if (reservations != null) {
        for (Reservasi rItem : reservations) {
            if (rItem.isBisaDiulas()) {
                menungguUlasanCount++;
            }
        }
    }
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Keranjang & Reservasi -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
            <h2 class="text-2xl font-extrabold text-[#2C3E50]">Keranjang Reservasi &amp; Pembelian Warung Lokal</h2>
            <p class="text-sm text-gray-500">Barang yang Anda pilih dari Showcase tersimpan di sini. Selesaikan checkout 2-tahap untuk mengunci stok sebelum diambil di warung.</p>
        </div>
        <a href="<%= ctx %>/konsumen/showcase" class="px-4 py-2.5 bg-[#2C3E50] hover:bg-slate-700 text-white rounded-xl text-xs font-bold shrink-0 inline-flex items-center gap-2 transition">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                <path stroke-linecap="round" stroke-linejoin="round" d="M12 4.5v15m7.5-7.5h-15" />
            </svg>
            <span>Tambah Barang dari Showcase</span>
        </a>
    </div>

    <!-- NOTIFIKASI SIMPLE JIKA ADA BARANG TERSIMPAN DI KERANJANG RESERVASI -->
    <div id="cartAlertBanner" class="<%= cartTotalQty > 0 ? "flex" : "hidden" %> bg-[#fdecea] border border-[#E74C3C]/30 text-[#2C3E50] px-5 py-3.5 rounded-2xl flex-wrap items-center justify-between gap-3">
        <div class="flex items-center gap-3 text-xs">
            <span class="w-8 h-8 rounded-xl bg-[#E74C3C] text-white flex items-center justify-center shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M14.857 17.082a23.848 23.848 0 0 0 5.454-1.31A8.967 8.967 0 0 1 18 9.75V9A6 6 0 0 0 6 9v.75a8.967 8.967 0 0 1-2.312 6.022c1.733.64 3.56 1.085 5.455 1.31m5.714 0a24.255 24.255 0 0 1-5.714 0m5.714 0a3 3 0 1 1-5.714 0" />
                </svg>
            </span>
            <div>
                <p class="font-extrabold text-[#2C3E50]">
                    Notifikasi Keranjang: Ada <span id="cartAlertQty"><%= cartTotalQty %></span> barang tersimpan dari <span id="cartAlertStores"><%= groupCount %></span> warung
                </p>
                <p class="text-gray-600 mt-0.5">
                    Segera lakukan checkout reservasi agar kuota stok barang Anda langsung dikunci oleh pemilik warung.
                </p>
            </div>
        </div>
        <span class="text-sm font-extrabold text-[#E74C3C]">
            Total: <span id="cartAlertTotal">Rp <%= FormatUtil.rupiahNumber(cartTotalHarga) %></span>
        </span>
    </div>

    <!-- ================= BAGIAN 1: KERANJANG BELANJA & CHECKOUT RESERVASI ================= -->
    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 text-xs">

        <!-- Daftar Item Keranjang Dikelompokkan Per Warung (Col-Span-8) -->
        <div class="lg:col-span-8 space-y-4">
            <h3 class="text-base font-extrabold text-[#2C3E50]">Daftar Keranjang Barang per Warung (<span id="cartHeadingQty"><%= cartTotalQty %></span> Item)</h3>

            <% if (cartGroupedByStore != null && !cartGroupedByStore.isEmpty()) {
                   for (Map.Entry<Integer, List<CartItem>> entry : cartGroupedByStore.entrySet()) {
                       int storeId = entry.getKey();
                       List<CartItem> items = entry.getValue();
                       Store warung = items.get(0).getStore();
                       int subtotalWarung = 0;
                       int qtyWarung = 0;
                       for (CartItem ci : items) {
                           subtotalWarung += ci.getSubtotal();
                           qtyWarung += ci.getJumlah();
                       }
                       boolean isOperating = warung != null && warung.isOperatingNow();
            %>
                <div data-cart-store-card="<%= storeId %>"
                     data-store-name="<%= warung != null ? FormatUtil.esc(warung.getNama()) : "Warung" %>"
                     data-store-open="<%= isOperating ? "1" : "0" %>"
                     class="bg-white rounded-2xl border border-gray-200 overflow-hidden shadow-sm">
                    <!-- Header Warung + Jam Kerja -->
                    <div class="bg-slate-50 px-5 py-3.5 border-b border-gray-200 flex flex-wrap items-center justify-between gap-2">
                        <div class="flex items-center gap-2.5">
                            <span class="w-8 h-8 rounded-xl bg-[#2C3E50] text-white flex items-center justify-center shrink-0">
                                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="M13.5 21v-7.5a.75.75 0 0 1 .75-.75h3a.75.75 0 0 1 .75.75V21m-4.5 0H2.36m11.14 0H18m0 0h3.64m-1.39 0V9.349M3.75 21V9.349m0 0a3.001 3.001 0 0 0 3.75-.615A2.993 2.993 0 0 0 9.75 9.75c.896 0 1.7-.393 2.25-1.016a2.993 2.993 0 0 0 2.25 1.016c.896 0 1.7-.393 2.25-1.015a3.001 3.001 0 0 0 3.75.614m-16.5 0a3.004 3.004 0 0 1-.621-4.72l1.189-1.19A1.5 1.5 0 0 1 5.378 3h13.243a1.5 1.5 0 0 1 1.06.44l1.19 1.189a3 3 0 0 1-.621 4.72" />
                                </svg>
                            </span>
                            <div>
                                <a href="<%= ctx %>/konsumen/showcase?store_id=<%= storeId %>" class="font-extrabold text-sm text-[#2C3E50] hover:text-[#E74C3C]">
                                    <%= warung != null ? FormatUtil.esc(warung.getNama()) : "Warung Lokal" %>
                                </a>
                                <p class="text-[11px] text-gray-500">
                                    Jam Kerja: <b><%= warung != null ? FormatUtil.esc(warung.getJamKerjaLabel()) : "-" %></b> &bull; Radius <%= warung != null ? warung.getJarakMeter() : 0 %>m
                                </p>
                            </div>
                        </div>
                        <span class="inline-flex items-center gap-1.5 px-2.5 py-1 rounded-full font-bold text-[11px] <%= isOperating ? "bg-emerald-100 text-emerald-700" : "bg-red-100 text-red-600" %>">
                            <span class="w-1.5 h-1.5 rounded-full <%= isOperating ? "bg-emerald-500" : "bg-red-500" %>"></span>
                            <span><%= isOperating ? "Warung Buka" : "Di Luar Jam Kerja / Tutup" %></span>
                        </span>
                    </div>

                    <!-- Daftar Barang di Warung Ini -->
                    <div class="divide-y divide-gray-100 p-5 space-y-3">
                        <% for (CartItem item : items) {
                               Produk prod = item.getProduct();
                               int hargaSatuan = prod != null ? prod.getHarga() : 0;
                               int subtotalItem = item.getSubtotal();
                               String imgUrl = prod != null ? prod.getImageUrl(ctx) : "";
                               int maxAllowed = prod != null ? Math.min(50, prod.getStok()) : 0;
                        %>
                            <div data-cart-item-row="<%= item.getId() %>" class="pt-3 first:pt-0 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
                                <div class="flex items-center gap-3.5">
                                    <div class="w-16 h-16 rounded-xl bg-[#F5F5F5] border border-gray-200 flex items-center justify-center overflow-hidden shrink-0">
                                        <% if (imgUrl != null && !imgUrl.isEmpty()) { %>
                                            <img src="<%= FormatUtil.esc(imgUrl) %>" alt="<%= FormatUtil.esc(prod.getNama()) %>" class="w-full h-full object-contain p-1">
                                        <% } else { %>
                                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.8" stroke="currentColor" class="w-7 h-7 text-slate-300">
                                                <path stroke-linecap="round" stroke-linejoin="round" d="m20.25 7.5-.625 10.632a2.25 2.25 0 0 1-2.247 2.118H6.622a2.25 2.25 0 0 1-2.247-2.118L3.75 7.5M10 11.25h4M3.375 7.5h17.25c.621 0 1.125-.504 1.125-1.125v-1.5c0-.621-.504-1.125-1.125-1.125H3.375c-.621 0-1.125.504-1.125 1.125v1.5c0 .621.504 1.125 1.125 1.125Z" />
                                            </svg>
                                        <% } %>
                                    </div>
                                    <div>
                                        <h4 class="font-extrabold text-sm text-[#2C3E50]"><%= prod != null ? FormatUtil.esc(prod.getNama()) : "Produk" %></h4>
                                        <p class="text-gray-500">
                                            Rp <%= FormatUtil.rupiahNumber(hargaSatuan) %> / <%= prod != null ? FormatUtil.esc(prod.getSatuan()) : "unit" %>
                                            &bull; Stok tersedia: <b><%= prod != null ? prod.getStok() : 0 %></b>
                                        </p>
                                        <p class="font-extrabold text-[#E74C3C] mt-0.5">
                                            Subtotal: <span data-item-subtotal="<%= item.getId() %>">Rp <%= FormatUtil.rupiahNumber(subtotalItem) %></span>
                                        </p>
                                    </div>
                                </div>

                                <div class="flex items-center gap-2 self-end sm:self-center">
                                    <div class="inline-flex items-center border border-gray-300 rounded-xl bg-[#F5F5F5] overflow-hidden">
                                        <form action="<%= ctx %>/konsumen/reservasi/keranjang/update" method="POST" data-ajax-cart="update" data-item-id="<%= item.getId() %>">
                                            <input type="hidden" name="cart_id" value="<%= item.getId() %>">
                                            <input type="hidden" name="jumlah" data-dec-input="<%= item.getId() %>" value="<%= Math.max(1, item.getJumlah() - 1) %>">
                                            <button type="submit" data-dec-btn="<%= item.getId() %>" class="px-3 py-1.5 font-extrabold text-[#2C3E50] hover:bg-gray-200 cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed" <%= item.getJumlah() <= 1 ? "disabled" : "" %>>-</button>
                                        </form>

                                        <span data-item-qty="<%= item.getId() %>" class="px-3 font-extrabold text-[#2C3E50]"><%= item.getJumlah() %></span>

                                        <form action="<%= ctx %>/konsumen/reservasi/keranjang/update" method="POST" data-ajax-cart="update" data-item-id="<%= item.getId() %>">
                                            <input type="hidden" name="cart_id" value="<%= item.getId() %>">
                                            <input type="hidden" name="jumlah" data-inc-input="<%= item.getId() %>" value="<%= item.getJumlah() + 1 %>">
                                            <button type="submit" data-inc-btn="<%= item.getId() %>" class="px-3 py-1.5 font-extrabold text-[#2C3E50] hover:bg-gray-200 cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed" <%= (prod != null && item.getJumlah() >= maxAllowed) ? "disabled" : "" %>>+</button>
                                        </form>
                                    </div>

                                    <form action="<%= ctx %>/konsumen/reservasi/keranjang/hapus" method="POST" data-ajax-cart="delete" data-item-id="<%= item.getId() %>">
                                        <input type="hidden" name="cart_id" value="<%= item.getId() %>">
                                        <button type="submit" data-del-btn="<%= item.getId() %>" class="p-2 rounded-xl bg-red-50 hover:bg-red-100 text-[#E74C3C] cursor-pointer disabled:opacity-40 transition" title="Hapus dari keranjang">
                                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                                                <path stroke-linecap="round" stroke-linejoin="round" d="m14.74 9-.346 9m-4.788 0L9.26 9m9.968-3.21c.342.052.682.107 1.022.166m-1.022-.165L18.16 19.673a2.25 2.25 0 0 1-2.244 2.077H8.084a2.25 2.25 0 0 1-2.244-2.077L4.772 5.79m14.456 0a48.108 48.108 0 0 0-3.478-.397m-12 .562c.34-.059.68-.114 1.022-.165m0 0a48.11 48.11 0 0 1 3.478-.397m7.5 0v-.916c0-1.18-.91-2.164-2.09-2.201a51.964 51.964 0 0 0-3.32 0c-1.18.037-2.09 1.022-2.09 2.201v.916m7.5 0a48.667 48.667 0 0 0-7.5 0" />
                                            </svg>
                                        </button>
                                    </form>
                                </div>
                            </div>
                        <% } %>
                    </div>

                    <!-- Checkout Spesifik Warung Ini dengan Verifikasi 2 Tahap -->
                    <form action="<%= ctx %>/konsumen/reservasi/checkout" method="POST" data-store-checkout-form="<%= storeId %>" class="bg-slate-50 px-5 py-3.5 border-t border-gray-200 flex flex-wrap items-center justify-between gap-3"
                          data-verify-title="Verifikasi Checkout &amp; Kunci Reservasi"
                          data-verify-message="Stok <%= qtyWarung %> barang di <%= warung != null ? FormatUtil.esc(warung.getNama()) : "Warung" %> akan langsung dikunci sesuai durasi hold yang Anda pilih. Pastikan Anda datang ke warung tepat waktu."
                          data-verify-summary="Warung: <%= warung != null ? FormatUtil.esc(warung.getNama()) : "-" %> | Total Barang: <%= qtyWarung %> item | Total Bayar: Rp <%= FormatUtil.rupiahNumber(subtotalWarung) %>"
                          data-verify-button="Ya, Kunci Stok &amp; Buat Tiket">
                        <input type="hidden" name="store_id" value="<%= storeId %>">
                        <div class="flex flex-wrap items-center gap-2">
                            <select name="durasi_menit" class="p-2 bg-white border border-gray-300 rounded-lg font-semibold text-[#2C3E50]">
                                <option value="15">Hold 15 Menit</option>
                                <option value="30" selected>Hold 30 Menit</option>
                                <option value="60">Hold 60 Menit</option>
                            </select>
                            <select name="metode_bayar" class="p-2 bg-white border border-gray-300 rounded-lg font-semibold text-[#2C3E50]">
                                <option value="Tunai / QRIS di Warung">Bayar di Warung (Tunai / QRIS Kasir)</option>
                                <option value="Bayar Tunai di Tempat">Bayar di Warung (Tunai di Tempat)</option>
                                <option value="QRIS di Warung">Bayar di Warung (QRIS Kasir)</option>
                            </select>
                        </div>
                        <div class="flex items-center gap-3">
                            <span class="font-extrabold text-sm text-[#2C3E50]">
                                Total Warung: <span data-store-subtotal="<%= storeId %>" class="text-[#E74C3C]">Rp <%= FormatUtil.rupiahNumber(subtotalWarung) %></span>
                            </span>
                            <button type="submit" class="px-4 py-2.5 bg-[#E74C3C] hover:bg-red-700 text-white font-bold rounded-xl cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed transition shadow-sm" <%= !isOperating ? "disabled" : "" %>>
                                Checkout Warung Ini
                            </button>
                        </div>
                    </form>
                </div>
            <%     }
               } %>

            <div id="emptyCartBox" class="<%= (cartGroupedByStore == null || cartGroupedByStore.isEmpty()) ? "block" : "hidden" %> bg-white p-10 rounded-2xl border-2 border-dashed border-gray-300 text-center space-y-3">
                <div class="w-14 h-14 rounded-2xl bg-slate-100 text-slate-400 flex items-center justify-center mx-auto">
                    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="1.8" stroke="currentColor" class="w-7 h-7">
                        <path stroke-linecap="round" stroke-linejoin="round" d="M15.75 10.5V6a3.75 3.75 0 1 0-7.5 0v4.5m11.356-1.993 1.263 12c.07.665-.45 1.243-1.119 1.243H4.25a1.125 1.125 0 0 1-1.12-1.243l1.264-12A1.125 1.125 0 0 1 5.513 7.5h12.974c.576 0 1.059.435 1.119 1.007Z" />
                    </svg>
                </div>
                <h4 class="text-base font-extrabold text-[#2C3E50]">Keranjang Reservasi Masih Kosong</h4>
                <p class="text-gray-500 max-w-md mx-auto">
                    Pilih warung lokal pada Peta Leaflet di menu <b>Showcase &amp; Peta Warung</b>, lalu klik tombol <b>Simpan Reservasi</b> atau <b>Beli</b> pada barang yang ingin dipesan.
                </p>
                <div>
                    <a href="<%= ctx %>/konsumen/showcase" class="inline-flex items-center gap-2 px-5 py-2.5 bg-[#E74C3C] hover:bg-red-700 text-white font-bold rounded-xl transition">
                        <span>Jelajahi Showcase Warung Lokal</span>
                    </a>
                </div>
            </div>
        </div>

        <!-- Panel Ringkasan Checkout Semua Sekaligus (Col-Span-4) -->
        <div class="lg:col-span-4">
            <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-4 lg:sticky lg:top-20">
                <h3 class="text-base font-extrabold text-[#2C3E50]">Ringkasan Pembelian &amp; Hold Stok</h3>
                <p class="text-gray-500">
                    Checkout menggunakan verifikasi 2 tahap untuk memastikan kuota stok dan jumlah pesanan Anda akurat sebelum dikunci di warung.
                </p>

                <div class="p-4 bg-[#F5F5F5] rounded-xl space-y-2">
                    <div class="flex justify-between">
                        <span class="text-gray-500">Jumlah Warung</span>
                        <span class="font-bold text-[#2C3E50]"><span id="summaryStoreCount"><%= groupCount %></span> Warung</span>
                    </div>
                    <div class="flex justify-between">
                        <span class="text-gray-500">Total Kuantitas Barang</span>
                        <span class="font-bold text-[#2C3E50]"><span id="summaryTotalQty"><%= cartTotalQty %></span> Barang</span>
                    </div>
                    <div class="pt-2 border-t border-gray-200 flex justify-between items-baseline">
                        <span class="font-bold text-[#2C3E50]">Estimasi Total Bayar</span>
                        <span id="summaryTotalHarga" class="text-lg font-extrabold text-[#E74C3C]">Rp <%= FormatUtil.rupiahNumber(cartTotalHarga) %></span>
                    </div>
                </div>

                <form id="checkoutAllForm" action="<%= ctx %>/konsumen/reservasi/checkout" method="POST" class="<%= cartTotalQty > 0 ? "space-y-3" : "hidden space-y-3" %>"
                      data-verify-title="Verifikasi Checkout Seluruh Keranjang"
                      data-verify-message="Seluruh <%= cartTotalQty %> barang dari <%= groupCount %> warung di keranjang Anda akan dikunci stoknya untuk diambil langsung di masing-masing warung."
                      data-verify-summary="Total Pesanan: <%= cartTotalQty %> Barang (<%= groupCount %> Warung) | Total Estimasi Bayar: Rp <%= FormatUtil.rupiahNumber(cartTotalHarga) %>"
                      data-verify-button="Ya, Verifikasi &amp; Kunci Semua Stok">
                    <div>
                        <label class="block font-bold mb-1">Durasi Hold Ambil di Tempat</label>
                        <select name="durasi_menit" class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl font-semibold">
                            <option value="15">15 Menit</option>
                            <option value="30" selected>30 Menit (Disarankan)</option>
                            <option value="60">60 Menit</option>
                        </select>
                    </div>
                    <div>
                        <label class="block font-bold mb-1">Metode Pembayaran</label>
                        <select id="checkoutAllMetodeSelect" name="metode_bayar" class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl font-semibold">
                            <option value="Tunai / QRIS di Warung">Bayar di Warung (Tunai / QRIS Kasir)</option>
                            <option value="Bayar Tunai di Tempat">Bayar di Warung (Tunai di Tempat)</option>
                            <option value="QRIS di Warung">Bayar di Warung (QRIS Kasir)</option>
                        </select>
                    </div>
                    <p id="checkoutAllClosedWarning" class="<%= hasClosedStoreInCart ? "block" : "hidden" %> text-[11px] font-semibold text-[#E74C3C] bg-red-50 border border-red-200 rounded-xl px-3 py-2">
                        Ada warung di keranjang yang sedang tutup. Hapus barang dari warung tutup atau checkout per warung yang sedang buka.
                    </p>
                    <button id="checkoutAllBtn" type="submit" class="w-full py-3 bg-[#2C3E50] hover:bg-slate-700 text-white font-bold rounded-xl cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed transition shadow-sm inline-flex items-center justify-center gap-2" <%= hasClosedStoreInCart ? "disabled" : "" %>>
                        <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                            <path stroke-linecap="round" stroke-linejoin="round" d="M16.5 10.5V6.75a4.5 4.5 0 1 0-9 0v3.75m-.75 11.25h10.5a2.25 2.25 0 0 0 2.25-2.25v-6.75a2.25 2.25 0 0 0-2.25-2.25H6.75a2.25 2.25 0 0 0-2.25 2.25v6.75a2.25 2.25 0 0 0 2.25 2.25Z" />
                        </svg>
                        <span>Checkout Semua Keranjang (<span id="checkoutAllQty"><%= cartTotalQty %></span>)</span>
                    </button>
                </form>
            </div>
        </div>

    </div>

    <!-- ================= BAGIAN 2: TIKET RESERVASI AKTIF & RIWAYAT PICK-UP ================= -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-4 text-xs">
        <div class="flex flex-wrap items-center justify-between gap-2">
            <div>
                <h3 class="text-base font-extrabold text-[#2C3E50]">Tiket Reservasi &amp; Pesanan Pick-Up Saya</h3>
                <p class="text-gray-500 mt-0.5">Tunjukkan kode tiket berikut saat mengambil dan membayar barang di kasir warung lokal. Setelah pesanan selesai, tombol <b>Beri Ulasan</b> akan muncul otomatis untuk menilai produk dan toko.</p>
            </div>
            <div class="flex flex-wrap items-center gap-2">
                <% if (menungguUlasanCount > 0) { %>
                    <a href="<%= ctx %>/konsumen/ulasan" class="px-3 py-1 rounded-full bg-amber-100 text-amber-800 hover:bg-amber-200 font-bold transition">
                        <%= menungguUlasanCount %> Pesanan Menunggu Ulasan
                    </a>
                <% } %>
                <span class="px-3 py-1 rounded-full bg-slate-100 text-[#2C3E50] font-bold">
                    <%= reservations != null ? reservations.size() : 0 %> Tiket Tercatat
                </span>
            </div>
        </div>

        <% if (reservations != null && !reservations.isEmpty()) {
               for (Reservasi res : reservations) { %>
            <div class="p-4 bg-[#F5F5F5] rounded-xl border border-gray-200/80 flex flex-col sm:flex-row sm:items-center justify-between gap-3">
                <div class="space-y-1">
                    <div class="flex flex-wrap items-center gap-2">
                        <span class="bg-[#2C3E50] text-white font-mono font-bold px-2.5 py-0.5 rounded"><%= FormatUtil.esc(res.getKodeReservasi()) %></span>
                        <span class="font-extrabold text-sm text-[#2C3E50]"><%= res.getProduct() != null ? FormatUtil.esc(res.getProduct().getNama()) : "Produk" %> (<%= res.getJumlah() %> item)</span>

                        <% if ("ready".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-green-100 text-green-700 font-bold px-2.5 py-0.5 rounded">Siap Ambil di Warung</span>
                        <% } else if ("pending".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-yellow-100 text-yellow-800 font-bold px-2.5 py-0.5 rounded">Menunggu Konfirmasi Warung</span>
                        <% } else if ("completed".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-emerald-600 text-white font-bold px-2.5 py-0.5 rounded">Selesai Diambil</span>
                        <% } else if ("rejected".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-red-100 text-red-700 font-bold px-2.5 py-0.5 rounded">Ditolak Warung</span>
                        <% } else { %>
                            <span class="bg-gray-200 text-gray-600 font-bold px-2.5 py-0.5 rounded">Dibatalkan</span>
                        <% } %>

                        <% if ("completed".equalsIgnoreCase(res.getStatus())) { %>
                            <span class="bg-emerald-100 text-emerald-800 border border-emerald-200 font-bold px-2.5 py-0.5 rounded">Lunas di Warung</span>
                        <% } else { %>
                            <span class="bg-slate-200 text-[#2C3E50] font-bold px-2.5 py-0.5 rounded">Bayar di Warung</span>
                        <% } %>
                    </div>

                    <p class="text-gray-700">
                        Warung Tujuan: <b><%= res.getStore() != null ? FormatUtil.esc(res.getStore().getNama()) : "-" %></b>
                        <% if (res.getBatasAmbil() != null && res.isAktif()) { %>
                            &bull; Batas Ambil: <b><%= res.getBatasAmbilJamWib() %> WIB</b>
                        <% } %>
                    </p>
                    <p class="text-gray-600">
                        Total Bayar di Lokasi: <b class="text-[#E74C3C] text-sm">Rp <%= FormatUtil.rupiahNumber(res.getTotalHarga()) %></b> (<%= FormatUtil.esc(res.getMetodeBayar()) %>)
                    </p>
                </div>

                <% if (res.isAktif()) { %>
                    <div class="flex flex-wrap gap-2 shrink-0">
                        <form action="<%= ctx %>/konsumen/reservasi/selesai" method="POST"
                              data-verify-title="Konfirmasi Pengambilan &amp; Pembayaran"
                              data-verify-message="Konfirmasi bahwa Anda sudah menerima barang dan menyelesaikan pembayaran tiket <%= FormatUtil.esc(res.getKodeReservasi()) %> di warung."
                              data-verify-button="Ya, Pesanan Selesai">
                            <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                            <button type="submit" class="px-3.5 py-2 bg-green-600 hover:bg-green-700 text-white font-bold rounded-lg cursor-pointer transition inline-flex items-center gap-1.5">
                                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.5" stroke="currentColor" class="w-3.5 h-3.5">
                                    <path stroke-linecap="round" stroke-linejoin="round" d="m4.5 12.75 6 6 9-13.5" />
                                </svg>
                                <span>Selesai Ambil</span>
                            </button>
                        </form>

                        <form action="<%= ctx %>/konsumen/reservasi/batal" method="POST"
                              data-verify-title="Verifikasi Pembatalan Reservasi"
                              data-verify-message="Tiket reservasi <%= FormatUtil.esc(res.getKodeReservasi()) %> akan dibatalkan dan kuota stok dikembalikan ke etalase warung."
                              data-verify-button="Ya, Batalkan Tiket">
                            <input type="hidden" name="reservation_id" value="<%= res.getId() %>">
                            <button type="submit" class="px-3.5 py-2 bg-gray-300 hover:bg-gray-400 text-[#2C3E50] font-bold rounded-lg cursor-pointer transition">
                                Batalkan
                            </button>
                        </form>
                    </div>
                <% } else if (res.isBisaDiulas()) { %>
                    <div class="flex flex-wrap gap-2 shrink-0">
                        <a href="<%= ctx %>/konsumen/ulasan?reservation_id=<%= res.getId() %>"
                           class="px-4 py-2 bg-amber-500 hover:bg-amber-600 text-white font-bold rounded-lg transition inline-flex items-center gap-1.5 shadow-sm">
                            <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="currentColor" class="w-4 h-4">
                                <path fill-rule="evenodd" d="M10.788 3.21c.448-1.077 1.976-1.077 2.424 0l2.082 5.006 5.404.434c1.164.093 1.636 1.545.749 2.305l-4.117 3.527 1.257 5.273c.271 1.136-.964 2.033-1.96 1.425L12 18.354 7.373 21.18c-.996.608-2.231-.29-1.96-1.425l1.257-5.273-4.117-3.527c-.887-.76-.415-2.212.749-2.305l5.404-.434 2.082-5.005Z" clip-rule="evenodd" />
                            </svg>
                            <span>Beri Ulasan</span>
                        </a>
                    </div>
                <% } else if ("completed".equalsIgnoreCase(res.getStatus()) && res.isSudahDiulas()) { %>
                    <div class="flex flex-wrap gap-2 shrink-0">
                        <a href="<%= ctx %>/konsumen/ulasan"
                           class="px-3.5 py-2 bg-emerald-100 hover:bg-emerald-200 text-emerald-700 font-bold rounded-lg transition inline-flex items-center gap-1.5">
                            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.5" stroke="currentColor" class="w-3.5 h-3.5">
                                <path stroke-linecap="round" stroke-linejoin="round" d="m4.5 12.75 6 6 9-13.5" />
                            </svg>
                            <span>Sudah Diulas</span>
                        </a>
                    </div>
                <% } %>
            </div>
        <%     }
           } else { %>
            <div class="p-6 text-center bg-[#F5F5F5] rounded-xl text-gray-500">
                Belum ada tiket reservasi aktif.
            </div>
        <% } %>
    </div>

</section>

<div id="reservasiToast" hidden class="fixed right-5 bottom-6 z-40 max-w-sm rounded-xl bg-[#2C3E50] px-4 py-3 text-xs font-semibold text-white shadow-xl border border-white/10"></div>

<script>
(function () {
    const pendingItemOps = new Set();

    function formatRp(n) {
        return 'Rp ' + Number(n || 0).toLocaleString('id-ID');
    }

    function showToast(msg, isError) {
        const el = document.getElementById('reservasiToast');
        if (!el) return;
        el.textContent = msg;
        el.className = 'fixed right-5 bottom-6 z-40 max-w-sm rounded-xl px-4 py-3 text-xs font-semibold text-white shadow-xl border border-white/10 ' + (isError ? 'bg-[#E74C3C]' : 'bg-[#2C3E50]');
        el.hidden = false;
        clearTimeout(showToast._t);
        showToast._t = setTimeout(function () { el.hidden = true; }, 2600);
    }

    function syncNavbarBadges(totalQty) {
        const sbBadge = document.getElementById('sidebarCartBadge');
        const sbCount = document.getElementById('sidebarCartCount');
        if (sbBadge && sbCount) {
            sbCount.textContent = totalQty;
            sbBadge.classList.toggle('hidden', totalQty <= 0);
            sbBadge.classList.toggle('inline-flex', totalQty > 0);
        }

        const hdText = document.getElementById('headerCartText');
        const hdDot = document.getElementById('headerCartDot');
        if (hdText && hdDot) {
            hdText.textContent = totalQty > 0 ? (totalQty + ' di Reservasi') : 'Reservasi';
            hdDot.classList.toggle('hidden', totalQty <= 0);
            hdDot.classList.toggle('block', totalQty > 0);
        }
    }

    function syncCheckoutAllState() {
        const storeCards = Array.from(document.querySelectorAll('[data-cart-store-card]'));
        const hasClosedStore = storeCards.some(function (card) {
            return card.getAttribute('data-store-open') !== '1';
        });
        const checkoutAllWarn = document.getElementById('checkoutAllClosedWarning');
        if (checkoutAllWarn) {
            checkoutAllWarn.classList.toggle('hidden', !hasClosedStore);
            checkoutAllWarn.classList.toggle('block', hasClosedStore);
        }
        const checkoutAllBtn = document.getElementById('checkoutAllBtn');
        if (checkoutAllBtn) {
            checkoutAllBtn.disabled = hasClosedStore;
        }
    }

    function syncSummaryUI(payload) {
        const totalQty = Number(payload.total_qty || 0);
        const totalPrice = Number(payload.total_price || 0);
        const storesCount = Number(payload.stores_count || 0);

        syncNavbarBadges(totalQty);

        const alertBanner = document.getElementById('cartAlertBanner');
        if (alertBanner) {
            alertBanner.classList.toggle('hidden', totalQty <= 0);
            alertBanner.classList.toggle('flex', totalQty > 0);
        }
        const alertQty = document.getElementById('cartAlertQty');
        if (alertQty) alertQty.textContent = totalQty;
        const alertStores = document.getElementById('cartAlertStores');
        if (alertStores) alertStores.textContent = storesCount;
        const alertTotal = document.getElementById('cartAlertTotal');
        if (alertTotal) alertTotal.textContent = formatRp(totalPrice);

        const headingQty = document.getElementById('cartHeadingQty');
        if (headingQty) headingQty.textContent = totalQty;

        const sumStores = document.getElementById('summaryStoreCount');
        if (sumStores) sumStores.textContent = storesCount;
        const sumQty = document.getElementById('summaryTotalQty');
        if (sumQty) sumQty.textContent = totalQty;
        const sumHarga = document.getElementById('summaryTotalHarga');
        if (sumHarga) sumHarga.textContent = formatRp(totalPrice);

        const checkoutAllForm = document.getElementById('checkoutAllForm');
        const checkoutAllQty = document.getElementById('checkoutAllQty');
        if (checkoutAllQty) checkoutAllQty.textContent = totalQty;
        if (checkoutAllForm) {
            checkoutAllForm.classList.toggle('hidden', totalQty <= 0);
            checkoutAllForm.setAttribute(
                'data-verify-message',
                'Seluruh ' + totalQty + ' barang dari ' + storesCount + ' warung di keranjang Anda akan dikunci stoknya untuk diambil langsung di masing-masing warung.'
            );
            checkoutAllForm.setAttribute(
                'data-verify-summary',
                'Total Pesanan: ' + totalQty + ' Barang (' + storesCount + ' Warung) | Total Estimasi Bayar: ' + formatRp(totalPrice)
            );
        }

        const emptyBox = document.getElementById('emptyCartBox');
        if (emptyBox) {
            emptyBox.classList.toggle('hidden', totalQty > 0);
            emptyBox.classList.toggle('block', totalQty <= 0);
        }

        if (payload.store_id !== undefined) {
            const storeCard = document.querySelector('[data-cart-store-card="' + payload.store_id + '"]');
            if (storeCard) {
                if (payload.store_empty) {
                    storeCard.remove();
                } else {
                    const storeSubEl = storeCard.querySelector('[data-store-subtotal="' + payload.store_id + '"]');
                    if (storeSubEl) storeSubEl.textContent = formatRp(payload.store_subtotal);

                    const storeForm = storeCard.querySelector('[data-store-checkout-form="' + payload.store_id + '"]');
                    const storeName = storeCard.getAttribute('data-store-name') || 'Warung';
                    if (storeForm) {
                        storeForm.setAttribute(
                            'data-verify-message',
                            'Stok ' + payload.store_qty + ' barang di ' + storeName + ' akan langsung dikunci sesuai durasi hold yang Anda pilih. Pastikan Anda datang ke warung tepat waktu.'
                        );
                        storeForm.setAttribute(
                            'data-verify-summary',
                            'Warung: ' + storeName + ' | Total Barang: ' + payload.store_qty + ' item | Total Bayar: ' + formatRp(payload.store_subtotal)
                        );
                    }
                }
            }
        }

        syncCheckoutAllState();
    }

    function setRowLoading(itemId, isLoading) {
        const row = document.querySelector('[data-cart-item-row="' + itemId + '"]');
        if (!row) return;
        row.classList.toggle('opacity-60', isLoading);
        row.querySelectorAll('button[type="submit"]').forEach(function (btn) {
            if (isLoading) {
                btn.dataset.prevDisabled = btn.disabled ? '1' : '0';
                btn.disabled = true;
            } else if (btn.dataset.prevDisabled !== '1') {
                btn.disabled = false;
            }
        });
    }

    document.addEventListener('submit', async function (e) {
        const form = e.target;
        if (!(form instanceof HTMLFormElement)) return;
        const actionType = form.getAttribute('data-ajax-cart');
        if (!actionType) return;

        e.preventDefault();

        const itemId = form.getAttribute('data-item-id');
        if (!itemId || pendingItemOps.has(itemId)) return;
        pendingItemOps.add(itemId);
        setRowLoading(itemId, true);

        try {
            const params = new URLSearchParams(new FormData(form));
            const res = await fetch(form.action, {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8',
                    'Accept': 'application/json',
                    'X-Requested-With': 'XMLHttpRequest'
                },
                body: params.toString()
            });

            const payload = await res.json();
            if (!res.ok || !payload.ok) {
                showToast(payload.message || 'Gagal memperbarui keranjang.', true);
                setRowLoading(itemId, false);
                return;
            }

            if (actionType === 'update') {
                const qtyEl = document.querySelector('[data-item-qty="' + itemId + '"]');
                if (qtyEl) qtyEl.textContent = payload.jumlah;

                const subEl = document.querySelector('[data-item-subtotal="' + itemId + '"]');
                if (subEl) subEl.textContent = formatRp(payload.item_subtotal);

                const decInput = document.querySelector('[data-dec-input="' + itemId + '"]');
                if (decInput) decInput.value = Math.max(1, payload.jumlah - 1);

                const incInput = document.querySelector('[data-inc-input="' + itemId + '"]');
                if (incInput) incInput.value = payload.jumlah + 1;

                const row = document.querySelector('[data-cart-item-row="' + itemId + '"]');
                if (row) row.classList.remove('opacity-60');

                const decBtn = document.querySelector('[data-dec-btn="' + itemId + '"]');
                if (decBtn) decBtn.disabled = payload.jumlah <= 1;

                const incBtn = document.querySelector('[data-inc-btn="' + itemId + '"]');
                if (incBtn) incBtn.disabled = payload.jumlah >= payload.max_stok;

                const delBtn = document.querySelector('[data-del-btn="' + itemId + '"]');
                if (delBtn) delBtn.disabled = false;
            } else if (actionType === 'delete') {
                const row = document.querySelector('[data-cart-item-row="' + itemId + '"]');
                if (row) row.remove();
            }

            syncSummaryUI(payload);
            showToast(payload.message || 'Keranjang diperbarui.', false);
        } catch (err) {
            showToast('Terjadi kendala jaringan saat memperbarui keranjang.', true);
            setRowLoading(itemId, false);
        } finally {
            pendingItemOps.delete(itemId);
        }
    });
})();
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
