/**
 * Scroll-driven exploded-watch stage for the Horology theme.
 *
 * Port of the AI Studio `WatchScrollStage` React component into a framework-free
 * module: same Three.js assembly, same scroll mapping, no React/Tailwind.
 *
 * This is the BUILD SOURCE. The shipped artefact is the committed bundle at
 * Themes/Horology/Content/js/horology-3d.min.js — the theme ships without a build
 * step, exactly like its hand-written CSS. Rebuild with `npm install && npm run
 * build` here, then copy dist/horology-3d.js over the theme file (keeping the
 * banner at the top of it).
 *
 * Markup lives in Themes/Horology/Views/Home/Index.cshtml; styles are the
 * `.horology-stage` block at the end of Content/css/horology.css.
 */
import * as THREE from 'three';
import { OrbitControls } from 'three/examples/jsm/controls/OrbitControls.js';
import { RoomEnvironment } from 'three/examples/jsm/environments/RoomEnvironment.js';
import { RectAreaLightUniformsLib } from 'three/examples/jsm/lights/RectAreaLightUniformsLib.js';
import { FINISH_PRESETS } from './watches';
import {
  clamp01,
  computeActiveChapterIndex,
  computeCameraOrbit,
  computeExplosionFromScroll,
  computeLayerOffsets,
  type WatchLayerKey,
} from './watchLogic';
import { createContactShadowTexture } from './proceduralTextures';
import { buildWatchAssembly } from './watchAssembly';
import { CHAPTERS, type Locale } from './chapters';

// Rough extents of the built watch, used to frame it on portrait viewports:
// the half-width of the case plus its crown and pushers (watchAssembly puts the
// crown at x=1.98), and half the total front-to-back travel of the exploded
// layers (crystal +3.65 to bracelet -3.05 in watchLogic's offsets).
const WATCH_HALF_WIDTH = 2.1;
const EXPLODED_HALF_DEPTH = 3.35;

const LAYER_KEYS: WatchLayerKey[] = [
  'crystal',
  'bezel',
  'hands',
  'dial',
  'movement',
  'caseMiddle',
  'caseback',
  'bracelet',
];

const _camTargetPos = new THREE.Vector3();

function currentLocale(): Locale {
  return (document.documentElement.lang || 'en').toLowerCase().startsWith('ar') ? 'ar' : 'en';
}

function detectSoftwareGl(): boolean {
  try {
    const probe = document.createElement('canvas');
    const gl = (probe.getContext('webgl2') || probe.getContext('webgl')) as
      | WebGL2RenderingContext
      | WebGLRenderingContext
      | null;
    if (!gl) return true;
    const ext = gl.getExtension('WEBGL_debug_renderer_info');
    const param = ext ? ext.UNMASKED_RENDERER_WEBGL : gl.RENDERER;
    const gpu = String(gl.getParameter(param) || '');
    gl.getExtension('WEBGL_lose_context')?.loseContext();
    return /SwiftShader|llvmpipe|softpipe|Software|Basic Render/i.test(gpu);
  } catch {
    return true;
  }
}

export function initHorology3d(): void {
  const section = document.querySelector<HTMLElement>('[data-horology-3d]');
  if (!section || section.dataset.horology3dReady === 'true') return;
  const sticky = section.querySelector<HTMLElement>('.horology-stage__sticky');
  const mount = section.querySelector<HTMLElement>('.horology-stage__canvas');
  if (!sticky || !mount) return;

  section.dataset.horology3dReady = 'true';
  // A bfcache restore re-runs this function on the same markup: drop any canvas
  // the previous renderer left behind before mounting a new one.
  mount.textContent = '';

  const locale = currentLocale();
  const chapters = CHAPTERS[locale];
  const titlePreEl = section.querySelector<HTMLElement>('[data-chapter-title-pre]');
  const titleEmEl = section.querySelector<HTMLElement>('[data-chapter-title-em]');
  const eyebrowEl = section.querySelector<HTMLElement>('[data-chapter-eyebrow]');
  const codeEl = section.querySelector<HTMLElement>('[data-chapter-code]');
  const subtitleEl = section.querySelector<HTMLElement>('[data-chapter-subtitle]');
  const dotsWrap = section.querySelector<HTMLElement>('[data-chapter-dots]');
  const liveEl = section.querySelector<HTMLElement>('[data-chapter-live]');

  let chapterIndex = 0;
  const dots: HTMLElement[] = [];

  if (dotsWrap) {
    chapters.forEach((chapter, index) => {
      const dot = document.createElement('button');
      dot.type = 'button';
      dot.className = 'horology-stage__dot';
      dot.setAttribute('aria-label', `${chapters.length > 0 ? (index + 1) : ''} ${chapter.eyebrow}`);
      dot.addEventListener('click', () => jumpToChapter(index));
      dotsWrap.appendChild(dot);
      dots.push(dot);
    });
  }

  function applyChapter(index: number): void {
    chapterIndex = index;
    const chapter = chapters[index] ?? chapters[0];
    if (titlePreEl) titlePreEl.textContent = chapter.titlePre;
    if (titleEmEl) titleEmEl.textContent = chapter.titleEm;
    if (eyebrowEl) eyebrowEl.textContent = chapter.eyebrow;
    if (codeEl) codeEl.textContent = chapter.code;
    if (subtitleEl) subtitleEl.textContent = chapter.subtitle;
    if (liveEl) liveEl.textContent = `${chapter.code} — ${chapter.eyebrow}`;
    section!.dataset.chapter = chapter.code;
    dots.forEach((dot, i) => {
      dot.setAttribute('aria-current', i === index ? 'step' : 'false');
    });
  }

  // The runway is the section height minus the *viewport* height, because the CSS
  // sizes the section in viewport units (100dvh of pinned stage + N dvh of
  // travel). Subtracting the sticky box's height instead would overstate the
  // travel by exactly the header offset, so progress would only reach 1 after the
  // stage had unpinned and the copy card had slid under the header.
  function travelDistance(): number {
    const rect = section!.getBoundingClientRect();
    return Math.max(1, rect.height - window.innerHeight);
  }

  function scrollProgress(): number {
    const rect = section!.getBoundingClientRect();
    return clamp01(-rect.top / travelDistance());
  }

  function jumpToChapter(index: number): void {
    const ratios = [0.02, 0.22, 0.4, 0.58, 0.76, 0.96];
    const ratio = ratios[index] ?? 0;
    const rect = section!.getBoundingClientRect();
    window.scrollTo({
      top: window.scrollY + rect.top + travelDistance() * ratio,
      behavior: 'smooth',
    });
  }

  applyChapter(0);

  let progress = scrollProgress();
  const onScroll = () => {
    progress = scrollProgress();
    applyChapter(computeActiveChapterIndex(progress));
  };
  window.addEventListener('scroll', onScroll, { passive: true });
  window.addEventListener('resize', onScroll, { passive: true });

  const isSoftwareGl = detectSoftwareGl();

  let renderer: THREE.WebGLRenderer;
  try {
    renderer = new THREE.WebGLRenderer({
      antialias: !isSoftwareGl,
      powerPreference: 'high-performance',
      alpha: true,
    });
  } catch {
    section.classList.add('horology-stage--no-webgl');
    section.dataset.horology3dError = 'webgl-unavailable';
    return;
  }

  const width = sticky.clientWidth || window.innerWidth;
  const height = sticky.clientHeight || window.innerHeight;

  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.15;
  renderer.setPixelRatio(isSoftwareGl ? 1 : Math.min(window.devicePixelRatio, 2));
  renderer.setSize(width, height);
  renderer.shadowMap.enabled = !isSoftwareGl;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  renderer.domElement.style.display = 'block';
  renderer.domElement.style.width = '100%';
  renderer.domElement.style.height = '100%';
  mount.appendChild(renderer.domElement);
  section.classList.add('horology-stage--webgl');
  // The class is what gives the section its scroll runway, so re-measure the
  // progress the copy is derived from once it is applied.
  progress = scrollProgress();
  applyChapter(computeActiveChapterIndex(progress));

  const handleContextLost = (e: Event) => {
    e.preventDefault();
    section.dataset.horology3dError = 'context-lost';
  };
  const handleContextRestored = () => {
    delete section.dataset.horology3dError;
  };
  renderer.domElement.addEventListener('webglcontextlost', handleContextLost);
  renderer.domElement.addEventListener('webglcontextrestored', handleContextRestored);

  const scene = new THREE.Scene();
  const pmremGenerator = new THREE.PMREMGenerator(renderer);
  const envTarget = pmremGenerator.fromScene(new RoomEnvironment(), 0.04);
  scene.environment = envTarget.texture;
  pmremGenerator.dispose();

  const camera = new THREE.PerspectiveCamera(40, width / height, 0.1, 100);
  camera.position.set(2.4, 1.4, 8.4);

  const controls = new OrbitControls(camera, renderer.domElement);
  controls.enableZoom = false;
  controls.enablePan = false;
  controls.enableDamping = !isSoftwareGl;
  controls.dampingFactor = 0.07;
  controls.minPolarAngle = 0.35;
  controls.maxPolarAngle = Math.PI - 0.35;
  // OrbitControls forces touch-action:none, which would trap vertical scroll on
  // phones: this section is 3-4 screens tall and the page must keep scrolling.
  renderer.domElement.style.touchAction = 'pan-y';

  let userOrbiting = false;
  let orbitResumeTimer = 0;
  controls.addEventListener('start', () => {
    userOrbiting = true;
    clearTimeout(orbitResumeTimer);
  });
  // Hand the camera back to the scroll narrative once the visitor stops
  // inspecting the watch, so the stage never dead-ends in a manual orbit.
  controls.addEventListener('end', () => {
    clearTimeout(orbitResumeTimer);
    orbitResumeTimer = window.setTimeout(() => {
      userOrbiting = false;
    }, 3000);
  });

  const hemiLight = new THREE.HemisphereLight(0xc2d8f2, 0x161412, 0.85);
  scene.add(hemiLight);

  const keyLight = new THREE.DirectionalLight(0xfff1dc, 2.2);
  keyLight.position.set(5, 7, 6);
  keyLight.castShadow = !isSoftwareGl;
  keyLight.shadow.mapSize.set(1024, 1024);
  keyLight.shadow.camera.near = 1;
  keyLight.shadow.camera.far = 22;
  const d = 5;
  keyLight.shadow.camera.left = -d;
  keyLight.shadow.camera.right = d;
  keyLight.shadow.camera.top = d;
  keyLight.shadow.camera.bottom = -d;
  keyLight.shadow.bias = -0.0005;
  keyLight.shadow.normalBias = 0.02;
  scene.add(keyLight);

  const rimLight = new THREE.DirectionalLight(0xb2cef8, 1.45);
  rimLight.position.set(-5, 3, -5);
  scene.add(rimLight);

  if (!isSoftwareGl) {
    RectAreaLightUniformsLib.init();
    const softboxTop = new THREE.RectAreaLight(0xfff7ea, 3.5, 6, 2.5);
    softboxTop.position.set(0, 6, 3);
    softboxTop.lookAt(0, 0, 0);
    scene.add(softboxTop);

    const softboxSide = new THREE.RectAreaLight(0xd6e4ff, 2.2, 3, 5);
    softboxSide.position.set(-6, 1, 2);
    softboxSide.lookAt(0, 0, 0);
    scene.add(softboxSide);
  }

  const shadowTex = createContactShadowTexture();
  const shadowGeo = new THREE.PlaneGeometry(7.5, 7.5);
  const shadowMat = new THREE.MeshBasicMaterial({
    map: shadowTex,
    transparent: true,
    opacity: 0.52,
    depthWrite: false,
  });
  const shadowPlane = new THREE.Mesh(shadowGeo, shadowMat);
  shadowPlane.rotation.x = -Math.PI / 2;
  shadowPlane.position.y = -3.05;
  scene.add(shadowPlane);

  const plinthRingGeo = new THREE.RingGeometry(2.45, 2.5, 64);
  const plinthRingMat = new THREE.MeshBasicMaterial({
    color: 0xe2856b,
    transparent: true,
    opacity: 0.25,
    side: THREE.DoubleSide,
  });
  const plinthRing = new THREE.Mesh(plinthRingGeo, plinthRingMat);
  plinthRing.rotation.x = -Math.PI / 2;
  plinthRing.position.y = -3.08;
  scene.add(plinthRing);

  const maxAniso = renderer.capabilities.getMaxAnisotropy();
  const assembly = buildWatchAssembly(FINISH_PRESETS.titanium, isSoftwareGl, maxAniso);
  scene.add(assembly.root);

  if (!isSoftwareGl) renderer.compile(scene, camera);

  const handleResize = () => {
    const w = sticky.clientWidth || window.innerWidth;
    const h = sticky.clientHeight || window.innerHeight;
    camera.aspect = w / h;
    camera.updateProjectionMatrix();
    renderer.setSize(w, h);
  };
  window.addEventListener('resize', handleResize);

  const prefersReducedMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

  const startMs = performance.now();
  let prevMs = startMs;
  let currentExplosion = 0;
  let currentAzimuth = 0.32;
  let currentPolar = 1.32;
  // Start already framed for the viewport: the damped approach would otherwise
  // spend the first seconds zoomed in on a phone.
  let currentRadius = 8.4 * (window.innerWidth < 768 ? 1.4 : 1);
  let currentTargetX = -0.65;
  let frameId = 0;
  let disposed = false;

  const afterDraw = (cb: () => void) => {
    const gl = renderer.getContext() as WebGL2RenderingContext;
    if (!gl || typeof gl.fenceSync !== 'function') {
      frameId = window.setTimeout(cb, 80);
      return;
    }
    const sync = gl.fenceSync(gl.SYNC_GPU_COMMANDS_COMPLETE, 0);
    gl.flush();
    const poll = () => {
      if (disposed) {
        if (sync) gl.deleteSync(sync);
        return;
      }
      const state = sync && gl.getSyncParameter(sync, gl.SYNC_STATUS);
      if (state === gl.UNSIGNALED) {
        frameId = window.setTimeout(poll, 5);
      } else {
        if (sync) gl.deleteSync(sync);
        frameId = window.setTimeout(cb, 80);
      }
    };
    frameId = window.setTimeout(poll, 5);
  };

  const tick = () => {
    if (disposed) return;

    const nowMs = performance.now();
    const delta = Math.min((nowMs - prevMs) / 1000, 0.1);
    prevMs = nowMs;
    const elapsed = (nowMs - startMs) / 1000;

    const targetExplosion = computeExplosionFromScroll(progress);

    if (prefersReducedMotion) {
      currentExplosion = targetExplosion;
    } else {
      currentExplosion = THREE.MathUtils.damp(currentExplosion, targetExplosion, 8.5, delta);
    }

    const offsets = computeLayerOffsets(currentExplosion);
    for (const key of LAYER_KEYS) {
      const layerObj = assembly.layers[key];
      const off = offsets[key];
      layerObj.position.z = off.z;
      layerObj.position.y = off.y;
    }

    assembly.root.position.y = prefersReducedMotion
      ? 0.08
      : 0.08 + Math.sin(elapsed * 1.1) * 0.04;
    assembly.updateMovement(prefersReducedMotion ? 0 : elapsed, currentExplosion);

    if (!userOrbiting) {
      const orbit = computeCameraOrbit(progress, null);
      const dampRate = prefersReducedMotion ? 40 : 5.5;
      // Portrait viewports get the camera fitted to the *exploded* assembly
      // rather than to the closed watch. The stack is ~6.7 world units deep along
      // z, and a z-offset projects onto screen width as sin(azimuth) — so the
      // profile chapters (azimuth ~1.35, the ones where the layers are furthest
      // apart) need roughly twice the distance the export's 16:9 framing assumed.
      // A fixed multiplier either crops those chapters or shrinks the hero shot;
      // deriving it from the spread keeps every chapter whole. The subject is
      // also nudged down, out from under the copy card.
      const isPhone = window.innerWidth < 768;
      const halfWidth = WATCH_HALF_WIDTH + EXPLODED_HALF_DEPTH * currentExplosion * Math.abs(Math.sin(currentAzimuth));
      const hHalfFov = Math.atan(Math.tan(THREE.MathUtils.degToRad(camera.fov) / 2) * camera.aspect);
      const fittedRadius = (halfWidth * 1.08) / Math.tan(hHalfFov);
      const desiredRadius = isPhone ? Math.max(orbit.radius, fittedRadius) : orbit.radius;
      currentAzimuth = THREE.MathUtils.damp(currentAzimuth, orbit.azimuth, dampRate, delta);
      currentPolar = THREE.MathUtils.damp(currentPolar, orbit.polar, dampRate, delta);
      currentRadius = THREE.MathUtils.damp(currentRadius, desiredRadius, dampRate, delta);
      const dirSign = document.documentElement.dir === 'rtl' ? -1 : 1;
      const desiredTargetX = window.innerWidth >= 1024 ? orbit.targetX * dirSign : 0;
      const desiredTargetY = isPhone ? orbit.targetY + 0.3 : orbit.targetY;
      currentTargetX = THREE.MathUtils.damp(currentTargetX, desiredTargetX, dampRate, delta);

      const sinP = Math.sin(currentPolar);
      _camTargetPos.set(
        currentRadius * sinP * Math.sin(currentAzimuth) + currentTargetX,
        currentRadius * Math.cos(currentPolar) + desiredTargetY,
        currentRadius * sinP * Math.cos(currentAzimuth),
      );
      camera.position.copy(_camTargetPos);
      camera.lookAt(currentTargetX, desiredTargetY, 0);
    } else {
      controls.update();
    }

    renderer.render(scene, camera);

    if (isSoftwareGl) {
      afterDraw(tick);
    } else {
      frameId = requestAnimationFrame(tick);
    }
  };

  tick();

  const teardown = () => {
    disposed = true;
    cancelAnimationFrame(frameId);
    clearTimeout(frameId);
    clearTimeout(orbitResumeTimer);
    window.removeEventListener('scroll', onScroll);
    window.removeEventListener('resize', onScroll);
    window.removeEventListener('resize', handleResize);
    controls.dispose();
    assembly.dispose();
    shadowTex.dispose();
    shadowGeo.dispose();
    shadowMat.dispose();
    plinthRingGeo.dispose();
    plinthRingMat.dispose();
    envTarget.dispose();
    renderer.dispose();
    if (renderer.domElement.parentNode === mount) mount.removeChild(renderer.domElement);
  };

  window.addEventListener('pagehide', (event) => {
    const persisted = (event as PageTransitionEvent).persisted;
    teardown();
    // Only a bfcache-frozen document needs a fresh mount on restore; a real
    // unload is about to discard the document anyway.
    if (persisted) section!.dataset.horology3dReady = 'false';
  });
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initHorology3d, { once: true });
} else {
  initHorology3d();
}

// Back/forward cache: the stage tears itself down on a persisted pagehide, so a
// restored document mounts a fresh renderer instead of showing a dead canvas.
window.addEventListener('pageshow', (event) => {
  if ((event as PageTransitionEvent).persisted) initHorology3d();
});
