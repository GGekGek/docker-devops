"use strict";

/* The e-book owns only reading state and navigation. Conceptual experiments
   are supplied by the shared CourseModels implementation. */
document.addEventListener("DOMContentLoaded", () => {
  const book = document.querySelector("#premium-book");
  if (!book) return;

  const panels = [...book.querySelectorAll(".book-panel")];
  const byId = new Map(panels.map((panel) => [panel.id, panel]));
  const navLinks = [...book.querySelectorAll("[data-book-nav]")];
  const picker = book.querySelector("#book-chapter-picker");
  const count = book.querySelector("#book-progress-count");
  const progress = book.querySelector("#book-progress");
  const storageStatus = book.querySelector("#book-storage-status");
  const liveStatus = book.querySelector("#book-live-status");
  const storageKey = "esilv-docker-premium-book:v5:read";
  const chapterIds = new Set([...book.querySelectorAll("[data-book-chapter]")].map((node) => node.id));
  const mountedFrames = new WeakSet();
  let currentId = "start";
  let persistent = true;
  let read = new Set();

  try {
    const saved = JSON.parse(localStorage.getItem(storageKey) || "[]");
    if (Array.isArray(saved)) read = new Set(saved.filter((id) => chapterIds.has(id)));
  } catch (_) {
    persistent = false;
  }

  function saveProgress() {
    try {
      localStorage.setItem(storageKey, JSON.stringify([...read]));
    } catch (_) {
      persistent = false;
    }
    updateProgress();
  }

  function updateProgress() {
    count.textContent = `${read.size} / 6`;
    progress.value = read.size;
    storageStatus.textContent = persistent
      ? ""
      : "Browser storage is unavailable; progress lasts only while this page stays open.";
    for (const link of navLinks) {
      const id = link.getAttribute("href").slice(1);
      link.dataset.read = String(read.has(id));
    }
    for (const button of book.querySelectorAll("[data-mark-read]")) {
      const marked = read.has(button.dataset.markRead);
      button.setAttribute("aria-pressed", String(marked));
      button.textContent = marked ? "✓ Marked as read" : "Mark this chapter as read";
    }
  }

  function mountVisibleModels(scope) {
    if (!window.CourseModels || typeof window.CourseModels.autoMount !== "function") return;
    for (const frame of scope.querySelectorAll(".book-model-frame")) {
      const disclosure = frame.closest("details");
      if (disclosure && !disclosure.open) continue;
      if (mountedFrames.has(frame)) continue;
      window.CourseModels.autoMount(frame);
      mountedFrames.add(frame);
    }
  }

  function setMode(chapter, mode) {
    const modes = new Set(["learn", "play", "why", "deeper"]);
    if (!modes.has(mode)) mode = "learn";
    for (const button of chapter.querySelectorAll("[data-book-mode]")) {
      button.setAttribute("aria-pressed", String(button.dataset.bookMode === mode));
    }
    for (const panel of chapter.querySelectorAll("[data-mode-panel]")) {
      panel.hidden = panel.dataset.modePanel !== mode;
    }
    if (mode === "play") mountVisibleModels(chapter.querySelector('[data-mode-panel="play"]'));
  }

  function requestedId() {
    const hash = decodeURIComponent(location.hash.slice(1));
    if (byId.has(hash)) return hash;
    const aliases = {
      foundations: "cm1", images: "cm2", runtime: "cm3",
      operations: "cm4", security: "cm5", delivery: "cm6",
    };
    return aliases[hash] || "start";
  }

  function showChapter(id, moveFocus = false) {
    const active = byId.get(id) || byId.get("start");
    currentId = active.id;
    for (const panel of panels) panel.hidden = panel !== active;
    for (const link of navLinks) {
      if (link.getAttribute("href") === `#${currentId}`) link.setAttribute("aria-current", "page");
      else link.removeAttribute("aria-current");
    }
    picker.value = currentId;
    const heading = active.querySelector("h2");
    liveStatus.textContent = `Now reading ${heading ? heading.textContent.trim().replace(/[.!?]+$/, "") : "the e-book"}.`;
    if (active.matches(".book-chapter")) {
      const selected = active.querySelector('[data-book-mode][aria-pressed="true"]');
      setMode(active, selected ? selected.dataset.bookMode : "learn");
    }
    if (moveFocus) {
      heading?.focus({ preventScroll: true });
      active.scrollIntoView({ behavior: "auto", block: "start" });
    }
  }

  function worldNow() {
    const value = window.CourseExperience?.getWorld?.();
    return ["laptop", "remote", "engineer"].includes(value) ? value : "laptop";
  }

  function updateWorldLinks(world = worldNow()) {
    book.dataset.world = world;
    for (const link of book.querySelectorAll("[data-world-link]")) {
      const original = link.dataset.bookBaseHref || link.getAttribute("href");
      link.dataset.bookBaseHref = original;
      const [address, ...fragment] = original.split("#");
      const [path, query = ""] = address.split("?");
      const parameters = new URLSearchParams(query);
      parameters.set("world", world);
      link.setAttribute("href", `${path}?${parameters.toString()}${fragment.length ? `#${fragment.join("#")}` : ""}`);
    }
  }

  book.classList.add("book-ready");
  for (const chapter of book.querySelectorAll(".book-chapter")) {
    setMode(chapter, "learn");
    chapter.querySelector(".book-tabs")?.addEventListener("click", (event) => {
      const button = event.target.closest("[data-book-mode]");
      if (!button) return;
      setMode(chapter, button.dataset.bookMode);
      liveStatus.textContent = `${button.textContent.trim()} section of chapter ${chapter.id.slice(2)}.`;
    });
    for (const disclosure of chapter.querySelectorAll(".book-extra-model")) {
      disclosure.addEventListener("toggle", () => {
        if (disclosure.open) mountVisibleModels(disclosure);
      });
    }
  }
  for (const button of book.querySelectorAll("[data-mark-read]")) {
    button.addEventListener("click", () => {
      const id = button.dataset.markRead;
      if (read.has(id)) read.delete(id);
      else read.add(id);
      saveProgress();
      liveStatus.textContent = read.has(id) ? "Chapter marked as read." : "Chapter removed from reading progress.";
    });
  }
  picker.addEventListener("change", () => { location.hash = picker.value; });
  book.querySelector("#book-print")?.addEventListener("click", () => window.print());
  window.addEventListener("hashchange", () => showChapter(requestedId(), true));
  window.addEventListener("course:world-change", (event) => updateWorldLinks(event.detail?.world));
  document.addEventListener("course:world-change", (event) => updateWorldLinks(event.detail?.world));
  updateProgress();
  updateWorldLinks();
  showChapter(requestedId());
});
