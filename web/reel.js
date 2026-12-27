// Reels aus dem Grow-Programm: Das Programm malt Bild für Bild auf die Leinwand (1080 x 1920), hier wird
// jedes Bild sofort als H.264 gepackt und am Ende eine MP4-Datei daraus gebaut. Alles auf dem Gerät,
// nichts wird hochgeladen. Muss vor index.js geladen werden, weil es sich in requestAnimationFrame einklinkt.
//
// Ablauf mit addons/grow_programm/prog_reel.gd:
//   oeffne(titel) -> groesse(true) -> beginne(bilder) -> je Bild: warten bis frei, malen, bild = n
//   -> schluss(name, text, sekunden) -> Vorschau mit "Video sichern"
{
const B = 1080, H = 1920, FPS = 30, CODECS = ['avc1.640028', 'avc1.4d0028', 'avc1.42e028'];
const rAF = window.requestAnimationFrame.bind(window);
window.requestAnimationFrame = f => rAF(t => { f(t); nachBild(); });

let enc = null, stuecke = [], beschreibung = null, letztes = -1, bilder = 1, fertigName = '', video = null, url = '', anfang = 0;
const r = window.growReel = { kann: 0, frei: true, bild: -1, abbruch: false, fehler: '', offen: false };

(async () => {
  if (typeof VideoEncoder === 'undefined' || typeof VideoFrame === 'undefined') { r.kann = -1; return; }
  for (const codec of CODECS) try {
    const c = { codec, width: B, height: H, bitrate: 10e6, framerate: FPS, latencyMode: 'quality', avc: { format: 'avc' } };
    if ((await VideoEncoder.isConfigSupported(c)).supported) { r.setzung = c; r.kann = 1; return; }
  } catch (e) { /* nächster Codec */ }
  r.kann = -1;
})();
const sichern = (async () => { try { return window.claude && claude.use ? await claude.use('downloads') : null; } catch (e) { return null; } })();
let lade = null;
sichern.then(d => { lade = d; });

// --- Leinwand auf Filmgröße stellen. Der Motor fragt jedes Bild nach der Fenstergröße.
const alt = {};
r.groesse = an => {
  for (const [k, w] of [['innerWidth', B], ['innerHeight', H], ['devicePixelRatio', 1]]) {
    if (an) {
      if (!(k in alt)) alt[k] = Object.getOwnPropertyDescriptor(window, k) || null;
      Object.defineProperty(window, k, { configurable: true, get: () => w, set: () => {} });
    } else if (k in alt) {
      if (alt[k]) Object.defineProperty(window, k, alt[k]); else delete window[k];
      delete alt[k];
    }
  }
  document.documentElement.classList.toggle('filmt', an);
  passe();
};
const passe = () => {
  const c = document.getElementById('canvas'), w = document.documentElement.clientWidth, h = document.documentElement.clientHeight;
  if (!r.offen || !document.documentElement.classList.contains('filmt')) { c.style.transform = ''; return; }
  const k = Math.min(w * 0.8 / B, (h - 210) / H);
  c.style.transform = `translate(${(w - B * k) / 2}px, 24px) scale(${k})`;
};
new ResizeObserver(passe).observe(document.documentElement);

// --- Aufnehmen
r.beginne = n => {
  anfang = performance.now(); stuecke = []; beschreibung = null; letztes = -1; bilder = Math.max(1, n); r.bild = -1; r.abbruch = false; r.fehler = '';
  enc = new VideoEncoder({
    output: (s, m) => {
      const d = new Uint8Array(s.byteLength);
      s.copyTo(d);
      stuecke.push({ d, t: s.timestamp, key: s.type === 'key' });
      if (m && m.decoderConfig && m.decoderConfig.description) beschreibung = m.decoderConfig;
    },
    error: e => { r.fehler = String(e.message || e); }
  });
  enc.configure(r.setzung);
};
const nachBild = () => {
  if (!enc || r.bild <= letztes || r.fehler) return;
  letztes = r.bild;
  try {
    const f = new VideoFrame(document.getElementById('canvas'), { timestamp: Math.round(letztes * 1e6 / FPS), duration: Math.round(1e6 / FPS), alpha: 'discard' });
    enc.encode(f, { keyFrame: letztes % (FPS * 2) === 0 });
    f.close();
  } catch (e) { r.fehler = String(e.message || e); }
  r.frei = enc.encodeQueueSize < 6;
  if (!r.frei) enc.ondequeue = () => { if (enc) r.frei = enc.encodeQueueSize < 6; };
  if (letztes % 10 === 0) {
    const rest = letztes < 30 ? 0 : (performance.now() - anfang) / letztes * (bilder - letztes) / 1000;
    stand(`${Math.round(100 * letztes / bilder)} % gemalt` + (rest > 90 ? `, noch etwa ${Math.round(rest / 60)} Minuten` : rest > 3 ? `, noch etwa ${Math.ceil(rest / 5) * 5} Sekunden` : '') + '. Lass es so lange offen.', letztes / bilder);
  }
};

r.schluss = async (name, text, sekunden) => {
  try {
    await enc.flush();
    enc.close(); enc = null;
    if (!stuecke.length || !beschreibung) throw new Error('Keine Bilder angekommen');
    video = new Blob([mp4(stuecke, beschreibung)], { type: 'video/mp4' });
    stuecke = [];
    fertigName = name;
    r.groesse(false);
    zeige(text, sekunden);
  } catch (e) { r.fehler = String(e.message || e); r.scheitert(r.fehler); }
};
r.scheitert = was => { weg(); r.groesse(false); stand('Das Video ist nicht fertig geworden: ' + was, 0); $('reelhalt').textContent = 'Schließen'; };
const weg = () => { if (enc) { try { enc.close(); } catch (e) { /* war schon zu */ } enc = null; } stuecke = []; r.frei = true; };

// --- MP4: eine Videospur, Inhaltsverzeichnis vorn, damit es überall sofort abspielt.
function mp4(l, conf) {
  const zahl = (n, b) => { const a = []; for (let i = b - 1; i >= 0; i--) a.push(Math.floor(n / 2 ** (8 * i)) & 255); return a; };
  const u32 = n => zahl(n >>> 0, 4), u16 = n => zahl(n, 2), wort = s => [...s].map(c => c.charCodeAt(0));
  const kiste = (name, ...t) => {
    const teile = t.map(x => x instanceof Uint8Array ? x : Uint8Array.from(x)), n = teile.reduce((s, x) => s + x.length, 8), a = new Uint8Array(n);
    a.set(u32(n)); a.set(wort(name), 4);
    let p = 8; for (const x of teile) { a.set(x, p); p += x.length; }
    return a;
  };
  const voll = (name, v, flags, ...t) => kiste(name, [v, ...zahl(flags, 3)], ...t);
  const takt = 15360, je = takt / FPS, dauer = l.length * je;
  const matrix = [1, 0, 0, 0, 1, 0, 0, 0, 0x4000].flatMap((x, i) => u32(i === 8 ? 0x40000000 : x * 65536));
  const groessen = new Uint8Array(l.length * 4), schluessel = [];
  l.forEach((s, i) => { groessen.set(u32(s.d.length), i * 4); if (s.key) schluessel.push(i + 1); });
  // Kommen Bilder in anderer Reihenfolge an, als man sie zeigt, braucht es die Verschiebung.
  const versatz = l.map((s, i) => Math.round(s.t * FPS / 1e6) - i), schub = -Math.min(0, ...versatz), krumm = versatz.some(x => x !== 0);
  const f = conf.colorSpace || {}, p = { bt709: 1, bt470bg: 5, smpte170m: 6 }, tr = { bt709: 1, smpte170m: 6, 'iec61966-2-1': 13 }, m = { rgb: 0, bt709: 1, bt470bg: 5, smpte170m: 6 };
  const farbe = kiste('colr', wort('nclx'), u16(p[f.primaries] ?? 1), u16(tr[f.transfer] ?? 1), u16(m[f.matrix] ?? 1), [f.fullRange ? 128 : 0]);
  const avc1 = kiste('avc1', new Uint8Array(6), u16(1), new Uint8Array(16), u16(B), u16(H), u32(0x480000), u32(0x480000), u32(0), u16(1), new Uint8Array(32), u16(24), [255, 255], kiste('avcC', new Uint8Array(conf.description.buffer || conf.description, conf.description.byteOffset || 0, conf.description.byteLength)), farbe);
  const bau = ab => kiste('moov',
    voll('mvhd', 0, 0, u32(0), u32(0), u32(takt), u32(dauer), u32(65536), u16(256), new Uint8Array(10), matrix, new Uint8Array(24), u32(2)),
    kiste('trak', voll('tkhd', 0, 3, u32(0), u32(0), u32(1), u32(0), u32(dauer), new Uint8Array(16), matrix, u32(B * 65536), u32(H * 65536)),
      kiste('mdia', voll('mdhd', 0, 0, u32(0), u32(0), u32(takt), u32(dauer), u16(0x55c4), u16(0)), voll('hdlr', 0, 0, u32(0), wort('vide'), new Uint8Array(12), wort('Video'), [0]),
        kiste('minf', voll('vmhd', 0, 1, new Uint8Array(8)), kiste('dinf', voll('dref', 0, 0, u32(1), voll('url ', 0, 1))),
          kiste('stbl', voll('stsd', 0, 0, u32(1), avc1), voll('stts', 0, 0, u32(1), u32(l.length), u32(je)),
            ...(krumm ? [voll('ctts', 0, 0, u32(l.length), versatz.flatMap(x => [...u32(1), ...u32((x + schub) * je)]))] : []),
            voll('stss', 0, 0, u32(schluessel.length), schluessel.flatMap(u32)), voll('stsc', 0, 0, u32(1), u32(1), u32(l.length), u32(1)),
            voll('stsz', 0, 0, u32(0), u32(l.length), groessen), voll('stco', 0, 0, u32(1), u32(ab)))))));
  const kopf = kiste('ftyp', wort('isom'), u32(512), wort('isomiso2avc1mp41')), masse = l.reduce((s, x) => s + x.d.length, 8);
  const moov = bau(kopf.length + bau(0).length + 8);
  return new Blob([kopf, moov, Uint8Array.from([...u32(masse), ...wort('mdat')]), ...l.map(x => x.d)]);
}

// --- Was man sieht: erst der Fortschritt, dann Vorschau und Text
const stil = document.createElement('style');
stil.textContent = `
#reel{display:none}
#reel.an{position:fixed;inset:0;display:flex;flex-direction:column;justify-content:flex-end;gap:12px;background:#161b52;padding:20px;box-sizing:border-box;touch-action:auto;z-index:2}
html.filmt #canvas{z-index:3;transform-origin:0 0;pointer-events:none}
#reel.fertig{justify-content:flex-start;overflow:auto;overscroll-behavior:contain}
#reel video{display:none;width:auto;max-width:100%;height:min(56vh,640px);aspect-ratio:9/16;margin:0 auto;background:#0b0e2e}
#reel.fertig video{display:block}
#reelwort{margin:0;text-align:center}
#reelbahn{height:16px;background:#3a45a8}#reelbahn i{display:block;height:100%;width:0;background:#ffcf3f}
#reeltext{display:none;min-height:150px;flex:1 0 150px;background:#1a2064;color:#fff6ea;border:0;border-radius:0;padding:12px;font:16px/1.4 system-ui,sans-serif;resize:none}
#reel.fertig #reeltext{display:block}#reel.fertig #reelbahn{display:none}
#reel div.reihe{display:flex;gap:8px;flex-wrap:wrap}
#reel button{flex:1 1 140px;min-height:52px;border:0;border-radius:0;background:#3a45a8;color:#fff6ea;font:18px system-ui,sans-serif}
#reel button:focus-visible{outline:3px solid #fff6ea}
#reelsichern,#reelkopie{display:none}#reel.fertig #reelsichern,#reel.fertig #reelkopie{display:block}
#reel #reelsichern{background:#ffcf3f;color:#161b52}
@media(min-width:900px) and (min-aspect-ratio:1/1){#reel.an.fertig{display:grid;grid-template:auto 1fr auto/auto minmax(0,1fr);column-gap:28px;max-width:none}#reel.fertig video{grid-row:1/4;height:calc(100vh - 40px)}#reel.fertig #reelwort{text-align:left}}`;
document.head.appendChild(stil);
const wand = document.createElement('div');
wand.id = 'reel';
wand.innerHTML = '<video id="reelvideo" controls playsinline loop></video><p id="reelwort" role="status"></p><div id="reelbahn"><i></i></div><textarea id="reeltext" readonly aria-label="Text zum Reel"></textarea><div class="reihe"><button id="reelsichern">Video sichern</button><button id="reelkopie">Text kopieren</button><button id="reelhalt">Abbrechen</button></div>';
document.body.appendChild(wand);
const $ = i => document.getElementById(i);
for (const t of ['keydown', 'keyup', 'keypress', 'touchstart', 'touchmove', 'touchend', 'pointerdown', 'mousedown', 'wheel']) wand.addEventListener(t, e => e.stopPropagation(), { passive: true });
const stand = (t, a) => { $('reelwort').textContent = t; $('reelbahn').firstChild.style.width = Math.min(100, a * 100) + '%'; };
r.stand = stand;
r.oeffne = titel => {
  r.offen = true; r.abbruch = false; r.fehler = '';
  wand.className = 'an'; $('reelhalt').textContent = 'Abbrechen';
  stand(titel, 0);
};
const zeige = (text, sekunden) => {
  wand.className = 'an fertig';
  if (url) URL.revokeObjectURL(url);
  url = URL.createObjectURL(video);
  $('reelvideo').src = url;
  $('reelwort').textContent = `Fertig: ${sekunden} Sekunden, ${(video.size / 1048576).toFixed(1).replace('.', ',')} MB, 1080 x 1920`;
  $('reeltext').value = text;
  $('reelsichern').textContent = 'Video sichern'; $('reelkopie').textContent = 'Text kopieren'; $('reelhalt').textContent = 'Schließen';
  r.gesichert = false;
};
$('reelsichern').onclick = async () => {
  const k = $('reelsichern');
  if (lade) {
    try { await lade.save({ filename: fertigName, data: video }); k.textContent = 'Gesichert'; r.gesichert = true; }
    catch (e) {
      const c = e && e.code;
      k.textContent = c === 'declined' ? 'Video sichern' : 'Noch einmal versuchen';
      if (c === 'host_unavailable' || c === 'unavailable' || c === 'not_granted') $('reelwort').textContent = 'Diese App kann keine Dateien sichern. Öffne das Programm im Browser oder am Computer.';
      else if (c && c !== 'declined') $('reelwort').textContent = 'Das hat nicht geklappt (' + c + ').';
    }
    return;
  }
  // Ohne Claude drumherum, etwa auf der eigenen Webseite
  const a = document.createElement('a');
  a.href = url; a.download = fertigName; document.body.appendChild(a); a.click(); a.remove();
  k.textContent = 'Gesichert';
};
$('reelkopie').onclick = async () => {
  const t = $('reeltext'); t.focus(); t.select();
  try { await navigator.clipboard.writeText(t.value); $('reelkopie').textContent = 'Kopiert'; }
  catch (e) { $('reelkopie').textContent = document.execCommand('copy') ? 'Kopiert' : 'Text halten und kopieren'; }
};
$('reelhalt').onclick = () => {
  if ($('reelhalt').textContent === 'Abbrechen') { r.abbruch = true; weg(); r.groesse(false); }
  $('reelvideo').pause(); $('reelvideo').removeAttribute('src');
  wand.className = ''; r.offen = false; video = null;
  passe();
  $('canvas').focus();
};

// Dateien aus dem Programm sichern, etwa die Tabelle. Gibt false, wenn es hier nicht geht.
window.growSichere = (name, inhalt) => {
  if (!lade) return false;
  lade.save({ filename: name, data: '\ufeff' + inhalt }).catch(() => {});
  return true;
};
}
