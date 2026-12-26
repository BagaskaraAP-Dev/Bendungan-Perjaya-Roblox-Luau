// Copyright (C) 2026 Bagaskara Amukti Palapa
// Kamera mengikuti gulir halaman, jam di dunia 3D ikut berjalan, dan ada mode jelajah bebas.
import * as THREE from "three";
import { OrbitControls } from "three/addons/controls/OrbitControls.js";
import { muat, susun, langit } from "./dunia.js";

const $ = (s) => document.querySelector(s);
const panggung = $("#panggung"), kanvas = $("#kanvas"), cerita = $("#cerita"), status = $("#status");
const bab = [...document.querySelectorAll("[data-bab]")];
const tenang = matchMedia("(prefers-reduced-motion: reduce)");
const V = (a) => new THREE.Vector3(...a);

// Posisi kamera, titik yang dilihat, dan jam untuk setiap bab
const KAMERA = {
  buka: [[-236, 66, -214], [34, 2, 6], 6.7],
  ranau: [[74, 58, -86], [-96, -6, 330], 7.6],
  belitang: [[748, 40, -196], [906, 6, -392], 8.6],
  alasan: [[430, 46, -462], [700, 2, -566], 10],
  bangun: [[-150, 24, -128], [6, 12, -4], 11.4],
  pintu: [[-64, 36, 86], [-34, 4, -4], 13],
  ambil: [[96, 52, 158], [214, 4, 74], 14.2],
  endap: [[322, 104, 34], [560, -6, -160], 15.3],
  hasil: [[146, 46, -398], [306, 6, -590], 16.5],
  hilir: [[158, 30, -66], [-120, -2, -186], 17.5],
  roblox: [[-128, 33, -98], [44, 13, -8], 19.5],
};
const TEMPAT = {
  "Bendung dari udara": [[-236, 66, -214], [34, 2, 6]],
  "Jembatan": [[-150, 27, -18], [40, 12, -18]],
  "Rumah katrol": [[138, 34, -44], [106, 20, 3]],
  "Pintu pengambilan": [[128, 40, 126], [208, 6, 76]],
  "Bak pengendap": [[330, 90, 10], [560, 0, -160]],
  "Taman Jerami": [[404, 30, -262], [470, 14, -352]],
  "Menara kontrol": [[196, 44, -190], [286, 24, -84]],
  "Taman Bendung": [[-300, 34, 130], [-226, 13, 62]],
  "Dermaga sampan": [[-196, 26, 214], [-132, 6, 168]],
  "Masjid kampung": [[-388, 40, -10], [-270, 18, -64]],
  "Komering Mart": [[-366, 26, -206], [-288, 14, -246]],
  "Kampung Perjaya": [[-392, 46, -420], [-320, 12, -300]],
  "Sawah": [[748, 40, -196], [906, 6, -392]],
};

// Warna per jam: langit atas, kaki langit, matahari, kuat matahari, cahaya langit, pantulan tanah, kuat cahaya langit, gelap
const JAM = [
  [5.4, 0x3c5078, 0xe9b79a, 0xffc9a0, 0.7, 0xaeb8d8, 0x6d6257, 1.1, 0.75],
  [6.7, 0x6fa3cf, 0xf5d6b4, 0xffd9ad, 2.1, 0xc4d4ea, 0x8f8368, 1.35, 0],
  [8.5, 0x4d95d6, 0xd9e6ea, 0xffeccd, 2.7, 0xcfe0f2, 0x8f8a66, 1.45, 0],
  [12, 0x3a88d4, 0xcfe1ea, 0xfff6e4, 3.0, 0xd6e6f5, 0x8d8a66, 1.5, 0],
  [15.5, 0x4a8fcc, 0xe0dfd2, 0xffe6bd, 2.8, 0xd2dcea, 0x94895f, 1.4, 0],
  [17.3, 0x5f86b4, 0xf7c793, 0xffc07a, 2.4, 0xc8c6d4, 0x94795a, 1.25, 0.05],
  [18.1, 0x4a5a8c, 0xf0a27c, 0xff9a5e, 1.2, 0xaaa4c0, 0x74604f, 1.1, 0.55],
  [18.9, 0x1d2a52, 0x7a6a86, 0x93a8d8, 0.7, 0x8c9ac8, 0x54545c, 1.35, 0.95],
  [20, 0x101c3c, 0x3a4d78, 0xa9bdea, 1.0, 0x8698cc, 0x464c5a, 1.45, 1],
];
const warna = (h) => new THREE.Color(h);
const JAM_WARNA = JAM.map((j) => [j[0], warna(j[1]), warna(j[2]), warna(j[3]), j[4], warna(j[5]), warna(j[6]), j[7], j[8]]);

let bebas = false, jam = 6.7, jamTujuan = 6.7, tampak = true, siap = false;

function gagal(sebab) {
  console.warn("3D tidak dimuat:", sebab);
  panggung.dataset.keadaan = "gagal";
  status.textContent = "Gambar 3D tidak bisa dimuat di peramban ini. Ceritanya tetap bisa dibaca.";
  document.querySelectorAll("[data-jelajah]").forEach((b) => { b.hidden = true; });
}

async function mulai() {
  if (!("DecompressionStream" in window)) return gagal("peramban lama");
  const sentuh = matchMedia("(pointer: coarse)").matches;
  let renderer;
  try {
    renderer = new THREE.WebGLRenderer({ canvas: kanvas, antialias: !sentuh || devicePixelRatio < 2.5, powerPreference: "high-performance" });
  } catch (e) { return gagal(e); }
  let kerapatan = Math.min(devicePixelRatio, sentuh ? 1.6 : 1.75);
  renderer.setPixelRatio(kerapatan);
  renderer.toneMapping = THREE.NeutralToneMapping;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFShadowMap;
  renderer.shadowMap.autoUpdate = false;

  let data;
  try {
    [data] = await Promise.all([
      muat(kanvas.dataset.dunia, (f) => { status.textContent = `Memuat bendung ${Math.round(f * 100)}%`; }),
      document.fonts?.load ? document.fonts.load("800 40px Overpass").catch(() => 0) : 0,
    ]);
  } catch (e) { return gagal(e); }

  const scene = new THREE.Scene();
  scene.fog = new THREE.FogExp2(0xffffff, 0.0006);
  const atap = langit(), { dunia, u, malam } = susun(data, { halus: !sentuh });
  const surya = new THREE.DirectionalLight(0xffffff, 2), udara = new THREE.HemisphereLight(0xffffff, 0x888866, 1.4);
  surya.castShadow = true;
  surya.shadow.mapSize.setScalar(sentuh ? 1024 : 2048);
  Object.assign(surya.shadow.camera, { near: 10, far: 1400 });
  surya.shadow.bias = -0.0006; surya.shadow.normalBias = 0.6;
  scene.add(atap.mesh, dunia, surya, surya.target, udara);

  const kamera = new THREE.PerspectiveCamera(48, 1, 1, 4200);
  const lihat = new THREE.Vector3();
  const kendali = new OrbitControls(kamera, kanvas);
  Object.assign(kendali, { enabled: false, enableDamping: true, dampingFactor: 0.08, minDistance: 14, maxDistance: 620, maxPolarAngle: 1.5, screenSpacePanning: false });

  const titik = bab.map((b) => { const [p, l, j] = KAMERA[b.dataset.bab]; return { p: V(p), l: V(l), j }; });
  const tuju = { p: titik[0].p.clone(), l: titik[0].l.clone() };
  kamera.position.copy(tuju.p); lihat.copy(tuju.l);

  let lebar = 0, tinggi = 0, puncak = [];
  function ukur() {
    lebar = panggung.clientWidth; tinggi = panggung.clientHeight;
    renderer.setSize(lebar, tinggi, false);
    kamera.aspect = lebar / tinggi;
    kamera.fov = lebar < 720 ? 62 : 48;
    geser();
    const awal = cerita.getBoundingClientRect().top + scrollY;
    puncak = bab.map((b) => { const r = b.getBoundingClientRect(); return r.top + scrollY - awal + r.height / 2 - innerHeight / 2; });
    puncak[0] = 0;
  }
  // Pusat gambar digeser menjauhi papan teks: ke kanan di layar lebar, ke atas di ponsel
  function geser() {
    if (bebas) kamera.clearViewOffset();
    else if (lebar < 720) kamera.setViewOffset(lebar, tinggi, 0, tinggi * 0.2, lebar, tinggi);
    else kamera.setViewOffset(lebar, tinggi, -lebar * 0.17, 0, lebar, tinggi);
    kamera.updateProjectionMatrix();
  }

  const halus = (t) => { t = Math.min(1, Math.max(0, t)); return t * t * (3 - 2 * t); };
  function dariGulir() {
    const y = scrollY - (cerita.getBoundingClientRect().top + scrollY);
    let i = 0;
    while (i < puncak.length - 2 && y > puncak[i + 1]) i++;
    let f = (y - puncak[i]) / (puncak[i + 1] - puncak[i]);
    f = tenang.matches ? Math.round(Math.min(1, Math.max(0, f))) : halus((f - 0.18) / 0.64);
    const a = titik[i], b = titik[i + 1], jauh = a.p.distanceTo(b.p);
    tuju.p.lerpVectors(a.p, b.p, f); tuju.l.lerpVectors(a.l, b.l, f);
    tuju.p.y += Math.sin(Math.PI * f) * Math.min(90, jauh * 0.13); // naik sedikit di tengah perjalanan
    jamTujuan = a.j + (b.j - a.j) * f;
  }

  const wA = new THREE.Color(), arah = new THREE.Vector3(), jangkar = new THREE.Vector3(1e9, 0, 0);
  let jamTerakhir = -1;
  function cuaca() {
    let i = 0;
    while (i < JAM_WARNA.length - 2 && jam > JAM_WARNA[i + 1][0]) i++;
    const a = JAM_WARNA[i], b = JAM_WARNA[i + 1], t = Math.min(1, Math.max(0, (jam - a[0]) / (b[0] - a[0])));
    const c = (n) => wA.copy(a[n]).lerp(b[n], t), f = (n) => a[n] + (b[n] - a[n]) * t, gelap = f(8);
    const sudut = (jam - 5.6) / 12.6 * Math.PI;
    if (jam > 18.4) arah.set(-0.45, 0.75, -0.4); else arah.set(Math.cos(sudut), Math.max(0.09, Math.sin(sudut)), 0.36);
    arah.normalize();
    atap.u.atas.value.copy(c(1)); u.langit.value.copy(wA).lerp(b[2], 0.45);
    atap.u.kaki.value.copy(c(2)); scene.fog.color.copy(wA); u.kabut.value.copy(wA);
    atap.u.surya.value.copy(c(3)).multiplyScalar(jam > 18.4 ? 0.12 : 1); u.kilau.value.copy(wA).multiplyScalar(jam > 18.4 ? 0.25 : 1);
    atap.u.awan.value.copy(c(2)).lerp(warna(0xffffff), 0.55 * (1 - gelap));
    surya.color.copy(c(3)); surya.intensity = f(4);
    udara.color.copy(c(5)); udara.groundColor.copy(c(6)); udara.intensity = f(7);
    u.cahaya.value.copy(c(5)).multiplyScalar(0.62 + f(4) * 0.32 - gelap * 0.35);
    u.arah.value.copy(arah); atap.u.arah.value.copy(arah); atap.u.gelap.value = gelap;
    malam(halus((gelap - 0.3) / 0.6));
  }
  function bayangan() {
    const pusat = lihat.clone().lerp(kamera.position, 0.35); pusat.y = 6;
    if (Math.abs(jam - jamTerakhir) < 0.02 && pusat.distanceTo(jangkar) < 14) return;
    jamTerakhir = jam; jangkar.copy(pusat);
    const r = Math.min(420, 150 + kamera.position.distanceTo(lihat) * 0.75), k = surya.shadow.camera;
    k.left = k.bottom = -r; k.right = k.top = r; k.updateProjectionMatrix();
    surya.target.position.copy(pusat); surya.position.copy(pusat).addScaledVector(arah, 700);
    renderer.shadowMap.needsUpdate = true;
  }

  let lalu = performance.now(), lambat = 0, terakhir = 0;
  function gambar(kini) {
    requestAnimationFrame(gambar);
    if (!tampak || document.hidden) { lalu = kini; return; }
    const dt = Math.min(0.1, (kini - lalu) / 1000); lalu = kini;
    if (!tenang.matches) { u.waktu.value += dt; atap.u.waktu.value += dt; }
    if (!bebas) dariGulir();
    const k = tenang.matches ? 1 : 1 - Math.exp(-dt * 5);
    jam += (jamTujuan - jam) * (tenang.matches ? 1 : 1 - Math.exp(-dt * 3.2));
    if (bebas && !terbang) { kendali.update(); lihat.copy(kendali.target); }
    else {
      kamera.position.lerp(tuju.p, k); lihat.lerp(tuju.l, k); kamera.lookAt(lihat);
      if (terbang && kamera.position.distanceTo(tuju.p) < 0.6) mendarat();
    }
    if (kamera.position.y < 9) kamera.position.y = 9;
    cuaca(); bayangan();
    renderer.render(scene, kamera);
    // Perangkat yang tidak kuat diberi gambar yang lebih kasar
    lambat = dt > 0.034 ? lambat + 1 : Math.max(0, lambat - 0.5);
    if (lambat > 45 && kerapatan > 0.8 && kini - terakhir > 2500) { kerapatan = Math.max(0.8, kerapatan * 0.8); renderer.setPixelRatio(kerapatan); renderer.setSize(lebar, tinggi, false); lambat = 0; terakhir = kini; }
  }

  let terbang = false, asal = null;
  function terbangKe([p, l]) { tuju.p.set(...p); tuju.l.set(...l); terbang = true; kendali.enabled = false; }
  function mendarat() { terbang = false; kendali.target.copy(lihat); kendali.enabled = bebas; kendali.update(); }
  const pilih = $("#tempat");
  pilih.append(...Object.keys(TEMPAT).map((n) => new Option(n)));
  pilih.addEventListener("change", () => terbangKe(TEMPAT[pilih.value]));
  document.querySelectorAll("[name=jam]").forEach((r) => r.addEventListener("change", () => { jamTujuan = Number(r.value); }));

  function jelajah(nyala, dari) {
    bebas = nyala;
    document.documentElement.classList.toggle("jelajah", nyala);
    $("#kendali").hidden = !nyala;
    cerita.querySelectorAll(".bab, .duga").forEach((e) => { e.inert = nyala; });
    if (nyala) {
      asal = dari; cerita.scrollIntoView({ block: "nearest", behavior: "instant" });
      const dekat = [...document.querySelectorAll("[name=jam]")].reduce((a, b) => Math.abs(b.value - jam) < Math.abs(a.value - jam) ? b : a);
      dekat.checked = true; jamTujuan = Number(dekat.value);
      geser(); mendarat(); kanvas.tabIndex = 0; kendali.listenToKeyEvents(kanvas); kanvas.focus({ preventScroll: true });
    } else {
      terbang = false; kendali.enabled = false; kendali.stopListenToKeyEvents(); kanvas.tabIndex = -1; geser(); asal?.focus({ preventScroll: true });
    }
  }
  document.querySelectorAll("[data-jelajah]").forEach((b) => { b.disabled = false; b.addEventListener("click", () => jelajah(true, b)); });
  $("#kembali").addEventListener("click", () => jelajah(false));
  addEventListener("keydown", (e) => { if (e.key === "Escape" && bebas) jelajah(false); });

  new ResizeObserver(ukur).observe(panggung);
  document.fonts?.ready.then(ukur);
  new IntersectionObserver(([e]) => { tampak = e.isIntersecting; }).observe(panggung);
  kanvas.addEventListener("webglcontextlost", () => gagal("konteks WebGL hilang"));
  ukur(); dariGulir();
  // Hanya ada di versi uji: menaruh kamera di titik tertentu untuk mengambil gambar
  if (UJI) window.kamera = (p, l, j, fov) => { bebas = true; jam = jamTujuan = j; kendali.enabled = false; terbang = true; tuju.p.set(...p); tuju.l.set(...l); kamera.position.copy(tuju.p).x += 1; lihat.copy(tuju.l); kamera.clearViewOffset(); kamera.fov = fov; kamera.updateProjectionMatrix(); };
  kamera.position.copy(tuju.p); lihat.copy(tuju.l); jam = jamTujuan;
  requestAnimationFrame((t) => { gambar(t); panggung.dataset.keadaan = "siap"; status.textContent = ""; siap = true; });
}

// Papan duga air: permukaannya naik mengikuti bab yang sedang dibaca
const air = $("#muka-air"), tanda = [...document.querySelectorAll(".duga a")];
function duga() {
  const tengah = innerHeight / 2;
  let kini = 0;
  bab.forEach((b, i) => { if (b.getBoundingClientRect().top < tengah) kini = i; });
  air.style.transform = `scaleY(${(kini + 0.5) / bab.length})`;
  tanda.forEach((a) => { if (a.hash === `#${bab[kini].id}`) a.setAttribute("aria-current", "step"); else a.removeAttribute("aria-current"); });
}
addEventListener("scroll", duga, { passive: true });
duga();
mulai().catch(gagal);
