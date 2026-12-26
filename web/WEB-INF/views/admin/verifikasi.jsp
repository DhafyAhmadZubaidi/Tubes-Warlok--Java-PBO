<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="model.Store" %>
<%@ page import="model.User" %>
<%@ page import="util.FormatUtil" %>
<%
    request.setAttribute("pageTitle", "WarLok — Kelola Akun & Pengaturan User Role");
    String ctx = request.getContextPath();
    List<User> users = (List<User>) request.getAttribute("users");
    Map<String, Integer> stats = (Map<String, Integer>) request.getAttribute("stats");
    String filterRole = (String) request.getAttribute("filterRole");
    if (filterRole == null) filterRole = "all";
    String filterStatus = (String) request.getAttribute("filterStatus");
    if (filterStatus == null) filterStatus = "all";
%>
<jsp:include page="/WEB-INF/views/partials/layout-top.jsp" />

<section class="space-y-6">

    <!-- Header Panel Admin: Kelola Akun & Pengaturan User Role -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 flex flex-col md:flex-row md:items-center justify-between gap-4">
        <div>
            <span class="px-2.5 py-1 rounded-full bg-[#fdecea] text-[#E74C3C] text-[11px] font-bold uppercase tracking-wider">Manajemen Pengguna</span>
            <h2 class="text-2xl font-extrabold text-[#2C3E50] mt-2">Kelola Akun &amp; Pengaturan User Role</h2>
            <p class="text-sm text-gray-500">Pendaftaran akun Konsumen &amp; Merchant kini langsung aktif otomatis. Administrator dapat mengelola atau mengubah peran pengguna terdaftar di sini.</p>
        </div>
        <div class="bg-[#2C3E50] text-white px-4 py-3 rounded-xl text-xs font-bold shrink-0 inline-flex items-center gap-2">
            <span>Total Pengguna:</span>
            <span class="bg-[#E74C3C] text-white px-2 py-0.5 rounded"><%= stats != null ? stats.getOrDefault("total_akun", 0) : 0 %> Akun</span>
        </div>
    </div>

    <!-- Ringkasan Statistik Pengguna -->
    <div class="grid grid-cols-1 sm:grid-cols-3 gap-4">
        <div class="bg-white p-5 rounded-2xl border border-gray-200">
            <p class="text-xs text-gray-400 font-bold uppercase">Merchant Terdaftar</p>
            <p class="text-2xl font-extrabold text-emerald-600 mt-1"><%= stats != null ? stats.getOrDefault("approved_merchant", 0) : 0 %></p>
            <p class="text-[11px] text-gray-500 mt-0.5">Mitra warung aktif</p>
        </div>
        <div class="bg-white p-5 rounded-2xl border border-gray-200">
            <p class="text-xs text-gray-400 font-bold uppercase">Konsumen Terdaftar</p>
            <p class="text-2xl font-extrabold text-[#2C3E50] mt-1"><%= stats != null ? stats.getOrDefault("approved_konsumen", 0) : 0 %></p>
            <p class="text-[11px] text-gray-500 mt-0.5">Mahasiswa &amp; pembeli sekitar</p>
        </div>
        <div class="bg-white p-5 rounded-2xl border border-gray-200">
            <p class="text-xs text-gray-400 font-bold uppercase">Akun Dinonaktifkan</p>
            <p class="text-2xl font-extrabold text-[#E74C3C] mt-1"><%= stats != null ? stats.getOrDefault("rejected_total", 0) : 0 %></p>
            <p class="text-[11px] text-gray-500 mt-0.5">Moderasi sistem</p>
        </div>
    </div>

    <!-- Filter Peran -->
    <div class="bg-white p-4 rounded-2xl border border-gray-200 flex flex-wrap items-center justify-between gap-3 text-xs">
        <div class="flex flex-wrap items-center gap-2">
            <span class="font-bold text-gray-400 uppercase mr-1">Filter Peran:</span>
            <a href="<%= ctx %>/admin/verifikasi?role=all&amp;status=<%= FormatUtil.esc(filterStatus) %>"
               class="px-3 py-1.5 rounded-lg font-bold transition <%= "all".equals(filterRole) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
                Semua Akun
            </a>
            <a href="<%= ctx %>/admin/verifikasi?role=merchant&amp;status=<%= FormatUtil.esc(filterStatus) %>"
               class="px-3 py-1.5 rounded-lg font-bold transition <%= "merchant".equals(filterRole) ? "bg-[#E74C3C] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
                Merchant (Toko)
            </a>
            <a href="<%= ctx %>/admin/verifikasi?role=konsumen&amp;status=<%= FormatUtil.esc(filterStatus) %>"
               class="px-3 py-1.5 rounded-lg font-bold transition <%= "konsumen".equals(filterRole) ? "bg-[#E74C3C] text-white" : "bg-[#F5F5F5] text-[#2C3E50] hover:bg-gray-200" %>">
                Konsumen
            </a>
        </div>

        <div class="flex flex-wrap items-center gap-2">
            <span class="font-bold text-gray-400 uppercase mr-1">Status:</span>
            <a href="<%= ctx %>/admin/verifikasi?role=<%= FormatUtil.esc(filterRole) %>&amp;status=all"
               class="px-3 py-1.5 rounded-lg font-semibold transition <%= "all".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-gray-600 hover:bg-gray-200" %>">
                Semua
            </a>
            <a href="<%= ctx %>/admin/verifikasi?role=<%= FormatUtil.esc(filterRole) %>&amp;status=approved"
               class="px-3 py-1.5 rounded-lg font-semibold transition <%= "approved".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-gray-600 hover:bg-gray-200" %>">
                Aktif
            </a>
            <a href="<%= ctx %>/admin/verifikasi?role=<%= FormatUtil.esc(filterRole) %>&amp;status=rejected"
               class="px-3 py-1.5 rounded-lg font-semibold transition <%= "rejected".equals(filterStatus) ? "bg-[#2C3E50] text-white" : "bg-[#F5F5F5] text-gray-600 hover:bg-gray-200" %>">
                Nonaktif
            </a>
        </div>
    </div>

    <!-- Daftar Akun Pengguna & Form Edit User Role (Dengan 2-Verification) -->
    <div class="bg-white p-6 rounded-2xl border border-gray-200 space-y-4">
        <h3 class="text-base font-extrabold text-[#2C3E50]">Daftar Akun Terdaftar &amp; Pengaturan Role</h3>

        <% if (users != null && !users.isEmpty()) {
               for (User u : users) {
                   Store st = u.getStore();
                   String identitasLabel = (st != null && st.getNomorLegalitas() != null) ? st.getNomorLegalitas() : (u.getNoIdentitas() != null ? u.getNoIdentitas() : "-");
                   String alamatLabel = (st != null && st.getAlamatKoordinat() != null) ? st.getAlamatKoordinat() : (u.getAlamat() != null ? u.getAlamat() : "-");
        %>
            <div class="p-4 rounded-xl border bg-[#F5F5F5] border-gray-200 flex flex-col lg:flex-row lg:items-center justify-between gap-4 text-xs">
                <div class="space-y-1.5">
                    <div class="flex flex-wrap items-center gap-2">
                        <% if (u.isMerchant()) { %>
                            <span class="px-2.5 py-0.5 rounded bg-[#2C3E50] text-white font-bold uppercase text-[10px]">MERCHANT</span>
                            <span class="font-extrabold text-sm text-[#2C3E50]"><%= FormatUtil.esc(st != null ? st.getNama() : ("Warung " + u.getNama())) %></span>
                        <% } else { %>
                            <span class="px-2.5 py-0.5 rounded bg-indigo-600 text-white font-bold uppercase text-[10px]">KONSUMEN</span>
                            <span class="font-extrabold text-sm text-[#2C3E50]"><%= FormatUtil.esc(u.getNama()) %></span>
                        <% } %>

                        <% if (u.isApproved()) { %>
                            <span class="bg-green-100 text-green-700 font-bold px-2.5 py-0.5 rounded">Aktif</span>
                        <% } else { %>
                            <span class="bg-red-100 text-red-700 font-bold px-2.5 py-0.5 rounded">Nonaktif</span>
                        <% } %>
                    </div>

                    <p class="text-gray-700">
                        Nama: <b><%= FormatUtil.esc(u.getNama()) %></b> &bull;
                        Username: <code class="bg-white px-1.5 py-0.5 rounded border border-gray-200 font-bold"><%= FormatUtil.esc(u.getUsername()) %></code> &bull;
                        Email: <%= FormatUtil.esc(u.getEmail()) %>
                    </p>

                    <p class="text-gray-600">
                        Identitas / Legalitas: <b><%= FormatUtil.esc(identitasLabel) %></b> &bull;
                        Alamat: <%= FormatUtil.esc(alamatLabel) %>
                        <% if (st != null) { %>
                            &bull; Jam Kerja: <b><%= FormatUtil.esc(st.getJamKerjaLabel()) %></b>
                        <% } %>
                    </p>
                </div>

                <!-- Kontrol Ubah Role & Status Akun dengan 2-Verification -->
                <div class="flex flex-wrap items-center gap-2 shrink-0">
                    <form action="<%= ctx %>/admin/users/role" method="POST" class="inline-flex items-center gap-2"
                          data-verify-title="Verifikasi Perubahan User Role"
                          data-verify-message="Anda akan mengubah peran akun <%= FormatUtil.esc(u.getNama()) %> (@<%= FormatUtil.esc(u.getUsername()) %>). Pastikan perubahan role sudah benar."
                          data-verify-button="Ya, Ubah Role Pengguna">
                        <input type="hidden" name="user_id" value="<%= u.getId() %>">
                        <select name="role" class="p-2 bg-white border border-gray-300 rounded-lg font-bold text-[#2C3E50]">
                            <option value="konsumen" <%= u.isKonsumen() ? "selected" : "" %>>Role: Konsumen</option>
                            <option value="merchant" <%= u.isMerchant() ? "selected" : "" %>>Role: Merchant</option>
                        </select>
                        <button type="submit" class="px-3.5 py-2 bg-[#2C3E50] hover:bg-slate-700 text-white font-bold rounded-lg transition cursor-pointer">
                            Simpan Role
                        </button>
                    </form>

                    <% if (u.isApproved()) { %>
                        <form action="<%= ctx %>/admin/verifikasi/reject" method="POST"
                              data-verify-title="Konfirmasi Nonaktifkan Akun"
                              data-verify-message="Akun <%= FormatUtil.esc(u.getNama()) %> tidak akan bisa masuk sementara hingga diaktifkan kembali."
                              data-verify-button="Ya, Nonaktifkan">
                            <input type="hidden" name="user_id" value="<%= u.getId() %>">
                            <button type="submit" class="px-3 py-2 bg-red-100 hover:bg-red-200 text-[#E74C3C] font-bold rounded-lg transition cursor-pointer">
                                Nonaktifkan
                            </button>
                        </form>
                    <% } else { %>
                        <form action="<%= ctx %>/admin/verifikasi/approve" method="POST">
                            <input type="hidden" name="user_id" value="<%= u.getId() %>">
                            <button type="submit" class="px-3 py-2 bg-green-600 hover:bg-green-700 text-white font-bold rounded-lg transition cursor-pointer">
                                Aktifkan Kembali
                            </button>
                        </form>
                    <% } %>
                </div>
            </div>
        <%     }
           } else { %>
            <div class="p-8 text-center text-gray-500 bg-[#F5F5F5] rounded-xl text-xs">
                Tidak ada data akun pada filter ini.
            </div>
        <% } %>
    </div>

</section>

<jsp:include page="/WEB-INF/views/partials/layout-bottom.jsp" />
