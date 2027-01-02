<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="model.Store" %>
<%@ page import="model.User" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Profil, Identitas & Role Akun Konsumen");
    String ctx = request.getContextPath();
    User user = (User) request.getAttribute("user");
    String avatarUrl = user != null ? user.getAvatarUrl(ctx) : null;
    String rawFoto = (user != null && user.getFotoProfil() != null) ? user.getFotoProfil() : "";
    String externalFotoUrl = rawFoto.startsWith("http") ? rawFoto : "";
    Store userStore = user != null ? user.getStore() : null;
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Profil & Pengaturan Role -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200">
        <span class="px-2.5 py-1 rounded-full bg-[#fdecea] text-[#E74C3C] text-[10px] font-extrabold uppercase tracking-wider">Pengaturan Akun</span>
        <h2 class="text-2xl font-extrabold text-[#2C3E50] mt-1.5">Profil, Identitas &amp; Pengaturan Peran Akun</h2>
        <p class="text-sm text-gray-500">Kelola foto profil, alamat kos sekitar kampus, serta pengaturan peran akun (Konsumen / beralih menjadi Merchant Warung tanpa menunggu verifikasi Admin).</p>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 text-xs">

        <!-- Form Update Profil & Ganti Role Konsumen (Col-Span-7) -->
        <div class="lg:col-span-7 bg-white p-6 rounded-2xl border border-gray-200">
            <h3 class="text-base font-extrabold text-[#2C3E50] mb-4">Form Pembaruan Profil &amp; Pengaturan User Role</h3>

            <form action="<%= ctx %>/konsumen/profil/update" method="POST" enctype="multipart/form-data" class="space-y-4"
                  data-verify-title="Verifikasi Perubahan Profil &amp; Role Akun"
                  data-verify-message="Pastikan data profil dan pilihan peran akun (User Role) Anda sudah sesuai sebelum disimpan."
                  data-verify-button="Ya, Simpan Pengaturan Akun">

                <!-- Pengaturan User Role -->
                <div class="p-4 rounded-xl bg-[#fdecea]/50 border border-[#E74C3C]/25 space-y-2.5">
                    <div>
                        <label class="block font-extrabold text-[#2C3E50] mb-1">Peran Pengguna Aktif (User Role)</label>
                        <select id="konsumenRoleSelect" name="role" onchange="toggleTokoUpgradeField()"
                                class="w-full p-2.5 bg-white border border-gray-300 rounded-xl font-bold text-[#2C3E50] focus:border-[#E74C3C] focus:outline-none">
                            <option value="konsumen" selected>Konsumen (Mahasiswa / Pembeli Sekitar Kos)</option>
                            <option value="merchant">Beralih menjadi Merchant (Buka / Kelola Toko Warung Lokal)</option>
                        </select>
                        <p class="text-[11px] text-gray-500 mt-1">Peralihan ke Merchant langsung aktif otomatis tanpa menunggu persetujuan Admin.</p>
                    </div>

                    <div id="namaTokoUpgradeBox" class="hidden">
                        <label class="block font-bold text-[#E74C3C] mb-1">Nama Toko / Warung Anda</label>
                        <input type="text" name="nama_toko" value="<%= userStore != null ? FormatUtil.esc(userStore.getNama()) : "" %>"
                               placeholder="Contoh: Warung Sembako <%= user != null ? FormatUtil.esc(user.getNama()) : "" %>"
                               class="w-full p-2.5 bg-white border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                    <div>
                        <label class="block font-bold mb-1">Nama Lengkap</label>
                        <input type="text" name="name" value="<%= user != null ? FormatUtil.esc(user.getNama()) : "" %>" required
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>

                    <div>
                        <label class="block font-bold mb-1">Alamat Email</label>
                        <input type="email" name="email" value="<%= user != null ? FormatUtil.esc(user.getEmail()) : "" %>" required
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                    <div>
                        <label class="block font-bold mb-1">Nomor Identitas (NIM / KTP)</label>
                        <input type="text" name="no_identitas" value="<%= user != null ? FormatUtil.esc(user.getNoIdentitas()) : "" %>" required
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                    <div>
                        <label class="block font-bold mb-1">Password Saat Ini <span class="text-gray-400 font-normal">(wajib jika ganti email/password)</span></label>
                        <input type="password" name="current_password" placeholder="Masukkan password saat ini"
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                    <div>
                        <label class="block font-bold mb-1">Password Baru (Opsional, min. 8 karakter)</label>
                        <input type="password" name="password_baru" placeholder="Kosongkan jika tidak diganti"
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                    <div>
                        <label class="block font-bold mb-1">Konfirmasi Password Baru</label>
                        <input type="password" name="password_baru_confirmation" placeholder="Ulangi password baru"
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                </div>

                <div>
                    <label class="block font-bold mb-1">Alamat Kos / Titik Lokasi Sekitar Kampus</label>
                    <input type="text" name="alamat" value="<%= user != null ? FormatUtil.esc(user.getAlamat()) : "" %>" required
                           class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                </div>

                <!-- Foto Profil: Upload JPG atau Link URL -->
                <div class="p-4 rounded-xl bg-[#F5F5F5] border border-gray-200 space-y-2.5">
                    <label class="block font-bold text-[#2C3E50]">Foto Profil Akun (Upload JPG/PNG atau Link URL)</label>
                    <input type="file" name="foto_profil_file" accept=".jpg,.jpeg,.png,.webp"
                           class="w-full text-[11px] file:mr-2.5 file:py-1.5 file:px-3 file:rounded-lg file:border-0 file:font-bold file:bg-[#2C3E50] file:text-white cursor-pointer" />
                    <input type="url" name="foto_profil_url" value="<%= FormatUtil.esc(externalFotoUrl) %>"
                           placeholder="Atau tempel link URL foto profil (https://...)"
                           class="w-full p-2.5 bg-white border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                </div>

                <button type="submit" class="w-full py-3 bg-[#2C3E50] hover:bg-slate-700 text-white font-bold rounded-xl cursor-pointer transition shadow-sm">
                    Simpan Profil &amp; Pengaturan Role
                </button>
            </form>
        </div>

        <!-- Ringkasan Kartu Akun Konsumen (Col-Span-5) -->
        <div class="lg:col-span-5 bg-white p-6 rounded-2xl border border-gray-200 space-y-4 h-fit">
            <h3 class="text-base font-extrabold text-[#2C3E50]">Ringkasan Identitas Akun</h3>

            <div class="flex items-center gap-4 p-4 rounded-2xl bg-[#F5F5F5] border border-gray-200">
                <% if (avatarUrl != null && !avatarUrl.isEmpty()) { %>
                    <img src="<%= FormatUtil.esc(avatarUrl) %>" alt="<%= FormatUtil.esc(user.getNama()) %>" class="w-14 h-14 rounded-full object-cover border-2 border-[#E74C3C]">
                <% } else { %>
                    <div class="w-14 h-14 rounded-full bg-[#2C3E50] text-white flex items-center justify-center text-lg font-extrabold shrink-0">
                        <%= user != null ? FormatUtil.esc(user.getInitial()) : "U" %>
                    </div>
                <% } %>
                <div class="min-w-0">
                    <p class="font-extrabold text-sm text-[#2C3E50] truncate"><%= user != null ? FormatUtil.esc(user.getNama()) : "-" %></p>
                    <p class="text-gray-500 truncate">@<%= user != null ? FormatUtil.esc(user.getUsername()) : "-" %></p>
                    <span class="inline-block mt-1 px-2 py-0.5 rounded bg-emerald-100 text-emerald-700 text-[10px] font-bold uppercase">
                        Konsumen Aktif
                    </span>
                </div>
            </div>

            <div class="p-4 bg-[#F5F5F5] rounded-2xl space-y-2 border border-gray-200">
                <p class="text-gray-700">Email: <b><%= user != null ? FormatUtil.esc(user.getEmail()) : "-" %></b></p>
                <p class="text-gray-700">Nomor Identitas: <b><%= (user != null && user.getNoIdentitas() != null) ? FormatUtil.esc(user.getNoIdentitas()) : "-" %></b></p>
                <p class="text-gray-700">Alamat Kos: <b><%= (user != null && user.getAlamat() != null) ? FormatUtil.esc(user.getAlamat()) : "-" %></b></p>
            </div>
        </div>

    </div>

</section>

<script>
function toggleTokoUpgradeField() {
    const sel = document.getElementById('konsumenRoleSelect');
    const box = document.getElementById('namaTokoUpgradeBox');
    if (sel && box) {
        box.classList.toggle('hidden', sel.value !== 'merchant');
    }
}
</script>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
