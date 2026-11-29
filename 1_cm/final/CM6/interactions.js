/* CM6 bounded SVG anchors and release/rollback object. No network, provider, or credential access. */
(() => {
  'use strict';
  const ANCHOR_STATUS = {
    pipeline: [
      'Spotlight: validate source tests, then build once from source A.',
      'Spotlight: publish candidate digest D and scan/SBOM that same D.',
      'Spotlight: human approval opens deployment; the target pulls D without rebuilding.'
    ],
    identity: [
      'Spotlight: source commit A is the input CI builds.',
      'Spotlight: artifact digest D is the registry and deployment identity.',
      'Spotlight: submission commit B records evidence after observation.'
    ],
    rollback: [
      'Spotlight: approve D, pull @D, then observe the smoke result.',
      'Spotlight: an explicit trigger chooses retain D or stop for recovery.',
      'Spotlight: check P, definition and data compatibility, roll back without rebuild, then rerun.'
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
        ? ({
            pipeline: 'All pipeline gates visible. Start with validation.',
            identity: 'All identities visible. Start with source A.',
            rollback: 'All release paths visible. Start with promotion.'
          }[root.dataset.anchor] || 'All paths visible.')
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
  'use strict';
  const root = document.querySelector('[data-release-object]');
  if (!root) return;
  const outcomes = {
    pass: {
      label: 'smoke passes; retain candidate D',
      stages: [
        ['SOURCE', 'Source tests pass; commit A is the input to this trace before one build.'],
        ['BUILD', 'One build creates the candidate; no deployment rebuild is allowed.'],
        ['PUBLISH', 'Registry publication captures immutable digest D; publication is not approval.'],
        ['SCAN', 'Scan and SBOM identify the same digest D.'],
        ['APPROVE', 'A human approves D with previous digest P and an explicit trigger.'],
        ['DEPLOY', 'The target pulls; inspect Config.Image shows the approved digest-qualified reference @D.'],
        ['SMOKE', 'Health, version, and regression checks pass for the target state.'],
        ['RECOVER', 'No rollback is needed; retain D and record the residual limit.']
      ]
    },
    fail: {
      label: 'smoke fails; rollback to previous P',
      stages: [
        ['SOURCE', 'Source tests pass; commit A is the input to this trace before one build.'],
        ['BUILD', 'One build creates the candidate; no deployment rebuild is allowed.'],
        ['PUBLISH', 'Registry publication captures immutable digest D; publication is not approval.'],
        ['SCAN', 'Scan and SBOM identify the same digest D.'],
        ['APPROVE', 'A human approves D with previous digest P and an explicit trigger.'],
        ['DEPLOY', 'The target pulls; inspect Config.Image shows the approved digest-qualified reference @D.'],
        ['SMOKE', 'The explicit smoke trigger fails; stop promotion and preserve evidence.'],
        ['RECOVER', 'Verify retained digest P, definition, and data compatibility; roll back without rebuilding, then rerun the same checks.']
      ]
    }
  };
  const select = root.querySelector('#release-scenario');
  const start = root.querySelector('#release-start');
  const step = root.querySelector('#release-step');
  const reset = root.querySelector('#release-reset');
  const replay = root.querySelector('#release-replay');
  const status = root.querySelector('#release-status');
  const detail = root.querySelector('#release-detail');
  const stages = [...root.querySelectorAll('[data-release-stage]')];
  let current = -1;
  function render(next) {
    const data = outcomes[select.value] || outcomes.pass;
    current = next;
    stages.forEach((node, i) => {
      node.classList.toggle('current', i === current);
      node.classList.toggle('complete', i < current);
    });
    step.disabled = current < 0 || current >= data.stages.length - 1;
    if (current < 0) {
      status.textContent = 'Choose an outcome, predict the next gate, then start at SOURCE.';
      detail.textContent = data.label + ' · the next gate stays hidden until the class names its identity or decision.';
      return;
    }
    const [name, text] = data.stages[current];
    status.textContent = data.label + ' · ' + name + ' revealed.';
    detail.textContent = text + (current === data.stages.length - 1 ? ' Synthetic model complete; no runtime evidence was produced.' : '');
  }
  select.addEventListener('change', () => render(-1));
  start.addEventListener('click', () => render(current < 0 ? 0 : current));
  step.addEventListener('click', () => {
    const data = outcomes[select.value] || outcomes.pass;
    if (current >= 0) render(Math.min(current + 1, data.stages.length - 1));
  });
  reset.addEventListener('click', () => render(-1));
  replay.addEventListener('click', () => { current = -1; render(0); });
  document.addEventListener('resetvisual', () => render(-1));
  document.addEventListener('replayvisual', () => render(-1));
  render(-1);
  window.cm6Release = { reset: () => render(-1), replay: () => { current = -1; render(0); } };
})();
