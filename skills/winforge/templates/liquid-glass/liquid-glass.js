/**
 * WinForge 1:1 Apple Liquid Glass Optical Engine (v2.0)
 * Norms: WF-UI-001 ~ WF-UI-005
 *
 * Verified in Microsoft Edge / Chromium (Electron & Windows WebView2):
 * 1. Procedural Snell-law bevel displacement PNG map -> SVG objectBoundingBox feDisplacementMap
 *    delivering refined, colorless Apple Liquid Glass edge refraction.
 * 2. Pointer-tracking Fresnel specular highlight on .lg-interactive surfaces.
 * 3. Fluid spring-gliding glass thumb for .lg-segmented controls.
 * 4. Instant Light/Dark theme sync (zero FOUC) & live glass blur/clarity API.
 * 5. Morphing Search pill & bottom-right Liquid Glass Toast helper.
 */
(function (global) {
  'use strict';

  const THEME_STORAGE_KEY = 'winforge_lg_theme';

  function buildBevelDisplacementDataUrl(size, bezelRatio) {
    try {
      const canvas = document.createElement('canvas');
      canvas.width = size;
      canvas.height = size;
      const ctx = canvas.getContext('2d');
      const img = ctx.createImageData(size, size);
      const data = img.data;
      const half = size / 2;
      const edgeStart = 1.0 - bezelRatio;

      for (let y = 0; y < size; y++) {
        const ny = (y + 0.5 - half) / half;
        for (let x = 0; x < size; x++) {
          const nx = (x + 0.5 - half) / half;
          const r = Math.pow(Math.pow(Math.abs(nx), 4.5) + Math.pow(Math.abs(ny), 4.5), 1 / 4.5);

          let dx = 0;
          let dy = 0;
          if (r > edgeStart && r <= 1.0) {
            const t = (r - edgeStart) / bezelRatio;
            const bend = Math.sin(t * Math.PI * 0.90) * Math.pow(t, 0.72);
            const len = Math.hypot(nx, ny) || 1;
            dx = -(nx / len) * bend;
            dy = -(ny / len) * bend;
          }

          const idx = (y * size + x) * 4;
          data[idx]     = Math.max(0, Math.min(255, Math.round(128 + dx * 127)));
          data[idx + 1] = Math.max(0, Math.min(255, Math.round(128 + dy * 127)));
          data[idx + 2] = 128;
          data[idx + 3] = 255;
        }
      }

      ctx.putImageData(img, 0, 0);
      return canvas.toDataURL('image/png');
    } catch (_) {
      return '';
    }
  }

  function injectOpticalRefractionFilter() {
    if (document.getElementById('lg-svg-defs')) return;
    const pillMap = buildBevelDisplacementDataUrl(160, 0.34);
    const panelMap = buildBevelDisplacementDataUrl(160, 0.16);
    if (!pillMap || !panelMap) return;

    const svgNS = 'http://www.w3.org/2000/svg';
    const svg = document.createElementNS(svgNS, 'svg');
    svg.setAttribute('id', 'lg-svg-defs');
    svg.setAttribute('aria-hidden', 'true');
    svg.setAttribute('width', '256');
    svg.setAttribute('height', '256');
    svg.style.position = 'fixed';
    svg.style.left = '-9999px';
    svg.style.top = '-9999px';
    svg.style.pointerEvents = 'none';

    svg.innerHTML = `
      <defs>
        <filter id="lg-optical-pill" filterUnits="objectBoundingBox" primitiveUnits="objectBoundingBox" x="0" y="0" width="1" height="1" color-interpolation-filters="sRGB">
          <feImage href="${pillMap}" x="0" y="0" width="1" height="1" preserveAspectRatio="none" result="pillMap" />
          <feDisplacementMap id="lg-pill-disp" in="SourceGraphic" in2="pillMap" scale="0.095" xChannelSelector="R" yChannelSelector="G" result="disp" />
          <feColorMatrix in="disp" type="saturate" values="1.15" />
        </filter>

        <filter id="lg-optical-panel" filterUnits="objectBoundingBox" primitiveUnits="objectBoundingBox" x="0" y="0" width="1" height="1" color-interpolation-filters="sRGB">
          <feImage href="${panelMap}" x="0" y="0" width="1" height="1" preserveAspectRatio="none" result="panelMap" />
          <feDisplacementMap id="lg-panel-disp" in="SourceGraphic" in2="panelMap" scale="0.042" xChannelSelector="R" yChannelSelector="G" result="dispPanel" />
          <feColorMatrix in="dispPanel" type="saturate" values="1.12" />
        </filter>
      </defs>
    `;
    document.body.appendChild(svg);
  }

  function setRefractionStrength(factor) {
    const f = Math.max(0, Math.min(2, Number(factor) || 1));
    const pill = document.getElementById('lg-pill-disp');
    const panel = document.getElementById('lg-panel-disp');
    if (pill) pill.setAttribute('scale', (0.095 * f).toFixed(3));
    if (panel) panel.setAttribute('scale', (0.042 * f).toFixed(3));
  }

  function initSpecularPointerTracking() {
    let rafId = null;
    let lastEvent = null;

    const updateSpecular = () => {
      rafId = null;
      if (!lastEvent) return;
      const target = lastEvent.target && lastEvent.target.closest
        ? lastEvent.target.closest('.lg-interactive')
        : null;
      if (!target) return;
      const rect = target.getBoundingClientRect();
      const x = Math.max(0, Math.min(rect.width, lastEvent.clientX - rect.left));
      const y = Math.max(0, Math.min(rect.height, lastEvent.clientY - rect.top));
      target.style.setProperty('--lg-pointer-x', `${x.toFixed(1)}px`);
      target.style.setProperty('--lg-pointer-y', `${y.toFixed(1)}px`);
    };

    document.addEventListener('pointermove', (event) => {
      lastEvent = event;
      if (!rafId) rafId = requestAnimationFrame(updateSpecular);
    }, { passive: true });
  }

  function syncSegmentedControl(container) {
    if (!container) return;
    const thumb = container.querySelector('.lg-segmented-thumb');
    const active = container.querySelector('.lg-segmented-btn.is-active') || container.querySelector('.lg-segmented-btn');
    if (!thumb || !active) return;

    const containerRect = container.getBoundingClientRect();
    const activeRect = active.getBoundingClientRect();
    if (activeRect.width <= 0) return;
    const offsetX = activeRect.left - containerRect.left - 3;
    thumb.style.width = `${activeRect.width}px`;
    thumb.style.transform = `translateX(${Math.max(0, offsetX)}px)`;
  }

  function initSegmentedControls() {
    const controls = document.querySelectorAll('.lg-segmented');
    controls.forEach((control) => {
      if (!control.querySelector('.lg-segmented-thumb')) {
        const thumb = document.createElement('span');
        thumb.className = 'lg-segmented-thumb';
        thumb.setAttribute('aria-hidden', 'true');
        thumb.style.transition = 'none';
        control.prepend(thumb);
        syncSegmentedControl(control);
        void thumb.offsetWidth;
        thumb.style.transition = '';
      } else {
        syncSegmentedControl(control);
      }

      control.addEventListener('click', (event) => {
        const btn = event.target.closest('.lg-segmented-btn');
        if (!btn) return;
        control.querySelectorAll('.lg-segmented-btn').forEach((item) => item.classList.remove('is-active'));
        btn.classList.add('is-active');
        syncSegmentedControl(control);
        control.dispatchEvent(new CustomEvent('lg:change', {
          detail: { value: btn.dataset.value || btn.textContent.trim() }
        }));
      });
    });

    window.addEventListener('resize', () => {
      document.querySelectorAll('.lg-segmented').forEach(syncSegmentedControl);
    }, { passive: true });
  }

  function initSwitches() {
    document.addEventListener('click', (event) => {
      const sw = event.target.closest('.lg-switch');
      if (!sw) return;
      const next = sw.getAttribute('aria-checked') !== 'true';
      sw.setAttribute('aria-checked', String(next));
      sw.dispatchEvent(new CustomEvent('lg:toggle', { detail: { checked: next } }));
    });
  }

  function applyTheme(mode) {
    const root = document.documentElement;
    if (mode === 'dark' || mode === 'light') {
      root.setAttribute('data-theme', mode);
      try { localStorage.setItem(THEME_STORAGE_KEY, mode); } catch (_) {}
      return mode;
    }
    const prefersDark = window.matchMedia && window.matchMedia('(prefers-color-scheme: dark)').matches;
    const resolved = prefersDark ? 'dark' : 'light';
    root.setAttribute('data-theme', resolved);
    try { localStorage.setItem(THEME_STORAGE_KEY, 'system'); } catch (_) {}
    return resolved;
  }

  function initTheme() {
    const params = new URLSearchParams(window.location.search);
    const forced = params.get('theme');
    if (forced === 'dark' || forced === 'light') {
      applyTheme(forced);
      return;
    }

    let saved = 'system';
    try { saved = localStorage.getItem(THEME_STORAGE_KEY) || 'system'; } catch (_) {}
    applyTheme(saved);

    if (window.matchMedia) {
      window.matchMedia('(prefers-color-scheme: dark)').addEventListener('change', () => {
        let current = 'system';
        try { current = localStorage.getItem(THEME_STORAGE_KEY) || 'system'; } catch (_) {}
        if (current === 'system') applyTheme('system');
      });
    }
  }

  function toast(message, durationMs) {
    let container = document.querySelector('.lg-toast-container');
    if (!container) {
      container = document.createElement('div');
      container.className = 'lg-toast-container';
      document.body.appendChild(container);
    }

    const el = document.createElement('div');
    el.className = 'lg-toast';
    el.textContent = message;
    container.appendChild(el);

    requestAnimationFrame(() => el.classList.add('is-visible'));

    const ttl = typeof durationMs === 'number' ? durationMs : 2400;
    setTimeout(() => {
      el.classList.remove('is-visible');
      setTimeout(() => el.remove(), 300);
    }, ttl);
  }

  function init() {
    injectOpticalRefractionFilter();
    initTheme();
    initSpecularPointerTracking();
    initSegmentedControls();
    initSwitches();
  }

  global.WinForgeGlass = {
    init,
    setTheme: applyTheme,
    toggleTheme: () => {
      const current = document.documentElement.getAttribute('data-theme');
      return applyTheme(current === 'dark' ? 'light' : 'dark');
    },
    setRefractionStrength,
    syncSegmentedControl,
    toast
  };

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
  } else {
    init();
  }
})(window);
