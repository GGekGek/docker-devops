"use strict";

/* Visual state only: no terminal command, SSH session, Docker action or grade. */
(() => {
  const landing = document.querySelector('.world-landing');
  if (!landing) return;

  const remote = landing.querySelector('[data-remote-scene]');
  const remoteButtons = [...landing.querySelectorAll('[data-remote-step]')];
  const remoteDescription = landing.querySelector('[data-remote-description]');
  const remoteShell = landing.querySelector('[data-remote-shell]');
  const remoteShellCaption = landing.querySelector('[data-remote-shell-caption]');
  const remoteMessages = [
    'Your shell is on the laptop. Before SSH, no command is running on the Ubuntu server.',
    'After SSH, this shell is on your own Ubuntu server. Run Docker commands there; your laptop remains a separate machine.',
    'The browser still runs on your laptop. A separate SSH tunnel carries its request to server loopback, then to the published web container.'
  ];
  function showRemote(step) {
    const value = Math.max(0, Math.min(2, Number(step) || 0));
    remote.dataset.remoteState = String(value);
    remoteButtons.forEach(button => button.setAttribute('aria-pressed', String(Number(button.dataset.remoteStep) === value)));
    remoteDescription.textContent = remoteMessages[value];
    remoteShell.textContent = value === 0 ? 'Laptop shell' : 'SSH → Ubuntu shell';
    remoteShellCaption.textContent = value === 0 ? 'Before SSH' : 'After SSH · shell runs remotely';
  }
  remoteButtons.forEach(button => button.addEventListener('click', () => showRemote(button.dataset.remoteStep)));

  const inspectButtons = [...landing.querySelectorAll('[data-inspect]')];
  const inspectPanels = [...landing.querySelectorAll('[data-inspector-panel]')];
  function inspect(key) {
    if (!inspectPanels.some(panel => panel.dataset.inspectorPanel === key)) return;
    inspectButtons.forEach(button => button.setAttribute('aria-pressed', String(button.dataset.inspect === key)));
    inspectPanels.forEach(panel => { panel.hidden = panel.dataset.inspectorPanel !== key; });
  }
  inspectButtons.forEach(button => button.addEventListener('click', () => inspect(button.dataset.inspect)));

  // Native buttons work with Enter, Space and touch. Arrow keys make the two
  // bounded visual controls quicker to inspect without trapping normal Tab.
  for (const buttons of [remoteButtons, inspectButtons]) {
    buttons.forEach((button, index) => button.addEventListener('keydown', event => {
      let target;
      if (event.key === 'ArrowRight' || event.key === 'ArrowDown') target = buttons[(index + 1) % buttons.length];
      else if (event.key === 'ArrowLeft' || event.key === 'ArrowUp') target = buttons[(index - 1 + buttons.length) % buttons.length];
      else if (event.key === 'Home') target = buttons[0];
      else if (event.key === 'End') target = buttons[buttons.length - 1];
      if (!target) return;
      event.preventDefault();
      target.focus();
      target.click();
    }));
  }

  window.addEventListener('course:world-change', event => {
    if (event.detail.world === 'remote') showRemote(0);
    if (event.detail.world === 'engineer') inspect('daemon');
  });
  showRemote(0);
  inspect('daemon');
})();
