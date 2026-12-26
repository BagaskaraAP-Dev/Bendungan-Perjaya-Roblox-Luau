// Copyright (C) 2026 Bagaskara Amukti Palapa
// Menghitung medan map untuk browser. Rumusnya salinan dari src/ServerStorage/PerjayaBuilder/Shape.luau dan Layout.luau,
// jadi tanah dan sungainya sama dengan yang ada di Roblox.
// Pemakaian: node ekspor_medan.mjs data
// Keluaran:  data/medan.bin (selisih tinggi int16 lalu bahan uint8) dan data/air.bin (potongan air int16)
import { writeFileSync } from "node:fs";

const S = 1.6, OX = -165, OY = 36, GROUND = 12, HULU = 6, HILIR = -8, CANAL = 5;
const MIN = [-568, -760], MAX = [1032, 600], CELL = 4;
const at = ([e, s]) => [(e - OX) * S, (s - OY) * S];
const METRES = {
  JalanRaya: [[-515, -300], [-460, -262], [-415, -228], [-388, -190], [-376, -140], [-372, -90], [-374, -30], [-379, 40], [-384, 95], [-388, 140], [-404, 178], [-432, 206], [-480, 230], [-515, 246]],
  JalanBarat: [[-376, 28.8], [-340, 27.6], [-300, 26.3], [-272, 26.3]],
  JalanTimur: [[-57, 26.3], [-20, 26.3], [6, 25], [26, 14], [37, -6], [40, -40], [43, -95], [52, -125], [62, -150], [65, -200], [66, -250], [76, -285], [100, -314], [140, -326], [220, -334], [330, -345], [480, -360]],
  JalanKompleks: [[-44, 30], [-43, 70], [-41, 118], [-22, 136], [4, 152], [20, 176], [23, 220], [27, 300], [60, 318], [105, 332], [160, 372]],
  JalanBakSelatan: [[26, 14], [60, 8], [120, 10], [200, 14], [300, 20]],
  JalanBakUtara: [[62, -156], [120, -156], [200, -156], [318, -156], [334, -120], [400, -84], [470, -40]],
  Kebun: [[300, 20], [336, 80], [326, 120], [300, 134], [180, 140], [100, 134], [-10, 128]],
};
const ROAD = Object.fromEntries(Object.entries(METRES).map(([k, v]) => [k, v.map(at)]));
const RIVER = [[640, -236, 132], [540, -150, 134], [440, -86, 140], [330, -40, 150], [220, -8, 162], [130, 2, 172], [40, 0, 174], [0, 0, 174], [-120, 0, 174], [-240, 0, 172], [-360, -4, 168], [-500, -22, 164], [-640, -46, 160], [-800, -84, 158]];
const INTAKE = { X: 184, First: 46, Pitch: 17 };
const B = { First: 395, Pitch: 80, Count: 5, Half: 34, Neck: 6, South: -34, WideSouth: -78, WideNorth: -214, North: -254, Turn: -470 };
const MAIN = { Half: 17, Points: [[452, -548], [560, -552], [720, -566], [880, -582], [1040, -598]] };
const FLUSH = [[352, -176], [300, -262], [220, -262], [150, -262]];
const basinX = (i) => B.First + (i - 1) * B.Pitch;

function feed(i) {
  const x = basinX(i), z = INTAKE.First + (i - 1) * INTAKE.Pitch, r = z - B.South;
  const p = [[INTAKE.X - 14, z], [x - r, z]];
  for (let s = 1; s <= 8; s++) { const a = s / 8 * Math.PI / 2; p.push([x - r + Math.sin(a) * r, z - r + Math.cos(a) * r]); }
  return p;
}
function outlet(i) {
  const x = basinX(i), p = [[x, B.North], [x, B.Turn]];
  for (let s = 1; s <= 6; s++) { const a = s / 6 * Math.PI / 2; p.push([x + 62 - Math.cos(a) * 62, B.Turn - Math.sin(a) * 84]); }
  return p;
}
function basinHalf(z) {
  if (z > B.South || z < B.North) return B.Neck;
  if (z > B.WideSouth) return B.Neck + (B.Half - B.Neck) * (B.South - z) / (B.South - B.WideSouth);
  if (z < B.WideNorth) return B.Neck + (B.Half - B.Neck) * (z - B.North) / (B.WideNorth - B.North);
  return B.Half;
}
function river(z) {
  for (let i = 0; i < RIVER.length - 1; i++) {
    const a = RIVER[i], b = RIVER[i + 1];
    if (z <= a[0] && z >= b[0]) { let t = (a[0] - z) / (a[0] - b[0]); t = t * t * (3 - 2 * t); return [a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t]; }
  }
  const e = z > RIVER[0][0] ? RIVER[0] : RIVER.at(-1);
  return [e[1], e[2]];
}

// math.noise milik Luau: Perlin 3D dengan tabel permutasi asli
const P = [151, 160, 137, 91, 90, 15, 131, 13, 201, 95, 96, 53, 194, 233, 7, 225, 140, 36, 103, 30, 69, 142, 8, 99, 37, 240, 21, 10, 23, 190, 6, 148, 247, 120, 234, 75, 0, 26, 197, 62, 94, 252, 219, 203, 117, 35, 11, 32, 57, 177, 33, 88, 237, 149, 56, 87, 174, 20, 125, 136, 171, 168, 68, 175, 74, 165, 71, 134, 139, 48, 27, 166, 77, 146, 158, 231, 83, 111, 229, 122, 60, 211, 133, 230, 220, 105, 92, 41, 55, 46, 245, 40, 244, 102, 143, 54, 65, 25, 63, 161, 1, 216, 80, 73, 209, 76, 132, 187, 208, 89, 18, 169, 200, 196, 135, 130, 116, 188, 159, 86, 164, 100, 109, 198, 173, 186, 3, 64, 52, 217, 226, 250, 124, 123, 5, 202, 38, 147, 118, 126, 255, 82, 85, 212, 207, 206, 59, 227, 47, 16, 58, 17, 182, 189, 28, 42, 223, 183, 170, 213, 119, 248, 152, 2, 44, 154, 163, 70, 221, 153, 101, 155, 167, 43, 172, 9, 129, 22, 39, 253, 19, 98, 108, 110, 79, 113, 224, 232, 178, 185, 112, 104, 218, 246, 97, 228, 251, 34, 242, 193, 238, 210, 144, 12, 191, 179, 162, 241, 81, 51, 145, 235, 249, 14, 239, 107, 49, 192, 214, 31, 181, 199, 106, 157, 184, 84, 204, 176, 115, 121, 50, 45, 127, 4, 150, 254, 138, 236, 205, 93, 222, 114, 67, 29, 24, 72, 243, 141, 128, 195, 78, 66, 215, 61, 156, 180, 151];
const GR = [[1, 1, 0], [-1, 1, 0], [1, -1, 0], [-1, -1, 0], [1, 0, 1], [-1, 0, 1], [1, 0, -1], [-1, 0, -1], [0, 1, 1], [0, -1, 1], [0, 1, -1], [0, -1, -1], [1, 1, 0], [0, -1, 1], [-1, 1, 0], [0, -1, -1]];
const fade = (t) => t * t * t * (t * (t * 6 - 15) + 10), lerp = (t, a, b) => a + t * (b - a);
const grad = (h, x, y, z) => { const g = GR[h & 15]; return g[0] * x + g[1] * y + g[2] * z; };
function noise(x, y, z) {
  const X = Math.floor(x), Y = Math.floor(y), Z = Math.floor(z), xi = X & 255, yi = Y & 255, zi = Z & 255;
  const xf = x - X, yf = y - Y, zf = z - Z, u = fade(xf), v = fade(yf), w = fade(zf);
  const a = (P[xi] + yi) & 255, aa = (P[a] + zi) & 255, ab = (P[a + 1] + zi) & 255;
  const b = (P[xi + 1] + yi) & 255, ba = (P[b] + zi) & 255, bb = (P[b + 1] + zi) & 255;
  const la = lerp(v, lerp(u, grad(P[aa], xf, yf, zf), grad(P[ba], xf - 1, yf, zf)), lerp(u, grad(P[ab], xf, yf - 1, zf), grad(P[bb], xf - 1, yf - 1, zf)));
  const lb = lerp(v, lerp(u, grad(P[aa + 1], xf, yf, zf - 1), grad(P[ba + 1], xf - 1, yf, zf - 1)), lerp(u, grad(P[ab + 1], xf, yf - 1, zf - 1), grad(P[bb + 1], xf - 1, yf - 1, zf - 1)));
  return Math.min(1, Math.max(-1, lerp(w, la, lb)));
}

const smooth = (t) => { t = Math.min(1, Math.max(0, t)); return t * t * (3 - 2 * t); };
function track(points, reach) {
  let x0 = 1e9, x1 = -1e9, z0 = 1e9, z1 = -1e9; const seg = [];
  points.forEach((p, i) => {
    x0 = Math.min(x0, p[0] - reach); x1 = Math.max(x1, p[0] + reach); z0 = Math.min(z0, p[1] - reach); z1 = Math.max(z1, p[1] + reach);
    const n = points[i + 1];
    if (n) { const dx = n[0] - p[0], dz = n[1] - p[1]; seg.push([p[0], p[1], dx, dz, 1 / Math.max(dx * dx + dz * dz, 1e-6)]); }
  });
  return (x, z) => {
    if (x < x0 || x > x1 || z < z0 || z > z1) return Infinity;
    let best = Infinity;
    for (const s of seg) {
      const px = x - s[0], pz = z - s[1], t = Math.min(1, Math.max(0, (px * s[2] + pz * s[3]) * s[4])), ox = px - s[2] * t, oz = pz - s[3] * t;
      best = Math.min(best, ox * ox + oz * oz);
    }
    return Math.sqrt(best);
  };
}
const roads = Object.values(ROAD).map((r) => track(r, 90)), mainRoad = track(ROAD.JalanRaya, 90), trail = track(ROAD.Kebun, 20);
const feeds = [], outlets = [];
for (let i = 1; i <= B.Count; i++) { feeds.push(track(feed(i), 20)); outlets.push(track(outlet(i), 24)); }
const canal = track(MAIN.Points, 60), flush = track(FLUSH, 24), BED = -2;
const FLAT = [[-300, -90, -170, 204], [184, -214, 330, -28], [350, -430, 740, -30]];
const level = (x, z) => Math.min(...FLAT.map((r) => Math.max(r[0] - x, x - r[2], 0) + Math.max(r[1] - z, z - r[3], 0)));
const trench = (h, d, half, bank, bed) => d >= half + bank ? h : Math.min(h, bed + (h - bed) * smooth((d - half) / bank));
const MAT = { Grass: 0, LeafyGrass: 1, Ground: 2, Mud: 3, Concrete: 4, Rock: 5 };

function column(x, z) {
  let height = GROUND, material = "Grass", water = null, wet = null;
  const road = Math.min(...roads.map((d) => d(x, z)));
  const [center, half] = river(z), shore = Math.abs(x - center) - half;
  const edge = Math.min(x - MIN[0], MAX[0] - x, z - MIN[1], MAX[1] - z);
  const clear = smooth((road - 14) / 60) * smooth((shore - 20) / 70) * smooth((canal(x, z) - 40) / 50);
  height += smooth((150 - edge) / 150) * (13 + 9 * noise(x / 90, z / 90, 3.7)) * clear;
  height -= (0.5 + 0.5 * noise(x / 34, z / 34, 8.1)) * 1.1 * smooth((road - 56) / 30) * smooth(level(x, z) / 24);
  const patch = noise(x / 26, z / 26, 1.3), bare = mainRoad(x, z);
  if (bare < 13) material = bare < 9 || patch > -0.1 ? "Ground" : "Grass";
  else if (bare < 80 && patch > 0.22) material = "Ground";
  else if (trail(x, z) < 4) material = "Ground";
  else if (patch > 0.42) material = "LeafyGrass";
  let lined = Infinity;
  for (let i = 0; i < B.Count; i++) {
    const a = feeds[i](x, z);
    if (a < 20) { height = trench(height, a, 4.6, 3, BED); lined = Math.min(lined, a - 4.6); if (a < 7) water = CANAL; if (a < 11) wet = CANAL; }
    const b = outlets[i](x, z);
    if (b < 24) { height = trench(height, b, 6, 5, BED); lined = Math.min(lined, b - 6); if (b < 10) water = CANAL; if (b < 14) wet = CANAL; }
    if (z <= B.South && z >= B.North) {
      const wide = basinHalf(z), c = Math.abs(x - basinX(i + 1));
      if (c < wide + 8) { height = trench(height, c, wide - 1, 5, BED); lined = Math.min(lined, c - wide); if (c < wide + 3) water = CANAL; if (c < wide + 7) wet = CANAL; }
    }
  }
  const d = canal(x, z);
  if (d < 60) { height = trench(height, d, MAIN.Half, 9, BED - 2); lined = Math.min(lined, d - MAIN.Half); if (d < MAIN.Half + 7) water = CANAL; if (d < MAIN.Half + 11) wet = CANAL; }
  if (lined < 10 && height < GROUND - 0.3) material = "Concrete";
  const f = flush(x, z);
  if (f < 14 && shore > 0) { height = trench(height, f, 4, 5, 3); if (f < 9) material = "Concrete"; }
  if (shore < 0) {
    let bed;
    if (z >= 6) bed = -4 - 5 * smooth((z - 6) / 50) + noise(x / 40, z / 40, 5.5);
    else if (z >= -20) bed = -6;
    else if (z >= -64) bed = -14;
    else {
      bed = -18 + 2.5 * noise(x / 30, z / 30, 6.6);
      const ridge = smooth(1 - Math.abs(z + 96) / 20);
      let bump = 0.55 + 0.45 * noise(x / 24, z / 17, 9.3);
      if (x > 40 && x < 120) bump += 0.35;
      bed += ridge * (8.4 + 5.2 * bump);
    }
    const bank = 3 + 33 * smooth((Math.abs(z) - 130) / 90);
    height = GROUND + (bed - GROUND) * smooth(-shore / bank);
    water = z >= 6 ? HULU : z < -20 ? HILIR : null;
    wet = water;
    material = height > (water ?? -30) + 0.5 ? "Ground" : "Mud";
    if (Math.abs(z) < 130 && ((z >= -64 && z < 40) || -shore < bank)) material = "Concrete";
    else if (z < -70 && z > -124) material = "Rock";
    else if (height > GROUND - 2) material = "Grass";
  }
  if (water !== null && height >= water) water = null;
  return [height, material, wet ?? water];
}

const nx = (MAX[0] - MIN[0]) / CELL, nz = (MAX[1] - MIN[1]) / CELL;
const heights = new Int16Array(nx * nz), mats = new Uint8Array(nx * nz), wets = new Int8Array(nx * nz).fill(-128);
for (let k = 0; k < nz; k++) for (let i = 0; i < nx; i++) {
  const [h, m, w] = column(MIN[0] + (i + 0.5) * CELL, MIN[1] + (k + 0.5) * CELL);
  heights[k * nx + i] = Math.round(h * 50); mats[k * nx + i] = MAT[m];
  if (w !== null) wets[k * nx + i] = w;
}
const delta = new Int16Array(nx * nz);
for (let k = 0; k < nz; k++) for (let i = 0; i < nx; i++) delta[k * nx + i] = heights[k * nx + i] - (i ? heights[k * nx + i - 1] : k ? heights[(k - 1) * nx] : 0);
const dir = process.argv[2];
writeFileSync(`${dir}/medan.bin`, Buffer.concat([Buffer.from(delta.buffer), Buffer.from(mats.buffer)]));

// Air: sel basah yang bersebelahan digabung jadi persegi panjang
const used = new Uint8Array(nx * nz), rects = [];
for (let k = 0; k < nz; k++) for (let i = 0; i < nx; i++) {
  const n = k * nx + i, w = wets[n];
  if (used[n] || w === -128) continue;
  let wide = 1; while (i + wide < nx && !used[n + wide] && wets[n + wide] === w) wide++;
  let deep = 1;
  outer: while (k + deep < nz) { for (let j = 0; j < wide; j++) { const q = (k + deep) * nx + i + j; if (used[q] || wets[q] !== w) break outer; } deep++; }
  for (let a = 0; a < deep; a++) for (let j = 0; j < wide; j++) used[(k + a) * nx + i + j] = 1;
  rects.push(MIN[0] + i * CELL, MIN[1] + k * CELL, wide * CELL, deep * CELL, w);
}
writeFileSync(`${dir}/air.bin`, Buffer.from(Int16Array.from(rects).buffer));
console.log({ nx, nz, air: rects.length / 5, tinggi: [heights.reduce((a, b) => Math.min(a, b)) / 50, heights.reduce((a, b) => Math.max(a, b)) / 50] });
