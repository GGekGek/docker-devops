(() => {
  'use strict';

  const NETWORK_ORDER = ['host', 'api', 'db'];
  const NETWORK_VIEWS = {
    host: {
      caller: 'Caller: Host', loopback: 'localhost:5432', target: 'host loopback',
      address: 'no DB publication',
      message: 'Host localhost is host loopback; TD3 has PortBindings = null and no host listener on 5432.'
    },
    api: {
      caller: 'Caller: API container', loopback: 'localhost:5432', target: 'API container loopback',
      address: 'postgres:5432 · td03-private',
      message: 'API localhost is API loopback; the internal database path is postgres:5432 on td03-private.'
    },
    db: {
      caller: 'Caller: DB container', loopback: 'localhost:5432', target: 'DB container loopback',
      address: 'peer callers use postgres:5432',
      message: 'DB localhost is DB loopback; peer callers use the service name on td03-private.'
    }
  };
  const STATUS = {
    contract: [
      'Spotlight: identity and process answer what runs and who owns shutdown.',
      'Spotlight: configuration, ports, and probes answer how callers reach readiness.',
      'Spotlight: resources, storage, and recovery answer what survives and how it returns.'
    ],
    network: [
      'Spotlight: the host caller sees host loopback and no PostgreSQL publication.',
      'Spotlight: the API caller uses postgres:5432 on td03-private for PostgreSQL.',
      'Spotlight: the database caller sees its own loopback; peers use the service name.'
    ],
    storage: [
      'Spotlight: writable layer and named volume have different replacement lifetimes.',
      'Spotlight: a bind mount couples state to an explicit host path.',
      'Spotlight: recovery needs checksum, clean target, restore, and application query.'
    ]
  };
  const network = document.querySelector('[data-network-object]');

  function rootFor(button) {
    return button.closest('.anchor-wrap')?.querySelector('[data-anchor]');
  }

  function setStep(root, step) {
    if (!root) return;
    root.dataset.step = String(step);
    root.querySelectorAll('[data-causal-step]').forEach((element) => {
      element.classList.toggle('is-muted', step !== 0 && Number(element.dataset.causalStep) !== step);
    });
    const wrap = root.closest('.anchor-wrap');
    if (!wrap) return;
    wrap.querySelectorAll('[data-anchor-action]').forEach((button) => {
      const selected = Number(button.dataset.anchorStep) === step;
      button.setAttribute('aria-pressed', String(selected));
      if (button.dataset.perspective) button.setAttribute('aria-selected', String(selected));
      button.classList.toggle('active', selected);
    });
    const status = wrap.querySelector('[data-anchor-status]');
    if (status) status.textContent = (STATUS[root.dataset.anchor] || [])[step - 1] || {
      contract: 'All fields visible. Trace the contract in three passes.',
      network: 'All callers visible. Start with the host boundary.',
      storage: 'All lanes visible. Compare owner and lifetime.'
    }[root.dataset.anchor] || 'All paths visible.';
  }

  function renderNetwork(current, spotlight = true) {
    if (!network) return;
    const view = NETWORK_VIEWS[current];
    if (!view) return;
    network.querySelectorAll('[data-perspective]').forEach((button) => {
      const active = button.dataset.perspective === current;
      button.classList.toggle('active', active);
      button.setAttribute('aria-selected', String(active));
      button.setAttribute('aria-pressed', String(active));
    });
    network.querySelector('[data-network-caller]').textContent = view.caller;
    network.querySelector('[data-network-loopback]').textContent = view.loopback;
    network.querySelector('[data-network-target]').textContent = view.target;
    network.querySelector('[data-network-address]').textContent = view.address;
    const message = network.querySelector('[data-network-message]');
    if (message) message.textContent = view.message;
    const root = network.querySelector('[data-anchor="network"]');
    if (root) setStep(root, spotlight ? NETWORK_ORDER.indexOf(current) + 1 : 0);
  }

  function resetAnchor(root) {
    setStep(root, 0);
    if (root?.dataset.anchor === 'network') renderNetwork('host', false);
  }

  function replayAnchor(root) {
    const current = Number(root.dataset.step || 0);
    const step = root.dataset.anchor === 'network'
      ? (current === 0 ? 2 : current >= 3 ? 1 : current + 1)
      : (current >= 3 ? 1 : current + 1);
    if (root.dataset.anchor === 'network') renderNetwork(NETWORK_ORDER[step - 1], true);
    else setStep(root, step);
  }

  document.querySelectorAll('[data-anchor-action]').forEach((button) => {
    button.addEventListener('click', () => {
      const root = rootFor(button);
      if (button.dataset.perspective) renderNetwork(button.dataset.perspective, true);
      else setStep(root, Number(button.dataset.anchorStep || button.dataset.anchorAction.split('-').pop()));
    });
  });
  document.querySelectorAll('[data-anchor-reset]').forEach((button) => {
    button.addEventListener('click', () => resetAnchor(rootFor(button)));
  });
  document.querySelectorAll('[data-anchor-replay]').forEach((button) => {
    button.addEventListener('click', () => replayAnchor(rootFor(button)));
  });
  document.addEventListener('positionchange', () => {
    document.querySelectorAll('[data-anchor]').forEach(resetAnchor);
  });
  document.addEventListener('resetvisual', () => {
    document.querySelectorAll('[data-anchor]').forEach(resetAnchor);
  });
  document.addEventListener('replayvisual', () => {
    document.querySelectorAll('[data-anchor]').forEach(resetAnchor);
  });
  if (network) renderNetwork('host', false);
})();
