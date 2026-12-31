// The drive in the hero. The hero holds still while you scroll. The drive opens and grows inside it,
// draws a line to each label, and then the page moves on.
import * as T from 'three';
import { makeDrive, studio } from './drive.js';

const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
const clamp = (v) => Math.min(1, Math.max(0, v));
const smooth = (p) => p * p * (3 - 2 * p);
const mix = (a, b, p) => a + (b - a) * p;

// Starts the scene inside the hero and returns a function that stops it.
export function startScene(track) {
  const hero = track.querySelector('.hero');
  const words = track.querySelector('.words');
  const title = words.querySelector('h1');
  const canvas = track.querySelector('canvas');
  const lines = track.querySelector('#lines');
  const labels = [...track.querySelectorAll('.labels li')];
  const root = document.documentElement;
  const wide = matchMedia('(min-width: 960px)');
  const renderer = new T.WebGLRenderer({ canvas, antialias: true, alpha: true }); // throws without WebGL: the picture stays
  renderer.toneMapping = T.ACESFilmicToneMapping;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = T.PCFShadowMap;
  const scene = new T.Scene();
  const camera = new T.PerspectiveCamera(28, 1, 0.1, 400);
  studio(renderer, scene);
  scene.environmentIntensity = 0.8;
  const key = new T.DirectionalLight(0xffffff, 2.2);
  key.position.set(-8, 26, 10);
  key.castShadow = true;
  key.shadow.mapSize.set(1024, 1024);
  key.shadow.normalBias = 0.05;
  key.shadow.radius = 5;
  Object.assign(key.shadow.camera, { left: -9, right: 9, top: 9, bottom: -9, near: 1, far: 60 });
  scene.add(key);
  const drive = makeDrive();
  // only the shadow of this floor is drawn, so the drive stands on the page itself
  const floor = new T.Mesh(new T.PlaneGeometry(60, 60), new T.ShadowMaterial({ color: 0x000000, opacity: 0.16 }));
  floor.rotation.x = -Math.PI / 2;
  floor.receiveShadow = true;
  scene.add(drive.group, floor);

  // the part each label belongs to, and the point on it where the line starts
  const targets = [
    ['nand', [-0.5, 0.05, 0.4]],
    ['ctl', [0.2, 0.06, 0.2]],
    ['pcb', [1.5, 0, 0.72]],
  ];
  const svg = (name) => lines.appendChild(document.createElementNS('http://www.w3.org/2000/svg', name));
  const marks = targets.map(() => {
    const path = svg('path');
    const dot = svg('circle');
    path.setAttribute('pathLength', 100);
    dot.setAttribute('r', 5);
    return { path, dot };
  });

  const VIEW = new T.Vector3(-5.4, 8.4, 15.6).normalize();
  const TAN = Math.tan(T.MathUtils.degToRad(14));
  const point = new T.Vector3();
  let W = 0;
  let H = 0;
  let rise = 0; // how far the headline moves up
  let closed; // where the closed drive sits, and how big it is
  let opened;
  let spots; // where each line ends
  let last = '';
  const measure = () => {
    W = hero.clientWidth;
    H = hero.clientHeight;
    root.style.setProperty('--hero', `${hero.offsetHeight + 2 * parseFloat(getComputedStyle(hero).marginTop)}px`);
    renderer.setPixelRatio(Math.min(devicePixelRatio, 2));
    renderer.setSize(W, H, false);
    // offsetTop ignores the transforms used by the animation, so this can run at any moment
    const wordsEnd = words.offsetTop + words.offsetHeight;
    const titleTop = words.offsetTop + title.offsetTop;
    const top = wide.matches ? 34 : 62; // the headline ends up level with, or just under, the logo
    rise = still ? 0 : Math.max(0, titleTop - top);
    const free = Math.max(150, H - wordsEnd);
    const size = Math.min((W * 0.86) / 6.7, free / 2.9, 96);
    closed = { x: W / 2, y: wordsEnd + free * 0.5, unit: size };
    spots = labels.map((li) => {
      let x = li.offsetLeft;
      let y = li.offsetTop;
      if (li.offsetParent !== hero) {
        x += li.offsetParent.offsetLeft;
        y += li.offsetParent.offsetTop;
      }
      return { x, y, w: li.offsetWidth, h: li.offsetHeight };
    });
    const y0 = still ? wordsEnd : top + title.offsetHeight + 8;
    const y1 = wide.matches ? H - 22 : Math.min(...spots.map((q) => q.y)) - 22;
    const room = wide.matches ? W - 2 * 250 : W * 0.94;
    opened = { x: W / 2, y: (y0 + y1) / 2, unit: Math.min(room / 7.4, (y1 - y0) / 6.5, 104) };
    last = '';
  };

  function draw(open, time) {
    const move = smooth(clamp(open / 0.75));
    const unit = mix(closed.unit, opened.unit, move); // pixels for one unit of the model
    const far = H / (2 * unit * TAN);
    drive.set(open);
    drive.group.rotation.y = 0.05 * Math.sin(time * 0.5);
    drive.group.position.y = 0.05 * Math.sin(time * 0.8);
    floor.position.y = mix(-0.75, -3.3, open);
    camera.aspect = W / H;
    camera.far = far + 60;
    camera.position.copy(VIEW).multiplyScalar(far);
    camera.lookAt(0, 0, 0);
    // the plug sticks out to the right, so the model sits a little left of the middle
    const cx = mix(closed.x, opened.x, move) - mix(0.75, 0.9, move) * unit;
    const cy = mix(closed.y, opened.y, move);
    camera.setViewOffset(W, H, W / 2 - cx, H / 2 - cy, W, H);
    camera.updateMatrixWorld();
    renderer.render(scene, camera);

    marks.forEach(({ path, dot }, i) => {
      const [part, at] = targets[i];
      drive.part[part].localToWorld(point.set(...at)).project(camera);
      const x = ((point.x + 1) / 2) * W;
      const y = ((1 - point.y) / 2) * H;
      const s = spots[i];
      const q = smooth(clamp((open - 0.62 - i * 0.09) / 0.19));
      let d;
      if (wide.matches) {
        const left = i === 0;
        const ex = left ? s.x + s.w : s.x;
        const ey = s.y + s.h / 2;
        d = `M${x} ${y} L${left ? ex + 40 : ex - 40} ${ey} H${ex}`;
      } else {
        // on phones the labels are a list: every line comes down first, and the later ones pass behind the rows above
        const top = Math.min(...spots.map((k) => k.y));
        const row = s.w > W * 0.6;
        const ex = row ? W * (0.4 + 0.22 * i) : s.x + s.w / 2;
        const turn = top - 30 + (row ? 0 : i * 6);
        const bend = Math.sign(ex - x) * Math.min(12, Math.abs(ex - x) / 2);
        d = `M${x} ${y} V${turn} L${x + bend} ${turn + 12} H${ex} V${s.y}`;
      }
      path.setAttribute('d', d);
      path.style.strokeDashoffset = 101 * (1 - q);
      path.style.opacity = dot.style.opacity = q > 0.01 ? 1 : 0;
      dot.setAttribute('cx', x);
      dot.setAttribute('cy', y);
      labels[i].style.opacity = q;
      labels[i].style.transform = `translateY(${20 * (1 - q)}px)`;
    });
  }

  let visible = true;
  const seen = new IntersectionObserver(([e]) => (visible = e.isIntersecting));
  const size = new ResizeObserver(measure);
  seen.observe(hero);
  size.observe(hero);
  document.fonts.ready.then(measure);
  if (!still) root.classList.add('live');
  measure();

  let open = 0;
  let id = 0;
  const frame = (ms) => {
    id = requestAnimationFrame(frame);
    if (!visible || document.hidden || !W) return;
    // how far the hero has been held: 0 when it stops, 1 when it lets go. The drive is fully open at 0.8
    const stop = parseFloat(getComputedStyle(hero).top) || 0;
    const held = (stop - track.getBoundingClientRect().top) / Math.max(1, track.offsetHeight - hero.offsetHeight);
    const goal = still ? 1 : smooth(clamp(held / 0.8));
    open += (goal - open) * (still ? 1 : 0.12); // trail the wheel a little, so it glides
    if (Math.abs(goal - open) < 0.0005) open = goal;
    // phones only redraw when something changes, to save battery; wider screens keep a slow drift
    const drift = wide.matches && !still ? ms / 1000 : 0;
    const now = `${open.toFixed(4)} ${drift}`;
    if (now === last) return;
    last = now;
    if (!still) {
      hero.style.setProperty('--o', open);
      hero.style.setProperty('--rise', rise * smooth(clamp((open - 0.08) / 0.5)));
      hero.classList.toggle('gone', open > 0.32);
    }
    draw(open, drift);
    hero.classList.add('drawn');
  };
  id = requestAnimationFrame(frame);

  return () => {
    cancelAnimationFrame(id);
    seen.disconnect();
    size.disconnect();
    lines.replaceChildren();
    root.classList.remove('live');
    hero.classList.remove('drawn', 'gone');
    renderer.dispose();
  };
}
