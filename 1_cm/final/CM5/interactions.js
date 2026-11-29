/* CM5 bounded visual anchors and comparison object. No network or provider dependency. */
(() => {
  'use strict';

  const ANCHOR_STATUS = {
    trust: [
      'Spotlight: the definition moves from workstation to CI / registry.',
      'Spotlight: the digest reaches daemon / host admission.',
      'Spotlight: runtime evidence covers the service boundary and its limit.'
    ],
    identity: [
      'Spotlight: api:latest is a moving lookup.',
      'Spotlight: @sha256:D binds the scanned bytes to content identity.',
      'Spotlight: provenance still needs builder and source evidence.'
    ],
    threat: [
      'Spotlight: a compromised API reaches the daemon through a socket path.',
      'Spotlight: inspect and reject the unsafe mount before execution.',
      'Spotlight: record the daemon / host residual outside this control.'
    ]
  };

  function anchorRoot(button) {
    return button.closest('.anchor-wrap')?.querySelector('[data-anchor]');
  }

  function setAnchorStep(root, step) {
    if (!root) return;
    const safeStep = Number.isInteger(step) && step >= 0 && step <= 3 ? step : 0;
    root.dataset.step = String(safeStep);
    root.querySelectorAll('[data-causal-step]').forEach((element) => {
      element.classList.toggle('is-muted', safeStep !== 0 && Number(element.dataset.causalStep) !== safeStep);
    });
    const wrap = root.closest('.anchor-wrap');
    if (!wrap) return;
    wrap.querySelectorAll('[data-anchor-action]').forEach((button) => {
      const active = Number(button.dataset.anchorStep) === safeStep;
      button.setAttribute('aria-pressed', String(active));
      button.classList.toggle('active', active);
    });
    const status = wrap.querySelector('[data-anchor-status]');
    if (status) {
      status.textContent = safeStep === 0
        ? ({trust: 'All boundaries visible. Start with authoring.', identity: 'All identity links visible. Start with the lookup.', threat: 'All row fields visible. Start with the threat.'}[root.dataset.anchor] || 'All paths visible.')
        : ANCHOR_STATUS[root.dataset.anchor][safeStep - 1];
    }
  }

  function resetAnchor(root) { setAnchorStep(root, 0); }

  function replayAnchor(root) {
    const current = Number(root?.dataset.step || 0);
    setAnchorStep(root, current >= 3 ? 1 : current + 1);
  }

  document.querySelectorAll('[data-anchor-action]').forEach((button) => {
    button.addEventListener('click', () => setAnchorStep(anchorRoot(button), Number(button.dataset.anchorStep || 0)));
  });
  document.querySelectorAll('[data-anchor-reset]').forEach((button) => {
    button.addEventListener('click', () => resetAnchor(anchorRoot(button)));
  });
  document.querySelectorAll('[data-anchor-replay]').forEach((button) => {
    button.addEventListener('click', () => replayAnchor(anchorRoot(button)));
  });
  document.addEventListener('positionchange', () => document.querySelectorAll('[data-anchor]').forEach(resetAnchor));
  document.addEventListener('resetvisual', () => document.querySelectorAll('[data-anchor]').forEach(resetAnchor));
  document.addEventListener('replayvisual', () => document.querySelectorAll('[data-anchor]').forEach(resetAnchor));
  document.querySelectorAll('[data-anchor]').forEach(resetAnchor);
})();

(() => {
  const root = document.querySelector('[data-threat-object]');
  if (!root) return;
  const cases = {
    socket: {
      label: 'THREAT · compromised API reaches daemon',
      control: 'No socket mount; reject socket pattern',
      evidence: 'Compose inspection + negative pattern test',
      residual: 'A daemon or host compromise remains outside this API control',
    },
    readonly: {
      label: 'THREAT · API mutates application code',
      control: 'Read-only root + narrow tmpfs',
      evidence: 'Allowed endpoint + denied /app write + mount/UID inspection',
      residual: 'Compromised API can still read allowed paths and use authorized DB access',
    },
    secret: {
      label: 'THREAT · secret leaks into image, logs, history, or evidence',
      control: 'File reference; no value in image/env/history/evidence',
      evidence: 'Path, permission, log, and redaction checks',
      residual: 'A compromised process that reads the secret can still expose its value',
    },
    tag: {
      label: 'THREAT · mutable tag changes delivered content',
      control: 'Pin digest; link scanned and deployed identity',
      evidence: 'Digest match + SBOM/scan linkage',
      residual: 'A compromised build or registry actor can still alter future delivery inputs',
    },
  };
  const tabs = [...root.querySelectorAll('[data-threat-case]')];
  const readout = root.querySelector('[data-threat-readout]');
  const control = root.querySelector('[data-threat-control]');
  const evidence = root.querySelector('[data-threat-evidence]');
  const residual = root.querySelector('[data-threat-residual]');
  const status = root.querySelector('[data-threat-status]');
  function select(name) {
    const item = cases[name] || cases.socket;
    tabs.forEach((tab) => {
      const active = tab.dataset.threatCase === (cases[name] ? name : 'socket');
      tab.classList.toggle('active', active);
      tab.setAttribute('aria-selected', String(active));
    });
    readout.textContent = item.label;
    control.textContent = item.control;
    evidence.textContent = item.evidence;
    residual.textContent = item.residual;
    status.textContent = `${(name || 'socket').replace(/^./, (c) => c.toUpperCase())} row selected`;
  }
  let current = 'socket';
  const order = ['socket', 'readonly', 'secret', 'tag'];
  const choose = (name) => { current = name; select(name); };
  tabs.forEach((tab) => tab.addEventListener('click', () => choose(tab.dataset.threatCase)));
  root.querySelector('[data-threat-reset]').addEventListener('click', () => choose('socket'));
  root.querySelector('[data-threat-replay]').addEventListener('click', () => {
    const next = order[(order.indexOf(current) + 1) % order.length];
    choose(next);
  });
  document.addEventListener('resetvisual', () => choose('socket'));
  document.addEventListener('replayvisual', () => choose('socket'));
  choose('socket');
})();
