/* Kova OS browser simulation — application logic. */
const PACKS = {
  day:   {label:"Day",    mode:"light", accent:"#2F7CF6", violet:"#7C5CFC"},
  night: {label:"Night",  mode:"dark",  accent:"#4C8DFF", violet:"#9B7DFF"},
  nord:  {label:"Nord",   mode:"dark",  accent:"#5E81AC", violet:"#81A1C1"},
  rose:  {label:"Rose",   mode:"light", accent:"#C2598C", violet:"#8E4E9C"},
  violet:{label:"Violet", mode:"dark",  accent:"#8B6BE8", violet:"#B57BEB"},
  forest:{label:"Forest", mode:"light", accent:"#2E7D5B", violet:"#55906F"},
};
const memStore = {};
const store = {
  get(k){ try { return localStorage.getItem(k); } catch(e){ return memStore[k] !== undefined ? memStore[k] : null; } },
  set(k,v){ try { localStorage.setItem(k,v); } catch(e){ memStore[k] = v; } },
};

let state = Object.assign({
  pack:"day", mode:"light", font:"Space Grotesk", clock:"classic", scale:0.85,
  brightness:100, workspace:1,
  widgets:{clock:false, system:false},
  view:"home", search:"",
  notifs:[
    {app:"System Update", sum:"New update is available!", kind:"blue", time:"2m ago"},
    {app:"Backup Complete", sum:"Your files are safely backed up.", kind:"green", time:"10m ago"},
  ],
}, JSON.parse(store.get("kova-demo") || "{}"));
const openPanels = {launcher:false, quick:false, notif:false, personal:false, scratch:false, power:false, keybinds:false};
let appsOpen = {};
let activeApp = null;

const $ = s => document.querySelector(s);
const $$ = s => [...document.querySelectorAll(s)];
function save(){ store.set("kova-demo", JSON.stringify(state)); }

// The Kova mark: generated vector artwork (branding/logo/kova-symbol.svg).


const APPSVG = {
  browser:'<rect width="56" height="56" rx="17" fill="url(#agb)"/><circle cx="28" cy="28" r="13.5" stroke="#fff" stroke-width="3.6"/><path d="M15 28h26M28 15c-4.6 4.2-4.6 26 0 30M28 15c4.6 4.2 4.6 26 0 30" stroke="#fff" stroke-width="3.2"/><path d="M17 23.5c7.5-2.8 15 4.6 22.5 1.9" stroke="#8FE3B4" stroke-width="3.6"/><defs><linearGradient id="agb" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#38B6F1"/><stop offset="1" stop-color="#2563C9"/></linearGradient></defs>',
  files:'<rect width="56" height="56" rx="17" fill="url(#agf)"/><path d="M11 19a4.5 4.5 0 0 1 4.5-4.5h7.5l4.5 5.5h12.5A4.5 4.5 0 0 1 44.5 24.5V40a4.5 4.5 0 0 1-4.5 4.5h-25A4.5 4.5 0 0 1 11 40z" fill="#fff" fill-opacity=".95"/><defs><linearGradient id="agf" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#5BA9F5"/><stop offset="1" stop-color="#2563C9"/></linearGradient></defs>',
  terminal:'<rect width="56" height="56" rx="17" fill="url(#agt)"/><path d="M16 21.5l8 7.5-8 7.5" stroke="#fff" stroke-width="3.8"/><path d="M28.5 41h14" stroke="#fff" stroke-width="3.8"/><defs><linearGradient id="agt" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#3A4250"/><stop offset="1" stop-color="#171C26"/></linearGradient></defs>',
  settings:'<rect width="56" height="56" rx="17" fill="url(#ags)"/><path d="M28 12.5 30 18l5.2-1.6 3.8 3.8L37.4 25l5.6 2v5.9L37.4 34l1.6 5.2-3.8 3.8L30 41.4l-2 5.6h-5.9l-2-5.6-5.2 1.6-3.8-3.8L14.6 34 9 32V26.1L14.6 24l-1.6-5.2 3.8-3.8L22 16.6l2-5.6z" fill="#4A5468"/><circle cx="28" cy="28" r="6.5" fill="#E8EDF6" stroke="#4A5468" stroke-width="3"/><defs><linearGradient id="ags" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#E8EDF6"/></linearGradient></defs>',
  store:'<rect width="56" height="56" rx="17" fill="url(#agst)"/><path d="M15.5 22h25l-2.2 19.5a3.5 3.5 0 0 1-3.5 3h-13.6a3.5 3.5 0 0 1-3.5-3z" fill="#fff" fill-opacity=".95"/><path d="M21.5 22v-3.5a6.5 6.5 0 0 1 13 0V22" stroke="#fff" stroke-width="3.6"/><defs><linearGradient id="agst" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#4FA0F2"/><stop offset="1" stop-color="#2456C9"/></linearGradient></defs>',
  music:'<rect width="56" height="56" rx="17" fill="url(#agm)"/><path d="M24.5 35V17.5l17.5-3.2V32" stroke="#fff" stroke-width="3.8"/><circle cx="21.5" cy="36.5" r="4.6" fill="#fff"/><circle cx="38.5" cy="33.5" r="4.6" fill="#fff"/><defs><linearGradient id="agm" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#F75C7E"/><stop offset="1" stop-color="#C22E86"/></linearGradient></defs>',
  videos:'<rect width="56" height="56" rx="17" fill="url(#agv)"/><path d="M23 19.5 42.5 30 23 40.5z" fill="#fff"/><defs><linearGradient id="agv" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#9B6BF3"/><stop offset="1" stop-color="#6A35D9"/></linearGradient></defs>',
  photos:'<rect width="56" height="56" rx="17" fill="url(#agp)"/><ellipse cx="28" cy="21" rx="5" ry="7.6" fill="#F2536D"/><ellipse cx="36.4" cy="25.6" rx="5" ry="7.6" fill="#F7A53C" transform="rotate(72 32 28)"/><ellipse cx="35.4" cy="33.4" rx="5" ry="7.6" fill="#3EC28F" transform="rotate(144 32 28)"/><ellipse cx="21.6" cy="33.4" rx="5" ry="7.6" fill="#3D8BEB" transform="rotate(216 32 28)"/><ellipse cx="19.6" cy="25.6" rx="5" ry="7.6" fill="#9B6BF3" transform="rotate(288 32 28)"/><defs><linearGradient id="agp" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#E8EDF6"/></linearGradient></defs>',
  calendar:'<rect width="56" height="56" rx="17" fill="url(#agc)"/><rect x="11" y="13.5" width="34" height="30" rx="6" fill="#fff" stroke="#E4574C" stroke-width="2.8"/><path d="M11 21.5h34" stroke="#E4574C" stroke-width="2.8"/><text x="28" y="38" font-family="sans-serif" font-size="14" font-weight="700" fill="#E4574C" text-anchor="middle">14</text><path d="M19 9.5v5M37 9.5v5" stroke="#E4574C" stroke-width="3" stroke-linecap="round"/><defs><linearGradient id="agc" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#fff"/><stop offset="1" stop-color="#E8EDF6"/></linearGradient></defs>',
  weather:'<rect width="56" height="56" rx="17" fill="url(#agw)"/><circle cx="22.5" cy="21.5" r="6.8" fill="#FFD34D"/><path d="M17 41a6.6 6.6 0 0 1 .8-13.3 8.8 8.8 0 0 1 17-2 6.9 6.9 0 0 1 .7 13.6z" fill="#fff"/><defs><linearGradient id="agw" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#63B3F5"/><stop offset="1" stop-color="#3B7BD6"/></linearGradient></defs>',
  sparkle:'<rect width="56" height="56" rx="17" fill="url(#agsp)"/><path d="M28 12c1.4 9.2 5.8 13.6 15 15-9.2 1.4-13.6 5.8-15 15-1.4-9.2-5.8-13.6-15-15 9.2-1.4 13.6-5.8 15-15z" fill="#fff"/><defs><linearGradient id="agsp" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#9B6BF3"/><stop offset="1" stop-color="#5B2ED9"/></linearGradient></defs>',
  monitor:'<rect width="56" height="56" rx="17" fill="url(#agmo)"/><rect x="9" y="13" width="38" height="25" rx="3.5" fill="#fff" fill-opacity=".95"/><path d="M21.5 44h13M28 38.5V44" stroke="#fff" stroke-width="3.4"/><defs><linearGradient id="agmo" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#5F7CF9"/><stop offset="1" stop-color="#3A48C2"/></linearGradient></defs>',
};
const APPS = [
  {id:"browser", name:"Browser", icon:"browser", cat:"Internet"},
  {id:"files", name:"Files", icon:"files", cat:"System", app:"files"},
  {id:"terminal", name:"Terminal", icon:"terminal", cat:"System", app:"terminal"},
  {id:"settings", name:"Settings", icon:"settings", cat:"System", app:"settings"},
  {id:"store", name:"Store", icon:"store", cat:"Utility", app:"store"},
  {id:"music", name:"Music", icon:"music", cat:"Entertainment", toast:"Music is simulated without a real player."},
  {id:"videos", name:"Videos", icon:"videos", cat:"Entertainment", toast:"Videos is simulated without a real player."},
  {id:"photos", name:"Photos", icon:"photos", cat:"Graphics", toast:"Photos is simulated without real images."},
  {id:"calendar", name:"Calendar", icon:"calendar", cat:"Productivity", toast:"Calendar arrives with the applications milestone."},
  {id:"weather", name:"Weather", icon:"weather", cat:"Utility", toast:"Weather needs a configured provider; none is set in the demo."},
];
const RECOMMENDED = [
  {name:"Code Studio", sub:"Write better code", toast:"Code Studio is a demo catalogue entry."},
  {name:"Photos Pro", sub:"Design better", toast:"Photos Pro is a demo catalogue entry."},
  {name:"Chat Lounge", sub:"Chat freely", toast:"Chat Lounge is a demo catalogue entry."},
  {name:"Game Hub", sub:"Play your games", toast:"Game Hub is a demo catalogue entry."},
];

function appIcon(name){ return '<svg viewBox="0 0 56 56">' + (APPSVG[name]||APPSVG.store) + '</svg>'; }
function icon(name, w){
  const P = {
    monitor:'<rect x="3" y="4.5" width="18" height="12.5" rx="2"/><path d="M9 20.5h6M12 17v3.5"/>',
    home:'<path d="M4 11 12 4l8 7"/><path d="M6 9.5V20h12V9.5"/>',
    trash:'<path d="M4.5 7h15"/><path d="M9.5 7V4.5h5V7"/><path d="M6 7l1 13.5h10L18 7"/><path d="M10 10.5v7M14 10.5v7"/>',
    bell:'<path d="M6.5 10a5.5 5.5 0 0 1 11 0v4l1.5 3h-14l1.5-3z"/><path d="M10 19.5a2 2 0 0 0 4 0"/>',
    check:'<path d="M5 12.5 10 17.5 19 7.5"/>',
    restart:'<path d="M5.5 7.5A8 8 0 1 1 4.5 14"/><path d="M5.5 3v4.5H10"/>',
    file:'<path d="M6.5 3.5h7L18 8v11a1.5 1.5 0 0 1-1.5 1.5h-10A1.5 1.5 0 0 1 5 19V5a1.5 1.5 0 0 1 1.5-1.5z"/><path d="M13.5 3.5V8H18"/>',
  };
  return '<svg class="ico" viewBox="0 0 24 24" style="width:'+(w||18)+'px;height:'+(w||18)+'px;flex-shrink:0">' + (P[name]||P.home) + '</svg>';
}

function renderLauncher(){
  const grid = $("#appgrid");
  const search = state.search.trim().toLowerCase();
  let apps;
  if(search) apps = APPS.filter(a => a.name.toLowerCase().includes(search));
  else if(state.view === "favorites") apps = [];
  else if(state.view === "all") apps = APPS;
  else apps = APPS.filter(a => ["browser","files","terminal","settings","store","music","videos","photos","calendar","weather"].includes(a.id));
  $("#launchT").textContent = search ? "Results" : (state.view==="home" ? "Pinned Apps" : state.view==="favorites" ? "Favorites" : "All Apps");
  grid.innerHTML = apps.map(a =>
    '<div class="apptile" data-id="' + a.id + '"><div class="ic">' + appIcon(a.icon) + '</div><div class="l">' + a.name + '</div></div>').join("")
    || '<div style="grid-column:1/-1;text-align:center;color:var(--text3);font-size:13px;padding:20px">No applications match your search.</div>';
  $$("#appgrid .apptile").forEach(t => t.onclick = () => launch(t.dataset.id));
  const recs = (state.view==="home" && !search) ? RECOMMENDED : [];
  $("#reclist").innerHTML = recs.map(r =>
    '<div class="recrow" data-toast="' + r.toast + '"><div><div class="n">' + r.name + '</div><div class="c">' + r.sub + '</div></div></div>').join("");
  $$("#reclist .recrow").forEach(r => r.onclick = () => showToast(r.toast));
  $$("#launcher .navitem").forEach(n => {
    n.classList.toggle("active", n.dataset.view === state.view);
    n.onclick = () => { state.view = n.dataset.view; renderLauncher(); };
  });
}

function renderDock(){
  const dock = $("#dock");
  dock.innerHTML = '<div class="ditem" id="docklaunch" title="Launcher (Super+Space)"><svg viewBox="0 0 24 24" class="glyph ico"><rect x="4" y="4" width="7" height="7" rx="2"/><rect x="13" y="4" width="7" height="7" rx="2"/><rect x="4" y="13" width="7" height="7" rx="2"/><rect x="13" y="13" width="7" height="7" rx="2"/></svg></div>'
    + ["browser","files","terminal","settings","store"].map(id=>{
      const a = APPS.find(x=>x.id===id);
      return '<div class="ditem" data-launch="' + (a.app||a.id) + '" title="' + a.name + '">' + appIcon(a.icon) + '</div>';
    }).join("")
    + '<div class="ditem" data-toast="Kova intelligence is a prototype." title="Kova intelligence">' + appIcon("sparkle") + '</div>'
    + '<div class="dsep"></div>'
    + '<div class="ditem" data-toast="The Recycle Bin opens with the installed Files app." title="Trash"><svg class="ico glyph" viewBox="0 0 24 24"><path d="M4.5 7h15"/><path d="M9.5 7V4.5h5V7"/><path d="M6 7l1 13.5h10L18 7"/><path d="M10 10.5v7M14 10.5v7"/></svg></div>';
  $("#docklaunch").onclick = () => togglePanel("launcher");
  $$("#dock .ditem").forEach(d => {
    if(d.dataset.launch) d.onclick = () => openApp(d.dataset.launch);
    else if(d.dataset.toast) d.onclick = () => showToast(d.dataset.toast);
  });
}

function renderPersonal(){
  $("#packgrid").innerHTML = Object.entries(PACKS).map(([id,p]) =>
    '<div class="packtile ' + (state.pack===id?"selected":"") + '" data-pack="' + id + '" style="--pk1:' + p.accent + ';--pk2:' + p.violet + '"><div class="sw"></div>' + p.label + '</div>').join("");
  $$("#packgrid .packtile").forEach(t => t.onclick = () => applyPack(t.dataset.pack));
  $$("#fontchoice button").forEach(b => {
    b.classList.toggle("selected", state.font === b.dataset.f);
    b.onclick = () => { state.font = b.dataset.f; save(); applyFont(); renderPersonal(); };
  });
  $$("#clockchoice button").forEach(b => {
    b.classList.toggle("selected", state.clock === b.dataset.c);
    b.onclick = () => { state.clock = b.dataset.c; save(); applyClock(); renderPersonal(); };
  });
  $$("#scalechoice button").forEach(b => {
    b.classList.toggle("selected", Math.abs(state.scale - +b.dataset.s) < .01);
    b.onclick = () => { state.scale = +b.dataset.s; save(); applyScale(); renderPersonal(); };
  });
  $("#wclock").classList.toggle("selected", !!state.widgets.clock);
  $("#wsys").classList.toggle("selected", !!state.widgets.system);
  $("#wclock").onclick = () => { state.widgets.clock = !state.widgets.clock; save(); renderWidgets(); renderPersonal(); };
  $("#wsys").onclick = () => { state.widgets.system = !state.widgets.system; save(); renderWidgets(); renderPersonal(); };
}

function renderNotifs(){
  const list = $("#notiflist");
  list.innerHTML = state.notifs.length ? state.notifs.map((n,i)=>
    '<div class="nrow"><div class="ic ' + n.kind + '">' + icon(n.kind==="green"?"check":"restart",16) + '</div>'
    + '<div style="flex:1;min-width:0"><div class="t">' + n.app + '</div><div class="b">' + n.sum + '</div></div>'
    + '<div class="time">' + n.time + '</div>'
    + '<div style="cursor:pointer;color:var(--text3)" onclick="dismissNotif(' + i + ')">✕</div></div>').join("")
    : '<div class="empty">' + icon("bell",28) + '<div>No notifications</div><div style="font-size:11.5px;color:var(--text3)">Notifications from applications appear here.</div></div>';
}
function dismissNotif(i){ state.notifs.splice(i,1); save(); renderNotifs(); }
function clearNotifs(){ state.notifs = []; save(); renderNotifs(); }
let toastTimer;
function goHome(){
  closeAll();
  switchWorkspace(1);
  showToast("Back to the desktop — Workspace 1.");
}
$("#wspill").onclick = () => switchWorkspace(ws % 9 + 1);
function showToast(msg){
  $("#toasttext").textContent = msg;
  $("#toast").classList.add("show");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(()=>$("#toast").classList.remove("show"), 3200);
}

/* workspaces */
let ws = state.workspace || 1;
function switchWorkspace(n){
  if(n === ws) return;
  appsOpen[ws] = $$(".appwin.open").map(w => w.id.replace("win-",""));
  $$(".appwin").forEach(w => w.classList.remove("open"));
  ws = n; state.workspace = n; save();
  $("#wsnum").textContent = n;
  (appsOpen[n]||[]).forEach(id => { const w = document.getElementById("win-"+id); if(w) w.classList.add("open"); });
  tileWindows();
  const flash = $("#wsflash");
  flash.textContent = "Workspace " + n;
  flash.classList.add("show");
  setTimeout(()=>flash.classList.remove("show"), 900);
}
function nextWorkspace(d){
  let n = ws + d;
  if(n < 1) n = 9;
  if(n > 9) n = 1;
  switchWorkspace(n);
}

function applyPack(id){
  state.pack = id;
  const p = PACKS[id];
  state.mode = p.mode;
  document.body.dataset.pack = id;
  document.body.dataset.mode = p.mode;
  document.documentElement.style.setProperty("--accent", p.accent);
  document.documentElement.style.setProperty("--violet", p.violet);
  document.documentElement.style.setProperty("--accentSoft", hexSoft(p.accent));
  save(); renderPersonal(); renderSettingsApp();
}
function hexSoft(hex){
  const r = parseInt(hex.slice(1,3),16)/255, g = parseInt(hex.slice(3,5),16)/255, b = parseInt(hex.slice(5,7),16)/255;
  return 'rgba(' + Math.round(r*255) + ',' + Math.round(g*255) + ',' + Math.round(b*255) + ',0.14)';
}
function applyMode(){
  document.body.dataset.mode = state.mode;
  save();
  const dark = state.mode === "dark";
  $("#themico").innerHTML = dark
    ? '<path d="M20 14.5A8.5 8.5 0 1 1 9.5 4a7 7 0 0 0 10.5 10.5z"/>'
    : '<circle cx="12" cy="12" r="4"/><path d="M12 2.5v2.5M12 19v2.5M2.5 12H5M19 12h2.5M5.3 5.3l1.8 1.8M16.9 16.9l1.8 1.8M18.7 5.3l-1.8 1.8M7.1 16.9l-1.8 1.8"/>';
  renderSettingsApp();
}
function applyFont(){
  document.documentElement.style.setProperty("--font", "'" + state.font + "', sans-serif");
  save();
}
function applyScale(){
  document.documentElement.style.setProperty("--s", state.scale);
  save();
}
function applyClock(){
  $("#bigclock").className = state.clock;
  $("#ckAnalog").style.display = state.clock === "analog" ? "block" : "none";
  const showFull = state.clock !== "minimal";
  $("#ckSuffix").style.display = showFull ? "" : "none";
  $("#ckDivider").style.display = showFull ? "" : "none";
  document.querySelector("#bigclock .tag").style.display = showFull ? "" : "none";
  save();
}
function renderWidgets(){ applyWidgets(); }
function applyWidgets(){
  let host = $("#widgethost");
  if(!host){
    host = document.createElement("div");
    host.id = "widgethost";
    host.style.cssText = "position:absolute;right:calc(44px*var(--s));bottom:calc(84px*var(--s));display:flex;flex-direction:column;gap:14px;z-index:10";
    $("#desktop").appendChild(host);
  }
  host.innerHTML = "";
  if(state.widgets.system){
    host.insertAdjacentHTML("beforeend", '<div class="glass" style="width:calc(210px*var(--s));border-radius:calc(16px*var(--s));padding:calc(14px*var(--s))">'
      + '<div style="font-size:calc(12.5px*var(--s));font-weight:700;color:var(--text);margin-bottom:8px">System</div>'
      + ["CPU","Memory","Disk"].map(n=>'<div style="margin-bottom:9px"><div style="font-size:calc(11px*var(--s));color:var(--text2);margin-bottom:4px">' + n + ' <span class="wv" data-n="' + n + '"></span></div>'
      + '<div style="height:5px;border-radius:99px;background:var(--sep);overflow:hidden"><i class="wb" data-n="' + n + '" style="display:block;height:100%;background:var(--accent);border-radius:99px;width:30%"></i></div></div>').join("")
      + '</div>');
  }
  if(state.widgets.clock){
    host.insertAdjacentHTML("beforeend", '<div class="glass" style="width:calc(210px*var(--s));border-radius:calc(16px*var(--s));padding:calc(14px*var(--s));text-align:center">'
      + '<div class="wt" style="font-size:calc(26px*var(--s));font-weight:500;color:var(--text)">10:24 AM</div>'
      + '<div class="wd" style="font-size:calc(11.5px*var(--s));color:var(--text2);margin-top:3px">Sat, Jun 14</div></div>');
  }
  tickWidgets();
}
function tickWidgets(){
  const d = new Date();
  $$(".wt").forEach(e => e.textContent = fmtTime(d).full);
  $$(".wd").forEach(e => e.textContent = d.toLocaleDateString(undefined,{weekday:"short",month:"short",day:"numeric"}));
}

function fmtTime(d){
  let h = d.getHours(), m = String(d.getMinutes()).padStart(2,"0");
  if(state.clock12 === false){
    return { main: String(h).padStart(2,"0") + ":" + m, suffix: "", full: String(h).padStart(2,"0") + ":" + m };
  }
  const suffix = h >= 12 ? "PM" : "AM";
  const h12 = h % 12 || 12;
  return { main: h12 + ":" + m, suffix: suffix, full: h12 + ":" + m + " " + suffix };
}
function tick(){
  const d = new Date();
  const t = fmtTime(d);
  const loc = d.toLocaleDateString(undefined,{weekday:"long",month:"long",day:"numeric",year:"numeric"});
  const sloc = d.toLocaleDateString(undefined,{weekday:"short",month:"short",day:"numeric"});
  $("#ckTime").textContent = t.main;
  $("#ckSuffix").textContent = t.suffix;
  $("#ckDate").textContent = loc;
  $("#tbTime").textContent = t.full;
  $("#tbDate").textContent = sloc;
  $("#lockTime").textContent = t.full;
  $("#lockDate").textContent = loc;
  const s = d.getSeconds(), m = d.getMinutes(), h = d.getHours() % 12;
  const set = (id, deg) => { const e = $(id); if(e) e.style.transform = "rotate(" + deg + "deg)"; };
  set("#hh", (h + m/60) * 30);
  set("#mh", m * 6 + s * .1);
  set("#sh", s * 6);
  const ana = $("#ckAnalog");
  if(state.clock === "analog" && ana){
    $$("#bigclock .tick").forEach((tickEl,i)=>{
      const ang = i * 30 * Math.PI / 180, r = ana.offsetWidth / 2 - 16;
      tickEl.style.left = "calc(50% + " + (Math.sin(ang)*r).toFixed(1) + "px - 1.5px)";
      tickEl.style.top = "calc(50% - " + (Math.cos(ang)*r).toFixed(1) + "px - 1.5px)";
    });
  }
  tickWidgets();
}
setInterval(tick, 1000);

function togglePanel(name){
  const isOpen = openPanels[name];
  Object.keys(openPanels).forEach(k => {
    const el = document.getElementById(k);
    if(el){ el.classList.remove("open"); openPanels[k] = false; }
  });
  if(!isOpen){
    openPanels[name] = true;
    document.getElementById(name).classList.add("open");
    if(name === "launcher") renderLauncher();
    if(name === "personal") renderPersonal();
    if(name === "notif") renderNotifs();
    if(name === "keybinds") renderKeybinds();
    if(name === "scratch") $("#scratchta").focus();
  }
}
function closeAll(){
  Object.keys(openPanels).forEach(k => {
    if(openPanels[k]){ document.getElementById(k).classList.remove("open"); openPanels[k] = false; }
  });
}


/* omarchy-style scrolling tiling: open windows sit side by side, equally
   sized, resizable by dragging the right edge; minimize/maximize too. */
function tileOrder(){
  return (appsOpen[ws] || []).map(id => document.getElementById("win-" + id))
    .filter(w => w && w.classList.contains("open") && !w.classList.contains("min")
                 && !w.classList.contains("max"));
}
function tileWindows(){
  const s = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--s")) || 1;
  const vis = tileOrder();
  const top = 66 * s, bottom = 84 * s, pad = 26 * s, gap = 12 * s;
  const x0 = pad, x1 = window.innerWidth - pad;
  const y0 = top, h = window.innerHeight - top - bottom;
  const n = vis.length;
  vis.forEach((w, i) => {
    if(n === 1){ w.style.left = x0 + "px"; w.style.width = (x1 - x0) + "px"; }
    else{
      const each = (x1 - x0 - gap * (n - 1)) / n;
      w.style.left = (x0 + i * (each + gap)) + "px";
      w.style.width = each + "px";
    }
    w.style.top = y0 + "px";
    w.style.height = h + "px";
    w.style.zIndex = 70 + i;
  });
}
function windowButtons(){
  $$(".appwin").forEach(w => {
    const bar = w.querySelector(".winbar");
    if(!bar || bar.querySelector(".wbtn")) return;
    const id = w.id.replace("win-", "");
    bar.insertAdjacentHTML("beforeend",
      '<div class="wbtn" data-act="min" title="Minimize">–</div>' +
      '<div class="wbtn" data-act="max" title="Maximize / restore">□</div>');
    bar.querySelectorAll(".wbtn").forEach(b => {
      b.onclick = () => {
        if(b.dataset.act === "min"){ w.classList.remove("max"); w.classList.add("min"); showToast(id + " minimized — open it again from the dock."); }
        else w.classList.toggle("max");
        tileWindows();
      };
    });
    const r = document.createElement("div");
    r.className = "resizer"; w.appendChild(r);
    let st = null;
    r.addEventListener("pointerdown", e => {
      if(w.classList.contains("max")) return;
      const order = tileOrder(), i = order.indexOf(w);
      if(i < 0) return;
      st = { w, i, x: e.clientX, w0: w.getBoundingClientRect().width,
             nb: order[i + 1] || null, nb0: order[i + 1] ? order[i + 1].getBoundingClientRect().width : 0 };
      r.setPointerCapture(e.pointerId);
    });
    r.addEventListener("pointermove", e => {
      if(!st) return;
      const s = parseFloat(getComputedStyle(document.documentElement).getPropertyValue("--s")) || 1;
      const minW = 300 * s;
      const x1 = window.innerWidth - 26 * s;
      let nw = Math.max(minW, Math.min(st.w0 + (e.clientX - st.x), x1 - st.w.getBoundingClientRect().left));
      st.w.style.width = nw + "px";
      st.w.style.transition = "none";
      if(st.nb){
        const shift = nw - st.w0;
        st.nb.style.width = Math.max(minW, st.nb0 - shift) + "px";
        st.nb.style.left = (st.w.getBoundingClientRect().right + 12 * s) + "px";
        st.nb.style.transition = "none";
      }
    });
    const end = () => { if(st){ st.w.style.transition = ""; if(st.nb) st.nb.style.transition = ""; st = null; } };
    r.addEventListener("pointerup", end);
    r.addEventListener("pointercancel", end);
  });
}

function openApp(id){
  const win = document.getElementById("win-" + id);
  if(!win){ showToast("That application is not part of the simulation."); return; }
  const wasMin = win.classList.contains("min");
  win.classList.remove("min");
  win.classList.add("open");
  appsOpen[ws] = appsOpen[ws] || [];
  if(!appsOpen[ws].includes(id)) appsOpen[ws].push(id);
  activeApp = id;
  if(id === "terminal" && !wasMin) $("#terminput").focus();
  windowButtons();
  tileWindows();
}
function closeApp(id){
  const w = document.getElementById("win-" + id);
  if(w) w.classList.remove("open");
  if(appsOpen[ws]) appsOpen[ws] = appsOpen[ws].filter(x => x !== id);
  if(activeApp === id) activeApp = null;
  tileWindows();
}
$("#lsearch").addEventListener("input", e => {
  state.search = e.target.value;
  renderLauncher();
});
function launch(id){
  const app = APPS.find(a => a.id === id);
  if(app && app.app) openApp(app.app);
  else if(app && app.toast) showToast(app.toast);
  else showToast("That application is a prototype in this build.");
  closeAll();
}

function termPrint(text, cls){
  const out = $("#termout");
  out.insertAdjacentHTML("beforeend", '<div class="line ' + (cls||"") + '">' + text + '</div>');
  out.scrollTop = out.scrollHeight;
}

const FAKEFS = {
  Home: [["Documents","dir"],["Downloads","dir"],["Music","dir"],["Pictures","dir"],["welcome.txt","12 KB"]],
  Documents: [["notes.txt","4 KB"],["kova-design.md","18 KB"],["resume.pdf","120 KB"]],
  Downloads: [["KovaOS-0.1.0.iso","2.6 GB"],["wallpaper-pack.tar.gz","24 MB"]],
  Music: [["ambient-vibes.mp3","8 MB"]],
  Pictures: [["screenshot.png","1.2 MB"],["mountains.jpg","4.5 MB"]],
};
let currentDir = "Home";
function renderFiles(){
  const list = $("#fileslist");
  if(!list) return;
  list.innerHTML = (FAKEFS[currentDir]||[]).map(([n,s]) =>
    '<div class="filesrow" data-name="' + n + '">' + icon(FAKEFS[n]?"folder":"file",18) + '<span>' + n + '</span><span class="size">' + (FAKEFS[n]?"Folder":s) + '</span></div>').join("");
  $$("#fileslist .filesrow").forEach(r => r.onclick = () => {
    const name = r.dataset.name;
    if(FAKEFS[name]){ currentDir = name; renderFiles(); }
  });
}

let cpuVal = 12;
function tickMonitor(){
  cpuVal = Math.max(4, Math.min(92, cpuVal + (Math.random()*18 - 9)));
  const mem = 34 + Math.sin(Date.now()/9000)*6, disk = 41;
  if(!$("#mcpu")) return;
  if(!document.getElementById("win-monitor").classList.contains("open")) return;
  $("#mcpu").textContent = Math.round(cpuVal) + "%";
  $("#mcpub").style.width = cpuVal + "%";
  $("#mmem").textContent = Math.round(mem) + "%";
  $("#mmemb").style.width = mem + "%";
  $("#mdisk").textContent = disk + "%";
  $("#mdiskb").style.width = disk + "%";
  $("#mprocs").innerHTML = [["kova-shell",cpuVal],["systemd",1.2],["pipewire",0.8],["sddm",0.5]]
    .map(([n,v])=>'<div class="proc"><span class="n">' + n + '</span><span>' + v.toFixed(1) + ' %</span></div>').join("");
}
setInterval(tickMonitor, 1200);

let locked = false;
function lockScreen(){ locked = true; closeAll(); $("#lock").classList.add("open"); }
function unlock(){ locked = false; $("#lock").classList.remove("open"); }

const KEYBINDS = [
  ["Super + Space", "Open / close the app launcher"],
  ["Super + Enter", "Open the Terminal"],
  ["Super + E", "Open Files"],
  ["Super + Q", "Close the active window"],
  ["Super + 1 … 9", "Switch workspace"],
  ["Super + Tab", "Next workspace"],
  ["Super + T", "Toggle light / dark"],
  ["Super + Escape", "Power menu"],
  ["Super + L  (or Ctrl+Alt+L)", "Lock screen"],
  ["Super + /", "This keybind list"],
  ["Ctrl + K", "Search applications"],
  ["Ctrl + `", "Scratchpad"],
  ["Esc", "Close panels and windows"],
];
function renderKeybinds(){
  $("#kblist").innerHTML = KEYBINDS.map(k =>
    '<div class="kbrow"><span>' + k[1] + '</span><span class="k">' + k[0] + '</span></div>').join("");
}

const isSuper = e => e.metaKey || (e.altKey && !e.ctrlKey && !e.shiftKey);
document.addEventListener("keydown", e => {
  if((e.ctrlKey || e.metaKey) && e.key.toLowerCase() === "k" && !e.altKey){
    e.preventDefault();
    if(!openPanels.launcher) togglePanel("launcher");
    state.view = "all"; renderLauncher();
    $("#search").focus();
    return;
  }
  if((e.ctrlKey || e.metaKey) && e.key === "`"){ e.preventDefault(); togglePanel("scratch"); return; }
  if(e.key === "Escape"){ closeAll(); if(locked) unlock(); return; }
  if(locked) return;
  if(e.key === "Tab" && e.metaKey){ e.preventDefault(); nextWorkspace(1); return; }
  if(isSuper(e)){
    const k = e.key.length === 1 ? e.key.toLowerCase() : e.key;
    if(k >= "1" && k <= "9"){ e.preventDefault(); switchWorkspace(+k); return; }
    switch(k){
      case " ": e.preventDefault(); togglePanel("launcher"); return;
      case "enter": e.preventDefault(); openApp("terminal"); return;
      case "e": e.preventDefault(); openApp("files"); return;
      case "b": e.preventDefault(); showToast("The demo Browser is not part of this simulation."); return;
      case "q": e.preventDefault(); if(activeApp) closeApp(activeApp); return;
      case "t": e.preventDefault(); state.mode = state.mode === "dark" ? "light" : "dark";
                document.body.dataset.mode = state.mode; applyMode(); save(); return;
      case "l": e.preventDefault(); lockScreen(); return;
      case "escape": e.preventDefault(); togglePanel("power"); return;
      case "/": e.preventDefault(); renderKeybinds(); togglePanel("keybinds"); return;
    }
  }
  if(e.ctrlKey && e.altKey && e.key.toLowerCase() === "l"){ e.preventDefault(); lockScreen(); return; }
});

$("#search").addEventListener("input", e => {
  state.search = e.target.value;
  if(!openPanels.launcher) togglePanel("launcher");
  state.view = "all"; renderLauncher();
});
$("#allAppsLink").onclick = () => { state.view = "all"; renderLauncher(); };
$("#themebtn").onclick = () => { state.mode = state.mode === "dark" ? "light" : "dark"; document.body.dataset.mode = state.mode; applyMode(); save(); };
$("#darktoggle").onclick = () => { state.mode = state.mode === "dark" ? "light" : "dark"; document.body.dataset.mode = state.mode; applyMode(); save(); };
$("#darktile2").onclick = $("#darktoggle").onclick;
$("#bright").oninput = e => {
  state.brightness = +e.target.value;
  e.target.style.setProperty("--v", state.brightness + "%");
  $("#bval").textContent = state.brightness + "%";
  $("#brightness").style.opacity = (100 - state.brightness) / 100 * 0.55;
  save();
};
$$(".qtoggle").forEach(t => t.onclick = () => {
  if(t.id === "darktoggle"){ applyMode(); return; }
  if(t.dataset.toast){ showToast(t.dataset.toast); return; }
  t.classList.toggle("on");
});
$$(".qsmall .tile.unavail, .sico.dim").forEach(t => t.onclick = () => showToast("This capability is simulated without real hardware."));
$$("[data-toast]").forEach(el => el.addEventListener("click", () => showToast(el.dataset.toast)));
$$(".shortcut").forEach(sc => sc.onclick = () => {
  const id = sc.dataset.app;
  if(id) openApp(id);
  if(sc.dataset.toast) showToast(sc.dataset.toast);
});
function renderSettingsApp(){
  const g = $("#packgrid2");
  g.innerHTML = Object.entries(PACKS).map(([id,p]) =>
    '<div class="packtile ' + (state.pack===id?"selected":"") + '" data-pack="' + id + '" style="--pk1:' + p.accent + ';--pk2:' + p.violet + '"><div class="sw"></div>' + p.label + '</div>').join("");
  $$("#packgrid2 .packtile").forEach(t => t.onclick = () => { applyPack(t.dataset.pack); renderSettingsApp(); });
  $$("#fontchoice2 button").forEach(b => {
    b.classList.toggle("selected", state.font === b.dataset.f);
    b.onclick = () => { state.font = b.dataset.f; applyFont(); save(); renderSettingsApp(); };
  });
  $$("#modechoice button").forEach(b => {
    b.classList.toggle("selected", state.mode === b.dataset.m);
    b.onclick = () => { state.mode = b.dataset.m; document.body.dataset.mode = state.mode; applyMode(); save(); renderSettingsApp(); };
  });
  const vol = $("#volset"), svol = state.volume ?? 70;
  if(vol){ vol.value = svol; $("#volval").textContent = svol + "%";
    vol.oninput = () => { state.volume = +vol.value; $("#volval").textContent = vol.value + "%"; save(); }; }
  const sc = $("#scaleset");
  if(sc){ sc.value = state.scale; $("#scaleval").textContent = Math.round(state.scale * 100) + "%";
    sc.oninput = () => { state.scale = +sc.value; $("#scaleval").textContent = Math.round(state.scale * 100) + "%";
      document.documentElement.style.setProperty("--s", state.scale); save(); }; }
  $$("#clockchoice button").forEach(b => {
    b.classList.toggle("selected", (state.clock12 ? "12" : "24") === b.dataset.c);
    b.onclick = () => { state.clock12 = b.dataset.c === "12"; save(); renderSettingsApp(); tick(); };
  });
  const dnd = $("#dndset");
  if(dnd){ dnd.classList.toggle("on", !!state.dnd); dnd.textContent = state.dnd ? "On" : "Off";
    dnd.onclick = () => { state.dnd = !state.dnd; save(); renderSettingsApp();
      showToast(state.dnd ? "Do Not Disturb on — notifications are held." : "Do Not Disturb off."); }; }
}
const mo = new MutationObserver(() => { if($("#win-settings").classList.contains("open")) renderSettingsApp(); });
mo.observe($("#win-settings"), {attributes:true});
const mo2 = new MutationObserver(() => { if($("#win-files").classList.contains("open")) renderFiles(); });
mo2.observe($("#win-files"), {attributes:true});

function enterDesktop(){
  $("#herologo").src = "kova-logo-scene.svg";
  $$(".klogo").forEach(img => img.src = "kova-symbol.svg");
  $("#sc1").innerHTML = icon("monitor", 22);
  $("#sc2").innerHTML = icon("home", 22);
  $("#sc3").innerHTML = icon("trash", 22);
  $("#sc4").innerHTML = appIcon("store");
  $("#sc5").innerHTML = appIcon("browser");
  document.body.dataset.pack = state.pack;
  document.body.dataset.mode = state.mode;
  document.documentElement.style.setProperty("--accent", PACKS[state.pack].accent);
  document.documentElement.style.setProperty("--violet", PACKS[state.pack].violet);
  document.documentElement.style.setProperty("--accentSoft", hexSoft(PACKS[state.pack].accent));
  applyFont(); applyScale(); applyClock(); applyMode(); applyWidgets();
  renderDock(); renderLauncher(); renderNotifs(); renderFiles(); renderKeybinds();
  $("#scratchta").value = store.get("kova-scratch") || "";
  $("#scratchta").addEventListener("input", e => store.set("kova-scratch", e.target.value));
  $("#bright").style.setProperty("--v", state.brightness + "%");
  $("#brightness").style.opacity = (100 - state.brightness) / 100 * 0.55;
  $("#bval").textContent = state.brightness + "%";
  $("#wsnum").textContent = ws;
  openApp("welcome");
  tick();
}

// The Try button must work even if start-up hits an unexpected error:
// attach it first, show any failure on screen instead of failing silently.
function initPage(){
  try {
    enterDesktop();
  } catch(err){
    const landing = document.getElementById("landing");
    if(landing) landing.remove();
    document.body.style.overflow = "auto";
    document.body.insertAdjacentHTML("afterbegin",
      '<div style="padding:24px;font-family:sans-serif;color:#b00"><b>Kova OS demo failed to start:</b> '
      + String(err && err.message || err)
      + '</div>');
  }
}
if(document.readyState === "loading")
  document.addEventListener("DOMContentLoaded", initPage);
else
  initPage();
document.getElementById("trybtn").addEventListener("click", () => {
  const landing = document.getElementById("landing");
  if(landing){ landing.classList.add("gone"); setTimeout(()=>landing.remove(), 700); }
});
