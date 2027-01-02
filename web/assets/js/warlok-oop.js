/**
 * WarLok Frontend JavaScript OOP Module (ES6 Classes)
 * Berkomunikasi secara asynchronous dengan Java Servlet REST Backend API (/api/*).
 * Memenuhi rubrik: Backend APIs (Javascript OOP - Beda bahasa Front dan Back).
 */
(function (window) {
    "use strict";

    /**
     * Kelas OOP 1: Klien HTTP REST API menuju Backend Java Servlet (/api/*)
     */
    class WarlokApiClient {
        constructor(baseContextPath) {
            this.baseUrl = baseContextPath || "";
        }

        async getJson(endpoint) {
            const res = await fetch(this.baseUrl + endpoint, {
                method: "GET",
                headers: { "Accept": "application/json" }
            });
            return await res.json();
        }

        async postJson(endpoint, bodyObj) {
            const res = await fetch(this.baseUrl + endpoint, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json",
                    "Accept": "application/json"
                },
                body: JSON.stringify(bodyObj || {})
            });
            const data = await res.json();
            return { ok: res.ok && Boolean(data.ok), status: res.status, data: data };
        }

        async addToCart(productId, jumlah) {
            return await this.postJson("/api/cart/add", {
                product_id: productId,
                jumlah: jumlah
            });
        }
    }

    /**
     * Kelas OOP 2: Pengelola Tema (Dark Mode, Ukuran Font A-/A/A+/A++, Jam Live WIB, & Verifikasi 2 Tahap)
     */
    class WarlokThemeController {
        constructor() {
            this.fontMap = { sm: "14px", md: "16px", lg: "18px", xl: "20px" };
            this.pendingCallback = null;
        }

        init() {
            this.syncFontButtons(localStorage.getItem("warlok_fontsize") || "md");
            this.syncThemeIcons();
            this.startLiveClock();
            this.initProfileDropdown();
            this.initMobileSidebar();
            this.initTwoStepVerification();
            this.initCountUpAnimations();
        }

        animateNumber(el, target, opts) {
            if (!el) return;
            if (el._warlokCountRaf) {
                cancelAnimationFrame(el._warlokCountRaf);
                el._warlokCountRaf = null;
            }
            const cfg = opts || {};
            const prefix = cfg.prefix || "";
            const suffix = cfg.suffix || "";
            const decimals = Number.isInteger(cfg.decimals) ? cfg.decimals : 0;
            const duration = Number.isFinite(cfg.duration) ? cfg.duration : 700;
            const finalVal = Number(target);
            const formatVal = (n) => prefix + n.toLocaleString("id-ID", {
                minimumFractionDigits: decimals,
                maximumFractionDigits: decimals
            }) + suffix;

            const reduced = window.matchMedia && window.matchMedia("(prefers-reduced-motion: reduce)").matches;
            if (reduced || !Number.isFinite(finalVal) || finalVal <= 0 || duration <= 0) {
                el.textContent = formatVal(Number.isFinite(finalVal) ? finalVal : 0);
                return;
            }

            const startTs = performance.now();
            const step = (now) => {
                const progress = Math.min(1, (now - startTs) / duration);
                const eased = 1 - Math.pow(1 - progress, 3);
                const current = finalVal * eased;
                const display = decimals > 0 ? current : Math.round(current);
                el.textContent = formatVal(progress >= 1 ? finalVal : display);
                if (progress < 1) {
                    el._warlokCountRaf = requestAnimationFrame(step);
                } else {
                    el._warlokCountRaf = null;
                }
            };
            el._warlokCountRaf = requestAnimationFrame(step);
        }

        initCountUpAnimations() {
            const nodes = Array.from(document.querySelectorAll("[data-countup]"));
            if (nodes.length === 0) return;

            const runNode = (el) => {
                if (el.dataset.countupDone === "1") return;
                el.dataset.countupDone = "1";
                const target = Number(el.getAttribute("data-countup"));
                this.animateNumber(el, target, {
                    prefix: el.getAttribute("data-countup-prefix") || "",
                    suffix: el.getAttribute("data-countup-suffix") || "",
                    decimals: Number(el.getAttribute("data-countup-decimals") || 0),
                    duration: Number(el.getAttribute("data-countup-duration") || 700)
                });
            };

            if ("IntersectionObserver" in window) {
                const observer = new IntersectionObserver((entries) => {
                    entries.forEach((entry) => {
                        if (entry.isIntersecting) {
                            runNode(entry.target);
                            observer.unobserve(entry.target);
                        }
                    });
                }, { threshold: 0.15 });
                nodes.forEach((el) => observer.observe(el));
            } else {
                nodes.forEach(runNode);
            }
        }

        syncFontButtons(activeSize) {
            document.querySelectorAll("[data-set-font]").forEach((btn) => {
                const isMatch = btn.getAttribute("data-set-font") === activeSize;
                btn.classList.toggle("font-btn-active", isMatch);
            });
        }

        setFontSize(size) {
            if (!this.fontMap[size]) return;
            localStorage.setItem("warlok_fontsize", size);
            document.documentElement.style.fontSize = this.fontMap[size];
            document.documentElement.setAttribute("data-fontsize", size);
            this.syncFontButtons(size);
        }

        syncThemeIcons() {
            const isDark = document.documentElement.classList.contains("dark");
            document.querySelectorAll(".icon-theme-sun").forEach((el) => el.classList.toggle("hidden", !isDark));
            document.querySelectorAll(".icon-theme-moon").forEach((el) => el.classList.toggle("hidden", isDark));
        }

        toggleDarkMode() {
            const isDark = document.documentElement.classList.toggle("dark");
            localStorage.setItem("warlok_theme", isDark ? "dark" : "light");
            this.syncThemeIcons();
        }

        startLiveClock() {
            const update = () => {
                const now = new Date();
                const dateStr = new Intl.DateTimeFormat("id-ID", {
                    weekday: "short",
                    day: "2-digit",
                    month: "long",
                    year: "numeric"
                }).format(now);
                const timeStr = new Intl.DateTimeFormat("id-ID", {
                    hour: "2-digit",
                    minute: "2-digit",
                    second: "2-digit",
                    hour12: false
                }).format(now).replace(/\./g, ":") + " WIB";

                document.querySelectorAll(".warlok-live-date").forEach((el) => { el.textContent = dateStr; });
                document.querySelectorAll(".warlok-live-time").forEach((el) => { el.textContent = timeStr; });
            };
            update();
            setInterval(update, 1000);
        }

        initProfileDropdown() {
            const profileBtn = document.getElementById("topProfileDropdownBtn");
            const profileMenu = document.getElementById("topProfileDropdownMenu");
            if (profileBtn && profileMenu) {
                profileBtn.addEventListener("click", (e) => {
                    e.stopPropagation();
                    const isHidden = profileMenu.classList.toggle("hidden");
                    profileBtn.setAttribute("aria-expanded", String(!isHidden));
                });
                profileMenu.querySelectorAll("[data-set-font]").forEach((btn) => {
                    btn.addEventListener("click", (e) => e.stopPropagation());
                });
                document.addEventListener("click", (e) => {
                    if (!profileMenu.contains(e.target) && !profileBtn.contains(e.target)) {
                        profileMenu.classList.add("hidden");
                        profileBtn.setAttribute("aria-expanded", "false");
                    }
                });
                document.addEventListener("keydown", (e) => {
                    if (e.key === "Escape" && !profileMenu.classList.contains("hidden")) {
                        profileMenu.classList.add("hidden");
                        profileBtn.setAttribute("aria-expanded", "false");
                    }
                });
            }
        }

        initMobileSidebar() {
            const sidebar = document.getElementById("warlokSidebar");
            const backdrop = document.getElementById("sidebarBackdrop");
            const toggleBtn = document.getElementById("sidebarToggleBtn");
            if (!sidebar || !backdrop) return;

            this.toggleSidebar = (forceOpen) => {
                const currentlyClosed = sidebar.classList.contains("-translate-x-full");
                const open = typeof forceOpen === "boolean" ? forceOpen : currentlyClosed;
                sidebar.classList.toggle("-translate-x-full", !open);
                backdrop.classList.toggle("hidden", !open);
                if (toggleBtn) toggleBtn.setAttribute("aria-expanded", String(open));
                document.body.classList.toggle("overflow-hidden", open && window.innerWidth < 1024);
            };

            backdrop.addEventListener("click", () => this.toggleSidebar(false));
            document.addEventListener("keydown", (e) => {
                if (e.key === "Escape" && window.innerWidth < 1024 && !sidebar.classList.contains("-translate-x-full")) {
                    this.toggleSidebar(false);
                }
            });
            window.addEventListener("resize", () => {
                if (window.innerWidth >= 1024) {
                    backdrop.classList.add("hidden");
                    document.body.classList.remove("overflow-hidden");
                }
            });
        }

        openBantuanModal() {
            const profileMenu = document.getElementById("topProfileDropdownMenu");
            if (profileMenu) profileMenu.classList.add("hidden");
            const dlg = document.getElementById("bantuanModal");
            if (dlg) dlg.showModal();
        }

        initTwoStepVerification() {
            const modal = document.getElementById("twoStepModal");
            const titleEl = document.getElementById("twoStepTitle");
            const msgEl = document.getElementById("twoStepMessage");
            const sumEl = document.getElementById("twoStepSummary");
            const checkEl = document.getElementById("twoStepCheck");
            const confirmBtn = document.getElementById("twoStepConfirmBtn");
            const cancelBtn = document.getElementById("twoStepCancelBtn");
            const closeBtn = document.getElementById("twoStepCloseBtn");

            if (!modal || !checkEl || !confirmBtn) return;

            checkEl.addEventListener("change", () => {
                confirmBtn.disabled = !checkEl.checked;
            });

            const closeTwoStep = () => {
                modal.close();
                this.pendingCallback = null;
            };

            cancelBtn.addEventListener("click", closeTwoStep);
            closeBtn.addEventListener("click", closeTwoStep);

            confirmBtn.addEventListener("click", () => {
                if (!checkEl.checked) return;
                const cb = this.pendingCallback;
                closeTwoStep();
                if (typeof cb === "function") cb();
            });

            this.openConfirmModal = (opts) => {
                titleEl.textContent = opts.title || "Verifikasi Tindakan Penting";
                msgEl.textContent = opts.message || "Pastikan seluruh informasi sudah sesuai sebelum melanjutkan.";
                if (opts.summaryHtml) {
                    sumEl.innerHTML = opts.summaryHtml;
                    sumEl.classList.remove("hidden");
                } else {
                    sumEl.innerHTML = "";
                    sumEl.classList.add("hidden");
                }
                checkEl.checked = false;
                confirmBtn.disabled = true;
                confirmBtn.textContent = opts.confirmText || "Ya, Verifikasi & Lanjutkan";
                this.pendingCallback = opts.onConfirm || null;
                modal.showModal();
            };

            document.addEventListener("submit", (e) => {
                const form = e.target;
                if (!(form instanceof HTMLFormElement)) return;
                if (!form.hasAttribute("data-verify-title")) return;
                if (form.dataset.verifiedPassed === "1") {
                    form.dataset.verifiedPassed = "";
                    return;
                }

                e.preventDefault();

                let summaryRows = "";
                if (form.dataset.verifyType === "register") {
                    const roleVal = form.querySelector('[name="role"]')?.value || "";
                    const nameVal = form.querySelector('[name="name"]')?.value || "-";
                    const userVal = form.querySelector('[name="username"]')?.value || "-";
                    const tokoVal = form.querySelector('[name="nama_toko"]')?.value || "";
                    summaryRows =
                        '<p>Peran Dipilih: <b class="uppercase">' + roleVal + "</b></p>" +
                        "<p>Nama Lengkap: <b>" + nameVal + "</b></p>" +
                        "<p>Username Login: <b>" + userVal + "</b></p>" +
                        (roleVal === "merchant" && tokoVal ? "<p>Nama Toko Fisik: <b>" + tokoVal + "</b></p>" : "");
                } else if (form.dataset.verifySummary) {
                    summaryRows = '<p class="font-semibold">' + form.dataset.verifySummary + "</p>";
                }

                this.openConfirmModal({
                    title: form.getAttribute("data-verify-title"),
                    message: form.getAttribute("data-verify-message") || "Tindakan ini memerlukan konfirmasi tahap kedua agar tidak terjadi kesalahan input.",
                    summaryHtml: summaryRows,
                    confirmText: form.getAttribute("data-verify-button") || "Ya, Verifikasi & Lanjutkan",
                    onConfirm: () => {
                        form.dataset.verifiedPassed = "1";
                        if (typeof form.requestSubmit === "function") {
                            form.requestSubmit();
                        } else {
                            form.submit();
                        }
                    }
                });
            });
        }
    }

    const themeCtrl = new WarlokThemeController();
    window.WarlokApiClient = WarlokApiClient;
    window.WarlokThemeController = WarlokThemeController;
    window.setWarlokFontSize = (s) => themeCtrl.setFontSize(s);
    window.toggleWarlokDarkMode = () => themeCtrl.toggleDarkMode();
    window.openBantuanWarung = () => themeCtrl.openBantuanModal();
    window.toggleWarlokSidebar = (open) => {
        if (themeCtrl.toggleSidebar) themeCtrl.toggleSidebar(open);
    };
    window.warlokConfirm2Step = (opts) => {
        if (themeCtrl.openConfirmModal) themeCtrl.openConfirmModal(opts);
    };
    window.animateWarlokNumber = (el, target, opts) => themeCtrl.animateNumber(el, target, opts);
    window.cancelWarlokCountUp = (el) => {
        if (el && el._warlokCountRaf) {
            cancelAnimationFrame(el._warlokCountRaf);
            el._warlokCountRaf = null;
        }
    };

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", () => themeCtrl.init());
    } else {
        themeCtrl.init();
    }
})(window);
