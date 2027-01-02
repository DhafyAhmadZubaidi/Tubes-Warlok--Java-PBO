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

        async syncDeviceLocation(lat, lng, accuracy) {
            return await this.postJson("/api/location", {
                lat: lat,
                lng: lng,
                accuracy: accuracy != null ? Math.round(accuracy) : 0
            });
        }

        async getShowcaseMap(params) {
            const qs = new URLSearchParams();
            if (params && typeof params === "object") {
                Object.keys(params).forEach((k) => {
                    if (params[k] !== undefined && params[k] !== null && params[k] !== "") {
                        qs.set(k, String(params[k]));
                    }
                });
            }
            const query = qs.toString();
            return await this.getJson("/api/showcase/map" + (query ? ("?" + query) : ""));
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

    /**
     * Kelas OOP 3: Pengelola Tampilan Peta Showcase (Leaflet Renderer tipis)
     * Seluruh perhitungan jarak Haversine, penyimpanan lokasi GPS device di session, dan konfigurasi peta
     * dikelola oleh Backend Java (ShowcaseMapService + ApiServlet /api/location & /api/showcase/map).
     */
    class WarlokShowcaseMap {
        constructor(options) {
            this.mapElementId = options.mapElementId || "leafletShowcaseMap";
            this.legendElementId = options.legendElementId || "mapLegend";
            this.apiClient = options.apiClient;
            this.mapConfig = options.mapConfig || {};
            this.userLocation = options.userLocation || { detected: false, lat: null, lng: null, accuracy: null };
            this.onBackendSync = options.onBackendSync || null;
            this.onStatusChange = options.onStatusChange || null;
            this.onToast = options.onToast || null;

            this.map = null;
            this.userMarker = null;
            this.accuracyCircle = null;
            this.radiusCircle = null;
            this.storeMarkersLayer = null;
            this.storeMarkerById = {};
        }

        static esc(val) {
            return String(val ?? "")
                .replace(/&/g, "&amp;")
                .replace(/</g, "&lt;")
                .replace(/>/g, "&gt;")
                .replace(/"/g, "&quot;")
                .replace(/'/g, "&#39;");
        }

        static formatDistance(m) {
            if (m === null || m === undefined || Number(m) < 0 || Number.isNaN(Number(m))) {
                return "Menunggu GPS";
            }
            const meters = Number(m);
            return meters < 1000
                ? (meters + " m")
                : ((meters / 1000).toFixed(1).replace(".", ",") + " km");
        }

        init() {
            if (typeof window.L === "undefined") return;
            const cfg = this.mapConfig;
            const initLat = this.userLocation.detected && this.userLocation.lat != null
                ? this.userLocation.lat
                : (cfg.center_lat != null ? cfg.center_lat : -6.9175);
            const initLng = this.userLocation.detected && this.userLocation.lng != null
                ? this.userLocation.lng
                : (cfg.center_lng != null ? cfg.center_lng : 107.6191);
            const initZoom = cfg.default_zoom || 15;

            this.map = window.L.map(this.mapElementId).setView([initLat, initLng], initZoom);
            window.L.tileLayer(cfg.tile_url || "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png", {
                maxZoom: cfg.max_zoom || 19,
                attribution: cfg.attribution || "&copy; OpenStreetMap"
            }).addTo(this.map);

            this.storeMarkersLayer = window.L.layerGroup().addTo(this.map);

            if (this.userLocation.detected && this.userLocation.lat != null && this.userLocation.lng != null) {
                this.renderUserMarker(this.userLocation);
                this.emitStatus(
                    "ok",
                    "GPS Device Aktif (" + Number(this.userLocation.lat).toFixed(5) + ", "
                        + Number(this.userLocation.lng).toFixed(5) + ")"
                        + (this.userLocation.accuracy ? " ±" + this.userLocation.accuracy + " m" : "")
                );
            } else {
                this.emitStatus("loading", "Menunggu lokasi GPS asli device untuk menghitung jarak...");
            }

            window.addEventListener("resize", () => this.invalidateSize());
        }

        emitStatus(status, message) {
            if (typeof this.onStatusChange === "function") {
                this.onStatusChange(status, message);
            }
        }

        emitToast(msg) {
            if (typeof this.onToast === "function") {
                this.onToast(msg);
            }
        }

        invalidateSize() {
            if (this.map) {
                this.map.invalidateSize();
            }
        }

        renderUserMarker(loc) {
            if (!this.map || !loc || !loc.detected || loc.lat == null || loc.lng == null) return;
            const lat = Number(loc.lat);
            const lng = Number(loc.lng);
            const acc = loc.accuracy ? Math.round(Number(loc.accuracy)) : 0;

            const icon = window.L.divIcon({
                className: "user-device-marker",
                html: '<div style="width:18px;height:18px;border-radius:9999px;background:#E74C3C;border:3px solid #fff;box-shadow:0 0 0 4px rgba(231,76,60,.28);"></div>',
                iconSize: [18, 18],
                iconAnchor: [9, 9]
            });

            const popupHtml =
                '<div style="font-family:\'Plus Jakarta Sans\',sans-serif;font-size:12px;line-height:1.45;">' +
                    '<b>Lokasi Asli Device Anda (GPS)</b><br>' +
                    'Lat: <code>' + lat.toFixed(6) + '</code><br>' +
                    'Lng: <code>' + lng.toFixed(6) + '</code>' +
                    (acc > 0 ? '<br>Akurasi: &plusmn;' + acc + ' m' : '') +
                    '<div style="font-size:10px;color:#64748b;margin-top:4px;">Titik acuan utama jarak warung (Backend Java)</div>' +
                '</div>';

            if (!this.userMarker) {
                this.userMarker = window.L.marker([lat, lng], { icon: icon }).addTo(this.map);
            } else {
                this.userMarker.setLatLng([lat, lng]);
            }
            this.userMarker.bindPopup(popupHtml);

            if (this.accuracyCircle) {
                this.map.removeLayer(this.accuracyCircle);
                this.accuracyCircle = null;
            }
            if (acc > 0) {
                this.accuracyCircle = window.L.circle([lat, lng], {
                    radius: Math.min(acc, 500),
                    color: "#2563EB",
                    weight: 1.2,
                    fillColor: "#3B82F6",
                    fillOpacity: 0.12
                }).addTo(this.map);
            }
        }

        renderStores(visibleStores, selectedStoreId, radiusMeter) {
            if (!this.map || !this.storeMarkersLayer) return;
            this.storeMarkersLayer.clearLayers();
            this.storeMarkerById = {};

            if (this.radiusCircle) {
                this.map.removeLayer(this.radiusCircle);
                this.radiusCircle = null;
            }

            if (radiusMeter > 0 && this.userLocation.detected && this.userLocation.lat != null && this.userLocation.lng != null) {
                this.radiusCircle = window.L.circle([this.userLocation.lat, this.userLocation.lng], {
                    radius: radiusMeter,
                    color: "#E74C3C",
                    weight: 1.8,
                    fillColor: "#E74C3C",
                    fillOpacity: 0.08,
                    dashArray: "5 5"
                }).addTo(this.map);
            }

            let legendHtml = "";
            const esc = WarlokShowcaseMap.esc;
            const fmtDist = WarlokShowcaseMap.formatDistance;

            (visibleStores || []).forEach((st, idx) => {
                const isSelected = selectedStoreId === st.id;
                const pinColor = !st.open ? "#94a3b8" : (isSelected ? "#E74C3C" : "#2C3E50");
                const size = isSelected ? 32 : 26;

                const icon = window.L.divIcon({
                    className: "warung-pin-icon",
                    html: '<div style="width:' + size + 'px;height:' + size + 'px;border-radius:9999px;background:' + pinColor + ';color:#fff;font-weight:800;font-size:11px;display:flex;align-items:center;justify-content:center;border:2.5px solid #fff;box-shadow:0 3px 10px rgba(0,0,0,.28);">' + (idx + 1) + '</div>',
                    iconSize: [size, size],
                    iconAnchor: [size / 2, size / 2]
                });

                const popupHtml =
                    '<div style="min-width:210px;max-width:250px;font-family:\'Plus Jakarta Sans\',sans-serif;font-size:12px;line-height:1.45;">' +
                        '<div style="font-weight:800;font-size:13px;margin-bottom:3px;">' + esc(st.name) + '</div>' +
                        '<div style="font-size:11px;margin-bottom:5px;opacity:0.85;"><b>Alamat:</b> ' + esc(st.address || "-") + '</div>' +
                        '<div style="font-weight:700;color:' + (st.open ? "#059669" : "#dc2626") + ';font-size:11px;">' +
                            (st.open ? "Sedang Buka" : "Sedang Tutup") + " &bull; " + esc(st.jam_kerja) +
                        '</div>' +
                        '<div style="font-size:11px;margin-top:2px;">' + esc(st.hari_operasional) + ' &bull; Jarak <b>' + esc(fmtDist(st.dist)) + '</b> &bull; ' + Number(st.ready_products) + ' produk</div>' +
                        '<div style="font-size:11px;margin-top:2px;color:#b45309;font-weight:700;">' +
                            (st.review_count > 0
                                ? ("Rating Toko &#9733; " + Number(st.rate).toFixed(1) + (Number(st.product_rate) > 0 ? " &bull; Produk &#9733; " + Number(st.product_rate).toFixed(1) : ""))
                                : "Belum ada ulasan pembeli") +
                        '</div>' +
                        '<button type="button" onclick="pilihToko(' + Number(st.id) + ', true)" style="margin-top:8px;width:100%;padding:6px 10px;border-radius:8px;background:#E74C3C;color:#fff;font-weight:700;font-size:11px;border:0;cursor:pointer;">' +
                            (isSelected ? "Tampilkan Semua Warung" : "Buka Etalase Warung Ini") +
                        '</button>' +
                    '</div>';

                const marker = window.L.marker([st.lat, st.lng], { icon: icon })
                    .bindPopup(popupHtml, {
                        maxWidth: 245,
                        autoPanPaddingTopLeft: window.L.point(50, 14),
                        autoPanPaddingBottomRight: window.L.point(14, 14)
                    })
                    .addTo(this.storeMarkersLayer);

                this.storeMarkerById[st.id] = marker;

                legendHtml += '<button type="button" onclick="pilihToko(' + Number(st.id) + ', true)" class="w-full flex items-start justify-between gap-2 px-2.5 py-2 rounded-lg text-left cursor-pointer transition ' +
                    (isSelected ? "bg-[#fdecea] text-[#E74C3C] font-bold" : "hover:bg-slate-100 text-[#2C3E50]") + '">' +
                    '<span class="flex items-start gap-2 min-w-0 flex-1">' +
                        '<span class="w-4 h-4 mt-0.5 rounded-full text-[10px] font-bold text-white flex items-center justify-center shrink-0" style="background:' + pinColor + '">' + (idx + 1) + '</span>' +
                        '<span class="min-w-0 flex-1">' +
                            '<span class="block truncate font-bold">' + esc(st.name) + '</span>' +
                            '<span class="block truncate text-[10px] font-normal ' + (isSelected ? "text-[#E74C3C]/80" : "text-gray-400") + '" title="' + esc(st.address || "") + '">' + esc(st.address || "-") + '</span>' +
                        '</span>' +
                    '</span>' +
                    '<span class="text-[10px] shrink-0 font-semibold mt-0.5">' + esc(fmtDist(st.dist)) + '</span>' +
                '</button>';
            });

            const legendEl = document.getElementById(this.legendElementId);
            if (legendEl) {
                legendEl.innerHTML = legendHtml || '<p class="text-center text-gray-400 py-2">Tidak ada warung dalam filter radius ini.</p>';
            }
        }

        focusStore(store) {
            if (!this.map || !store) return;
            const zoom = this.mapConfig.focus_zoom || 16;
            this.map.flyTo([store.lat, store.lng], zoom, { duration: 0.5 });
            if (this.storeMarkerById[store.id]) {
                this.storeMarkerById[store.id].openPopup();
            }
        }

        focusUser() {
            if (!this.map || !this.userLocation.detected || this.userLocation.lat == null || this.userLocation.lng == null) {
                return false;
            }
            const zoom = this.mapConfig.default_zoom || 15;
            this.map.flyTo([this.userLocation.lat, this.userLocation.lng], zoom, { duration: 0.5 });
            if (this.userMarker) {
                this.userMarker.openPopup();
            }
            return true;
        }

        fitRadius() {
            if (this.map && this.radiusCircle) {
                this.map.fitBounds(this.radiusCircle.getBounds(), { padding: [15, 15] });
            }
        }

        fitStores(stores) {
            if (!this.map || !stores || !stores.length) return;
            const bounds = window.L.latLngBounds(stores.map((st) => [st.lat, st.lng]));
            this.map.fitBounds(bounds, { padding: [24, 24], maxZoom: 15 });
        }

        detectDeviceGps(options) {
            const opts = options || {};
            const showToastMsg = Boolean(opts.showToast);
            const flyToUser = opts.flyToUser !== false;
            const onStart = opts.onStart;
            const onFinish = opts.onFinish;

            if (!navigator.geolocation) {
                this.emitStatus("error", "Browser tidak mendukung Geolocation GPS.");
                if (showToastMsg) this.emitToast("Browser Anda tidak mendukung fitur GPS Geolocation.");
                if (typeof onFinish === "function") onFinish();
                return;
            }
            if (!window.isSecureContext) {
                this.emitStatus("error", "GPS membutuhkan akses localhost atau HTTPS.");
                if (showToastMsg) this.emitToast("Akses GPS browser memerlukan localhost atau HTTPS.");
                if (typeof onFinish === "function") onFinish();
                return;
            }

            if (typeof onStart === "function") onStart();
            this.emitStatus("loading", "Mendeteksi lokasi asli device & menghitung jarak di backend...");

            navigator.geolocation.getCurrentPosition(
                async (pos) => {
                    const lat = pos.coords.latitude;
                    const lng = pos.coords.longitude;
                    const acc = Math.round(pos.coords.accuracy || 0);

                    try {
                        const resp = await this.apiClient.syncDeviceLocation(lat, lng, acc);
                        if (!resp.ok || !resp.data) {
                            throw new Error((resp.data && resp.data.message) || "Sinkronisasi lokasi backend gagal.");
                        }

                        this.userLocation = resp.data.user_location || {
                            detected: true, lat: lat, lng: lng, accuracy: acc
                        };
                        if (resp.data.map_config) {
                            this.mapConfig = resp.data.map_config;
                        }

                        this.renderUserMarker(this.userLocation);
                        this.emitStatus(
                            "ok",
                            "GPS Device Aktif (" + Number(lat).toFixed(5) + ", " + Number(lng).toFixed(5) + ")"
                                + (acc > 0 ? " ±" + acc + " m" : "")
                        );

                        if (typeof this.onBackendSync === "function") {
                            this.onBackendSync(resp.data);
                        }

                        if (flyToUser) {
                            this.focusUser();
                        }
                        if (showToastMsg) {
                            this.emitToast("Jarak warung dihitung ulang di backend dari lokasi asli device Anda (" + lat.toFixed(5) + ", " + lng.toFixed(5) + ").");
                        }
                    } catch (err) {
                        this.emitStatus("error", "Gagal menyinkronkan lokasi GPS ke server backend.");
                        if (showToastMsg) {
                            this.emitToast("Gagal menyinkronkan titik GPS device ke backend.");
                        }
                    } finally {
                        if (typeof onFinish === "function") onFinish();
                    }
                },
                (err) => {
                    let msg = "Gagal membaca GPS device. Izinkan akses lokasi agar jarak dihitung dari posisi Anda.";
                    if (err && err.code === 1) {
                        msg = "Izin lokasi ditolak browser. Aktifkan izin GPS untuk menghitung jarak dari device Anda.";
                    } else if (err && err.code === 2) {
                        msg = "Sinyal lokasi device tidak tersedia saat ini.";
                    } else if (err && err.code === 3) {
                        msg = "Waktu deteksi GPS habis. Coba klik tombol Lokasi GPS Device Saya lagi.";
                    }
                    this.emitStatus("error", msg);
                    if (showToastMsg) {
                        this.emitToast(msg);
                    }
                    if (typeof onFinish === "function") onFinish();
                },
                {
                    enableHighAccuracy: true,
                    timeout: 12000,
                    maximumAge: 0
                }
            );
        }
    }

    const themeCtrl = new WarlokThemeController();
    window.WarlokApiClient = WarlokApiClient;
    window.WarlokThemeController = WarlokThemeController;
    window.WarlokShowcaseMap = WarlokShowcaseMap;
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
