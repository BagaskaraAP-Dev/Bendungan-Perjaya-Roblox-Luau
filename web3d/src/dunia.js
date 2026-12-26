// Copyright (C) 2026 Bagaskara Amukti Palapa
// Menyusun dunia 3D dari dunia.gz: medan, air, bangunan, papan tulisan, lampu, dan langit.
import * as THREE from "three";

const MIN = [-568, -760], NX = 400, NZ = 340, CELL = 4;
const TANAH = [[96, 126, 62], [84, 116, 56], [148, 122, 90], [104, 84, 60], [150, 146, 136], [92, 90, 92]];

export async function muat(url, kabar) {
  const res = await fetch(url);
  if (!res.ok) throw new Error(`HTTP ${res.status}`);
  const total = Number(res.headers.get("content-length")) || 0;
  let got = 0;
  const hitung = new TransformStream({
    transform(chunk, c) { got += chunk.byteLength; if (total) kabar(Math.min(1, got / total)); c.enqueue(chunk); },
  });
  const stream = res.body.pipeThrough(hitung).pipeThrough(new DecompressionStream("gzip"));
  const buf = await new Response(stream).arrayBuffer();
  const n = new DataView(buf).getUint32(0, true);
  const meta = JSON.parse(new TextDecoder().decode(new Uint8Array(buf, 4, n)));
  let at = 4 + n;
  const [part, medan, air] = meta.bytes.map((b) => { const s = buf.slice(at, at + b); at += b; return s; });
  return { meta, part, medan, air };
}

function segitiga(faces) {
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(faces.flat(2), 3));
  g.computeVertexNormals();
  return g;
}

function bentuk(halus) {
  const a = [-0.5, -0.5, -0.5], b = [0.5, -0.5, -0.5], c = [0.5, -0.5, 0.5], d = [-0.5, -0.5, 0.5];
  const e = [-0.5, 0.5, 0.5], f = [0.5, 0.5, 0.5], p = [0.5, 0.5, -0.5];
  return {
    box: new THREE.BoxGeometry(1, 1, 1),
    // Baji Roblox: sisi tegaknya di +Z, sisi miringnya turun ke -Z
    wedge: segitiga([[a, b, c], [a, c, d], [d, c, f], [d, f, e], [a, e, f], [a, f, b], [a, d, e], [b, f, c]]),
    // Baji sudut Roblox: puncaknya di +X, -Z
    corner: segitiga([[a, b, c], [a, c, d], [a, p, b], [b, p, c], [d, c, p], [a, d, p]]),
    cylinder: new THREE.CylinderGeometry(0.5, 0.5, 1, halus ? 14 : 9).rotateZ(Math.PI / 2),
    ball: new THREE.IcosahedronGeometry(0.5, halus ? 2 : 1),
  };
}

export const NOISE = /* glsl */ `
float hash2(vec2 p){ p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise2(vec2 p){ vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash2(i), hash2(i + vec2(1, 0)), f.x), mix(hash2(i + vec2(0, 1)), hash2(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p){ float s = 0.0, a = 0.5; for (int i = 0; i < 4; i++) { s += a * noise2(p); p = p * 2.03 + 17.1; a *= 0.5; } return s; }
`;

function medan(buf) {
  const n = NX * NZ, delta = new Int16Array(buf, 0, n), bahan = new Uint8Array(buf, n * 2, n);
  const tinggi = new Float32Array(n);
  for (let k = 0; k < NZ; k++) {
    let v = k ? tinggi[(k - 1) * NX] * 50 : 0;
    for (let i = 0; i < NX; i++) { v = Math.round(v) + delta[k * NX + i]; tinggi[k * NX + i] = v / 50; }
  }
  const pos = new Float32Array(n * 3), col = new Float32Array(n * 3), c = new THREE.Color();
  for (let k = 0, o = 0; k < NZ; k++) for (let i = 0; i < NX; i++, o++) {
    pos[o * 3] = MIN[0] + (i + 0.5) * CELL; pos[o * 3 + 1] = tinggi[o]; pos[o * 3 + 2] = MIN[1] + (k + 0.5) * CELL;
    const t = TANAH[bahan[o]], w = 0.94 + 0.12 * Math.abs(Math.sin(i * 12.9898 + k * 78.233) * 43758.5453 % 1);
    c.setRGB(t[0] / 255 * w, t[1] / 255 * w, t[2] / 255 * w, THREE.SRGBColorSpace);
    col[o * 3] = c.r; col[o * 3 + 1] = c.g; col[o * 3 + 2] = c.b;
  }
  const idx = new Uint32Array((NX - 1) * (NZ - 1) * 6);
  for (let k = 0, q = 0; k < NZ - 1; k++) for (let i = 0; i < NX - 1; i++) {
    const a = k * NX + i, b = a + 1, d = a + NX, e = d + 1;
    idx[q++] = a; idx[q++] = d; idx[q++] = b; idx[q++] = b; idx[q++] = d; idx[q++] = e;
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.BufferAttribute(pos, 3));
  g.setAttribute("color", new THREE.BufferAttribute(col, 3));
  g.setIndex(new THREE.BufferAttribute(idx, 1));
  g.computeVertexNormals();
  const mesh = new THREE.Mesh(g, new THREE.MeshLambertMaterial({ vertexColors: true }));
  mesh.receiveShadow = true;
  const di = (x, z) => {
    const i = Math.min(NX - 1, Math.max(0, Math.floor((x - MIN[0]) / CELL))), k = Math.min(NZ - 1, Math.max(0, Math.floor((z - MIN[1]) / CELL)));
    return tinggi[k * NX + i];
  };
  return { mesh, di };
}

function air(buf, u) {
  const r = new Int16Array(buf), pos = [], idx = [];
  for (let o = 0; o < r.length; o += 5) {
    const [x, z, w, d, y] = r.subarray(o, o + 5), n = pos.length / 3;
    pos.push(x, y, z, x + w, y, z, x, y, z + d, x + w, y, z + d);
    idx.push(n, n + 2, n + 1, n + 1, n + 2, n + 3);
  }
  const g = new THREE.BufferGeometry();
  g.setAttribute("position", new THREE.Float32BufferAttribute(pos, 3));
  g.setIndex(idx);
  const m = new THREE.ShaderMaterial({
    uniforms: u, fog: false,
    vertexShader: `varying vec3 vP; void main(){ vP = position; gl_Position = projectionMatrix * viewMatrix * vec4(position, 1.0); }`,
    fragmentShader: `precision highp float; varying vec3 vP; uniform float waktu; uniform vec3 langit, cahaya, kabut, arah, kilau; uniform float pekat;
      ${NOISE}
      void main(){
        bool sungai = vP.y > 5.5 || vP.y < 0.0; bool hilir = vP.y < 0.0;
        float laju = hilir ? 7.0 : (sungai ? 1.6 : 2.2);
        vec2 p = vec2(vP.x, vP.z + waktu * laju);
        float jauh = length(cameraPosition - vP);
        float rinci = 1.0 - smoothstep(180.0, 900.0, jauh);
        float a = fbm(p * vec2(0.09, 0.035)), b = noise2(p * vec2(0.42, 0.2) + a * 3.0);
        vec3 N = normalize(vec3((a - 0.47) * 0.35 + (b - 0.5) * 0.16 * rinci, 1.0, (b - 0.5) * 0.22 * rinci));
        vec3 V = normalize(cameraPosition - vP);
        float f = 0.03 + 0.46 * pow(1.0 - max(dot(N, V), 0.0), 4.0);
        vec3 lumpur = mix(vec3(0.235, 0.168, 0.074), vec3(0.34, 0.25, 0.12), a) * cahaya;
        vec3 w = mix(lumpur, mix(langit, langit * vec3(0.95, 0.78, 0.55), 0.6), f);
        w += kilau * pow(max(dot(reflect(-normalize(arah), N), V), 0.0), 90.0) * 0.7;
        if (hilir) {
          float buka = smoothstep(-146.0, -128.0, vP.x) * (1.0 - smoothstep(34.0, 52.0, vP.x));
          float olak = buka * smoothstep(-66.0, -26.0, vP.z);
          float batu = exp(-pow((vP.z + 100.0) / 17.0, 2.0)) * 0.55;
          float buih = smoothstep(0.42, 0.78, fbm(p * vec2(0.16, 0.07) + 9.0) + max(olak * 0.42, batu * 0.36) - 0.02) * clamp(olak + batu, 0.0, 1.0);
          w = mix(w, vec3(0.86, 0.82, 0.72) * cahaya, buih * 0.85);
        }
        w = mix(w, kabut, 1.0 - exp(-pow(jauh * pekat, 2.0)));
        gl_FragColor = vec4(w, 1.0);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
  });
  return new THREE.Mesh(g, m);
}

function papan(sign) {
  const NORMAL = [[1, 0, 0], [0, 1, 0], [0, 0, 1], [-1, 0, 0], [0, -1, 0], [0, 0, -1]][sign.face];
  const samping = NORMAL[0] !== 0, w = samping ? sign.size[2] : sign.size[0], h = NORMAL[1] !== 0 ? sign.size[2] : sign.size[1];
  const px = Math.min(1024 / w, 96), cv = document.createElement("canvas");
  cv.width = Math.round(w * px); cv.height = Math.round(h * px);
  const c = cv.getContext("2d");
  c.textAlign = "center"; c.textBaseline = "middle";
  for (const [teks, y, t, rgb] of sign.lines) {
    let ukuran = t * cv.height * 0.95;
    c.font = `800 ${ukuran}px Overpass, Arial, sans-serif`;
    const lebar = c.measureText(teks).width;
    if (lebar > cv.width * 0.92) { ukuran *= cv.width * 0.92 / lebar; c.font = `800 ${ukuran}px Overpass, Arial, sans-serif`; }
    c.fillStyle = `rgb(${rgb})`;
    c.fillText(teks, cv.width / 2, (y + t / 2) * cv.height + ukuran * 0.06);
  }
  const tex = new THREE.CanvasTexture(cv);
  tex.colorSpace = THREE.SRGBColorSpace; tex.anisotropy = 4;
  const mesh = new THREE.Mesh(new THREE.PlaneGeometry(w, h), new THREE.MeshBasicMaterial({ map: tex, transparent: true, polygonOffset: true, polygonOffsetFactor: -2 }));
  const at = new THREE.Matrix4().fromArray(sign.at), arah = new THREE.Vector3(...NORMAL);
  const lokal = new THREE.Matrix4().lookAt(arah, new THREE.Vector3(), new THREE.Vector3(0, 1, 0));
  const jarak = (samping ? sign.size[0] : NORMAL[1] ? sign.size[1] : sign.size[2]) / 2 + 0.03;
  lokal.setPosition(arah.multiplyScalar(jarak));
  mesh.applyMatrix4(at.multiply(lokal));
  return mesh;
}

function bulatan() {
  const cv = document.createElement("canvas"); cv.width = cv.height = 64;
  const c = cv.getContext("2d"), g = c.createRadialGradient(32, 32, 0, 32, 32, 32);
  g.addColorStop(0, "rgba(255,255,255,1)"); g.addColorStop(0.35, "rgba(255,255,255,.42)"); g.addColorStop(1, "rgba(255,255,255,0)");
  c.fillStyle = g; c.fillRect(0, 0, 64, 64);
  return new THREE.CanvasTexture(cv);
}

export function susun(data, { halus }) {
  const dunia = new THREE.Group();
  const u = {
    waktu: { value: 0 }, langit: { value: new THREE.Color() }, cahaya: { value: new THREE.Color() }, kabut: { value: new THREE.Color() },
    arah: { value: new THREE.Vector3(0, 1, 0) }, kilau: { value: new THREE.Color() }, pekat: { value: 0.0006 },
  };
  const tanah = medan(data.medan);
  dunia.add(tanah.mesh, air(data.air, u));

  const geo = bentuk(halus), padat = new THREE.MeshLambertMaterial();
  const lampu = new THREE.MeshBasicMaterial(), jendela = new THREE.MeshLambertMaterial();
  const limpas = new THREE.MeshLambertMaterial({ transparent: true, opacity: 0.94 });
  limpas.onBeforeCompile = (s) => {
    s.uniforms.waktu = u.waktu;
    s.vertexShader = s.vertexShader.replace("#include <common>", "#include <common>\nvarying vec3 vAsli;")
      .replace("#include <project_vertex>", "#include <project_vertex>\nvAsli = (instanceMatrix * vec4(position, 1.0)).xyz;");
    s.fragmentShader = s.fragmentShader.replace("#include <common>", `#include <common>\nvarying vec3 vAsli; uniform float waktu;\n${NOISE}`)
      .replace("#include <color_fragment>", `#include <color_fragment>
        float garis = fbm(vec2(vAsli.x * 0.55, (vAsli.z + vAsli.y * 0.7) * 0.16 + waktu * 1.9));
        diffuseColor.rgb = mix(diffuseColor.rgb, vec3(0.93, 0.9, 0.82), smoothstep(0.4, 0.66, garis));`);
  };
  const view = new DataView(data.part), m = new THREE.Matrix4(), p = new THREE.Vector3(), s = new THREE.Vector3(), q = new THREE.Quaternion(), c = new THREE.Color();
  let o = 0;
  const bola = [];
  for (const [kelompok, rupa, jumlah] of data.meta.runs) {
    const mesh = new THREE.InstancedMesh(geo[rupa], [padat, padat, lampu, limpas, jendela][kelompok], jumlah);
    for (let i = 0; i < jumlah; i++, o += 36) {
      const f = (n) => view.getFloat32(o + n * 4, true), h = (n) => view.getInt16(o + 24 + n * 2, true) / 32767;
      p.set(f(0), f(1), f(2)); s.set(f(3), f(4), f(5)); q.set(h(0), h(1), h(2), h(3)).normalize();
      mesh.setMatrixAt(i, m.compose(p, q, s));
      c.setRGB(view.getUint8(o + 32) / 255, view.getUint8(o + 33) / 255, view.getUint8(o + 34) / 255, THREE.SRGBColorSpace);
      mesh.setColorAt(i, c);
      if (kelompok === 2) bola.push(p.x, p.y, p.z);
    }
    mesh.castShadow = kelompok === 0; mesh.receiveShadow = kelompok < 2;
    mesh.frustumCulled = false;
    dunia.add(mesh);
  }

  const tulisan = data.meta.signs.map(papan);
  dunia.add(...tulisan);

  // Pendar lampu dan lingkaran cahayanya di tanah, terlihat hanya saat gelap
  const titik = bulatan();
  const pendar = new THREE.Points(new THREE.BufferGeometry().setAttribute("position", new THREE.Float32BufferAttribute(bola, 3)),
    new THREE.PointsMaterial({ map: titik, size: 9, color: 0xffd9a0, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, fog: false }));
  pendar.frustumCulled = false;
  const kolam = new THREE.InstancedMesh(new THREE.PlaneGeometry(1, 1).rotateX(-Math.PI / 2),
    new THREE.MeshBasicMaterial({ map: titik, color: 0xffc27a, transparent: true, depthWrite: false, blending: THREE.AdditiveBlending, fog: false }), data.meta.lights.length);
  data.meta.lights.forEach(([x, y, z, jangkau], i) => {
    const jembatan = Math.abs(x) < 176 && z > -32 && z < -4;
    const alas = (jembatan ? 14.62 : Math.max(tanah.di(x, z), 12) + 0.45), lebar = jangkau * 1.25;
    kolam.setMatrixAt(i, m.compose(p.set(x, Math.min(alas, y), z), q.identity(), s.set(lebar, 1, lebar)));
  });
  kolam.frustumCulled = false;
  dunia.add(pendar, kolam);

  // Kabut air di bawah pintu yang terbuka
  const uap = [];
  for (let i = 0; i < 46; i++) { const a = (i * 0.618) % 1, b = (i * 0.377) % 1; uap.push(-134 + a * 176, -6.5 + b * 3.2, -24 - ((i * 0.719) % 1) * 17); }
  const kabutAir = new THREE.Points(new THREE.BufferGeometry().setAttribute("position", new THREE.Float32BufferAttribute(uap, 3)),
    new THREE.PointsMaterial({ map: titik, size: 13, color: 0xf6f0e0, transparent: true, opacity: 0.3, depthWrite: false }));
  dunia.add(kabutAir);

  function malam(g) {
    lampu.color.setScalar(0.85 + g * 0.6);
    pendar.material.opacity = g * 0.85; pendar.visible = g > 0.02;
    kolam.material.opacity = g * 0.72; kolam.visible = g > 0.02;
    jendela.emissive.setRGB(0.95 * g, 0.6 * g, 0.24 * g);
    const t = 1 - g * 0.45;
    tulisan.forEach((x) => x.material.color.setScalar(t));
    kabutAir.material.opacity = 0.3 - g * 0.17;
  }
  return { dunia, u, malam };
}

export function langit() {
  const u = { atas: { value: new THREE.Color() }, kaki: { value: new THREE.Color() }, arah: { value: new THREE.Vector3() }, surya: { value: new THREE.Color() }, awan: { value: new THREE.Color() }, gelap: { value: 0 }, waktu: { value: 0 } };
  const mesh = new THREE.Mesh(new THREE.SphereGeometry(1, 32, 20), new THREE.ShaderMaterial({
    uniforms: u, side: THREE.BackSide, depthWrite: false, depthTest: false, fog: false,
    vertexShader: `varying vec3 vD; void main(){ vD = position; vec4 p = projectionMatrix * mat4(mat3(viewMatrix)) * vec4(position, 1.0); gl_Position = p.xyww; }`,
    fragmentShader: `precision highp float; varying vec3 vD; uniform vec3 atas, kaki, arah, surya, awan; uniform float gelap, waktu; ${NOISE}
      void main(){
        vec3 d = normalize(vD); float h = max(d.y, 0.0);
        vec3 w = mix(kaki, atas, pow(smoothstep(0.0, 0.75, h), 0.6));
        float s = max(dot(d, normalize(arah)), 0.0);
        w += surya * (pow(s, 900.0) * 3.0 + pow(s, 28.0) * 0.28 + pow(s, 5.0) * 0.1);
        vec2 p = d.xz / (h + 0.16);
        float a = fbm(p * vec2(1.1, 1.9) + waktu * 0.004);
        w = mix(w, awan, smoothstep(0.5, 0.78, a) * smoothstep(0.015, 0.2, h) * 0.75);
        vec2 b = floor(d.xz / (h + 0.35) * 150.0);
        w += step(0.9972, hash2(b)) * gelap * smoothstep(0.08, 0.4, h) * 0.75 * (1.0 - smoothstep(0.45, 0.65, a));
        gl_FragColor = vec4(w, 1.0);
        #include <tonemapping_fragment>
        #include <colorspace_fragment>
      }`,
  }));
  mesh.frustumCulled = false; mesh.renderOrder = -10;
  return { mesh, u };
}
