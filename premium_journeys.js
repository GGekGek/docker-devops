"use strict";

(() => {
  const support = window.CourseExperience || {};
  const journeys = [...document.querySelectorAll("[data-lab-journey]")];
  const worldLinks = [...document.querySelectorAll("[data-world-href], .lab-journey a[href]")];
  if (journeys.length) document.documentElement.classList.add("lab-journey-js");

  function world() {
    try {
      const value = support.getWorld?.();
      if (["laptop", "remote", "engineer"].includes(value)) return value;
    } catch (_) { /* Use the URL or the local route below. */ }
    const query = new URLSearchParams(location.search).get("world");
    return ["laptop", "remote", "engineer"].includes(query) ? query : "laptop";
  }

  function execution() {
    try {
      const value = support.getExecution?.();
      if (["laptop", "remote"].includes(value)) return value;
    } catch (_) { /* Use a safe display fallback. */ }
    try {
      const saved = localStorage.getItem("docker-course:environment:v4");
      if (saved === "cloud") return "remote";
    } catch (_) { /* Storage may be unavailable for local course files. */ }
    return world() === "remote" || world() === "engineer" ? "remote" : "laptop";
  }

  function updateWorldLinks() {
    const selected = world();
    worldLinks.forEach((anchor) => {
      const original = anchor.dataset.originalWorldHref || anchor.getAttribute("href");
      if (!original || original.startsWith("#")) return;
      anchor.dataset.originalWorldHref = original;
      try {
        const url = new URL(original, location.href);
        if (url.protocol !== location.protocol || url.origin !== location.origin || !url.pathname.endsWith(".html")) return;
        url.searchParams.set("world", url.pathname.includes("/engineer/") ? "engineer" : selected);
        anchor.setAttribute("href", url.href);
      } catch (_) { /* Keep the original usable link. */ }
    });
  }

  function decorateSource(root) {
    root.querySelectorAll(".lab-step-source p, .lab-checkpoint-source p").forEach((paragraph) => {
      const strong = paragraph.firstElementChild;
      if (!strong || strong.tagName !== "STRONG") return;
      const title = strong.textContent.trim().toLowerCase();
      if (title.startsWith("what should you see")) paragraph.classList.add("lab-observation");
      if (title.startsWith("if it fails")) paragraph.classList.add("lab-rescue");
      if (title.startsWith("one simple question")) paragraph.classList.add("lab-question");
    });
  }

  async function copyExact(text) {
    if (navigator.clipboard?.writeText) {
      try {
        await navigator.clipboard.writeText(text);
        return true;
      } catch (_) { /* File URLs may not grant clipboard access. */ }
    }
    const fallback = document.createElement("textarea");
    fallback.value = text;
    fallback.style.position = "fixed";
    fallback.style.opacity = "0";
    document.body.appendChild(fallback);
    fallback.select();
    let copied = false;
    try { copied = document.execCommand("copy"); } catch (_) { /* Leave text visible. */ }
    fallback.remove();
    return copied;
  }

  function installCopyButtons(root) {
    root.querySelectorAll(".lab-step-source pre, .lab-checkpoint-source pre").forEach((pre) => {
      const code = pre.querySelector("code");
      if (!code) return;
      const button = document.createElement("button");
      button.type = "button";
      button.className = "lab-copy";
      button.textContent = "Copy commands";
      button.setAttribute("aria-label", "Copy this exact command block");
      button.addEventListener("click", async () => {
        const copied = await copyExact(code.textContent);
        button.textContent = copied ? "Copied" : "Select code to copy";
        setTimeout(() => { button.textContent = "Copy commands"; }, 2400);
      });
      pre.appendChild(button);
    });
  }

  function initJourney(root) {
    const lab = root.dataset.labId;
    const panels = [...root.querySelectorAll("[data-step-panel]")];
    const tabs = [...root.querySelectorAll(".lab-step-tab")];
    const stepChecks = [...root.querySelectorAll("[data-step-reviewed]")];
    const checkpointList = root.querySelector(".lab-checkpoint-source ol");
    const checkpointChecks = [];
    if (checkpointList) {
      [...checkpointList.children].filter((item) => item.tagName === "LI").forEach((item, index) => {
        const check = document.createElement("input");
        check.type = "checkbox";
        check.dataset.checkReviewed = String(index + 1);
        check.setAttribute("aria-label", `Self-mark checkpoint ${index + 1}`);
        item.prepend(check);
        checkpointChecks.push(check);
      });
    }
    let labWorkStep = 1;
    let activeSection = "where-am-i";
    let state = { steps: [], checks: [], lastStep: 1 };
    let storageAvailable = true;
    const memory = new Map();

    const key = () => `docker-course:lab-journey:v5:${lab}:${execution()}`;
    const normalize = (saved) => ({
      steps: Array.isArray(saved?.steps) ? [...new Set(saved.steps.filter((item) => Number.isInteger(item) && item >= 1 && item <= panels.length))] : [],
      checks: Array.isArray(saved?.checks) ? [...new Set(saved.checks.filter((item) => Number.isInteger(item) && item >= 1 && item <= checkpointChecks.length))] : [],
      lastStep: Number.isInteger(saved?.lastStep) && saved.lastStep >= 1 && saved.lastStep <= panels.length ? saved.lastStep : 1,
    });
    function readState() {
      try {
        const stored = localStorage.getItem(key());
        state = normalize(stored ? JSON.parse(stored) : memory.get(key()));
      } catch (_) { state = normalize(memory.get(key())); storageAvailable = false; }
      updateProgress();
    }
    function saveState() {
      memory.set(key(), { steps: [...state.steps], checks: [...state.checks], lastStep: state.lastStep });
      try { localStorage.setItem(key(), JSON.stringify(state)); }
      catch (_) { storageAvailable = false; }
      updateProgress();
    }
    function updateProgress() {
      stepChecks.forEach((box) => { box.checked = state.steps.includes(Number(box.dataset.stepReviewed)); });
      tabs.forEach((tab) => { tab.dataset.reviewed = String(state.steps.includes(Number(tab.dataset.stepTarget))); });
      checkpointChecks.forEach((box) => { box.checked = state.checks.includes(Number(box.dataset.checkReviewed)); });
      const count = root.querySelector("[data-progress-count]");
      if (count) count.textContent = `${state.steps.length}/${panels.length}`;
      const fill = root.querySelector("[data-progress-fill]");
      if (fill) fill.style.width = `${100 * state.steps.length / Math.max(1, panels.length)}%`;
      const status = root.querySelector("[data-check-status]");
      if (status) status.textContent = checkpointChecks.length ? `${state.checks.length}/${checkpointChecks.length} checks self-marked${storageAvailable ? " in this browser" : " for this open page"}. Run the source checks yourself.` : "Run the source checks yourself.";
    }

    function activate(number, focus = false, scroll = false) {
      if (!Number.isInteger(number) || number < 1 || number > panels.length) return;
      labWorkStep = number;
      state.lastStep = number;
      saveState();
      panels.forEach((panel) => { panel.hidden = Number(panel.dataset.stepPanel) !== number; });
      tabs.forEach((tab) => { tab.setAttribute("aria-current", Number(tab.dataset.stepTarget) === number ? "step" : "false"); });
      const stepper = root.querySelector(".lab-stepper");
      const tab = tabs[number - 1];
      if (stepper && tab) {
        const left = tab.getBoundingClientRect().left - stepper.getBoundingClientRect().left + stepper.scrollLeft;
        stepper.scrollLeft = left - (stepper.clientWidth - tab.clientWidth) / 2;
      }
      const selected = panels[number - 1];
      if (scroll) selected.scrollIntoView({ behavior: matchMedia("(prefers-reduced-motion: reduce)").matches ? "auto" : "smooth", block: "start" });
      if (focus) {
        const heading = selected.querySelector("h2");
        if (heading) { heading.tabIndex = -1; heading.focus({ preventScroll: true }); }
      }
    }
    const primaryPanels = [...root.querySelectorAll('[data-primary-panel]')];
    const primaryLinks = [...root.querySelectorAll('[data-section-link]')];
    const picker = root.querySelector('[data-section-picker]');
    const sectionIds = primaryPanels.map(panel => panel.id);
    const visitedKey = `docker-course:lab-navigation:v5.1:${lab}`;
    let visited = new Set();
    try {
      const saved = JSON.parse(localStorage.getItem(visitedKey) || '[]');
      if (Array.isArray(saved)) visited = new Set(saved.filter(id => sectionIds.includes(id)));
    } catch (_) { /* Navigation remains usable without storage. */ }

    function routeFromHash() {
      let id;
      try { id = decodeURIComponent(location.hash.slice(1)); } catch (_) { id = ''; }
      const legacyStep = /^step-(\d+)$/.exec(id);
      if (legacyStep) return { section: 'work', step: Number(legacyStep[1]) };
      if (id === 'where') id = 'where-am-i';
      if (sectionIds.includes(id)) return { section: id, step: history.state?.labWorkStep };
      const target = document.getElementById(id);
      const owner = target?.closest('[data-primary-panel]');
      return { section: owner?.id || 'where-am-i', target: owner ? target : null };
    }
    function writeRoute(section) {
      const url = new URL(location.href);
      url.hash = section;
      history.pushState({ ...history.state, labWorkStep }, '', url);
    }
    function showSection(section, { focus = false, scroll = false, step = null, target = null } = {}) {
      activeSection = sectionIds.includes(section) ? section : 'where-am-i';
      root.dataset.activeSection = activeSection;
      primaryPanels.forEach(panel => { panel.hidden = panel.id !== activeSection; });
      if (activeSection === 'work') activate(Number.isInteger(step) ? step : labWorkStep);
      visited.add(activeSection);
      try { localStorage.setItem(visitedKey, JSON.stringify([...visited])); } catch (_) {}
      primaryLinks.forEach(link => {
        const id = link.dataset.sectionLink;
        const current = id === activeSection;
        if (current) link.setAttribute('aria-current', 'step');
        else link.removeAttribute('aria-current');
        const status = current ? '●' : visited.has(id) ? '✓' : '○';
        link.querySelector('[data-section-status]').textContent = status;
        link.setAttribute('aria-label', `${link.textContent.slice(1).trim()} — ${current ? 'current' : visited.has(id) ? 'visited' : 'not visited'}`);
      });
      picker.value = activeSection;
      [...picker.options].forEach((option,index) => {
        const status = option.value === activeSection ? '●' : visited.has(option.value) ? '✓' : '○';
        option.textContent = `${status} ${primaryPanels[index].querySelector('.lab-primary-heading h2').textContent}`;
      });
      if (scroll) (target || root.querySelector('.lab-layout')).scrollIntoView({ behavior: 'auto', block: 'start' });
      if (focus) document.getElementById(activeSection + '-heading').focus({ preventScroll: true });
    }
    function restoreRoute(scroll = true, focus = false) {
      const route = routeFromHash();
      showSection(route.section, { scroll, focus, step: route.step, target: route.target });
    }
    root.addEventListener('click', event => {
      const link = event.target.closest('a[href^="#"]');
      if (!link || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey || event.button !== 0) return;
      const id = link.getAttribute('href').slice(1);
      if (!sectionIds.includes(id)) return;
      event.preventDefault();
      writeRoute(id);
      showSection(id, { focus: true, scroll: true });
    });
    picker.addEventListener('change', () => {
      writeRoute(picker.value);
      showSection(picker.value, { focus: true, scroll: true });
    });
    root.querySelectorAll('[data-step-target]').forEach(control => {
      control.addEventListener('click', () => {
        activate(Number(control.dataset.stepTarget), true, false);
        writeRoute('work');
        showSection('work');
      });
    });
    window.addEventListener('hashchange', () => restoreRoute(true, true));
    window.addEventListener('popstate', () => restoreRoute(true, true));
    stepChecks.forEach((box) => box.addEventListener("change", () => {
      const number = Number(box.dataset.stepReviewed);
      state.steps = box.checked ? [...new Set([...state.steps, number])].sort() : state.steps.filter((item) => item !== number);
      saveState();
    }));
    checkpointChecks.forEach((box) => box.addEventListener("change", () => {
      const number = Number(box.dataset.checkReviewed);
      state.checks = box.checked ? [...new Set([...state.checks, number])].sort() : state.checks.filter((item) => item !== number);
      saveState();
    }));

    function updateContext(changed = false) {
      const selected = execution();
      root.querySelectorAll('[data-execution-note]').forEach(note => { note.hidden = note.dataset.executionNote !== selected; });
      root.querySelectorAll('[data-primary-context]').forEach(note => {
        note.textContent = `My ${selected === 'remote' ? 'Own Cloud' : 'Laptop'} · ${world() === 'engineer' ? 'reference view; work on your own machine' : 'your execution environment'}`;
      });
      const engineerNote = root.querySelector('[data-engineer-context]');
      if (engineerNote) engineerNote.hidden = world() !== 'engineer';
      const drawer = root.querySelector('[data-engineer-drawer]');
      if (drawer && world() === 'engineer') drawer.open = true;
      const previousStep = labWorkStep;
      readState();
      activate(changed ? previousStep : state.lastStep);
      // Environment changes never select a primary section or rewrite its hash.
    }
    decorateSource(root);
    installCopyButtons(root);
    updateContext();
    restoreRoute(false);
    // Suppress browser restoration into hidden former content on a fresh open.
    if ('scrollRestoration' in history) history.scrollRestoration = 'manual';
    const initialScroll = () => {
      if (location.hash) restoreRoute(true);
      else window.scrollTo(0, 0);
    };
    if (document.readyState === 'complete') requestAnimationFrame(initialScroll);
    else window.addEventListener('load', () => requestAnimationFrame(initialScroll), { once: true });
    window.addEventListener('course:world-change', () => updateContext(true));
    root.querySelector('[data-progress-reset]')?.addEventListener('click', () => {
      state = { steps: [], checks: [], lastStep: 1 };
      saveState();
      activate(1, true, false);
      const url = new URL(location.href); url.hash = activeSection;
      history.replaceState({ ...history.state, labWorkStep: 1 }, '', url);
    });

  }

  updateWorldLinks();
  journeys.forEach(initJourney);
  window.addEventListener("course:world-change", updateWorldLinks);

  // Print the entire canonical journey, including collapsed source/reference details.
  let previouslyOpen = [];
  window.addEventListener("beforeprint", () => {
    previouslyOpen = [...document.querySelectorAll(".lab-journey details")].filter((detail) => detail.open);
    document.querySelectorAll(".lab-journey details").forEach((detail) => { detail.open = true; });
  });
  window.addEventListener("afterprint", () => {
    document.querySelectorAll(".lab-journey details").forEach((detail) => { detail.open = previouslyOpen.includes(detail); });
  });
})();
