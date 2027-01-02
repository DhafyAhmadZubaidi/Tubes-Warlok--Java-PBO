<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.Locale" %>
<%@ page import="model.Store" %>
<%@ page import="model.User" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Profil, Identitas & Role Akun Merchant");
    String ctx = request.getContextPath();
    User user = (User) request.getAttribute("user");
    Store store = (Store) request.getAttribute("store");
    if (store == null) store = new Store();
    String avatarUrl = user != null ? user.getAvatarUrl(ctx) : null;
    String rawFoto = (user != null && user.getFotoProfil() != null) ? user.getFotoProfil() : "";
    String externalFotoUrl = rawFoto.startsWith("http") ? rawFoto : "";
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Profil & Pengaturan Role -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col sm:flex-row sm:items-center justify-between gap-4">
        <div>
            <span class="px-2.5 py-1 rounded-full bg-[#fdecea] text-[#E74C3C] text-[10px] font-extrabold uppercase tracking-wider">Pengaturan Akun</span>
            <h2 class="text-2xl font-extrabold text-[#2C3E50] mt-1.5">Profil, Identitas &amp; Pengaturan Peran Akun</h2>
            <p class="text-sm text-gray-500">Kelola foto profil, data identitas pemilik warung, keamanan kata sandi, serta pengalihan peran pengguna (Merchant / Konsumen).</p>
        </div>
        <a href="<%= ctx %>/merchant/kelola-toko" class="px-4 py-2.5 bg-[#2C3E50] hover:bg-slate-700 text-white text-xs font-bold rounded-xl shrink-0 transition">
            Buka Kelola Toko
        </a>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-12 gap-6 text-xs">

        <!-- Form Pengaturan Akun & Role (Col-Span-7) -->
        <div class="lg:col-span-7 bg-white p-6 rounded-2xl border border-gray-200">
            <h3 class="text-base font-extrabold text-[#2C3E50] mb-4">Form Pengaturan Profil &amp; User Role</h3>

            <form action="<%= ctx %>/merchant/profil/update" method="POST" enctype="multipart/form-data" class="space-y-4"
                  data-verify-title="Verifikasi Perubahan Pengaturan Akun"
                  data-verify-message="Pastikan perubahan profil, identitas, atau peran akun (User Role) yang Anda pilih sudah benar."
                  data-verify-button="Ya, Simpan Pengaturan Akun">

                <!-- Edit Setting User Role -->
                <div class="p-4 rounded-xl bg-[#fdecea]/50 border border-[#E74C3C]/25 space-y-1.5">
                    <label class="block font-extrabold text-[#2C3E50]">Peran Pengguna Aktif (User Role)</label>
                    <select name="role" class="w-full p-2.5 bg-white border border-gray-300 rounded-xl font-bold text-[#2C3E50] focus:border-[#E74C3C] focus:outline-none">
                        <option value="merchant" selected>Merchant (Pemilik Warung / Toko Lokal)</option>
                        <option value="konsumen">Beralih menjadi Konsumen (Pembeli / Mahasiswa)</option>
                    </select>
                    <p class="text-[11px] text-gray-500">Anda dapat beralih peran kapan saja tanpa perlu menunggu verifikasi Admin.</p>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                    <div>
                        <label class="block font-bold mb-1">Nama Lengkap Pemilik</label>
                        <input type="text" name="name" value="<%= user != null ? FormatUtil.esc(user.getNama()) : "" %>" required
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                    <div>
                        <label class="block font-bold mb-1">Email Akun</label>
                        <input type="email" name="email" value="<%= user != null ? FormatUtil.esc(user.getEmail()) : "" %>" required
                               class="w-full p-2.5 bg-[#F5F5F5] border border-gray-300 rounded-xl focus:border-[#E74C3C] focus:outline-none" />
                    </div>
                </div>

                <div class="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                    <div>
                        <label class="block font-bold mb-1">Nomor Legalitas (NIB / KTP)</label>
                        <input type="text" name="nomor_legalitas" value="<%= FormatUtil.esc(store.getNomorLegalitas()) %>" required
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
                    <label class="block font-bold mb-1">Alamat Domisili / Lokasi Warung</label>
                    <input type="text" name="alamat_koordinat" value="<%= FormatUtil.esc(store.getAlamatKoordinat()) %>" required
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
                    Simpan Pengaturan Profil &amp; Role
                </button>
            </form>
        </div>

        <!-- Ringkasan Kartu Akun & Toko (Col-Span-5) -->
        <div class="lg:col-span-5 bg-white p-6 rounded-2xl border border-gray-200 space-y-4 h-fit">
            <h3 class="text-base font-extrabold text-[#2C3E50]">Ringkasan Identitas &amp; Toko</h3>

            <div class="flex items-center gap-4 p-4 rounded-2xl bg-[#F5F5F5] border border-gray-200">
                <% if (avatarUrl != null && !avatarUrl.isEmpty()) { %>
                    <img src="<%= FormatUtil.esc(avatarUrl) %>" alt="<%= FormatUtil.esc(user.getNama()) %>" class="w-14 h-14 rounded-full object-cover border-2 border-[#E74C3C]">
                <% } else { %>
                    <div class="w-14 h-14 rounded-full bg-[#2C3E50] text-white flex items-center justify-center text-lg font-extrabold shrink-0">
                        <%= user != null ? FormatUtil.esc(user.getInitial()) : "M" %>
                    </div>
                <% } %>
                <div class="min-w-0">
                    <p class="font-extrabold text-sm text-[#2C3E50] truncate"><%= user != null ? FormatUtil.esc(user.getNama()) : "-" %></p>
                    <p class="text-gray-500 truncate">@<%= user != null ? FormatUtil.esc(user.getUsername()) : "-" %></p>
                    <span class="inline-block mt-1 px-2 py-0.5 rounded bg-emerald-100 text-emerald-700 text-[10px] font-bold uppercase">
                        Merchant Aktif
                    </span>
                </div>
            </div>

            <div class="p-4 rounded-2xl bg-[#F5F5F5] border border-gray-200 space-y-1.5">
                <p class="font-extrabold text-[#2C3E50]"><%= FormatUtil.esc(store.getNama()) %></p>
                <p class="text-gray-600">Jam Operasional: <b><%= FormatUtil.esc(store.getHariOperasional()) %>, <%= FormatUtil.esc(store.getJamKerjaLabel()) %></b></p>
                <p class="text-gray-600">Koordinat Peta: <b><%= String.format(Locale.US, "%.7f", store.getLatitude()) %>, <%= String.format(Locale.US, "%.7f", store.getLongitude()) %></b></p>
                <p class="text-gray-600">Legalitas: <b><%= FormatUtil.esc(store.getNomorLegalitas()) %></b></p>
            </div>
        </div>

    </div>

</section>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
