<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<!-- ================= MODAL VERIFIKASI 2 TAHAP (2-STEP VERIFICATION) ================= -->
<dialog id="twoStepModal" class="w-[calc(100%-24px)] max-w-md rounded-2xl bg-white p-0 text-[#2C3E50] backdrop:bg-black/60 shadow-2xl border border-gray-200">
    <div class="px-5 py-4 bg-[#2C3E50] text-white rounded-t-2xl flex items-center justify-between">
        <div class="flex items-center gap-2.5">
            <span class="w-8 h-8 rounded-xl bg-[#E74C3C] flex items-center justify-center shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M9 12.75 11.25 15 15 9.75m-3-7.036A11.959 11.959 0 0 1 3.598 6 11.99 11.99 0 0 0 3 9.749c0 5.592 3.824 10.29 9 11.623 5.176-1.332 9-6.03 9-11.622 0-1.31-.21-2.571-.598-3.751h-.152c-3.196 0-6.1-1.248-8.25-3.285Z" />
                </svg>
            </span>
            <div>
                <p class="text-[10px] uppercase tracking-wider text-slate-300 font-bold">Konfirmasi Keamanan Tahap 2</p>
                <h3 id="twoStepTitle" class="text-sm font-extrabold">Verifikasi Tindakan Penting</h3>
            </div>
        </div>
        <button type="button" id="twoStepCloseBtn" class="text-slate-300 hover:text-white cursor-pointer">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 18 18 6M6 6l12 12" />
            </svg>
        </button>
    </div>

    <div class="p-5 space-y-4 text-xs">
        <p id="twoStepMessage" class="text-gray-600 leading-relaxed"></p>

        <div id="twoStepSummary" class="hidden p-3.5 rounded-xl bg-[#F5F5F5] border border-gray-200 space-y-1.5 text-xs"></div>

        <label class="flex items-start gap-2.5 p-3 rounded-xl bg-[#fdecea]/60 border border-[#E74C3C]/25 cursor-pointer select-none">
            <input type="checkbox" id="twoStepCheck" class="accent-[#E74C3C] w-4 h-4 mt-0.5 shrink-0">
            <span class="font-semibold text-[#2C3E50] leading-snug">
                Saya telah memeriksa kembali detail di atas dan yakin ingin melanjutkan tindakan ini.
            </span>
        </label>

        <div class="flex items-center justify-end gap-2 pt-1">
            <button type="button" id="twoStepCancelBtn" class="px-4 py-2.5 rounded-xl border border-gray-300 font-bold text-[#2C3E50] hover:bg-gray-100 cursor-pointer transition">
                Periksa Kembali
            </button>
            <button type="button" id="twoStepConfirmBtn" disabled
                    class="px-4 py-2.5 rounded-xl bg-[#E74C3C] hover:bg-red-700 text-white font-bold cursor-pointer disabled:opacity-40 disabled:cursor-not-allowed transition shadow-sm">
                Ya, Verifikasi &amp; Lanjutkan
            </button>
        </div>
    </div>
</dialog>

<!-- ================= MODAL BANTUAN WARUNG 24/7 ================= -->
<dialog id="bantuanModal" class="w-[calc(100%-24px)] max-w-md rounded-2xl bg-white p-0 text-[#2C3E50] backdrop:bg-black/60 shadow-2xl border border-gray-200">
    <div class="px-5 py-4 bg-[#2C3E50] text-white rounded-t-2xl flex items-center justify-between">
        <div class="flex items-center gap-2.5">
            <span class="w-8 h-8 rounded-xl bg-[#E74C3C] flex items-center justify-center shrink-0">
                <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4">
                    <path stroke-linecap="round" stroke-linejoin="round" d="M2.25 6.75c0 8.284 6.716 15 15 15h2.25a2.25 2.25 0 0 0 2.25-2.25v-1.372c0-.516-.351-.966-.852-1.091l-4.423-1.106c-.44-.11-.902.055-1.173.417l-.97 1.293c-.282.376-.769.542-1.21.38a12.035 12.035 0 0 1-7.143-7.143c-.162-.441.004-.928.38-1.21l1.293-.97c.363-.271.527-.734.417-1.173L6.963 3.102a1.125 1.125 0 0 0-1.091-.852H4.5A2.25 2.25 0 0 0 2.25 4.5v2.25Z" />
                </svg>
            </span>
            <div>
                <h3 class="text-sm font-extrabold">Pusat Bantuan WarLok 24/7</h3>
                <p class="text-[11px] text-slate-300">Dukungan Konsumen &amp; Mitra Warung Lokal</p>
            </div>
        </div>
        <button type="button" onclick="document.getElementById('bantuanModal').close()" class="text-slate-300 hover:text-white cursor-pointer">
            <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2.2" stroke="currentColor" class="w-4 h-4">
                <path stroke-linecap="round" stroke-linejoin="round" d="M6 18 18 6M6 6l12 12" />
            </svg>
        </button>
    </div>
    <div class="p-5 space-y-3 text-xs">
        <div class="p-3.5 rounded-xl bg-[#F5F5F5] border border-gray-200 space-y-1">
            <p class="font-extrabold text-[#2C3E50]">Layanan Bantuan Operasional</p>
            <p class="text-gray-600">Email Resmi: <b>support@warlok-kampus.id</b></p>
            <p class="text-gray-600">Hotline Kampus: <b>(022) 7564-108 (24 Jam)</b></p>
        </div>
        <div class="p-3.5 rounded-xl bg-[#F5F5F5] border border-gray-200 space-y-1">
            <p class="font-extrabold text-[#2C3E50]">Panduan Singkat</p>
            <p class="text-gray-600">1. Gunakan pintasan <b>Ctrl + (+)</b> / <b>Ctrl + (-)</b> atau <b>Ctrl + Scroll Mouse Atas/Bawah</b> untuk memperbesar maupun memperkecil ukuran font secara otomatis (<b>Ctrl + 0</b> untuk reset).</p>
            <p class="text-gray-600">2. Anda dapat mengubah peran akun (Konsumen / Merchant) kapan saja melalui menu <b>Profil &amp; Pengaturan Akun</b>.</p>
            <p class="text-gray-600">3. Reservasi barang mengunci stok warung sesuai durasi hold yang Anda pilih saat checkout.</p>
        </div>
        <div class="text-right pt-1">
            <button type="button" onclick="document.getElementById('bantuanModal').close()" class="px-4 py-2 rounded-xl bg-[#2C3E50] text-white font-bold cursor-pointer">
                Tutup Bantuan
            </button>
        </div>
    </div>
</dialog>

<!-- Indikator Ringkas Skala Font (Muncul Sesaat Saat Ctrl + (+)/(-) atau Ctrl + Scroll) -->
<div id="warlokFontScaleHud"
     aria-live="polite"
     class="pointer-events-none fixed bottom-5 right-5 z-50 hidden items-center gap-2 rounded-xl bg-[#2C3E50] px-3.5 py-2 text-xs font-bold text-white shadow-xl border border-white/15 transition-opacity duration-200 opacity-0">
    <svg xmlns="http://www.w3.org/2000/svg" fill="none" viewBox="0 0 24 24" stroke-width="2" stroke="currentColor" class="w-4 h-4 text-[#ff8a7e] shrink-0">
        <path stroke-linecap="round" stroke-linejoin="round" d="m21 21-5.197-5.197m0 0A7.5 7.5 0 1 0 5.196 5.196a7.5 7.5 0 0 0 10.607 10.607ZM10.5 7.5v6m3-3h-6" />
    </svg>
    <span id="warlokFontScaleText">Ukuran Font: 100%</span>
</div>

<script src="<%= request.getContextPath() %>/assets/js/warlok-oop.js"></script>
