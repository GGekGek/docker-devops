"use strict";
(() => {
  const base = new URL('.', document.currentScript.src);
  const worlds = ['laptop', 'remote', 'engineer'];
  const storageKey = 'docker-course:environment:v4';
  let execution = 'laptop';
  try { if (localStorage.getItem(storageKey) === 'cloud') execution = 'remote'; } catch (_) {}
  let world = execution;
  const captions = {
    laptop: 'Local terminal → local Docker Engine. No SSH. Desktop runs its engine in a local Linux VM.',
    remote: 'Laptop → SSH → your Ubuntu shell. Browser access uses your laptop’s tunnel to server loopback.',
    engineer: 'Badr’s Hades reference. No student access. Historical/illustrative examples, not a live host.'
  };
  const api = window.CourseExperience = {
    getWorld: () => world, getExecution: () => execution,
    asset: path => new URL(path, base).href,
    chooseWorld: value => choose(value, true)
  };
  function queryWorld() { const value = new URL(location.href).searchParams.get('world'); return worlds.includes(value) ? value : execution; }
  function carryLinks(root=document) {
    root.querySelectorAll('a[href]').forEach(a => {
      const raw=a.getAttribute('href');
      if (!raw || raw.startsWith('#') || /^(https?:|mailto:)/.test(raw)) return;
      const url=new URL(raw,location.href);
      if (!url.pathname.startsWith(base.pathname) || !/\.html$/.test(url.pathname)) return;
      if (a.dataset.enterWorld) url.searchParams.set('world',a.dataset.enterWorld);
      else if (!url.pathname.includes('/engineer/')) url.searchParams.set('world',world);
      else url.searchParams.set('world','engineer');
      // Relative links stay portable through exporter remapping; URL state only.
      const path=raw.split(/[?#]/)[0];a.setAttribute('href',path+'?'+url.searchParams.toString()+url.hash);
    });
  }
  function choose(value,push=false) {
    world=worlds.includes(value)?value:execution;
    if (world!=='engineer') {
      execution=world;
      try { localStorage.setItem(storageKey,execution==='remote'?'cloud':'laptop'); }
      catch (_) { document.querySelectorAll('[data-world-storage-note]').forEach(e=>e.textContent='Browser storage is unavailable. Your chosen environment still travels in course links.'); }
    }
    if (push) { const url=new URL(location.href);url.searchParams.set('world',world);history.pushState({},'',url); }
    document.body.dataset.world=world;
    document.querySelectorAll('[data-world-select]').forEach(b=>b.setAttribute('aria-pressed',String(b.dataset.worldSelect===world)));
    document.querySelectorAll('[data-world-panel]').forEach(p=>p.hidden=p.dataset.worldPanel!==world);
    document.querySelectorAll('[data-world-caption]').forEach(p=>p.textContent=captions[world]);
    carryLinks();
    window.dispatchEvent(new CustomEvent('course:world-change',{detail:{world,execution}}));
  }
  api.carryLinks=carryLinks;
  document.querySelectorAll('[data-course-world-bar]').forEach(bar=>{
    bar.innerHTML='<button type="button" data-world-select="laptop">My Laptop</button><button type="button" data-world-select="remote">Remote / Cloud</button><button type="button" data-world-select="engineer">Engineer reference</button><p data-world-caption></p>';
  });
  document.addEventListener('click',e=>{
    const selector=e.target.closest('[data-world-select]');if(selector)choose(selector.dataset.worldSelect,true);
    if(e.target.closest('[data-return-work]'))choose(execution,true);
    const entry=e.target.closest('[data-enter-world]');if(entry&&entry.dataset.enterWorld!=='engineer') {try{localStorage.setItem(storageKey,entry.dataset.enterWorld==='remote'?'cloud':'laptop');}catch(_) {}}
    const zoom=e.target.closest('[data-zoom-hero]');if(zoom){const figure=zoom.closest('figure'),original=figure?.querySelector('img'),dialog=document.querySelector('.hero-dialog');if(original&&dialog){dialog.querySelector('img').src=original.src;dialog.querySelector('img').alt=original.alt;dialog.querySelector('[data-full-hero]').href=original.src;dialog.querySelector('p').textContent=original.alt;dialog.showModal();}}
    if(e.target.closest('[data-close-hero]'))document.querySelector('.hero-dialog')?.close();
  });
  window.addEventListener('popstate',()=>choose(queryWorld()));
  choose(queryWorld());
  // Companion changes chapter DOM in place; keep new course links contextual.
  const companion=document.querySelector('#chapter-content');if(companion)new MutationObserver(()=>carryLinks(companion)).observe(companion,{childList:true,subtree:true});

  const scene=document.querySelector('.project-scene');
  if(scene){
    let stage=1;
    const position=document.querySelector('[data-project-position]');
    function setStage(value,hash=true){
      stage=Math.max(1,Math.min(7,Number(value)||1));const visual=Math.min(stage,6);
      scene.querySelectorAll('[data-min-stage]').forEach(n=>n.classList.toggle('stage-off',Number(n.dataset.minStage)>visual));
      scene.querySelector('[data-project-node="proxy"]').classList.toggle('stage-off',visual<4);
      scene.querySelector('[data-project-edge=create]').classList.toggle('stage-off',visual>=6);
      scene.querySelector('[data-project-edge=build]').classList.toggle('stage-off',visual<2||visual>=6);
      const runtime=scene.querySelector('[data-project-node="runtime"]');
      runtime.querySelector('.node-title').textContent=visual===1?'Web container':'Our API';
      runtime.querySelector('.node-detail').textContent=visual===1?':8080':visual>=4?':8000 · edge + data':':8000';
      const image=scene.querySelector('[data-project-node="image"]');image.querySelector('.node-title').textContent=visual===1?'Pinned web image':'Our API image';image.querySelector('.node-detail').textContent=visual<2?'Reusable content':'Registry identity: digest D';
      const path=scene.querySelector('[data-project-edge="browser"]');
      path.classList.toggle('stage-off',visual===3);path.setAttribute('d',visual>=4?'M168 340h12':'M168 340h184');
      scene.querySelector('[data-project-node="browser"]').classList.toggle('stage-off',visual===3);
      scene.querySelector('.data-boundary').classList.toggle('stage-off',visual<3);
      scene.querySelector('.edge-boundary').classList.toggle('stage-off',visual<4);
      const port=scene.querySelector('[data-project-port]');port.textContent=visual===3?'No host ports published':world!=='laptop'?'Laptop SSH tunnel → host :8080':visual===2?'127.0.0.1:8080 → API :8000':visual===1?'127.0.0.1:8080 → web :8080':'127.0.0.1:8080 → proxy :8080';
      const host=scene.querySelector('.boundary-label');host.textContent=world==='engineer'?'HADES · REFERENCE':world==='remote'?'UBUNTU RUNTIME':'LOCAL RUNTIME';
      document.querySelectorAll('[data-stage-select]').forEach(b=>{const active=Number(b.dataset.stageSelect)===stage;b.setAttribute('aria-pressed',String(active));if(active)b.setAttribute('aria-current','step');else b.removeAttribute('aria-current');});
      document.querySelectorAll('[data-stage-copy]').forEach(p=>p.hidden=Number(p.dataset.stageCopy)!==stage);
      document.querySelector('#defense').hidden=stage!==7;
      scene.querySelectorAll('[data-min-stage],[data-project-edge],[data-project-node]').forEach(n=>n.setAttribute('aria-hidden',String(n.classList.contains('stage-off'))));
      const currentCopy=document.querySelector('[data-stage-copy="'+stage+'"]');
      scene.setAttribute('aria-label',(stage===7?'Defense':'After TD'+stage)+'. '+currentCopy.querySelector('h2').textContent+'. '+currentCopy.querySelectorAll('p')[1].textContent);
      document.querySelector('#project-stage-slider').value=stage;
      document.querySelector('[data-stage-prev]').disabled=stage===1;document.querySelector('[data-stage-next]').disabled=stage===7;
      position.textContent=(stage===7?'Defense':'TD'+stage)+' / 7 stages — explore, not completion';
      if(hash){const url=new URL(location.href);url.hash='stage-'+stage;if(url.href!==location.href)history.pushState({},'',url);}
      carryLinks();
    }
    document.querySelectorAll('[data-stage-select]').forEach(b=>b.addEventListener('click',()=>setStage(b.dataset.stageSelect)));
    document.querySelector('#project-stage-slider').addEventListener('input',e=>setStage(e.target.value));
    document.querySelector('[data-stage-prev]').addEventListener('click',()=>setStage(stage-1));
    document.querySelector('[data-stage-next]').addEventListener('click',()=>setStage(stage+1));
    document.querySelector('[data-stage-reset]').addEventListener('click',()=>setStage(1));
    window.addEventListener('course:world-change',()=>setStage(stage,false));
    function restoreStage(){const requested=location.hash.match(/^#stage-([1-7])$/);setStage(requested?requested[1]:location.hash==='#defense'?7:1,false);}
    window.addEventListener('hashchange',restoreStage);
    window.addEventListener('popstate',restoreStage);
    restoreStage();
  }
})();
