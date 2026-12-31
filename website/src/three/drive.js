import * as T from 'three';
import { RoundedBoxGeometry } from 'three/addons/geometries/RoundedBoxGeometry.js';
export const PIECES = [
  [
    [62, 150],
    [128, 216],
    [128, 298],
    [62, 364],
  ],
  [
    [62, 34],
    [94, 66],
    [94, 166],
    [62, 134],
  ],
  [
    [106, 178],
    [106, 112],
    [176, 42],
    [176, 120],
    [118, 178],
  ],
  [
    [144, 224],
    [222, 146],
    [294, 146],
    [216, 224],
    [144, 296],
  ],
  [
    [311, 146],
    [372, 207],
    [372, 364],
    [306, 298],
    [306, 241],
    [261, 196],
  ],
  [
    [233, 224],
    [290, 281],
    [290, 326],
    [233, 269],
  ],
];
const R = (w, h, d, r, m) => new T.Mesh(new RoundedBoxGeometry(w, h, d, 5, r), m);
// a half shell: rounded outline, a floor and a raised wall
function shell(L, W, H, t, m) {
  const g = new T.Group(),
    o = (l, w, r) => {
      const s = new T.Shape(),
        x = l / 2,
        y = w / 2;
      s.moveTo(-x + r, -y);
      s.lineTo(x - r, -y);
      s.quadraticCurveTo(x, -y, x, -y + r);
      s.lineTo(x, y - r);
      s.quadraticCurveTo(x, y, x - r, y);
      s.lineTo(-x + r, y);
      s.quadraticCurveTo(-x, y, -x, y - r);
      s.lineTo(-x, -y + r);
      s.quadraticCurveTo(-x, -y, -x + r, -y);
      return s;
    };
  const e = { bevelEnabled: true, bevelSize: 0.035, bevelThickness: 0.035, bevelSegments: 4, curveSegments: 20 };
  const f = new T.Mesh(new T.ExtrudeGeometry(o(L - 0.07, W - 0.07, 0.36), { depth: t, ...e }), m);
  f.rotation.x = -Math.PI / 2;
  f.position.y = H - t - 0.035;
  const w = o(L - 0.07, W - 0.07, 0.36);
  w.holes.push(o(L - 0.26, W - 0.26, 0.28));
  const q = new T.Mesh(new T.ExtrudeGeometry(w, { depth: H - t - 0.1, ...e, bevelSize: 0.02, bevelThickness: 0.02 }), m);
  q.rotation.x = -Math.PI / 2;
  q.position.y = 0.02;
  g.add(f, q);
  return g;
}
export function makeDrive() {
  const alu = new T.MeshPhysicalMaterial({ color: 0x121315, metalness: 0, roughness: 0.55, specularIntensity: 0.4 }),
    steel = new T.MeshStandardMaterial({ color: 0xc9c9cb, metalness: 1, roughness: 0.26 }),
    ink = new T.MeshStandardMaterial({ color: 0x050505, roughness: 0.75, metalness: 0 }),
    paper = new T.MeshStandardMaterial({ color: 0xffffff, roughness: 0.6, emissive: 0xffffff, emissiveIntensity: 0.25 }),
    pcb = new T.MeshPhysicalMaterial({ color: 0xb4b4b8, roughness: 0.42, metalness: 0.15, clearcoat: 0.6 }),
    chip = new T.MeshStandardMaterial({ color: 0x17181a, roughness: 0.6, metalness: 0.1 }),
    gold = new T.MeshStandardMaterial({ color: 0x9a9a9c, metalness: 1, roughness: 0.28 }),
    blue = new T.MeshStandardMaterial({ color: 0xffffff, emissive: 0xffffff, emissiveIntensity: 1 }),
    plast = new T.MeshStandardMaterial({ color: 0x1b1c1e, roughness: 0.45 });
  const g = new T.Group(),
    L = 4.5,
    W = 1.9,
    part = {};
  const top = (part.top = new T.Group());
  top.add(shell(L, W, 0.44, 0.1, alu));
  const lg = new T.Group();
  PIECES.forEach((p) => {
    const s = new T.Shape(p.map(([x, y]) => new T.Vector2((x - 217) / 330, (199 - y) / 330)));
    lg.add(new T.Mesh(new T.ExtrudeGeometry(s, { depth: 0.02, bevelEnabled: false }), paper));
  });
  lg.rotation.x = -Math.PI / 2;
  lg.scale.setScalar(1.12);
  lg.position.set(-0.35, 0.442, 0);
  top.add(lg);
  const bot = (part.bot = new T.Group()),
    b = shell(L, W, 0.42, 0.1, alu);
  b.rotation.x = Math.PI;
  bot.add(b);
  const bd = (part.pcb = new T.Group());
  bd.add(R(4.0, 0.09, 1.46, 0.04, pcb));
  for (let i = 0; i < 9; i++) {
    const l = new T.Mesh(new T.BoxGeometry(0.5 + ((i * 37) % 11) / 9, 0.006, 0.022), gold);
    l.position.set(-1.2 + (i % 5) * 0.72, 0.049, -0.6 + ((i * 53) % 13) / 11);
    bd.add(l);
  }
  for (let i = 0; i < 4; i++) {
    const l = new T.Mesh(new T.BoxGeometry(0.34, 0.02, 0.13), gold);
    l.position.set(1.8, 0.05, -0.36 + i * 0.24);
    bd.add(l);
  }
  for (let i = 0; i < 10; i++) {
    const c = new T.Mesh(new T.BoxGeometry(0.13, 0.07, 0.07), i % 3 ? steel : gold);
    c.position.set(0.25 + (i % 5) * 0.23, 0.08, i < 5 ? 0.52 : -0.55);
    bd.add(c);
  }
  const led = new T.Mesh(new T.BoxGeometry(0.14, 0.08, 0.1), blue);
  led.position.set(-1.86, 0.08, 0.5);
  bd.add(led);
  const leg = (m, l, w) => {
    const q = new T.Group();
    q.add(R(l, 0.15, w, 0.03, m));
    for (let i = 0; i < 9; i++)
      for (const s of [-1, 1]) {
        const p = new T.Mesh(new T.BoxGeometry(l / 22, 0.05, 0.1), steel);
        p.position.set(-l / 2 + ((i + 0.7) * l) / 9.4, -0.055, s * (w / 2 + 0.03));
        q.add(p);
      }
    const d = new T.Mesh(new T.CylinderGeometry(0.045, 0.045, 0.01, 16), steel);
    d.position.set(-l / 2 + 0.13, 0.077, w / 2 - 0.13);
    q.add(d);
    return q;
  };
  const nand = (part.nand = leg(chip, 1.55, 0.98)),
    ctl = (part.ctl = leg(chip, 0.72, 0.72)),
    rom = (part.rom = leg(chip, 0.4, 0.4));
  const con = (part.con = new T.Group()),
    sh = new T.Shape();
  sh.moveTo(-0.6, -0.225);
  sh.lineTo(0.6, -0.225);
  sh.lineTo(0.6, 0.225);
  sh.lineTo(-0.6, 0.225);
  const h = new T.Path();
  h.moveTo(-0.55, -0.175);
  h.lineTo(0.55, -0.175);
  h.lineTo(0.55, 0.175);
  h.lineTo(-0.55, 0.175);
  sh.holes.push(h);
  const tube = new T.Mesh(new T.ExtrudeGeometry(sh, { depth: 1.75, bevelEnabled: false }), steel);
  tube.rotation.y = Math.PI / 2;
  con.add(tube);
  const tg = new T.Mesh(new T.BoxGeometry(1.65, 0.14, 1.06), plast);
  tg.position.set(0.82, 0.09, 0);
  con.add(tg);
  for (const z of [-0.28, 0.28]) {
    const q = new T.Mesh(new T.BoxGeometry(0.24, 0.012, 0.2), ink);
    q.position.set(1.05, 0.231, z);
    con.add(q);
  }
  for (let i = 0; i < 4; i++) {
    const q = new T.Mesh(new T.BoxGeometry(0.9, 0.012, 0.12), gold);
    q.position.set(1.1, 0.014, -0.36 + i * 0.24);
    con.add(q);
  }
  const scr = (part.scr = new T.Group());
  for (const [x, z] of [
    [-1.95, -0.66],
    [-1.95, 0.66],
    [1.95, -0.66],
    [1.95, 0.66],
  ]) {
    const q = new T.Group(),
      a = new T.Mesh(new T.CylinderGeometry(0.09, 0.09, 0.06, 20), steel),
      c = new T.Mesh(new T.CylinderGeometry(0.045, 0.04, 0.3, 14), steel);
    c.position.y = 0.16;
    q.add(a, c);
    q.position.set(x, 0, z);
    scr.add(q);
  }
  Object.values(part).forEach((p) => g.add(p));
  g.traverse((o) => {
    if (o.isMesh) o.castShadow = o.receiveShadow = true;
  });
  // e = 0 closed, 1 open. parts leave one after another, the way a watch comes apart
  const st = (e, a, b) => {
    const p = Math.min(1, Math.max(0, (e - a) / (b - a)));
    return p * p * (3 - 2 * p);
  };
  const set = (e, k = 1) => {
    part.top.position.y = 2.25 * k * st(e, 0, 0.62);
    part.nand.position.set(-0.85, 0.14 + 1.2 * k * st(e, 0.12, 0.75), 0);
    part.ctl.position.set(0.62, 0.14 + 0.92 * k * st(e, 0.2, 0.85), 0.02);
    part.rom.position.set(1.32, 0.14 + 0.7 * k * st(e, 0.28, 0.92), 0.02);
    part.pcb.position.y = 0.02;
    part.con.position.set(1.62 + 1.3 * st(e, 0.22, 0.9), 0, 0);
    part.bot.position.y = -1.15 * k * st(e, 0.1, 0.8);
    part.scr.position.y = -0.4 - 2.0 * k * st(e, 0.05, 0.8);
    part.scr.visible = e > 0.02;
  };
  set(0);
  return { group: g, part, set, mat: { alu, blue } };
}
export function studio(r, scene) {
  // a white room with a few brighter panels: gives the metal something to reflect
  const s = new T.Scene();
  s.background = new T.Color(0x6e6e70);
  const b = (w, h, x, y, z, i) => {
    const m = new T.Mesh(new T.PlaneGeometry(w, h), new T.MeshBasicMaterial({ color: new T.Color(0xffffff).multiplyScalar(i), side: T.DoubleSide }));
    m.position.set(x, y, z);
    m.lookAt(0, 0, 0);
    s.add(m);
  };
  b(10, 5, 0, 8, 2, 3);
  b(2, 9, -8, 2, 4, 5);
  b(2, 9, 8, 2, 3, 6);
  b(8, 2, 0, 2, -9, 4);
  b(12, 2.4, 0, 1.5, 9, 2.4);
  b(3, 3, 5, 6, 6, 4);
  const p = new T.PMREMGenerator(r);
  scene.environment = p.fromScene(s, 0.03).texture;
  p.dispose();
}
