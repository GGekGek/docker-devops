(() => {
  'use strict';

  const ANCHOR_STATUS = {
    topology: [
      'Spotlight: host loopback reaches proxy on the published edge endpoint.',
      'Spotlight: proxy/API share edge; API/PostgreSQL share data.',
      'Spotlight: the named volume owns state; runtime evidence still verifies the model.'
    ],
    evidence: [
      'Spotlight: bound impact and runtime state before explaining a cause.',
      'Spotlight: compare the resolved model with lifecycle history.',
      'Spotlight: test the user claim and state the limit before repair.'
    ],
    request: [
      'Spotlight: caller reaches proxy on loopback :8080.',
      'Spotlight: compare the resolved upstream with API listener and readiness.',
      'Spotlight: repeat the request and the bounded regression checks.'
    ]
  };

  function anchorRoot(button) {
    return button.closest('.anchor-wrap')?.querySelector('[data-anchor]');
  }

  function setAnchorStep(root, step) {
    if (!root) return;
    root.dataset.step = String(step);
    root.querySelectorAll('[data-causal-step]').forEach((element) => {
      element.classList.toggle('is-muted', step !== 0 && Number(element.dataset.causalStep) !== step);
    });
    const wrap = root.closest('.anchor-wrap');
    if (!wrap) return;
    wrap.querySelectorAll('[data-anchor-action]').forEach((button) => {
      const active = Number(button.dataset.anchorStep) === step;
      button.setAttribute('aria-pressed', String(active));
      button.classList.toggle('active', active);
    });
    const status = wrap.querySelector('[data-anchor-status]');
    if (status) status.textContent = (ANCHOR_STATUS[root.dataset.anchor] || [])[step - 1] || {
      topology: 'All boundaries visible. Start with host publication.',
      evidence: 'All rungs visible. Start with impact and state.',
      request: 'All hops visible. Start at the caller.'
    }[root.dataset.anchor] || 'All paths visible.';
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

  const cases = {
    proxy: {
      label: 'proxy returns 502 while API is running',
      stages: [
        ['OBSERVE', 'Caller sees 502; API process is listed; readiness is still unknown.'],
        ['TEST', 'Hypothesis: the proxy targets the wrong internal port. Illustrative worked trace: resolved upstream is delivery-api:8001, the API listener is 8000, a direct API check is 200 and the proxy request is 502. This supports a route mismatch; it is not measured runtime evidence.'],
        ['OWNER', 'The proxy route definition owns the upstream coordinate; the API process is evidence, not the owner.'],
        ['REPAIR', 'Change one versioned upstream coordinate and preserve the captured record.'],
        ['REGRESSION', 'Repeat the proxy request plus the relevant health, readiness and CRUD checks; record limits.']
      ]
    },
    readiness: {
      label: 'health is green while readiness is 503',
      stages: [
        ['OBSERVE', '/healthz is 200; /readyz is 503; API process remains running.'],
        ['TEST', 'Hypothesis: the dependency path is unavailable. Illustrative worked trace: health is 200, the readiness SELECT 1 cannot connect, and CRUD is not yet run. This supports a readiness issue while leaving schema behavior unknown; it is not measured runtime evidence.'],
        ['OWNER', 'The dependency/readiness contract owns the failing condition; a restart policy is not the diagnosis.'],
        ['REPAIR', 'Change one owned dependency or readiness definition only after evidence is captured.'],
        ['REGRESSION', 'Repeat health, readiness and a CRUD path; state that SELECT 1 is not full schema proof.']
      ]
    },
    volume: {
      label: 'record disappears after instance replacement',
      stages: [
        ['OBSERVE', 'The record was present before replacement and is absent after a new instance starts.'],
        ['TEST', 'Hypothesis: the replacement attached the wrong retained volume. Illustrative worked trace: the declared target is td4-dbdata, the replacement mount is td4-dbdata-old, and a direct read of the retained owned volume finds the record. This supports an attachment mismatch; restore still requires verified retained-volume or backup evidence, and this is not measured runtime evidence.'],
        ['OWNER', 'The service mount or state definition owns the path; the instance is only one lifecycle.'],
        ['REPAIR', 'Correct one mount or state coordinate; do not remove unrelated volumes.'],
        ['REGRESSION', 'Repeat write, read, replacement and scoped cleanup checks; backup restore remains separate.']
      ]
    },
    resource: {
      label: 'worker exits under a small memory limit',
      stages: [
        ['OBSERVE', 'Worker exits during the bounded job; stats and exit evidence are time-scoped.'],
        ['TEST', 'Hypothesis: the limit is below the fixed job working set. Illustrative worked trace: the fixed job is OOM-killed at 64 MiB; the same job completes at 128 MiB with a 96 MiB peak; repeating both limits reproduces the contrast. This supports an undersized constraint; one sample is not a capacity guarantee and this is not measured runtime evidence.'],
        ['OWNER', 'The resource constraint owns the change; logs and stats describe the event.'],
        ['REPAIR', 'Adjust one versioned resource assumption and keep the job scope fixed.'],
        ['REGRESSION', 'Replay the job and the failure guard; state that one sample is not a capacity guarantee.']
      ]
    }
  };

  function bind(root) {
    if (!root || root.dataset.bound === 'true') return;
    root.dataset.bound = 'true';
    const select = root.querySelector('#diagnosis-scenario');
    const run = root.querySelector('#diagnosis-run');
    const step = root.querySelector('#diagnosis-step');
    const reset = root.querySelector('#diagnosis-reset');
    const replay = root.querySelector('#diagnosis-replay');
    const status = root.querySelector('#diagnosis-status');
    const detail = root.querySelector('#diagnosis-detail');
    const stages = [...root.querySelectorAll('[data-diagnosis-stage]')];
    let current = -1;
    let lastScenario = select.value;

    function render(next) {
      const data = cases[select.value] || cases.proxy;
      current = next;
      lastScenario = select.value;
      stages.forEach((node, index) => {
        node.classList.toggle('current', index === current);
        node.classList.toggle('complete', index < current);
      });
      step.disabled = current < 0 || current >= data.stages.length - 1;
      if (current < 0) {
        status.textContent = 'Choose a scenario, make a prediction, then start with OBSERVE.';
        detail.textContent = data.label + ' · the next observation stays hidden until the class states what could change its mind.';
      } else {
        const [name, text] = data.stages[current];
        status.textContent = data.label + ' · ' + name + ' revealed.';
        detail.textContent = text + (current === data.stages.length - 1 ? ' Synthetic model complete; no runtime evidence was produced.' : '');
      }
    }

    select.addEventListener('change', () => { current = -1; render(-1); });
    run.addEventListener('click', () => { render(current < 0 ? 0 : current); });
    step.addEventListener('click', () => { if (current >= 0) render(Math.min(current + 1, cases[select.value].stages.length - 1)); });
    reset.addEventListener('click', () => { current = -1; render(-1); });
    replay.addEventListener('click', () => { current = -1; render(0); });
    document.addEventListener('resetvisual', event => { if (event.detail && event.detail.index !== undefined) render(-1); });
    document.addEventListener('replayvisual', () => { render(-1); });
    render(-1);
    window.cm4Diagnosis = { reset: () => render(-1), replay: () => { current = -1; render(0); } };
  }

  document.addEventListener('positionchange', () => {
    bind(document.querySelector('[data-diagnosis-explorer]'));
  });
  bind(document.querySelector('[data-diagnosis-explorer]'));
})();
