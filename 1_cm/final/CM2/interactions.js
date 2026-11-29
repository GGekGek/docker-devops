(() => {
  'use strict';

  const CACHE_STATES = {
    app: { label: 'application source', first: 'APP', reusable: ['BASE', 'LOCK', 'INSTALL'], rebuild: ['APP', 'CONFIG'] },
    lock: { label: 'dependency lock', first: 'LOCK', reusable: ['BASE'], rebuild: ['LOCK', 'INSTALL', 'APP', 'CONFIG'] },
    base: { label: 'base image digest', first: 'BASE', reusable: [], rebuild: ['BASE', 'LOCK', 'INSTALL', 'APP', 'CONFIG'] },
  };
  const ANCHOR_STATUS = {
    context: 'All boundaries visible. Trace the input path.',
    identity: 'All links visible. Trace the identity chain.',
  };

  function setAnchorStep(button) {
    const wrap = button.closest('.anchor-wrap');
    const root = wrap && wrap.querySelector('[data-anchor]');
    if (!root) return;
    const step = Number(button.dataset.anchorStep || button.dataset.anchorAction.split('-').pop());
    root.dataset.step = String(step);
    root.querySelectorAll('[data-causal-step]').forEach((element) => {
      element.classList.toggle('is-muted', Number(element.dataset.causalStep) !== step);
    });
    wrap.querySelectorAll('[data-anchor-action]').forEach((candidate) => {
      candidate.setAttribute('aria-pressed', String(candidate === button));
    });
    const status = wrap.querySelector('[data-anchor-status]');
    if (status) {
      const messages = {
        context: ['Spotlight: choose the context root.', 'Spotlight: filter local state before transfer.', 'Spotlight: send only the filtered context to the builder.'],
        identity: ['Spotlight: source revision becomes image content.', 'Spotlight: publication resolves content identity.', 'Verdict: retain the digest; tests still establish behavior.'],
      };
      status.textContent = (messages[root.dataset.anchor] || [])[step - 1] || ANCHOR_STATUS[root.dataset.anchor] || 'Trace the highlighted causal link.';
    }
  }

  function resetAnchor(root) {
    root.dataset.step = '0';
    root.querySelectorAll('[data-causal-step]').forEach((element) => element.classList.remove('is-muted'));
    const wrap = root.closest('.anchor-wrap');
    if (!wrap) return;
    wrap.querySelectorAll('[data-anchor-action]').forEach((button) => button.setAttribute('aria-pressed', 'false'));
    const status = wrap.querySelector('[data-anchor-status]');
    if (status) status.textContent = ANCHOR_STATUS[root.dataset.anchor] || 'All paths visible.';
  }

  function bindAnchors() {
    document.querySelectorAll('[data-anchor-action]').forEach((button) => {
      button.addEventListener('click', () => setAnchorStep(button));
    });
  }

  function bindCache(host) {
    const select = host.querySelector('[data-cache-input]');
    const status = host.querySelector('[data-cache-status]');
    const results = host.querySelector('[data-cache-results]');
    const svg = host.querySelector('[data-anchor="cache"]');
    const steps = [...host.querySelectorAll('[data-cache-node]')];
    let last = null;
    const render = (key, replay = false) => {
      const state = CACHE_STATES[key];
      if (!state) return;
      last = key;
      steps.forEach((step) => {
        const label = step.dataset.cacheNode;
        step.classList.toggle('is-reused', state.reusable.includes(label));
        step.classList.toggle('is-first', label === state.first);
        step.classList.toggle('is-dependent', state.rebuild.includes(label) && label !== state.first);
      });
      status.textContent = `${replay ? 'Replay' : 'Run'} ${state.label}: first miss at ${state.first}; dependent suffix rebuilds.`;
      results.innerHTML = [
        ...state.reusable.map((label) => `<span class="cache-result reused">${label} · reusable</span>`),
        `<span class="cache-result first-miss">${state.first} · first miss</span>`,
        ...state.rebuild.filter((label) => label !== state.first).map((label) => `<span class="cache-result rebuild">${label} · dependent</span>`),
      ].join('');
    };
    const reset = () => {
      last = null;
      select.value = 'app';
      steps.forEach((step) => step.classList.remove('is-reused', 'is-first', 'is-dependent', 'is-muted'));
      if (svg) resetAnchor(svg);
      status.textContent = 'Baseline: no input changed. Other inputs remain fixed.';
      results.innerHTML = '';
    };
    host.querySelector('[data-cache-action="run"]').addEventListener('click', () => render(select.value));
    host.querySelector('[data-cache-action="replay"]').addEventListener('click', () => render(last || select.value, true));
    host.querySelector('[data-cache-action="reset"]').addEventListener('click', reset);
    reset();
  }

  bindAnchors();
  document.querySelectorAll('[data-cache-explorer]').forEach(bindCache);
  function resetAll() {
    document.querySelectorAll('[data-anchor]').forEach(resetAnchor);
    document.querySelectorAll('[data-cache-explorer]').forEach((host) => host.querySelector('[data-cache-action="reset"]').click());
  }
  document.addEventListener('resetvisual', resetAll);
  document.addEventListener('replayvisual', resetAll);
  document.addEventListener('positionchange', resetAll);
})();
