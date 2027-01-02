<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="model.Produk" %>
<%@ page import="model.Reservasi" %>
<%@ page import="model.Store" %>
<%@ page import="model.Ulasan" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Ulasan Komunitas & Voting Stok");
    String ctx = request.getContextPath();
    List<Store> stores = (List<Store>) request.getAttribute("stores");
    List<Produk> productsForVote = (List<Produk>) request.getAttribute("productsForVote");
    List<Ulasan> reviews = (List<Ulasan>) request.getAttribute("reviews");
    List<Reservasi> unreviewedTransactions = (List<Reservasi>) request.getAttribute("unreviewedTransactions");
    Integer selectedStoreObj = (Integer) request.getAttribute("selectedStoreId");
    int selectedStoreId = selectedStoreObj != null ? selectedStoreObj : 0;
    Integer selectedResObj = (Integer) request.getAttribute("selectedReservationId");
    int selectedReservationId = selectedResObj != null ? selectedResObj : 0;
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
                        <div class="flex flex-wrap items-center gap-1.5">
                            <span class="inline-block px-2 py-0.5 rounded text-[11px] font-semibold <%= rev.isAkuratSesuai() ? "badge-emerald bg-emerald-100 text-emerald-700" : "badge-amber bg-amber-100 text-amber-800" %>">
                                <%= FormatUtil.esc(rev.getStatusAkurasi()) %>
                            </span>
                            <% if (rev.getKodeReservasi() != null && !rev.getKodeReservasi().isEmpty()) { %>
                                <span class="inline-block px-2 py-0.5 rounded text-[11px] font-bold badge-blue bg-blue-100 text-blue-800">
                                    Transaksi Terverifikasi &bull; <%= FormatUtil.esc(rev.getKodeReservasi()) %>
                                </span>
                            <% } %>
                            <% if (rev.getProduct() != null) { %>
                                <span class="inline-block px-2 py-0.5 rounded text-[11px] font-semibold badge-slate bg-slate-200 text-slate-700">
                                    Produk: <%= FormatUtil.esc(rev.getProduct().getNama()) %>
                                    <% if (rev.getRatingProduk() != null) { %>
                                        &bull; <b class="text-amber-600">&starf; <%= rev.getRatingProduk() %>.0</b>
                                    <% } %>
                                </span>
                            <% } %>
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
            <form id="ulasanPageForm" action="<%= ctx %>/konsumen/ulasan/store" method="POST" onsubmit="return validateUlasanPageForm()" class="space-y-3.5 text-xs">
                <input type="hidden" name="redirect_to" value="ulasan">
                <input type="hidden" name="rating_target" id="ulasanRatingTarget" value="toko_produk">
                <% if (unreviewedTransactions != null && !unreviewedTransactions.isEmpty()) { %>
                    <div class="p-3 rounded-xl surface-muted bg-slate-50/90 border border-slate-200 space-y-2.5">
                        <label for="ulasanResSelect" class="block font-bold text-[#2C3E50]">Pilih dari Riwayat Transaksi Selesai (Opsional)</label>
                        <select name="reservation_id" id="ulasanResSelect" onchange="onSelectUlasanTransaksi()"
                                class="w-full p-2.5 bg-white border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                            <option value="0" data-store-id="0">-- Ulasan Umum Tanpa Transaksi --</option>
                            <% for (Reservasi trx : unreviewedTransactions) {
                                   String pNm = trx.getProduct() != null ? trx.getProduct().getNama() : "Produk";
                                   String sNm = trx.getStore() != null ? trx.getStore().getNama() : "Warung";
                            %>
                                <option value="<%= trx.getId() %>"
                                        data-store-id="<%= trx.getStoreId() %>"
                                        <%= selectedReservationId == trx.getId() ? "selected" : "" %>>
                                    <%= FormatUtil.esc(trx.getKodeReservasi()) %> — <%= FormatUtil.esc(pNm) %> (<%= FormatUtil.esc(sNm) %>)
                                </option>
                            <% } %>
                        </select>
                        <div id="ulasanTargetWrap" class="hidden space-y-1.5 pt-1">
                            <div class="flex items-center justify-between gap-2">
                                <p class="font-bold text-[#2C3E50]">Centang bagian yang ingin dinilai</p>
                                <span id="ulasanTargetHint" class="hidden text-[11px] font-semibold text-red-600">Minimal pilih satu</span>
                            </div>
                            <div class="flex flex-wrap gap-3">
                                <label class="inline-flex items-center gap-2 px-3 py-2 rounded-xl bg-white border border-slate-200 cursor-pointer select-none font-semibold text-[#2C3E50]">
                                    <input type="checkbox" id="ulasanCheckToko" checked onchange="syncUlasanTargets('toko')"
                                           class="w-4 h-4 rounded accent-[#E74C3C] cursor-pointer">
                                    <span>Pelayanan Toko</span>
                                </label>
                                <label class="inline-flex items-center gap-2 px-3 py-2 rounded-xl bg-white border border-slate-200 cursor-pointer select-none font-semibold text-[#2C3E50]">
                                    <input type="checkbox" id="ulasanCheckProduk" checked onchange="syncUlasanTargets('produk')"
                                           class="w-4 h-4 rounded accent-[#E74C3C] cursor-pointer">
                                    <span>Kualitas Produk</span>
                                </label>
                            </div>
                        </div>
                    </div>
                <% } %>

                <div>
                    <label class="block font-bold mb-1">Pilih Nama Toko / Warung</label>
                    <select name="store_id" id="ulasanStoreSelect" required class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                        <% if (stores != null) {
                               for (Store st : stores) { %>
                            <option value="<%= st.getId() %>" <%= selectedStoreId == st.getId() ? "selected" : "" %>>
                                <%= FormatUtil.esc(st.getNama()) %> (Radius <%= st.getJarakMeter() %>m)
                            </option>
                        <%     }
                           } %>
                    </select>
                </div>

                <div id="ulasanAkurasiWrap">
                    <label class="block font-bold mb-1">Status Akurasi Stok Saat Didatangi</label>
                    <select name="status_akurasi" id="ulasanAkurasiSelect" required class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                        <option value="Stok & Harga Akurat Sesuai Aplikasi">Stok &amp; Harga Akurat Sesuai Aplikasi</option>
                        <option value="Laporan: Tertulis Tersedia tapi Barang Habis (Stok Fiktif)">Laporan: Tertulis Tersedia tapi Barang Habis (Stok Fiktif)</option>
                        <option value="Laporan: Harga di Kasir Berbeda dengan Aplikasi">Laporan: Harga di Kasir Berbeda dengan Aplikasi</option>
                    </select>
                </div>

                <div id="ulasanRatingTokoWrap">
                    <label class="block font-bold mb-1">Rating Pelayanan Toko</label>
                    <select name="rating" id="ulasanRatingTokoSelect" onchange="renderUlasanQuickTags(false)" required class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                        <option value="5">5.0 - Sangat Memuaskan</option>
                        <option value="4">4.0 - Baik</option>
                        <option value="3">3.0 - Cukup</option>
                        <option value="2">2.0 - Kurang Akurat</option>
                        <option value="1">1.0 - Mengecewakan</option>
                    </select>
                </div>

                <div id="ulasanRatingProdukWrap" class="hidden">
                    <label class="block font-bold mb-1">Rating Kualitas Produk</label>
                    <select name="rating_produk" id="ulasanRatingProdukSelect" onchange="renderUlasanQuickTags(false)" class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none">
                        <option value="5">5.0 - Sangat Memuaskan</option>
                        <option value="4">4.0 - Baik</option>
                        <option value="3">3.0 - Cukup</option>
                        <option value="2">2.0 - Kurang Baik</option>
                        <option value="1">1.0 - Mengecewakan</option>
                    </select>
                </div>

                <div class="space-y-2">
                    <p id="ulasanTagsTitle" class="font-bold text-[#2C3E50]">Apa yang bikin kamu puas?</p>
                    <div id="ulasanTagsContainer" class="flex flex-wrap gap-2"></div>
                </div>

                <div>
                    <label class="block font-bold mb-1">Ulasan Tambahan <span class="font-normal text-slate-400">(opsional jika sudah centang tag)</span></label>
                    <textarea id="ulasanKomentarInput" name="komentar" rows="4" placeholder="Tuliskan ulasan pelayanan warung atau detail laporan stok..."
                              class="w-full p-3 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:bg-white focus:outline-none"></textarea>
                    <p id="ulasanFormError" class="hidden text-[11px] font-semibold text-red-600 mt-1">Pilih minimal 1 tag checkbox di atas atau tulis ulasan singkat.</p>
                </div>

                <button type="submit" class="w-full py-3 bg-[#E74C3C] hover:bg-red-700 text-white font-bold rounded-xl cursor-pointer transition shadow-sm">
                    Kirim Ulasan / Laporan Stok
                </button>
            </form>
        </div>

    </div>

</section>

<script>
const ULASAN_TAGS_POSITIVE = [
    "Pelayanan ramah",
    "Stok sesuai aplikasi",
    "Harga pas & jujur",
    "Proses ambil cepat",
    "Kualitas produk baik",
    "Kemasan rapi & aman"
];

const ULASAN_TAGS_IMPROVE = [
    "Stok tidak sesuai aplikasi",
    "Harga berbeda di kasir",
    "Respon / antrean lambat",
    "Kualitas produk kurang baik",
    "Kemasan rusak / kurang rapi",
    "Pelayanan kurang ramah"
];

let ulasanTagSentiment = null;

function renderUlasanQuickTags(forceReset) {
    const resSel = document.getElementById("ulasanResSelect");
    const hasTrx = resSel && Number(resSel.value || 0) > 0;
    const chkToko = document.getElementById("ulasanCheckToko");
    const chkProduk = document.getElementById("ulasanCheckProduk");
    const rToko = Number(document.getElementById("ulasanRatingTokoSelect")?.value || 5);
    const rProd = Number(document.getElementById("ulasanRatingProdukSelect")?.value || 5);

    const activeScores = [];
    if (!hasTrx || (chkToko && chkToko.checked)) activeScores.push(rToko);
    if (hasTrx && chkProduk && chkProduk.checked) activeScores.push(rProd);
    const minScore = activeScores.length > 0 ? Math.min(...activeScores) : 5;
    const isPositive = minScore >= 4;

    if (!forceReset && ulasanTagSentiment === isPositive) return;
    ulasanTagSentiment = isPositive;

    const titleEl = document.getElementById("ulasanTagsTitle");
    const boxEl = document.getElementById("ulasanTagsContainer");
    if (titleEl) {
        titleEl.textContent = isPositive ? "Apa yang bikin kamu puas?" : "Apa yang perlu diperbaiki?";
    }
    if (!boxEl) return;

    boxEl.innerHTML = "";
    const tags = isPositive ? ULASAN_TAGS_POSITIVE : ULASAN_TAGS_IMPROVE;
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
            const errEl = document.getElementById("ulasanFormError");
            if (errEl) errEl.classList.add("hidden");

            const form = document.getElementById("ulasanPageForm");
            const sel = document.getElementById("ulasanAkurasiSelect");
            if (form && sel) {
                const checked = Array.from(form.querySelectorAll('input[name="review_tags"]:checked')).map((el) => el.value);
                if (checked.includes("Stok tidak sesuai aplikasi")) {
                    sel.value = "Laporan: Tertulis Tersedia tapi Barang Habis (Stok Fiktif)";
                } else if (checked.includes("Harga berbeda di kasir")) {
                    sel.value = "Laporan: Harga di Kasir Berbeda dengan Aplikasi";
                } else {
                    sel.value = "Stok & Harga Akurat Sesuai Aplikasi";
                }
            }
        };

        const txt = document.createElement("span");
        txt.textContent = tag;
        lbl.appendChild(cb);
        lbl.appendChild(txt);
        boxEl.appendChild(lbl);
    });
}

function syncUlasanTargets(lastClicked) {
    const resSel = document.getElementById("ulasanResSelect");
    const chkToko = document.getElementById("ulasanCheckToko");
    const chkProduk = document.getElementById("ulasanCheckProduk");
    const targetInput = document.getElementById("ulasanRatingTarget");
    const tokoWrap = document.getElementById("ulasanRatingTokoWrap");
    const prodWrap = document.getElementById("ulasanRatingProdukWrap");
    const hintEl = document.getElementById("ulasanTargetHint");
    const hasTrx = resSel && Number(resSel.value || 0) > 0;

    if (!hasTrx) {
        if (targetInput) targetInput.value = "toko";
        if (tokoWrap) tokoWrap.classList.remove("hidden");
        if (prodWrap) prodWrap.classList.add("hidden");
        renderUlasanQuickTags(false);
        return;
    }

    if (chkToko && chkProduk) {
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
        if (tokoWrap) tokoWrap.classList.toggle("hidden", !chkToko.checked);
        if (prodWrap) prodWrap.classList.toggle("hidden", !chkProduk.checked);
    }
    renderUlasanQuickTags(false);
}

function onSelectUlasanTransaksi() {
    const resSel = document.getElementById("ulasanResSelect");
    const storeSel = document.getElementById("ulasanStoreSelect");
    const targetWrap = document.getElementById("ulasanTargetWrap");
    const akurasiWrap = document.getElementById("ulasanAkurasiWrap");
    const hasTrx = resSel && Number(resSel.value || 0) > 0;

    if (targetWrap) targetWrap.classList.toggle("hidden", !hasTrx);
    if (akurasiWrap) akurasiWrap.classList.toggle("hidden", hasTrx);
    if (hasTrx && storeSel) {
        const opt = resSel.options[resSel.selectedIndex];
        const sid = opt ? opt.getAttribute("data-store-id") : null;
        if (sid && Number(sid) > 0) {
            storeSel.value = sid;
        }
    }
    syncUlasanTargets("toko");
}

function validateUlasanPageForm() {
    const form = document.getElementById("ulasanPageForm");
    const komentar = document.getElementById("ulasanKomentarInput");
    const errEl = document.getElementById("ulasanFormError");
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

document.addEventListener("DOMContentLoaded", () => {
    onSelectUlasanTransaksi();
    renderUlasanQuickTags(true);
});
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
