// Lampião: arte compartilhada pelos dois protótipos, desenhada em canvas.
// Traço escuro grosso, paleta terrosa apagada e uma única cor quente: a luz.
const P = {
  ink: '#1a1418', night: '#221e29', night2: '#2c2835', slate: '#3d3f4c', slate2: '#575a68',
  mist: '#8d8f93', fog: '#b9b6ad', cream: '#efe3cf', paper: '#e6dac2', skin: '#f3e4d0',
  wine: '#6e2a35', wine2: '#8c3a45', moss: '#4f5a38', moss2: '#77814f', rose: '#c07a7d',
  fur: '#b0503a', fur2: '#d4774f', plum: '#2e2433', brown: '#6b4c37', tan: '#c9a47c',
  amber: '#ffc46b', amber2: '#ff9e45', water: '#262c38', water2: '#384152'
};
const TAU = Math.PI * 2;

function ell(c, x, y, rx, ry, rot = 0) { c.beginPath(); c.ellipse(x, y, rx, ry, rot, 0, TAU); }
function ink(c, fill, lw = 2.6) {
  c.lineJoin = 'round'; c.lineCap = 'round';
  if (fill) { c.fillStyle = fill; c.fill(); }
  c.lineWidth = lw; c.strokeStyle = P.ink; c.stroke();
}
function rrect(c, x, y, w, h, r) {
  c.beginPath(); c.moveTo(x + r, y); c.arcTo(x + w, y, x + w, y + h, r); c.arcTo(x + w, y + h, x, y + h, r);
  c.arcTo(x, y + h, x, y, r); c.arcTo(x, y, x + w, y, r); c.closePath();
}

// Olhos grandes com olheira: a assinatura do estilo.
function eyes(c, pts, blink, r = 3.4, iris = P.ink) {
  for (const [x, y] of pts) {
    c.strokeStyle = 'rgba(120,60,80,.45)'; c.lineWidth = 1.6;
    c.beginPath(); c.arc(x, y + 2.2, r + 1.6, 0.15 * Math.PI, 0.85 * Math.PI); c.stroke();
    if (blink) { c.strokeStyle = P.ink; c.lineWidth = 2; c.beginPath(); c.moveTo(x - r, y + 1); c.quadraticCurveTo(x, y + 3, x + r, y + 1); c.stroke(); continue; }
    ell(c, x, y, r, r * 1.35); c.fillStyle = iris; c.fill();
    ell(c, x - r * 0.35, y - r * 0.5, r * 0.38, r * 0.45); c.fillStyle = '#fff'; c.fill();
    ell(c, x + r * 0.4, y + r * 0.55, r * 0.18, r * 0.18); c.fill();
  }
}
function blush(c, x, y) { ell(c, x, y, 3.2, 1.8); c.fillStyle = 'rgba(214,110,120,.45)'; c.fill(); }

// Heroína: menina-mariposa de capa vinho com lampião numa vara.
// Devolve a posição do lampião no mundo, para a luz.
function drawMoth(c, x, y, o = {}) {
  const f = o.face || 1, s = o.s || 1, t = o.t || 0, ph = o.walk || 0, air = o.air, blink = o.blink;
  const bob = air ? 0 : Math.abs(Math.sin(ph)) * -1.6;
  c.save(); c.translate(x, y); c.scale(f * s, s); c.translate(0, bob);
  // asas
  const flap = air ? Math.sin(t * 22) * 0.35 : Math.sin(t * 2) * 0.06;
  for (const [ang, sc] of [[-0.5 - flap, 1], [-1.1 - flap * 0.6, 0.75]]) {
    c.save(); c.translate(-7, -32); c.rotate(ang); c.scale(sc, sc);
    ell(c, -13, 0, 15, 10); ink(c, P.tan);
    ell(c, -14, 0, 5.5, 4.5); ink(c, P.wine, 1.6);
    ell(c, -14, 0, 2, 1.8); c.fillStyle = P.cream; c.fill();
    c.restore();
  }
  // pernas
  const lg = air ? 0.5 : Math.sin(ph) * 0.7;
  for (const k of [-1, 1]) {
    c.save(); c.translate(k * 3, -10); c.rotate(k * lg * (air ? -1 : 1));
    c.beginPath(); c.moveTo(0, 0); c.lineTo(0, 9); ink(c, null, 5.2); c.strokeStyle = P.plum; c.lineWidth = 2.6; c.stroke();
    ell(c, 1.5, 10, 4, 2.6); ink(c, P.brown, 2);
    c.restore();
  }
  // capa
  c.beginPath(); c.moveTo(-6, -32); c.quadraticCurveTo(-14, -16, -12, -9); c.quadraticCurveTo(0, -6, 12, -9);
  c.quadraticCurveTo(13, -18, 7, -32); c.closePath(); ink(c, P.wine);
  c.beginPath(); c.moveTo(0, -30); c.quadraticCurveTo(1, -18, -1, -8); c.strokeStyle = 'rgba(26,20,24,.35)'; c.lineWidth = 1.4; c.stroke();
  // gola de pelo
  c.beginPath();
  for (let i = 0; i <= 6; i++) { const a = Math.PI + (i / 6) * Math.PI; const xx = Math.cos(a) * 10, yy = -31 - Math.sin(a) * -4; i ? c.quadraticCurveTo(xx - 1, yy + 4, xx, yy) : c.moveTo(xx, yy); }
  c.quadraticCurveTo(0, -24, -10, -31); ink(c, P.cream, 2.2);
  // braço e vara do lampião
  const sw = Math.sin(t * 3 + ph) * 1.5;
  c.beginPath(); c.moveTo(4, -24); c.lineTo(17, -40 + sw * 0.3); ink(c, null, 2.4); c.strokeStyle = P.brown; c.lineWidth = 1.4; c.stroke();
  ell(c, 6, -22, 3, 3); ink(c, P.skin, 2);
  // cabeça
  ell(c, 0, -45, 14.5, 13.5); ink(c, P.skin);
  // cabelo
  c.beginPath(); c.moveTo(-15, -42); c.quadraticCurveTo(-17, -62, 1, -60); c.quadraticCurveTo(16, -60, 15, -46);
  c.quadraticCurveTo(10, -53, 4, -51); c.quadraticCurveTo(2, -47, -3, -52); c.quadraticCurveTo(-7, -48, -9, -51);
  c.quadraticCurveTo(-11, -44, -9, -36); c.quadraticCurveTo(-15, -36, -15, -42); ink(c, P.plum);
  // antenas plumosas
  for (const [bx, ex, ey] of [[-3, -17, -71], [4, 15, -73]]) {
    const sway = Math.sin(t * 2.5 + bx) * 1.2, tx = ex + sway, ty = ey;
    const a = Math.atan2(ty + 58, tx - bx), nx = -Math.sin(a), ny = Math.cos(a);
    c.beginPath(); c.moveTo(bx, -58); c.quadraticCurveTo(bx, ty + 2, tx, ty); ink(c, null, 1.8);
    c.beginPath();
    for (let k = 0.45; k <= 1.01; k += 0.11) {
      const px = bx + (tx - bx) * k, py = -58 + (ty + 58) * k, l = 3.2 * Math.sin(k * Math.PI * 0.95);
      c.moveTo(px - nx * l, py - ny * l); c.lineTo(px + nx * l, py + ny * l);
    }
    c.lineWidth = 1.3; c.stroke();
  }
  eyes(c, [[3, -44], [10.5, -44]], blink);
  blush(c, 1, -38); blush(c, 12, -38);
  c.beginPath(); c.moveTo(6, -37.5); c.quadraticCurveTo(7.3, -36.4, 8.4, -37.6); c.strokeStyle = P.ink; c.lineWidth = 1.4; c.stroke();
  c.restore();
  // lampião
  const lx = x + f * 17 * s, ly = y + (bob - 37 + sw * 0.3) * s;
  drawLantern(c, lx, ly, s, o.lit ?? 1, t);
  return { x: lx, y: ly + 5 * s };
}

function drawLantern(c, x, y, s, lit, t) {
  c.save(); c.translate(x, y); c.scale(s, s);
  c.rotate(Math.sin(t * 2.2) * 0.12);
  c.beginPath(); c.moveTo(0, 0); c.lineTo(0, 3); ink(c, null, 1.6);
  rrect(c, -4.5, 3, 9, 11, 2.5); ink(c, lit > 0 ? (lit > 0.4 ? P.amber : '#d59a52') : P.slate2, 2);
  if (lit > 0) { ell(c, 0, 9, 2, 3); c.fillStyle = '#fff6dc'; c.fill(); }
  c.beginPath(); c.moveTo(-5.5, 3); c.lineTo(5.5, 3); c.moveTo(-5.5, 14); c.lineTo(5.5, 14); ink(c, null, 2.2);
  c.restore();
}

// Caracol bibliotecária: concha em espiral com livros empilhados.
function drawSnail(c, x, y, o = {}) {
  const s = o.s || 1, t = o.t || 0, f = o.face || 1;
  c.save(); c.translate(x, y); c.scale(f * s, s);
  c.beginPath(); c.moveTo(-26, 0); c.quadraticCurveTo(-28, -8, -14, -9); c.lineTo(14, -9); c.quadraticCurveTo(22, -9, 22, 0); c.closePath(); ink(c, '#cdb9a0');
  ell(c, -8, -24, 19, 19); ink(c, P.tan);
  c.beginPath(); for (let a = 0; a < 14; a += 0.2) { const r = 17 - a * 1.15; c.lineTo(-8 + Math.cos(a) * r, -24 + Math.sin(a) * r); }
  c.strokeStyle = P.brown; c.lineWidth = 2; c.stroke();
  const books = [[P.wine, 16], [P.moss2, 14], [P.slate2, 17]];
  books.forEach(([col, w], i) => { rrect(c, -8 - w / 2 + (i % 2) * 2, -48 - i * 6, w, 6, 1.5); ink(c, col, 2); });
  // corpo e rosto
  c.beginPath(); c.moveTo(8, -8); c.quadraticCurveTo(8, -26, 14, -30); c.lineTo(22, -30); c.quadraticCurveTo(26, -20, 22, -8); c.closePath(); ink(c, P.moss);
  ell(c, 18, -38, 11, 10.5); ink(c, '#e9dccb');
  c.beginPath(); c.moveTo(8, -40); c.quadraticCurveTo(10, -52, 20, -50); c.quadraticCurveTo(30, -48, 28, -38); c.quadraticCurveTo(22, -44, 16, -43); c.quadraticCurveTo(11, -42, 8, -40); ink(c, P.moss2);
  for (const k of [0, 1]) { const ax = 14 + k * 8; c.beginPath(); c.moveTo(ax, -48); c.quadraticCurveTo(ax + 1, -56 - k, ax + 3 + Math.sin(t * 2 + k) * 1.5, -60); ink(c, null, 2); ell(c, ax + 3 + Math.sin(t * 2 + k) * 1.5, -60, 2.2, 2.2); ink(c, '#e9dccb', 1.6); }
  eyes(c, [[15, -37], [22, -37]], o.blink, 2.6);
  c.strokeStyle = P.ink; c.lineWidth = 1.4; ell(c, 15, -37, 4.4, 4.4); c.stroke(); ell(c, 22, -37, 4.4, 4.4); c.stroke();
  c.beginPath(); c.moveTo(19.4, -37.5); c.lineTo(17.6, -37.5); c.stroke();
  blush(c, 13, -32); blush(c, 24, -32);
  c.restore();
}

// Panda-vermelho boticária: orelhas, rabo listrado, avental verde, pilão.
function drawPanda(c, x, y, o = {}) {
  const s = o.s || 1, t = o.t || 0, f = o.face || 1;
  c.save(); c.translate(x, y); c.scale(f * s, s);
  c.save(); c.translate(-8, -10); c.rotate(-0.6 + Math.sin(t * 1.6) * 0.15);
  ell(c, -14, 0, 16, 7); ink(c, P.fur);
  for (const k of [-20, -12, -4]) { c.beginPath(); c.moveTo(k, -6); c.quadraticCurveTo(k - 2, 0, k, 6); c.strokeStyle = '#5c2a20'; c.lineWidth = 3; c.stroke(); }
  c.restore();
  for (const k of [-1, 1]) { rrect(c, k * 4 - 2.5, -11, 5, 11, 2); ink(c, P.plum, 2); }
  c.beginPath(); c.moveTo(-10, -34); c.quadraticCurveTo(-14, -14, -11, -9); c.lineTo(11, -9); c.quadraticCurveTo(14, -14, 10, -34); c.closePath(); ink(c, P.cream);
  c.beginPath(); c.moveTo(-7, -30); c.lineTo(7, -30); c.lineTo(9, -10); c.lineTo(-9, -10); c.closePath(); ink(c, P.moss, 2.2);
  ell(c, 8, -22, 7, 4); ink(c, P.slate2, 2); ell(c, 8, -24, 5, 2); c.fillStyle = P.wine; c.fill();
  ell(c, 0, -46, 14, 13); ink(c, P.skin);
  for (const k of [-1, 1]) { c.beginPath(); c.moveTo(k * 6, -56); c.lineTo(k * 14, -66); c.lineTo(k * 15, -52); c.closePath(); ink(c, P.fur); c.beginPath(); c.moveTo(k * 8.5, -56); c.lineTo(k * 13, -62); c.lineTo(k * 13, -55); c.fillStyle = P.cream; c.fill(); }
  c.beginPath(); c.moveTo(-15, -40); c.quadraticCurveTo(-18, -62, 0, -60); c.quadraticCurveTo(17, -61, 15, -40); c.quadraticCurveTo(13, -50, 6, -52); c.quadraticCurveTo(0, -46, -6, -52); c.quadraticCurveTo(-12, -48, -15, -40); ink(c, P.fur2);
  c.beginPath(); c.moveTo(-14, -40); c.quadraticCurveTo(-19, -26, -12, -22); c.lineTo(-10, -36); c.closePath(); ink(c, P.fur2, 2);
  eyes(c, [[-5, -44], [5, -44]], o.blink, 3.2, '#3e5a2c');
  blush(c, -8, -38); blush(c, 8, -38);
  c.beginPath(); c.moveTo(-2, -37); c.quadraticCurveTo(0, -35, 2, -37); c.strokeStyle = P.ink; c.lineWidth = 1.4; c.stroke();
  c.restore();
}

// Morcego relojoeira: orelhonas, asas fechadas como capa, relógio de bolso.
function drawBat(c, x, y, o = {}) {
  const s = o.s || 1, t = o.t || 0, f = o.face || 1;
  c.save(); c.translate(x, y + Math.sin(t * 2) * 1.2 * s); c.scale(f * s, s);
  for (const k of [-1, 1]) { rrect(c, k * 3.5 - 2, -9, 4, 9, 2); ink(c, P.plum, 2); }
  c.beginPath(); c.moveTo(0, -34);
  c.quadraticCurveTo(-20, -30, -17, -6); c.lineTo(-11, -10); c.lineTo(-7, -5); c.lineTo(-2, -9); c.lineTo(2, -5); c.lineTo(7, -9); c.lineTo(11, -5); c.lineTo(17, -6);
  c.quadraticCurveTo(20, -30, 0, -34); ink(c, P.slate);
  c.beginPath(); c.moveTo(0, -24); c.lineTo(5, -17); c.strokeStyle = '#c8a24a'; c.lineWidth = 1.4; c.stroke();
  ell(c, 6, -15, 4, 4); ink(c, '#d8b45a', 1.8); c.beginPath(); c.moveTo(6, -15); c.lineTo(6, -17.5); c.moveTo(6, -15); c.lineTo(7.8, -15); c.lineWidth = 1; c.stroke();
  for (const k of [-1, 1]) { c.save(); c.translate(k * 7, -52); c.rotate(k * (0.35 + Math.sin(t * 3) * 0.05)); c.beginPath(); c.moveTo(-6, 6); c.quadraticCurveTo(-7, -14, 0, -20); c.quadraticCurveTo(7, -14, 6, 6); c.closePath(); ink(c, P.slate2); c.beginPath(); c.moveTo(-2.5, 3); c.quadraticCurveTo(-3, -9, 0, -13); c.quadraticCurveTo(3, -9, 2.5, 3); c.fillStyle = P.rose; c.fill(); c.restore(); }
  ell(c, 0, -44, 13.5, 12.5); ink(c, '#d9d2cf');
  c.beginPath(); c.moveTo(-14, -42); c.quadraticCurveTo(-14, -58, 0, -57); c.quadraticCurveTo(14, -58, 14, -42); c.quadraticCurveTo(8, -50, 3, -46); c.quadraticCurveTo(-3, -51, -7, -46); c.quadraticCurveTo(-11, -48, -14, -42); ink(c, P.night2);
  eyes(c, [[-5, -42], [5, -42]], o.blink, 3.4, P.wine2);
  c.beginPath(); c.moveTo(-3, -36); c.quadraticCurveTo(0, -34, 3, -36); c.strokeStyle = P.ink; c.lineWidth = 1.4; c.stroke();
  c.beginPath(); c.moveTo(1.6, -35.4); c.lineTo(2.2, -33); c.lineTo(2.8, -35.6); c.fillStyle = '#fff'; c.fill();
  blush(c, -9, -37); blush(c, 9, -37);
  c.restore();
}

// Sombra: bolha de tinta com olhos, ondula embaixo. a = opacidade (some na luz).
function drawShade(c, x, y, o = {}) {
  const s = o.s || 1, t = o.t || 0, a = o.a ?? 1, f = o.face || 1;
  c.save(); c.globalAlpha = a; c.translate(x, y); c.scale(s, s);
  c.beginPath(); c.moveTo(-16, 0);
  for (let i = 0; i <= 8; i++) c.lineTo(-16 + i * 4, -2 + Math.sin(t * 6 + i * 1.3) * 3 * (i % 2 ? 1 : -0.4));
  c.quadraticCurveTo(18, -26, 4, -38 + Math.sin(t * 3) * 2); c.quadraticCurveTo(-14, -42, -18, -22); c.quadraticCurveTo(-19, -8, -16, 0);
  c.fillStyle = '#120f16'; c.fill(); c.strokeStyle = '#000'; c.lineWidth = 2; c.stroke();
  for (const ex of [-5, 5]) { ell(c, ex * f + f * 2, -24, 3.4, 4.6); c.fillStyle = '#f2ece0'; c.fill(); ell(c, ex * f + f * 3.2, -23, 1.5, 2); c.fillStyle = '#120f16'; c.fill(); }
  c.restore();
}

// Poste de luz: apagado ou aceso.
function drawLamppost(c, x, y, lit, t, s = 1) {
  c.save(); c.translate(x, y); c.scale(s, s);
  c.beginPath(); c.moveTo(-6, 0); c.lineTo(6, 0); c.lineTo(3, -8); c.lineTo(-3, -8); c.closePath(); ink(c, P.slate, 2.2);
  rrect(c, -2, -86, 4, 80, 1.5); ink(c, P.slate, 2.2);
  c.beginPath(); c.moveTo(0, -84); c.quadraticCurveTo(12, -96, 14, -84); ink(c, null, 2.4);
  c.beginPath(); c.moveTo(7, -84); c.lineTo(21, -84); c.lineTo(17, -70); c.lineTo(11, -70); c.closePath();
  ink(c, lit ? P.amber : P.slate2, 2.2);
  if (lit) { ell(c, 14, -77, 2.5, 3.5 + Math.sin(t * 9) * 0.5); c.fillStyle = '#fff6dc'; c.fill(); }
  c.restore();
}

// Gota de cera (recarga do lampião).
function drawWax(c, x, y, t) {
  const b = Math.sin(t * 3 + x) * 3;
  c.save(); c.translate(x, y + b);
  c.beginPath(); c.moveTo(0, -9); c.quadraticCurveTo(7, 0, 0, 5); c.quadraticCurveTo(-7, 0, 0, -9); ink(c, '#f4d99b', 2);
  ell(c, -1.5, -1, 1.3, 2); c.fillStyle = '#fff'; c.fill();
  c.restore();
}

// Chuva em espaço de tela.
function makeRain(n, w, h) {
  return Array.from({ length: n }, () => ({ x: Math.random() * w, y: Math.random() * h, v: 520 + Math.random() * 280, l: 8 + Math.random() * 10 }));
}
function drawRain(c, drops, dt, w, h, wind = -60) {
  c.strokeStyle = 'rgba(200,205,220,.28)'; c.lineWidth = 1.2; c.beginPath();
  for (const d of drops) {
    d.y += d.v * dt; d.x += wind * dt;
    if (d.y > h) { d.y = -20; d.x = Math.random() * (w + 80); }
    if (d.x < -20) d.x += w + 40;
    c.moveTo(d.x, d.y); c.lineTo(d.x + wind * 0.02, d.y + d.l);
  }
  c.stroke();
}

// Escuridão com recortes de luz e um brilho quente por cima.
function makeDark(w, h, R = 1) {
  const cv = document.createElement('canvas'); cv.width = w * R; cv.height = h * R;
  const dc = cv.getContext('2d');
  return {
    draw(c, lights, darkness) {
      dc.setTransform(R, 0, 0, R, 0, 0);
      dc.globalCompositeOperation = 'source-over';
      dc.clearRect(0, 0, w, h);
      dc.fillStyle = `rgba(10,16,38,${darkness})`; dc.fillRect(0, 0, w, h); // noite azulada: contrasta com a luz âmbar
      dc.globalCompositeOperation = 'destination-out';
      for (const L of lights) {
        if (L.r <= 1) continue;
        const g = dc.createRadialGradient(L.x, L.y, L.r * 0.15, L.x, L.y, L.r);
        g.addColorStop(0, `rgba(0,0,0,${L.i ?? 1})`); g.addColorStop(0.55, `rgba(0,0,0,${(L.i ?? 1) * 0.7})`); g.addColorStop(1, 'rgba(0,0,0,0)');
        dc.fillStyle = g; dc.beginPath(); dc.arc(L.x, L.y, L.r, 0, TAU); dc.fill();
      }
      c.drawImage(cv, 0, 0, w, h);
      c.save(); c.globalCompositeOperation = 'lighter';
      for (const L of lights) {
        if (L.r <= 1) continue;
        const g = c.createRadialGradient(L.x, L.y, 0, L.x, L.y, L.r * 0.7);
        g.addColorStop(0, `rgba(255,170,80,${0.22 * (L.i ?? 1)})`); g.addColorStop(1, 'rgba(255,140,60,0)');
        c.fillStyle = g; c.beginPath(); c.arc(L.x, L.y, L.r * 0.7, 0, TAU); c.fill();
      }
      c.restore();
    }
  };
}

// Partículas simples (faíscas e fumaça de sombra).
function makeParticles() {
  const ps = [];
  return {
    add(x, y, n, col, sp = 120, life = 0.7, up = -40) {
      for (let i = 0; i < n; i++) { const a = Math.random() * TAU, v = Math.random() * sp; ps.push({ x, y, vx: Math.cos(a) * v, vy: Math.sin(a) * v + up, life, max: life, col, r: 1.5 + Math.random() * 2.5 }); }
    },
    step(dt) { for (let i = ps.length - 1; i >= 0; i--) { const p = ps[i]; p.x += p.vx * dt; p.y += p.vy * dt; p.vx *= 0.96; p.vy *= 0.96; if ((p.life -= dt) <= 0) ps.splice(i, 1); } },
    draw(c, ox = 0, oy = 0) { for (const p of ps) { c.globalAlpha = Math.max(0, p.life / p.max); c.fillStyle = p.col; c.beginPath(); c.arc(p.x - ox, p.y - oy, p.r, 0, TAU); c.fill(); } c.globalAlpha = 1; }
  };
}

// Caixa de fala no estilo papel e nanquim.
function drawSpeech(c, x, y, name, text, w = 300) {
  c.save();
  c.font = '17px Nunito, sans-serif';
  const words = text.split(' '), lines = []; let ln = '';
  for (const wd of words) { const tt = ln ? ln + ' ' + wd : wd; if (c.measureText(tt).width > w - 28) { lines.push(ln); ln = wd; } else ln = tt; }
  lines.push(ln);
  const h = 44 + lines.length * 21;
  const bx = Math.round(x - w / 2), by = Math.round(y - h);
  rrect(c, bx, by, w, h, 10); ink(c, P.paper, 3);
  c.fillStyle = P.wine; c.font = '22px "Caveat Brush", cursive'; c.fillText(name, bx + 14, by + 26);
  c.fillStyle = P.ink; c.font = '17px Nunito, sans-serif';
  lines.forEach((l, i) => c.fillText(l, bx + 14, by + 48 + i * 21));
  c.restore();
}

// Medidor de óleo do lampião no HUD.
function drawOil(c, x, y, oil, t) {
  drawLantern(c, x, y - 6, 2, oil > 0 ? 1 : 0, t * 0.3);
  rrect(c, x + 18, y + 2, 150, 14, 7); ink(c, P.night2, 2.4);
  if (oil > 0) { rrect(c, x + 20, y + 4, 146 * oil / 100, 10, 5); c.fillStyle = oil < 25 ? (Math.sin(t * 10) > 0 ? P.amber2 : P.wine2) : P.amber; c.fill(); }
}
