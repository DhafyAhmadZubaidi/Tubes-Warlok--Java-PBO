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
                headers: {
                    "Accept": "application/json",
                    "X-Requested-With": "XMLHttpRequest"
                }
            });
            const data = await res.json();
            return { ok: res.ok && Boolean(data.ok), status: res.status, data: data };
        }

        async postJson(endpoint, bodyObj) {
            const res = await fetch(this.baseUrl + endpoint, {
                method: "POST",
                headers: {
                    "Content-Type": "application/json",
                    "Accept": "application/json",
                    "X-Requested-With": "XMLHttpRequest"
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

        async searchGeocode(query) {
            return await this.getJson("/api/geocode/search?q=" + encodeURIComponent(query || ""));
        }

        async reverseGeocode(lat, lng) {
            return await this.getJson(
                "/api/geocode/reverse?lat=" + encodeURIComponent(lat) + "&lng=" + encodeURIComponent(lng)
            );
        }
    }

    /**
     * Kelas OOP 2: Pengelola Tema (Dark Mode, Skala Font Ctrl+(+)/(-)/0 & Ctrl+Scroll, Jam Live WIB, & Verifikasi 2 Tahap)
     */
    class WarlokThemeController {
        constructor() {
            this.minFontPx = 12;
            this.defaultFontPx = 16;
            this.maxFontPx = 24;
            this.hudTimer = null;
            this.resizeTimer = null;
            this.wheelAccum = 0;
            this.lastWheelAt = 0;
            this.wheelThreshold = 50;
            this.pendingCallback = null;
        }

        init() {
            this.initIntegratedFontZoom();
            this.syncThemeIcons();
            this.startLiveClock();
            this.initProfileDropdown();
            this.initTwoStepVerification();
        }

        getCurrentFontPx() {
            const saved = parseFloat(localStorage.getItem("warlok_font_px") || String(this.defaultFontPx));
            if (isNaN(saved)) return this.defaultFontPx;
            return Math.min(this.maxFontPx, Math.max(this.minFontPx, Math.round(saved)));
        }

        showFontHud(px) {
            const hudEl = document.getElementById("warlokFontScaleHud");
            const hudTextEl = document.getElementById("warlokFontScaleText");
            if (!hudEl || !hudTextEl) return;

            const pct = Math.round((px / this.defaultFontPx) * 100);
            hudTextEl.textContent = "Ukuran Font: " + pct + "% (" + px + "px)"
                    + (px !== this.defaultFontPx ? " | Ctrl+0 Reset" : "");
            hudEl.classList.remove("hidden");
            hudEl.classList.add("inline-flex");
            requestAnimationFrame(() => {
                hudEl.classList.remove("opacity-0");
                hudEl.classList.add("opacity-100");
            });

            clearTimeout(this.hudTimer);
            this.hudTimer = setTimeout(() => {
                hudEl.classList.remove("opacity-100");
                hudEl.classList.add("opacity-0");
                setTimeout(() => {
                    if (hudEl.classList.contains("opacity-0")) {
                        hudEl.classList.add("hidden");
                        hudEl.classList.remove("inline-flex");
                    }
                }, 200);
            }, 1250);
        }

        applyFontPx(nextPx, announce) {
            const clamped = Math.min(this.maxFontPx, Math.max(this.minFontPx, Math.round(nextPx)));
            localStorage.setItem("warlok_font_px", String(clamped));
            document.documentElement.style.fontSize = clamped + "px";

            if (announce) {
                this.showFontHud(clamped);
            }

            clearTimeout(this.resizeTimer);
            this.resizeTimer = setTimeout(() => {
                window.dispatchEvent(new Event("resize"));
            }, 140);
        }

        initIntegratedFontZoom() {
            window.addEventListener("keydown", (e) => {
                if (!(e.ctrlKey || e.metaKey) || e.altKey) return;

                const isZoomIn = e.key === "+" || e.key === "=" || e.code === "Equal" || e.code === "NumpadAdd";
                const isZoomOut = e.key === "-" || e.key === "_" || e.code === "Minus" || e.code === "NumpadSubtract";
                const isZoomReset = e.key === "0" || e.code === "Digit0" || e.code === "Numpad0";

                if (isZoomIn) {
                    e.preventDefault();
                    this.applyFontPx(this.getCurrentFontPx() + 1, true);
                } else if (isZoomOut) {
                    e.preventDefault();
                    this.applyFontPx(this.getCurrentFontPx() - 1, true);
                } else if (isZoomReset) {
                    e.preventDefault();
                    this.applyFontPx(this.defaultFontPx, true);
                }
            });

            window.addEventListener("wheel", (e) => {
                if (!(e.ctrlKey || e.metaKey)) return;
                e.preventDefault();

                const now = Date.now();
                if (now - this.lastWheelAt > 260) {
                    this.wheelAccum = 0;
                }
                this.lastWheelAt = now;

                let delta = e.deltaY;
                if (e.deltaMode === 1) delta *= 33;
                else if (e.deltaMode === 2) delta *= 100;

                if ((this.wheelAccum > 0 && delta < 0) || (this.wheelAccum < 0 && delta > 0)) {
                    this.wheelAccum = 0;
                }

                if (Math.abs(delta) >= this.wheelThreshold) {
                    this.wheelAccum = 0;
                    this.applyFontPx(this.getCurrentFontPx() + (delta < 0 ? 1 : -1), true);
                    return;
                }

                this.wheelAccum += delta;
                if (Math.abs(this.wheelAccum) >= this.wheelThreshold) {
                    const dir = this.wheelAccum < 0 ? 1 : -1;
                    this.wheelAccum -= (this.wheelAccum < 0 ? -this.wheelThreshold : this.wheelThreshold);
                    this.applyFontPx(this.getCurrentFontPx() + dir, true);
                }
            }, { passive: false });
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
                    profileMenu.classList.toggle("hidden");
                });
                document.addEventListener("click", (e) => {
                    if (!profileMenu.contains(e.target) && !profileBtn.contains(e.target)) {
                        profileMenu.classList.add("hidden");
                    }
                });
            }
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
                if (!checkEl.checked || confirmBtn.disabled) return;
                confirmBtn.disabled = true;
                const cb = this.pendingCallback;
                closeTwoStep();
                if (typeof cb === "function") cb();
            });

            this.openConfirmModal = (opts) => {
                titleEl.textContent = opts.title || "Verifikasi Tindakan Penting";
                msgEl.textContent = opts.message || "Pastikan seluruh informasi sudah sesuai sebelum melanjutkan.";
                sumEl.textContent = "";

                if (Array.isArray(opts.summaryRows) && opts.summaryRows.length > 0) {
                    opts.summaryRows.forEach((row) => {
                        const p = document.createElement("p");
                        if (row.label) {
                            p.appendChild(document.createTextNode(row.label + ": "));
                        }
                        const b = document.createElement("b");
                        if (row.className) b.className = row.className;
                        b.textContent = String(row.value != null ? row.value : "");
                        p.appendChild(b);
                        sumEl.appendChild(p);
                    });
                    sumEl.classList.remove("hidden");
                } else if (opts.summaryText) {
                    const p = document.createElement("p");
                    p.className = "font-semibold";
                    p.textContent = String(opts.summaryText);
                    sumEl.appendChild(p);
                    sumEl.classList.remove("hidden");
                } else if (opts.summaryHtml) {
                    sumEl.innerHTML = opts.summaryHtml;
                    sumEl.classList.remove("hidden");
                } else {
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
                if (form.dataset.submitting === "1") {
                    e.preventDefault();
                    return;
                }
                if (!form.hasAttribute("data-verify-title")) return;
                if (form.dataset.verifiedPassed === "1") {
                    form.dataset.verifiedPassed = "";
                    form.dataset.submitting = "1";
                    form.querySelectorAll('button[type="submit"], input[type="submit"]').forEach((btn) => {
                        btn.disabled = true;
                    });
                    return;
                }

                e.preventDefault();

                let summaryRows = [];
                let summaryText = "";
                if (form.dataset.verifyType === "register") {
                    const roleVal = form.querySelector('[name="role"]')?.value || "";
                    const nameVal = form.querySelector('[name="name"]')?.value || "-";
                    const userVal = form.querySelector('[name="username"]')?.value || "-";
                    const tokoVal = form.querySelector('[name="nama_toko"]')?.value || "";
                    const alamatVal = form.querySelector('[name="alamat"]')?.value || "";
                    const latVal = form.querySelector('[name="latitude"]')?.value || "";
                    const lngVal = form.querySelector('[name="longitude"]')?.value || "";
                    const confirmedVal = form.querySelector('[name="coords_confirmed"]')?.value === "1";

                    summaryRows = [
                        { label: "Peran Dipilih", value: roleVal, className: "uppercase" },
                        { label: "Nama Lengkap", value: nameVal },
                        { label: "Username Login", value: userVal }
                    ];
                    if (roleVal === "merchant" && tokoVal) {
                        summaryRows.push({ label: "Nama Toko Fisik", value: tokoVal });
                    }
                    if (alamatVal) {
                        summaryRows.push({
                            label: roleVal === "merchant" ? "Alamat Lengkap Warung" : "Alamat",
                            value: alamatVal
                        });
                    }
                    if (roleVal === "merchant") {
                        summaryRows.push({
                            label: "Titik Peta",
                            value: confirmedVal && latVal && lngVal
                                ? (latVal + ", " + lngVal + " (Terkonfirmasi)")
                                : "Akan dipetakan otomatis dari alamat lengkap"
                        });
                    }
                } else if (form.dataset.verifySummary) {
                    summaryText = form.dataset.verifySummary;
                }

                this.openConfirmModal({
                    title: form.getAttribute("data-verify-title"),
                    message: form.getAttribute("data-verify-message") || "Tindakan ini memerlukan konfirmasi tahap kedua agar tidak terjadi kesalahan input.",
                    summaryRows: summaryRows,
                    summaryText: summaryText,
                    confirmText: form.getAttribute("data-verify-button") || "Ya, Verifikasi & Lanjutkan",
                    onConfirm: () => {
                        if (form.dataset.submitting === "1") return;
                        form.dataset.verifiedPassed = "1";
                        if (typeof form.requestSubmit === "function") {
                            form.requestSubmit();
                        } else {
                            form.dataset.submitting = "1";
                            form.querySelectorAll('button[type="submit"], input[type="submit"]').forEach((btn) => {
                                btn.disabled = true;
                            });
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
    window.toggleWarlokDarkMode = () => themeCtrl.toggleDarkMode();
    window.openBantuanWarung = () => themeCtrl.openBantuanModal();
    window.warlokConfirm2Step = (opts) => {
        if (themeCtrl.openConfirmModal) themeCtrl.openConfirmModal(opts);
    };

    if (document.readyState === "loading") {
        document.addEventListener("DOMContentLoaded", () => themeCtrl.init());
    } else {
        themeCtrl.init();
    }
})(window);
