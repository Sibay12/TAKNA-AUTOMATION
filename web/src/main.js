import { mountAvatar } from './avatar.js';
import './style.css';
import './admin.css';
import { mountAdmin } from './admin.js';
import { mountPublicSite, mountLoginPage } from './public.js';

const agents = [
 ['ALEX','AI CEO'],['SOPHIA','सचिव'],['MAX','Operations'],['ATLAS','Agent Manager'],['ORION','Approvals'],
 ['NOVA','Ideas'],['STORY','Script Writer'],['DIRECTOR','Film Director'],['SCOUT','Research'],['PIXEL','Images'],
 ['MOTION','Video Scenes'],['VOX','Hindi Voice'],['BEAT','Music & SFX'],['EDITOR','Editing'],['CHROMA','Color'],
 ['VFX','Visual Effects'],['AUDITOR','Quality Check'],['CODER','Developer'],['DEBUGGER','Bug Fix'],['ARCHITECT','Architecture'],
 ['DEVOPS','Deployment'],['SENTINEL','Security'],['RESEARCHER','Fact Check'],['SEO','SEO'],['PUBLISHER','Publishing'],
 ['COMMUNITY','Community'],['ANALYST','Analytics'],['REPORTER','Reports'],['WHATSAPP','Delivery'],['COORDINATOR','Meeting']
];
function mountWorkspace(){
const app = document.querySelector('#app');
app.innerHTML = `
<header><div class="brand"><span class="logo">T</span><div><b>TAKNA AI</b><small>AUTONOMOUS HEADQUARTERS</small></div></div><div class="live"><i></i> LOCAL WORKSPACE</div><button class="secondary-btn" id="admin-open">⚙ Admin Panel</button><button class="secondary-btn" id="logout">Logout</button><button class="camera" id="camera">◉ Camera OFF</button></header>
<main><aside><div class="side-title">AI TEAM <span>30</span></div><div id="agent-list" class="agent-list"></div></aside>
<section class="meeting"><div class="meeting-top"><div><h1>AI Conference Room</h1><p>आप ALEX या किसी भी एजेंट से सीधे बात कर सकते हैं।</p></div><span class="private">🔒 PRIVATE SESSION</span></div>
<div class="stage"><div class="avatar-wrap"><canvas id="avatar"></canvas><div class="avatar-name" id="avatar-name">ALEX <small>AI CEO</small></div><div class="avatar-state" id="avatar-state">● तैयार</div></div><div class="stage-info"><div class="wave"><i></i><i></i><i></i><i></i><i></i><i></i><i></i></div><h2 id="stage-title">ALEX आपका इंतज़ार कर रहा है</h2><p>3D avatar preview · बोलने और काम करने के संकेत</p><div class="typing" id="typing">ALEX लिख रहा है<span></span><span></span><span></span></div></div></div>
<div class="transcript" id="transcript"><div class="msg system">नमस्ते! यह TAKNA-AUTOMATION का शुरुआती 3D UI प्रोटोटाइप है। टास्क भेजने के लिए नीचे लिखें।</div></div>
<form id="task-form"><select id="target"><option value="ALEX">ALEX को भेजें</option></select><input id="prompt" placeholder="अपना निर्देश हिंदी में लिखें..." minlength="3" required><button type="submit">भेजें ➤</button></form>
<div class="footnote">आपका कैमरा डिफ़ॉल्ट रूप से बंद है। यह डेमो अभी वास्तविक AI आवाज़ या असली 3D मानव मॉडल नहीं चलाता।</div>
</section></main>`;
const admin = mountAdmin();
const list=document.querySelector('#agent-list'), target=document.querySelector('#target');
agents.forEach(([name,role],i)=>{const b=document.createElement('button');b.className='agent'+(!i?' selected':'');b.innerHTML=`<span class="mini">${name.slice(0,1)}</span><span><b>${name}</b><small>${role}</small></span><i></i>`;b.onclick=()=>select(name,role,b);list.append(b);const o=document.createElement('option');o.value=name;o.textContent=name+' को भेजें';target.append(o);});
let selected='ALEX', avatar=mountAvatar(document.querySelector('#avatar'));
function select(name,role,button){selected=name;document.querySelectorAll('.agent').forEach(x=>x.classList.remove('selected'));button.classList.add('selected');target.value=name;document.querySelector('#avatar-name').innerHTML=name+' <small>'+role+'</small>';document.querySelector('#stage-title').textContent=name+' तैयार है';document.querySelector('#avatar-state').textContent='● तैयार';avatar.setMode('idle');}
const transcript=document.querySelector('#transcript');
function add(text,cls='user'){const d=document.createElement('div');d.className='msg '+cls;d.textContent=text;transcript.append(d);transcript.scrollTop=transcript.scrollHeight;}
document.querySelector('#camera').onclick=e=>{e.currentTarget.textContent='◉ Camera OFF';add('गोपनीयता के लिए कैमरा बंद ही रखा गया है।','system');};
document.querySelector('#task-form').onsubmit=async e=>{e.preventDefault();const input=document.querySelector('#prompt'),prompt=input.value.trim();if(!prompt)return;add('आप → '+selected+': '+prompt);input.value='';avatar.setMode('working');document.querySelector('#typing').classList.add('show');document.querySelector('#avatar-state').textContent='● काम कर रहा है';try{const r=await fetch('/tasks',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({prompt,requested_by:selected})});if(!r.ok)throw new Error('API '+r.status);const data=await r.json();add('सिस्टम: टास्क कतार में सेव हुआ। ID: '+data.id,'system');}catch(err){add('सिस्टम: बैकएंड से कनेक्शन नहीं हुआ। पहले Python API चालू करें।','system');}finally{document.querySelector('#typing').classList.remove('show');avatar.setMode('idle');document.querySelector('#avatar-state').textContent='● तैयार';}};

document.querySelector('#logout').onclick=async()=>{try{await fetch('/auth/logout',{method:'POST'});}finally{location.reload();}};
}
async function bootstrap(){
 const appRoot=document.querySelector('#app');
 try{
  const r=await fetch('/auth/me');
  if(r.ok){mountWorkspace();return;}
 }catch{}
 const render=()=>{
  const route=(location.hash||'#home').slice(1).split('/')[0];
  if(route==='login'){mountLoginPage({onSuccess:()=>{history.replaceState(null,'','#workspace');mountWorkspace();}});return;}
  if(route==='workspace'){mountLoginPage({onSuccess:()=>mountWorkspace()});return;}
  mountPublicSite();
 };
 render();
 window.addEventListener('hashchange',render);
}
bootstrap();
