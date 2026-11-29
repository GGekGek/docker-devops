(()=>{
let state=0;
const labels=['Container exists; main process has not started.','Main process running; same instance.','Main process stopped; same instance.','Instance removed; image remains.'];
const anchorStatus={
 'arch-1':'Spotlight: the machine sends a request to the daemon.',
 'arch-2':'Spotlight: the registry supplies content to the image store.',
 'arch-3':'Spotlight: the daemon creates and starts the process.',
 'kernel-1':'Spotlight: a VM includes a guest kernel.',
 'kernel-2':'Spotlight: a container uses an isolated process view.',
 'kernel-3':'Verdict: the container shares the host kernel.'
};
function draw(){
 document.querySelectorAll('[data-life]').forEach((e,i)=>e.classList.toggle('current',i===state));
 const result=document.querySelector('#life-result');if(result)result.textContent=labels[state];
 const button=document.querySelector('#life-step');if(button){button.textContent=['Start →','Stop →','Remove →','Complete'][state];button.disabled=state===3;}
 const restart=document.querySelector('#life-restart');if(restart)restart.disabled=state!==2;
 document.querySelectorAll('[data-life-state]').forEach((e,i)=>{e.classList.toggle('is-current',i===state);e.classList.toggle('is-past',i<state)});
 document.querySelectorAll('[data-life-transition]').forEach((e,i)=>e.classList.toggle('is-current',i===state-1||((state===1||state===2)&&i===3)));
}
function focusAnchor(action){
 const root=action.closest('[data-anchor-controls]')?.parentElement.querySelector('[data-anchor]');
 if(!root)return;
 const key=action.dataset.anchorAction;
 const step=Number(key.slice(-1));
 root.dataset.step=String(step);
 root.querySelectorAll('[data-causal-step]').forEach(e=>e.classList.toggle('is-muted',Number(e.dataset.causalStep)!==step));
 const status=action.closest('[data-anchor-controls]').querySelector('[data-anchor-status]');
 if(status)status.textContent=anchorStatus[key]||'Trace the highlighted causal step.';
 action.closest('[data-anchor-controls]').querySelectorAll('button').forEach(b=>b.setAttribute('aria-pressed',String(b===action)));
}
function resetAnchors(){
 document.querySelectorAll('[data-anchor]').forEach(root=>{
  root.dataset.step='0';
  root.querySelectorAll('[data-causal-step]').forEach(e=>e.classList.remove('is-muted'));
  const status=root.parentElement.querySelector('[data-anchor-status]');
  if(status)status.textContent=root.dataset.anchor==='architecture'?'All paths visible. Trace one causal path.':root.dataset.anchor==='kernel'?'Both stacks visible. Compare the kernel boundary.':status.textContent;
 });
 document.querySelectorAll('[data-anchor-action]').forEach(b=>b.setAttribute('aria-pressed','false'));
}
document.querySelectorAll('[data-anchor-action]').forEach(b=>b.addEventListener('click',()=>focusAnchor(b)));
const lifeStep=document.querySelector('#life-step');if(lifeStep)lifeStep.onclick=()=>{state=Math.min(3,state+1);draw()};
const lifeRestart=document.querySelector('#life-restart');if(lifeRestart)lifeRestart.onclick=()=>{state=1;draw()};
document.addEventListener('positionchange',()=>{state=0;draw();resetAnchors()});
document.addEventListener('resetvisual',()=>{state=0;draw();resetAnchors()});
document.addEventListener('replayvisual',()=>{state=0;draw();resetAnchors()});
draw();resetAnchors();
})();