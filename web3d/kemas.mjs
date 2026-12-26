// Copyright (C) 2026 Bagaskara Amukti Palapa
// Menggabungkan data/ jadi satu berkas gzip: panjang JSON (uint32), JSON, lalu part, medan, dan air.
// Pemakaian: node kemas.mjs data <keluaran.gz>
import { readFileSync, writeFileSync } from "node:fs";
import { gzipSync } from "node:zlib";
const [, , dir, out] = process.argv;
const meta = JSON.parse(readFileSync(`${dir}/part.json`, "utf8"));
const bins = ["part", "medan", "air"].map((n) => readFileSync(`${dir}/${n}.bin`));
meta.bytes = bins.map((b) => b.length);
let json = Buffer.from(JSON.stringify(meta));
json = Buffer.concat([json, Buffer.alloc((4 - (json.length % 4)) % 4, 32)]);
const head = Buffer.alloc(4); head.writeUInt32LE(json.length);
const body = gzipSync(Buffer.concat([head, json, ...bins]), { level: 9 });
writeFileSync(out, body);
console.log(out, body.length, "byte");
