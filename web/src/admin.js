import QRCode from 'qrcode';
const API='http://127.0.0.1:8000';
const WA='http://127.0.0.1:3031';
const providers=[
 {id:'youtube',name:'YouTube',desc:'Google OAuth · YouTube Data API v3',icon:'▶'},
 {id:'facebook',name:'Facebook Page',desc:'Meta OAuth · Page publishing',icon:'f'},
 {id:'instagram',name:'Instagram',desc:'Meta Graph API · Professional account',icon:'◎'},
 {id:'whatsapp_web',name:'WhatsApp Web',desc:'Personal account · QR linked device',icon:'◉'},
 {id:'openrouter',name:'OpenRouter',desc:'Optional cloud AI model provider',icon:'◇'},
 {id:'ollama',name:'Ollama',desc:'Local AI model runtime',icon:'⌘'}
];
export function mountAdmin(){
 const root=document.createElement('section');root.id='admin-panel';root.className='admin-panel hidden';
 root.innerHTML=`<div class="admin-head"><div><div class="eyebrow">TAKNA CONTROL CENTER</div><h1>Admin Panel</h1><p>अकाउंट, API और ऑटोमेशन सेटिंग्स</p></div><button id="admin-close" class="secondary-btn">← Conference Room</button></div>
 <div class="admin-tabs"><button class="active" data-tab="overview">Overview</button><button data-tab="connections">Connections</button><button data-tab="publishing">Publishing</button><button data-tab="security">Security</button></div>
 <div id="admin-content"></div>`;
 document.querySelector('main').append(root);
 const content=root.querySelector('#admin-content');
 let statuses=[];
 async function load(){try{const r=await fetch(API+'/integrations/status');if(!r.ok)throw Error();statuses=(await r.json()).integrations||[];}catch{statuses=[];}render(root.querySelector('.admin-tabs .active')?.dataset.tab||'overview');}
 function render(tab){
  root.querySelectorAll('[data-tab]').forEach(b=>b.classList.toggle('active',b.dataset.tab===tab));
  if(tab==='overview'){
   content.innerHTML=`<div class="admin-grid"><article class="admin-card"><span class="eyebrow">CONNECTED ACCOUNTS</span><strong>0</strong><small>OAuth setup required</small></article><article class="admin-card"><span class="eyebrow">PLATFORM CONNECTORS</span><strong>6</strong><small>Readiness checks available</small></article><article class="admin-card"><span class="eyebrow">PUBLISHING QUEUE</span><strong>Local</strong><small>Uploads not enabled yet</small></article></div><article class="admin-card"><h2>System overview</h2><p>यह पैनल अकाउंट कनेक्शन और API कॉन्फ़िगरेशन को एक जगह से मैनेज करने के लिए है। अभी OAuth adapters और live upload services जोड़ना बाकी है।</p><button class="primary-btn" data-goto="connections">Connect services</button></article>`;
  }else if(tab==='connections'){
   content.innerHTML='<div class="integration-grid">'+providers.map(p=>{const s=statuses.find(x=>x.id===p.id);const ok=!!s?.configured;return `<article class="integration-card"><div class="integration-icon">${p.icon}</div><div class="integration-copy"><h3>${p.name}</h3><p>${p.desc}</p><small class="${ok?'configured':'not-configured'}">${p.id==='whatsapp_web'?(ok?'Recipient configured · QR pairing required':'Set one recipient number'): (ok?'Credentials configured · OAuth pending':'Setup required')}</small></div><button class="secondary-btn" data-details="${p.id}">Setup details</button></article>`}).join('')+'</div><div id="provider-details"></div>';
  }else if(tab==='publishing'){
   content.innerHTML=`<article class="admin-card"><h2>Automatic video publishing</h2><p>यहाँ से तैयार वीडियो के लिए YouTube, Facebook और Instagram का publishing job बनाया जा सकेगा। वास्तविक upload तभी होगा जब OAuth और platform upload adapters सेटअप और टेस्ट हो जाएँगे।</p><form id="publish-form" class="publish-form"><label>वीडियो का नाम<input name="title" required placeholder="उदाहरण: Hindi Horror Episode 01"></label><label>वीडियो फाइल का लोकल पाथ<input name="video_path" required placeholder="D:\\TAKNA\\videos\\final.mp4"></label><label>प्लेटफॉर्म<select name="platforms" multiple size="3"><option value="youtube">YouTube</option><option value="facebook">Facebook Page</option><option value="instagram">Instagram</option></select><small>एक या अधिक प्लेटफॉर्म चुनें (Ctrl के साथ)।</small></label><button class="primary-btn">Add to local queue</button></form><div id="publish-result"></div></article>`;
   root.querySelector('#publish-form').onsubmit=async e=>{e.preventDefault();const fd=new FormData(e.currentTarget);const platforms=[...e.currentTarget.elements.platforms.selectedOptions].map(o=>o.value);const result=root.querySelector('#publish-result');try{const r=await fetch(API+'/publishing/queue',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify({title:fd.get('title'),video_path:fd.get('video_path'),platforms})});const d=await r.json();if(!r.ok)throw Error(d.detail||'Request failed');result.textContent='Queue में सेव हुआ: '+d.id+' · '+d.status;}catch(err){result.textContent='Queue error: '+err.message;}};
  }else{
   content.innerHTML=`<article class="admin-card"><h2>Security & permissions</h2><ul><li>API secrets केवल server-side environment variables में रखें।</li><li>OAuth tokens browser में या GitHub पर न रखें।</li><li>पहली बार publishing से पहले user approval रखें।</li><li>कनेक्टेड अकाउंट की permissions सीमित रखें और revoke विकल्प दें।</li></ul><p>Setup guide: <code>docs/ADMIN-PANEL-AND-INTEGRATIONS.md</code></p></article>`;
  }
 }
 root.querySelectorAll('[data-tab]').forEach(b=>b.onclick=()=>render(b.dataset.tab));
 content.onclick=e=>{const go=e.target.closest('[data-goto]');if(go){render(go.dataset.goto);return;}const btn=e.target.closest('[data-details]');if(!btn)return;const s=statuses.find(x=>x.id===btn.dataset.details);const box=root.querySelector('#provider-details');if(btn.dataset.details==='whatsapp_web'){box.innerHTML=`<article class="admin-card"><h2>WhatsApp Web · QR pairing</h2><p>अपने मोबाइल में WhatsApp → Linked devices → Link a device खोलकर नीचे QR स्कैन करें।</p><div class="wa-pair"><canvas id="wa-qr"></canvas><div><strong id="wa-state">कनेक्शन की स्थिति जाँची जा रही है…</strong><p id="wa-target"></p><button class="secondary-btn" id="wa-refresh">Refresh QR / Status</button> <button class="secondary-btn" id="wa-logout">Logout</button><p id="wa-error"></p></div></div><small>एक ही configured recipient number पर वीडियो भेजे जाएँगे।</small></article>`;const refresh=async()=>{const stateEl=box.querySelector('#wa-state'),targetEl=box.querySelector('#wa-target'),canvas=box.querySelector('#wa-qr'),errorEl=box.querySelector('#wa-error');try{const sr=await fetch(WA+'/status');const st=await sr.json();targetEl.textContent='Configured recipient: +'+st.targetNumber;if(st.connected){stateEl.textContent='Connected · Sender: +'+(st.accountNumber||'linked account');canvas.style.display='none';}else{stateEl.textContent='WhatsApp not connected · '+st.state;canvas.style.display='block';const qrRes=await fetch(WA+'/qr');if(qrRes.ok){const q=await qrRes.json();await QRCode.toCanvas(canvas,q.qr,{width:230,margin:1});}else{errorEl.textContent='QR अभी तैयार नहीं है। कुछ सेकंड बाद Refresh दबाएँ।';}}}catch(err){stateEl.textContent='WhatsApp bridge उपलब्ध नहीं है';errorEl.textContent='पहले scripts/start-whatsapp.ps1 चलाएँ। '+err.message;}};box.querySelector('#wa-refresh').onclick=refresh;box.querySelector('#wa-logout').onclick=async()=>{try{await fetch(WA+'/logout',{method:'POST'});await refresh();}catch(err){box.querySelector('#wa-error').textContent=err.message;}};refresh();return;}box.innerHTML=`<article class="admin-card"><h2>${btn.dataset.details.toUpperCase()} setup</h2><p>${s?.note||'Configure provider credentials on the server.'}</p><p><b>Required environment variables</b></p><code>${(s?.missing_fields||[]).join(', ')||'Credentials present; OAuth authorization still pending'}</code><p>इन values को project की local .env file या server environment settings में रखें। इन्हें GitHub या इस browser form में paste न करें।</p></article>`;};
 root.querySelector('#admin-close').onclick=()=>{root.classList.add('hidden');document.querySelector('.meeting').classList.remove('hidden');};
 const open=()=>{root.classList.remove('hidden');document.querySelector('.meeting').classList.add('hidden');load();};
 document.querySelector('#admin-open').onclick=open;
 render('overview');
 return {open,close:()=>root.classList.add('hidden')};
}
