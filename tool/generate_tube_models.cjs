'use strict';
/**
 * AL-AWNI LAB - procedural GLB generator for blood collection tubes.
 *
 * Produces real binary glTF 2.0 (.glb) files with PBR materials:
 *  - translucent (alpha-blend) tube body, double walled
 *  - blood / broth fill volume, optional separator gel
 *  - rubber stopper plug and coloured cap (PBR plastic)
 *  - label with an embedded PNG texture (UV-mapped)
 *
 * Dimensions are real-world metres (a 13 x 75 mm evacuated tube, etc.).
 * These models are procedurally generated reference models, NOT scanned
 * manufacturer CAD assets. Manufacturer geometry and cap colours differ.
 *
 * Usage:  node tool/generate_tube_models.cjs
 */
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const OUT = path.join(__dirname, '..', 'assets', 'models', 'tubes');
const SEG = 48;

// ---------------------------------------------------------------- helpers
function toLinear(hex, a) {
  const c = [(hex >> 16) & 255, (hex >> 8) & 255, hex & 255].map((v) =>
    Math.pow(v / 255, 2.2),
  );
  return [c[0], c[1], c[2], a === undefined ? 1 : a];
}

function segNormal(p, q) {
  const dr = q[0] - p[0];
  const dy = q[1] - p[1];
  const l = Math.hypot(dr, dy) || 1;
  return [dy / l, -dr / l];
}

function offsetProfile(profile, d) {
  return profile.map((p, i) => {
    let nx = 0;
    let ny = 0;
    if (i > 0) {
      const n = segNormal(profile[i - 1], p);
      nx += n[0];
      ny += n[1];
    }
    if (i < profile.length - 1) {
      const n = segNormal(p, profile[i + 1]);
      nx += n[0];
      ny += n[1];
    }
    const l = Math.hypot(nx, ny) || 1;
    return [Math.max(p[0] - (nx / l) * d, 0), p[1] - (ny / l) * d];
  });
}

function arc(cx, cy, r, a0, a1, n) {
  const pts = [];
  for (let i = 0; i <= n; i++) {
    const a = a0 + ((a1 - a0) * i) / n;
    pts.push([cx + r * Math.cos(a), cy + r * Math.sin(a)]);
  }
  return pts;
}

function blend(a, b) {
  if (!b || a[0] * b[0] + a[1] * b[1] < 0.8) return a;
  const x = a[0] + b[0];
  const y = a[1] + b[1];
  const l = Math.hypot(x, y) || 1;
  return [x / l, y / l];
}

/** Surface of revolution around the Y axis. profile = [[radius, y], ...] */
function lathe(profile, opts) {
  const o = opts || {};
  const seg = o.seg || SEG;
  const a0 = o.a0 === undefined ? 0 : o.a0;
  const a1 = o.a1 === undefined ? Math.PI * 2 : o.a1;
  const v0 = o.v0 === undefined ? 0 : o.v0;
  const v1 = o.v1 === undefined ? 1 : o.v1;
  const pos = [];
  const nor = [];
  const uv = [];
  const idx = [];
  const n = profile.length - 1;
  const sn = [];
  for (let k = 0; k < n; k++) sn.push(segNormal(profile[k], profile[k + 1]));
  for (let k = 0; k < n; k++) {
    const p = profile[k];
    const q = profile[k + 1];
    const n0 = blend(sn[k], k > 0 ? sn[k - 1] : null);
    const n1 = blend(sn[k], k < n - 1 ? sn[k + 1] : null);
    const base = pos.length / 3;
    for (let i = 0; i <= seg; i++) {
      const t = i / seg;
      const th = a0 + (a1 - a0) * t;
      const c = Math.cos(th);
      const s = Math.sin(th);
      const ends = [
        [p, n0],
        [q, n1],
      ];
      for (let e = 0; e < 2; e++) {
        const pt = ends[e][0];
        const nn = ends[e][1];
        pos.push(pt[0] * c, pt[1], pt[0] * s);
        nor.push(nn[0] * c, nn[1], nn[0] * s);
        uv.push(t, 1 - (pt[1] - v0) / (v1 - v0));
      }
    }
    for (let i = 0; i < seg; i++) {
      const a = base + i * 2;
      const d = a + 1;
      const b = base + (i + 1) * 2;
      const c2 = b + 1;
      idx.push(a, d, c2, a, c2, b);
    }
  }
  return { pos, nor, uv, idx };
}

// ------------------------------------------------------------ PNG texture
const CRC_TABLE = (() => {
  const t = [];
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    t[n] = c >>> 0;
  }
  return t;
})();

function crc32(buf) {
  let c = 0xffffffff;
  for (let i = 0; i < buf.length; i++) c = CRC_TABLE[(c ^ buf[i]) & 255] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}

function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type, 'ascii'), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
}

function encodePng(w, h, rgba) {
  const raw = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) {
    raw[y * (w * 4 + 1)] = 0;
    rgba.copy(raw, y * (w * 4 + 1) + 1, y * w * 4, (y + 1) * w * 4);
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0);
  ihdr.writeUInt32BE(h, 4);
  ihdr[8] = 8;
  ihdr[9] = 6;
  return Buffer.concat([
    Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]),
    chunk('IHDR', ihdr),
    chunk('IDAT', zlib.deflateSync(raw, { level: 9 })),
    chunk('IEND', Buffer.alloc(0)),
  ]);
}

function labelTexture() {
  const w = 256;
  const h = 256;
  const px = Buffer.alloc(w * h * 4);
  const rect = (x0, y0, x1, y1, r, g, b) => {
    for (let y = y0; y < y1; y++) {
      for (let x = x0; x < x1; x++) {
        const o = (y * w + x) * 4;
        px[o] = r;
        px[o + 1] = g;
        px[o + 2] = b;
        px[o + 3] = 255;
      }
    }
  };
  rect(0, 0, w, h, 246, 247, 245);
  rect(0, 0, w, 26, 14, 116, 144); // header band
  rect(18, 8, 70, 18, 255, 255, 255);
  for (let i = 0; i < 4; i++) rect(18, 44 + i * 16, 150 - i * 14, 49 + i * 16, 70, 76, 84);
  let seed = 7;
  const rnd = () => {
    seed = (seed * 1103515245 + 12345) & 0x7fffffff;
    return seed / 0x7fffffff;
  };
  let x = 20;
  let dark = true;
  while (x < 236) {
    const bw = 1 + Math.floor(rnd() * 4);
    if (dark) rect(x, 128, Math.min(x + bw, 236), 206, 20, 20, 24);
    x += bw;
    dark = !dark;
  }
  for (let i = 0; i < 3; i++) rect(20, 216 + i * 10, 140 + i * 30, 221 + i * 10, 120, 126, 134);
  return encodePng(w, h, px);
}

// ------------------------------------------------------------ GLB builder
function buildGlb(name, parts, png) {
  const chunks = [];
  let offset = 0;
  const bufferViews = [];
  const accessors = [];
  const materials = [];
  const primitives = [];

  function addView(buf, target) {
    const pad = (4 - (buf.length % 4)) % 4;
    const view = { buffer: 0, byteOffset: offset, byteLength: buf.length };
    if (target) view.target = target;
    bufferViews.push(view);
    chunks.push(buf, Buffer.alloc(pad));
    offset += buf.length + pad;
    return bufferViews.length - 1;
  }

  function addAccessor(view, componentType, count, type, minMax) {
    const acc = { bufferView: view, componentType, count, type };
    if (minMax) {
      acc.min = minMax.min;
      acc.max = minMax.max;
    }
    accessors.push(acc);
    return accessors.length - 1;
  }

  let hasTexture = false;
  parts.forEach((part) => {
    const g = part.geo;
    const vcount = g.pos.length / 3;
    const min = [Infinity, Infinity, Infinity];
    const max = [-Infinity, -Infinity, -Infinity];
    for (let i = 0; i < vcount; i++) {
      for (let k = 0; k < 3; k++) {
        const v = g.pos[i * 3 + k];
        if (v < min[k]) min[k] = v;
        if (v > max[k]) max[k] = v;
      }
    }
    const attributes = {};
    attributes.POSITION = addAccessor(
      addView(Buffer.from(new Float32Array(g.pos).buffer), 34962),
      5126,
      vcount,
      'VEC3',
      { min, max },
    );
    attributes.NORMAL = addAccessor(
      addView(Buffer.from(new Float32Array(g.nor).buffer), 34962),
      5126,
      vcount,
      'VEC3',
    );
    if (part.mat.texture) {
      hasTexture = true;
      attributes.TEXCOORD_0 = addAccessor(
        addView(Buffer.from(new Float32Array(g.uv).buffer), 34962),
        5126,
        vcount,
        'VEC2',
      );
    }
    const use32 = vcount > 65535;
    const idxBuf = Buffer.from((use32 ? new Uint32Array(g.idx) : new Uint16Array(g.idx)).buffer);
    const indices = addAccessor(addView(idxBuf, 34963), use32 ? 5125 : 5123, g.idx.length, 'SCALAR');

    const pbr = {
      baseColorFactor: part.mat.color,
      metallicFactor: part.mat.metallic,
      roughnessFactor: part.mat.roughness,
    };
    if (part.mat.texture) pbr.baseColorTexture = { index: 0 };
    const material = {
      name: part.name,
      pbrMetallicRoughness: pbr,
      alphaMode: part.mat.color[3] < 1 ? 'BLEND' : 'OPAQUE',
      doubleSided: true,
    };
    materials.push(material);
    primitives.push({ attributes, indices, material: materials.length - 1, mode: 4 });
  });

  const json = {
    asset: { version: '2.0', generator: 'AL-AWNI LAB tool/generate_tube_models.cjs' },
    scene: 0,
    scenes: [{ nodes: [0] }],
    nodes: [{ mesh: 0, name }],
    meshes: [{ name, primitives }],
    materials,
    accessors,
    bufferViews,
  };
  if (hasTexture) {
    const imgView = addView(png, undefined);
    json.bufferViews = bufferViews;
    json.samplers = [{ magFilter: 9729, minFilter: 9987, wrapS: 33071, wrapT: 33071 }];
    json.images = [{ bufferView: imgView, mimeType: 'image/png', name: 'label' }];
    json.textures = [{ sampler: 0, source: 0 }];
  }
  json.buffers = [{ byteLength: offset }];

  let jsonBuf = Buffer.from(JSON.stringify(json), 'utf8');
  jsonBuf = Buffer.concat([jsonBuf, Buffer.alloc((4 - (jsonBuf.length % 4)) % 4, 0x20)]);
  const binBuf = Buffer.concat(chunks);
  const total = 12 + 8 + jsonBuf.length + 8 + binBuf.length;
  const header = Buffer.alloc(12);
  header.writeUInt32LE(0x46546c67, 0);
  header.writeUInt32LE(2, 4);
  header.writeUInt32LE(total, 8);
  const jh = Buffer.alloc(8);
  jh.writeUInt32LE(jsonBuf.length, 0);
  jh.writeUInt32LE(0x4e4f534a, 4);
  const bh = Buffer.alloc(8);
  bh.writeUInt32LE(binBuf.length, 0);
  bh.writeUInt32LE(0x004e4942, 4);
  return Buffer.concat([header, jh, jsonBuf, bh, binBuf]);
}

// ------------------------------------------------------------ tube shapes
const GLASS = { color: [0.86, 0.93, 0.95, 0.2], metallic: 0, roughness: 0.04 };

function capMaterial(hex) {
  return { color: toLinear(hex, 1), metallic: 0, roughness: 0.42 };
}

function fillProfile(inner, fillY) {
  const pts = inner.filter((p) => p[1] < fillY);
  const r = pts[pts.length - 1][0];
  pts.push([r, fillY]);
  pts.push([0, fillY]);
  return pts;
}

function standardTube(def, png) {
  const R = def.radius || 0.0065;
  const L = def.length || 0.075;
  const wall = 0.0008;
  const outer = arc(0, R, R, -Math.PI / 2, 0, 14).map((p) => [Math.max(p[0], 0), p[1]]);
  outer.push([R, L]);
  const glassProfile = outer.concat(offsetProfile(outer, wall).reverse());
  const inner = offsetProfile(outer, wall + 0.00012);
  const capR = R * 1.1;
  const capBot = L - 0.017;
  const capTop = L + 0.0115;
  const capProfile = [
    [R - wall, capBot],
    [capR, capBot],
    [capR, capTop - 0.0028],
    [capR - 0.0007, capTop - 0.001],
    [capR - 0.0022, capTop],
    [0, capTop],
  ];
  const plug = [
    [0, L - 0.011],
    [R - wall - 0.0009, L - 0.011],
    [R - wall - 0.0001, L - 0.0098],
    [R - wall - 0.0001, L + 0.0004],
    [0, L + 0.0004],
  ];
  const parts = [];
  parts.push({
    name: 'blood_fill',
    geo: lathe(fillProfile(inner, L * def.fill)),
    mat: { color: toLinear(def.fillColor || 0x5a0a12, 0.93), metallic: 0, roughness: 0.12 },
  });
  if (def.gel) {
    const gr = inner[inner.length - 1][0] + 0.00004;
    parts.push({
      name: 'separator_gel',
      geo: lathe([[0, 0.019], [gr, 0.019], [gr, 0.0265], [0, 0.0265]]),
      mat: { color: toLinear(0xe9d9a1, 0.95), metallic: 0, roughness: 0.3 },
    });
  }
  parts.push({ name: 'glass_body', geo: lathe(glassProfile), mat: GLASS });
  parts.push({ name: 'rubber_stopper', geo: lathe(plug), mat: { color: toLinear(0x1d1f22, 1), metallic: 0, roughness: 0.85 } });
  parts.push({ name: 'cap_shell', geo: lathe(capProfile), mat: capMaterial(def.cap) });
  if (def.ring) {
    parts.push({
      name: 'cap_ring',
      geo: lathe([[capR - 0.0004, capBot + 0.0045], [capR + 0.0003, capBot + 0.0045], [capR + 0.0003, capBot + 0.0062], [capR - 0.0004, capBot + 0.0062]]),
      mat: capMaterial(def.ring),
    });
  }
  const labelHeight = L * 0.42;
  parts.push({
    name: 'label',
    geo: lathe([[R + 0.00014, 0.012], [R + 0.00014, 0.012 + labelHeight]], {
      a0: -0.61,
      a1: 3.75,
      v0: 0.012,
      v1: 0.012 + labelHeight,
    }),
    mat: { color: [1, 1, 1, 1], metallic: 0, roughness: 0.55, texture: true },
  });
  return buildGlb(def.id, parts, png);
}

function cultureBottle(def, png) {
  const R = 0.0225;
  const cr = 0.005;
  const outer = [[0, 0]];
  arc(R - cr, cr, cr, -Math.PI / 2, 0, 10).forEach((p) => outer.push(p));
  outer.push([R, 0.082]);
  for (let i = 1; i <= 10; i++) {
    const t = (Math.PI / 2) * (i / 10);
    outer.push([0.0135 + (R - 0.0135) * Math.cos(t), 0.082 + 0.012 * Math.sin(t)]);
  }
  outer.push([0.0135, 0.1]);
  const wall = 0.0016;
  const glassProfile = outer.concat(offsetProfile(outer, wall).reverse());
  const inner = offsetProfile(outer, wall + 0.0002);
  const parts = [];
  parts.push({
    name: 'culture_broth',
    geo: lathe(fillProfile(inner, 0.04)),
    mat: { color: toLinear(0xc98a2b, 0.82), metallic: 0, roughness: 0.15 },
  });
  parts.push({ name: 'glass_body', geo: lathe(glassProfile), mat: { color: [0.82, 0.92, 0.88, 0.22], metallic: 0, roughness: 0.04 } });
  parts.push({
    name: 'rubber_septum',
    geo: lathe([[0, 0.096], [0.0115, 0.096], [0.0115, 0.1015], [0, 0.1015]]),
    mat: { color: toLinear(0x2a2c30, 1), metallic: 0, roughness: 0.85 },
  });
  parts.push({
    name: 'aluminium_seal',
    geo: lathe([[0.0108, 0.0985], [0.0152, 0.0985], [0.0152, 0.1042], [0.0143, 0.1052], [0.0108, 0.1052]]),
    mat: { color: toLinear(0xc9ced4, 1), metallic: 0.92, roughness: 0.32 },
  });
  parts.push({
    name: 'flip_off_cap',
    geo: lathe([[0, 0.1052], [0.0106, 0.1052], [0.0106, 0.1072], [0.0094, 0.1082], [0, 0.1082]]),
    mat: capMaterial(def.cap),
  });
  parts.push({
    name: 'label',
    geo: lathe([[R + 0.0002, 0.012], [R + 0.0002, 0.072]], { a0: -0.7, a1: 3.85, v0: 0.012, v1: 0.072 }),
    mat: { color: [1, 1, 1, 1], metallic: 0, roughness: 0.55, texture: true },
  });
  return buildGlb(def.id, parts, png);
}

// cap colours are the commonly used Hemogard / conventional colours;
// they vary by manufacturer and country.
const TUBES = [
  { id: 'red', cap: 0xd62828, fill: 0.55 },
  { id: 'gold', cap: 0xd9a21b, ring: 0xb52a2a, gel: true, fill: 0.55 },
  { id: 'yellow', cap: 0xf2d21b, fill: 0.5, fillColor: 0xc98a2b },
  { id: 'light_blue', cap: 0x6fc2e8, fill: 0.5 },
  { id: 'black', cap: 0x1b1b1d, fill: 0.5 },
  { id: 'green', cap: 0x1f9d55, fill: 0.55 },
  { id: 'light_green', cap: 0x9bd36a, gel: true, fill: 0.55 },
  { id: 'lavender', cap: 0x8e6bbf, fill: 0.55 },
  { id: 'pink', cap: 0xf08cb1, fill: 0.55 },
  { id: 'gray', cap: 0x8d9399, fill: 0.55 },
  { id: 'royal_blue', cap: 0x1f3f9e, fill: 0.55 },
  { id: 'tan', cap: 0xc8a273, fill: 0.55 },
  { id: 'white', cap: 0xf1f1ee, gel: true, fill: 0.55 },
  { id: 'special', cap: 0xf28c28, fill: 0.5 },
  { id: 'esr', cap: 0x1b1b1d, radius: 0.0055, length: 0.11, fill: 0.7 },
  { id: 'culture', cap: 0x2b6cb0, bottle: true },
];

fs.mkdirSync(OUT, { recursive: true });
const png = labelTexture();
TUBES.forEach((def) => {
  const glb = def.bottle ? cultureBottle(def, png) : standardTube(def, png);
  fs.writeFileSync(path.join(OUT, def.id + '.glb'), glb);
  console.log(def.id + '.glb', glb.length, 'bytes');
});
