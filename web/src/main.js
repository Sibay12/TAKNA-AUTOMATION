import { mountAvatar } from './avatar.js';
import './style.css';
import './admin.css';
import { mountAdmin } from './admin.js';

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
const appRoot=document.querySelector('#app');
appRoot.innerHTML=`<style>
.login-shell{min-height:100vh;display:grid;place-items:center;padding:22px;background:radial-gradient(ellipse at 50% 0%,#1b3150 0,transparent 55%),#090d18;color:#e8eefb;font-family:Inter,"Noto Sans Devanagari",system-ui,sans-serif}
.login-card{width:min(420px,100%);background:#111c2d;border:1px solid #30425e;border-radius:20px;padding:28px;box-shadow:0 24px 80px #0008}
.login-logo{width:44px;height:44px;display:grid;place-items:center;border-radius:14px;background:linear-gradient(135deg,#59d6c7,#5369e8);color:#06101e;font-size:24px;font-weight:900}
.login-card h1{font-size:23px;margin:18px 0 5px}.login-card p{font-size:12px;color:#9aabc7;margin:0 0 22px}
.login-card label{display:grid;gap:7px;margin:13px 0;font-size:11px;color:#b9c7dc}
.login-card input{width:100%;background:#0b1422;border:1px solid #344761;border-radius:9px;color:#e8eefb;padding:13px;font:inherit}
.login-card button{width:100%;margin-top:12px;background:#58d7c6;border:0;border-radius:9px;padding:13px;color:#07141e;font-weight:800}
.login-error{min-height:18px;color:#f2a6a6;font-size:11px;margin-top:12px}.login-foot{font-size:10px;color:#7f92b0;margin-top:18px}
</style><div class="login-shell"><form class="login-card" id="login-form"><div class="login-logo">T</div><h1>TAKNA AI Headquarters</h1><p>Private owner access · केवल अधिकृत लॉगिन</p><label>Login ID<input name="login_id" autocomplete="username" required></label><label>Password<input name="password" type="password" autocomplete="current-password" required></label><button type="submit">Secure Login</button><div class="login-error" id="login-error"></div><div class="login-foot">Public registration बंद है। केवल सर्वर मालिक का लॉगिन स्वीकार होगा।</div></form></div>`;
async function verifySession(){try{const r=await fetch('/auth/me');if(r.ok){mountWorkspace();return true;}}catch{}return false;}
if(!await verifySession()){
 const form=document.querySelector('#login-form');
 form.onsubmit=async e=>{e.preventDefault();const fd=new FormData(form);const err=document.querySelector('#login-error');const button=form.querySelector('button');button.disabled=true;button.textContent='Checking…';err.textContent='';try{const r=await fetch('/auth/login',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({login_id:fd.get('login_id'),password:fd.get('password')})});const data=await r.json();if(!r.ok)throw new Error(data.detail||'Login failed');mountWorkspace();}catch(ex){err.textContent=ex.message;}finally{button.disabled=false;button.textContent='Secure Login';}};
}
