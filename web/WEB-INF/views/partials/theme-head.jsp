<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<script>
    (function () {
        var fontMap = { sm: '14px', md: '16px', lg: '18px', xl: '20px' };
        var savedFont = localStorage.getItem('warlok_fontsize') || 'md';
        document.documentElement.style.fontSize = fontMap[savedFont] || '16px';
        document.documentElement.setAttribute('data-fontsize', savedFont);

        var savedTheme = localStorage.getItem('warlok_theme') || 'light';
        if (savedTheme === 'dark') {
            document.documentElement.classList.add('dark');
        }
    })();
</script>
<script src="https://cdn.tailwindcss.com"></script>
<script>
    tailwind.config = {
        darkMode: 'class',
    };
</script>
<style>
    body {
        font-family: 'Plus Jakarta Sans', sans-serif;
        background-color: #F5F5F5;
        color: #2C3E50;
        -webkit-font-smoothing: antialiased;
        font-variant-numeric: tabular-nums;
        transition: background-color 0.2s ease, color 0.2s ease;
    }

    ::selection {
        background-color: rgba(231, 76, 60, 0.18);
        color: #2C3E50;
    }
    html.dark ::selection {
        background-color: rgba(231, 76, 60, 0.35);
        color: #F8FAFC;
    }

    a:focus-visible, button:focus-visible, input:focus-visible, select:focus-visible, textarea:focus-visible {
        outline: 2px solid #E74C3C;
        outline-offset: 2px;
    }

    .text-\[9px\]  { font-size: 0.58rem !important; }
    .text-\[10px\] { font-size: 0.65rem !important; }
    .text-\[11px\] { font-size: 0.72rem !important; }

    .card-bubble {
        background: #FFFFFF;
        border-radius: 16px;
        border: 1px solid #E2E8F0;
    }

    .surface-muted {
        background-color: #F8FAFC;
        border: 1px solid #E2E8F0;
    }

    .icon-box-neutral {
        background-color: #E2E8F0;
        color: #2C3E50;
    }

    /* ================= SEMANTIC BADGES (LIGHT & DARK SAFE) ================= */
    .badge-emerald {
        background-color: #D1FAE5;
        color: #065F46;
    }
    .badge-amber {
        background-color: #FEF3C7;
        color: #92400E;
    }
    .badge-blue {
        background-color: #DBEAFE;
        color: #1E40AF;
    }
    .badge-red {
        background-color: #FEE2E2;
        color: #991B1B;
    }
    .badge-slate {
        background-color: #E2E8F0;
        color: #334155;
    }
    .badge-brand {
        background-color: #FDEAEA;
        color: #B91C1C;
    }

    .bar-stripes {
        background: repeating-linear-gradient(
            45deg,
            #F1F5F9,
            #F1F5F9 6px,
            #E2E8F0 6px,
            #E2E8F0 12px
        );
    }

    .font-btn-active {
        background-color: #E74C3C !important;
        color: #FFFFFF !important;
    }

    .warlok-sidebar {
        scrollbar-width: thin;
        scrollbar-color: rgba(148, 163, 184, 0.35) transparent;
    }
    .warlok-sidebar::-webkit-scrollbar {
        width: 5px;
    }
    .warlok-sidebar::-webkit-scrollbar-track {
        background: transparent;
    }
    .warlok-sidebar::-webkit-scrollbar-thumb {
        background-color: rgba(148, 163, 184, 0.35);
        border-radius: 9999px;
    }

    .warlok-scroll {
        scrollbar-width: thin;
        scrollbar-color: rgba(148, 163, 184, 0.45) transparent;
    }
    .warlok-scroll::-webkit-scrollbar {
        width: 6px;
    }
    .warlok-scroll::-webkit-scrollbar-track {
        background: transparent;
    }
    .warlok-scroll::-webkit-scrollbar-thumb {
        background-color: rgba(148, 163, 184, 0.45);
        border-radius: 9999px;
    }
    html.dark .warlok-scroll {
        scrollbar-color: rgba(100, 116, 139, 0.6) transparent;
    }
    html.dark .warlok-scroll::-webkit-scrollbar-thumb {
        background-color: rgba(100, 116, 139, 0.6);
    }

    /* ================= DARK MODE GLOBAL THEME ================= */
    /* CATATAN: Gunakan [class~="..."] untuk kelas warna hex agar Tomcat Jasper tidak memodifikasi escape JSP. */
    html.dark body {
        background-color: #0F172A !important;
        color: #F1F5F9 !important;
    }
    html.dark header {
        color: #F1F5F9 !important;
    }
    html.dark [class~="bg-[#F5F5F5]"],
    html.dark [class~="bg-[#F5F5F5]/60"],
    html.dark [class~="bg-[#F5F5F5]/70"] {
        background-color: #0F172A !important;
    }
    html.dark .bg-white {
        background-color: #1E293B !important;
    }
    html.dark .card-bubble {
        background-color: #1E293B !important;
        border-color: #334155 !important;
    }
    html.dark .surface-muted {
        background-color: #0F172A !important;
        border-color: #334155 !important;
    }
    html.dark a.surface-muted:hover,
    html.dark .surface-muted:hover {
        background-color: #1E293B !important;
        border-color: #E74C3C !important;
    }
    html.dark .icon-box-neutral {
        background-color: #334155 !important;
        color: #F1F5F9 !important;
    }
    html.dark .badge-emerald {
        background-color: rgba(16, 185, 129, 0.22) !important;
        color: #6EE7B7 !important;
    }
    html.dark .badge-amber {
        background-color: rgba(245, 158, 11, 0.22) !important;
        color: #FCD34D !important;
    }
    html.dark .badge-blue {
        background-color: rgba(59, 130, 246, 0.22) !important;
        color: #93C5FD !important;
    }
    html.dark .badge-red {
        background-color: rgba(239, 68, 68, 0.22) !important;
        color: #FCA5A5 !important;
    }
    html.dark .badge-slate {
        background-color: #334155 !important;
        color: #E2E8F0 !important;
    }
    html.dark .badge-brand {
        background-color: rgba(231, 76, 60, 0.24) !important;
        color: #FCA5A5 !important;
    }

    /* Surfaces & utility backgrounds */
    html.dark .bg-slate-50,
    html.dark [class~="bg-slate-50/70"],
    html.dark [class~="bg-slate-50/80"],
    html.dark [class~="bg-slate-50/90"],
    html.dark .bg-slate-100,
    html.dark .bg-gray-100 {
        background-color: #0F172A !important;
    }
    html.dark .bg-slate-200,
    html.dark [class~="bg-slate-200/80"],
    html.dark .bg-gray-200,
    html.dark .bg-gray-300 {
        background-color: #334155 !important;
    }
    html.dark .bg-emerald-50,
    html.dark .bg-emerald-100,
    html.dark .bg-green-100 {
        background-color: rgba(16, 185, 129, 0.18) !important;
        color: #6EE7B7 !important;
    }
    html.dark .bg-amber-100,
    html.dark .bg-yellow-100 {
        background-color: rgba(245, 158, 11, 0.18) !important;
        color: #FCD34D !important;
    }
    html.dark .bg-blue-100,
    html.dark .bg-indigo-100 {
        background-color: rgba(59, 130, 246, 0.18) !important;
        color: #93C5FD !important;
    }
    html.dark .bg-red-50,
    html.dark .bg-red-100 {
        background-color: rgba(239, 68, 68, 0.18) !important;
        color: #FCA5A5 !important;
    }
    html.dark [class~="bg-[#fdecea]"],
    html.dark [class~="bg-[#FDEAEA]"],
    html.dark [class~="bg-[#FDEAEA]/50"],
    html.dark [class~="bg-[#FDEAEA]/60"] {
        background-color: rgba(231, 76, 60, 0.22) !important;
    }

    /* Text colors (WCAG AA >= 4.5:1 on #0F172A & #1E293B) */
    html.dark [class~="text-[#2C3E50]"] {
        color: #F1F5F9 !important;
    }
    html.dark aside [class~="bg-white"][class~="text-[#2C3E50]"] {
        background-color: #E74C3C !important;
        color: #FFFFFF !important;
    }
    html.dark [class~="text-[#C0392B]"] {
        color: #FCA5A5 !important;
    }
    html.dark [class~="text-[#E74C3C]"] {
        color: #F87171 !important;
    }
    html.dark .text-emerald-600,
    html.dark .text-emerald-700,
    html.dark .text-emerald-800,
    html.dark .text-emerald-900,
    html.dark .text-green-700 {
        color: #6EE7B7 !important;
    }
    html.dark .text-amber-600,
    html.dark .text-amber-800,
    html.dark .text-amber-900,
    html.dark .text-yellow-800 {
        color: #FCD34D !important;
    }
    html.dark .text-blue-700,
    html.dark .text-blue-800,
    html.dark .text-indigo-700 {
        color: #93C5FD !important;
    }
    html.dark .text-red-500,
    html.dark .text-red-600,
    html.dark .text-red-700 {
        color: #FCA5A5 !important;
    }
    html.dark .text-slate-700 {
        color: #E2E8F0 !important;
    }
    html.dark .text-gray-700,
    html.dark .text-gray-600,
    html.dark .text-slate-600,
    html.dark .text-gray-500,
    html.dark .text-slate-500 {
        color: #CBD5E1 !important;
    }
    html.dark .text-slate-400,
    html.dark .text-gray-400 {
        color: #94A3B8 !important;
    }

    /* Borders */
    html.dark .border-gray-200,
    html.dark [class~="border-gray-200/80"],
    html.dark .border-gray-300,
    html.dark .border-gray-100,
    html.dark .border-slate-100,
    html.dark .border-slate-200,
    html.dark [class~="border-slate-200/70"],
    html.dark [class~="border-slate-200/80"] {
        border-color: #334155 !important;
    }
    html.dark .border-slate-300,
    html.dark [class~="border-[#2C3E50]"],
    html.dark [class~="border-[#2C3E50]/10"],
    html.dark [class~="border-[#2C3E50]/15"],
    html.dark [class~="border-[#2C3E50]/20"] {
        border-color: #475569 !important;
    }
    html.dark .border-emerald-200 {
        border-color: rgba(16, 185, 129, 0.35) !important;
    }
    html.dark .border-red-200,
    html.dark .border-red-300 {
        border-color: rgba(239, 68, 68, 0.45) !important;
    }
    html.dark .divide-gray-100 > :not([hidden]) ~ :not([hidden]) {
        border-color: #334155 !important;
    }

    /* Hover states (mencegah flash putih di dark mode) */
    html.dark [class~="hover:bg-white"]:hover {
        background-color: #1E293B !important;
    }
    html.dark [class~="hover:bg-[#F5F5F5]"]:hover,
    html.dark [class~="hover:bg-slate-50"]:hover,
    html.dark [class~="hover:bg-slate-50/80"]:hover,
    html.dark [class~="hover:bg-slate-100"]:hover,
    html.dark [class~="hover:bg-slate-200"]:hover,
    html.dark [class~="hover:bg-slate-300"]:hover,
    html.dark [class~="hover:bg-gray-50"]:hover,
    html.dark [class~="hover:bg-gray-100"]:hover,
    html.dark [class~="hover:bg-gray-200"]:hover,
    html.dark [class~="hover:bg-gray-200/60"]:hover,
    html.dark [class~="hover:bg-gray-300"]:hover {
        background-color: #334155 !important;
    }
    html.dark [class~="hover:bg-amber-50"]:hover,
    html.dark [class~="hover:bg-amber-200"]:hover {
        background-color: rgba(245, 158, 11, 0.3) !important;
    }
    html.dark [class~="hover:bg-red-50"]:hover,
    html.dark [class~="hover:bg-red-100"]:hover,
    html.dark [class~="hover:bg-red-200"]:hover,
    html.dark [class~="hover:bg-[#fdecea]"]:hover {
        background-color: rgba(239, 68, 68, 0.25) !important;
    }
    html.dark [class~="hover:text-[#2C3E50]"]:hover {
        color: #F8FAFC !important;
    }
    html.dark [class~="hover:text-[#E74C3C]"]:hover {
        color: #F87171 !important;
    }

    /* Form controls, dialogs & plugins */
    html.dark input:not([type="checkbox"]):not([type="radio"]),
    html.dark select,
    html.dark textarea {
        background-color: #0F172A !important;
        color: #F8FAFC !important;
        border-color: #475569 !important;
    }
    html.dark input::placeholder,
    html.dark textarea::placeholder {
        color: #64748B !important;
    }
    html.dark dialog {
        background-color: #1E293B !important;
        color: #F1F5F9 !important;
    }
    html.dark .bar-stripes {
        background: repeating-linear-gradient(
            45deg,
            #334155,
            #334155 6px,
            #475569 6px,
            #475569 12px
        );
    }
    html.dark .leaflet-popup-content-wrapper,
    html.dark .leaflet-popup-tip {
        background-color: #1E293B !important;
        color: #F1F5F9 !important;
    }
</style>
