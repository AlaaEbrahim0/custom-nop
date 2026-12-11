import * as THREE from 'three';
import type { WatchFinishPreset } from '../data/watches';
import type { WatchLayerKey } from '../utils/watchLogic';
import {
  createBezelTachymeterTexture,
  createBrushedMetalBumpTexture,
  createCotesDeGeneveTexture,
  createDialTexture,
} from './proceduralTextures';

export interface WatchAssemblyHandle {
  root: THREE.Group;
  layers: Record<WatchLayerKey, THREE.Group>;
  animatedParts: {
    hourHand: THREE.Object3D;
    minuteHand: THREE.Object3D;
    secondHand: THREE.Object3D;
    subHands: THREE.Object3D[];
    gears: Array<{ mesh: THREE.Object3D; ratio: number }>;
    balanceWheel: THREE.Object3D;
    rotor: THREE.Object3D;
  };
  applyFinish: (preset: WatchFinishPreset) => void;
  setHighlightedLayer: (layerKey: WatchLayerKey | null) => void;
  updateMovement: (elapsedSeconds: number, explosionFactor: number) => void;
  dispose: () => void;
}

function createSpurGearGeometry(
  teeth: number,
  outerRadius: number,
  rootRadius: number,
  boreRadius: number,
  depth: number,
): THREE.ExtrudeGeometry {
  const shape = new THREE.Shape();
  const step = (Math.PI * 2) / teeth;

  for (let i = 0; i < teeth; i++) {
    const a0 = i * step;
    const a1 = a0 + step * 0.18;
    const a2 = a0 + step * 0.32;
    const a3 = a0 + step * 0.68;
    const a4 = a0 + step * 0.82;

    const p0x = Math.cos(a0) * rootRadius;
    const p0y = Math.sin(a0) * rootRadius;
    if (i === 0) shape.moveTo(p0x, p0y);
    else shape.lineTo(p0x, p0y);

    shape.lineTo(Math.cos(a1) * rootRadius, Math.sin(a1) * rootRadius);
    shape.lineTo(Math.cos(a2) * outerRadius, Math.sin(a2) * outerRadius);
    shape.lineTo(Math.cos(a3) * outerRadius, Math.sin(a3) * outerRadius);
    shape.lineTo(Math.cos(a4) * rootRadius, Math.sin(a4) * rootRadius);
  }
  shape.closePath();

  if (boreRadius > 0.02) {
    const hole = new THREE.Path();
    hole.absarc(0, 0, boreRadius, 0, Math.PI * 2, true);
    shape.holes.push(hole);

    // Add 4 lightweight skeleton cutouts if gear is large enough
    if (rootRadius - boreRadius > 0.16) {
      const midR = (rootRadius + boreRadius) * 0.52;
      const spokeR = (rootRadius - boreRadius) * 0.24;
      for (let s = 0; s < 4; s++) {
        const sa = (s / 4) * Math.PI * 2;
        const cutout = new THREE.Path();
        cutout.absarc(
          Math.cos(sa) * midR,
          Math.sin(sa) * midR,
          spokeR,
          0,
          Math.PI * 2,
          true,
        );
        shape.holes.push(cutout);
      }
    }
  }

  const geo = new THREE.ExtrudeGeometry(shape, {
    depth,
    bevelEnabled: true,
    bevelSegments: 2,
    steps: 1,
    bevelSize: 0.006,
    bevelThickness: 0.006,
  });
  geo.center();
  return geo;
}

function createDauphineHandGeometry(length: number, baseWidth: number): THREE.ExtrudeGeometry {
  const shape = new THREE.Shape();
  shape.moveTo(0, -length * 0.22);
  shape.lineTo(baseWidth * 0.55, 0);
  shape.lineTo(baseWidth * 0.14, length);
  shape.lineTo(-baseWidth * 0.14, length);
  shape.lineTo(-baseWidth * 0.55, 0);
  shape.closePath();

  const geo = new THREE.ExtrudeGeometry(shape, {
    depth: 0.018,
    bevelEnabled: true,
    bevelSegments: 2,
    steps: 1,
    bevelSize: 0.005,
    bevelThickness: 0.005,
  });
  return geo;
}

function createLugGeometry(): THREE.ExtrudeGeometry {
  const shape = new THREE.Shape();
  shape.moveTo(-0.22, 0);
  shape.lineTo(0.22, 0);
  shape.quadraticCurveTo(0.18, 0.42, 0.11, 0.62);
  shape.lineTo(-0.11, 0.62);
  shape.quadraticCurveTo(-0.18, 0.42, -0.22, 0);
  shape.closePath();

  return new THREE.ExtrudeGeometry(shape, {
    depth: 0.24,
    bevelEnabled: true,
    bevelSegments: 3,
    steps: 1,
    bevelSize: 0.025,
    bevelThickness: 0.025,
  });
}

function createRotorGeometry(): THREE.ExtrudeGeometry {
  const shape = new THREE.Shape();
  const outer = 1.24;
  const inner = 0.34;
  shape.absarc(0, 0, outer, -Math.PI * 0.88, -Math.PI * 0.12, false);
  shape.absarc(0, 0, inner, -Math.PI * 0.12, -Math.PI * 0.88, true);
  shape.closePath();

  // Skeleton cutouts inside rotor
  for (const angle of [-Math.PI * 0.68, -Math.PI * 0.5, -Math.PI * 0.32]) {
    const hole = new THREE.Path();
    hole.absarc(Math.cos(angle) * 0.72, Math.sin(angle) * 0.72, 0.14, 0, Math.PI * 2, true);
    shape.holes.push(hole);
  }

  return new THREE.ExtrudeGeometry(shape, {
    depth: 0.045,
    bevelEnabled: true,
    bevelSegments: 2,
    steps: 1,
    bevelSize: 0.008,
    bevelThickness: 0.008,
  });
}

function createBridgeGeometry(points: Array<[number, number]>, depth = 0.06): THREE.ExtrudeGeometry {
  const shape = new THREE.Shape();
  points.forEach(([x, y], idx) => {
    if (idx === 0) shape.moveTo(x, y);
    else shape.lineTo(x, y);
  });
  shape.closePath();
  const geo = new THREE.ExtrudeGeometry(shape, {
    depth,
    bevelEnabled: true,
    bevelSegments: 2,
    steps: 1,
    bevelSize: 0.01,
    bevelThickness: 0.01,
  });
  return geo;
}

export function buildWatchAssembly(
  initialPreset: WatchFinishPreset,
  isSoftwareGl: boolean,
  maxAnisotropy: number,
): WatchAssemblyHandle {
  const disposables: Array<{ dispose: () => void }> = [];
  const track = <T extends { dispose: () => void }>(item: T): T => {
    disposables.push(item);
    return item;
  };

  const root = new THREE.Group();
  root.name = 'HolologyWatchRoot';

  const layers: Record<WatchLayerKey, THREE.Group> = {
    crystal: new THREE.Group(),
    bezel: new THREE.Group(),
    hands: new THREE.Group(),
    dial: new THREE.Group(),
    movement: new THREE.Group(),
    caseMiddle: new THREE.Group(),
    caseback: new THREE.Group(),
    bracelet: new THREE.Group(),
  };

  Object.entries(layers).forEach(([key, grp]) => {
    grp.name = `layer_${key}`;
    root.add(grp);
  });

  // Shared procedural textures
  const brushedBump = track(createBrushedMetalBumpTexture(maxAnisotropy));
  const cotesTex = createCotesDeGeneveTexture(maxAnisotropy);
  track(cotesTex.map);
  track(cotesTex.bumpMap);

  let currentDialTex = createDialTexture(initialPreset, maxAnisotropy);
  let currentBezelTex = createBezelTachymeterTexture(initialPreset, maxAnisotropy);

  // Calibrated PBR materials
  const caseMetalMat = track(
    new THREE.MeshPhysicalMaterial({
      color: initialPreset.caseColor,
      metalness: initialPreset.metalness,
      roughness: initialPreset.roughness,
      bumpMap: brushedBump,
      bumpScale: 0.003,
      clearcoat: 0.28,
      clearcoatRoughness: 0.16,
    }),
  );

  const polishedMetalMat = track(
    new THREE.MeshPhysicalMaterial({
      color: initialPreset.caseColor,
      metalness: 0.98,
      roughness: 0.08,
      clearcoat: 0.6,
      clearcoatRoughness: 0.08,
    }),
  );

  const bezelMetalMat = track(
    new THREE.MeshPhysicalMaterial({
      color: initialPreset.bezelColor,
      metalness: initialPreset.metalness,
      roughness: Math.max(0.12, initialPreset.roughness - 0.06),
      clearcoat: 0.45,
      clearcoatRoughness: 0.12,
    }),
  );

  const bezelInsertMat = track(
    new THREE.MeshStandardMaterial({
      color: 0xffffff,
      map: currentBezelTex,
      roughness: 0.22,
      metalness: 0.4,
      polygonOffset: true,
      polygonOffsetFactor: -1,
      polygonOffsetUnits: -1,
    }),
  );

  const dialMat = track(
    new THREE.MeshStandardMaterial({
      color: 0xffffff,
      map: currentDialTex,
      roughness: 0.38,
      metalness: 0.28,
    }),
  );

  const handMat = track(
    new THREE.MeshPhysicalMaterial({
      color: initialPreset.handColor,
      metalness: 0.95,
      roughness: 0.12,
      clearcoat: 0.5,
    }),
  );

  const secondHandMat = track(
    new THREE.MeshPhysicalMaterial({
      color: initialPreset.secondHandColor,
      metalness: 0.9,
      roughness: 0.16,
    }),
  );

  const sapphireMat = track(
    new THREE.MeshPhysicalMaterial({
      color: 0xeef6ff,
      metalness: 0,
      roughness: 0.04,
      transmission: isSoftwareGl ? 0 : 0.92,
      transparent: true,
      opacity: isSoftwareGl ? 0.22 : 1,
      ior: 1.77,
      thickness: 0.35,
      clearcoat: 1.0,
      clearcoatRoughness: 0.04,
      depthWrite: false,
      side: THREE.DoubleSide,
    }),
  );

  const brassGearMat = track(
    new THREE.MeshPhysicalMaterial({
      color: 0xd9b166,
      metalness: 0.96,
      roughness: 0.18,
      anisotropy: 0.65,
    }),
  );

  const steelGearMat = track(
    new THREE.MeshStandardMaterial({
      color: 0xc8cdd4,
      metalness: 0.94,
      roughness: 0.22,
    }),
  );

  const bridgeMat = track(
    new THREE.MeshStandardMaterial({
      color: 0xffffff,
      map: cotesTex.map,
      bumpMap: cotesTex.bumpMap,
      bumpScale: 0.015,
      metalness: 0.88,
      roughness: 0.28,
    }),
  );

  const mainplateMat = track(
    new THREE.MeshStandardMaterial({
      color: 0x9aa0aa,
      metalness: 0.85,
      roughness: 0.36,
      bumpMap: brushedBump,
      bumpScale: 0.012,
    }),
  );

  const rubyMat = track(
    new THREE.MeshPhysicalMaterial({
      color: 0xb81442,
      emissive: 0x26020d,
      metalness: 0.1,
      roughness: 0.08,
      clearcoat: 1.0,
    }),
  );

  const bluedScrewMat = track(
    new THREE.MeshPhysicalMaterial({
      color: 0x1e56a0,
      metalness: 0.92,
      roughness: 0.14,
      clearcoat: 0.6,
    }),
  );

  const rotorMat = track(
    new THREE.MeshPhysicalMaterial({
      color: initialPreset.rotorColor,
      metalness: 0.96,
      roughness: 0.16,
      anisotropy: 0.8,
      clearcoat: 0.3,
    }),
  );

  // =========================================================================
  // 1. DOMED SAPPHIRE CRYSTAL (front-most Z = +0.26)
  // =========================================================================
  const crystalPoints: THREE.Vector2[] = [];
  for (let i = 0; i <= 16; i++) {
    const t = i / 16;
    const r = t * 1.46;
    const y = 0.08 * Math.cos(t * Math.PI * 0.45);
    crystalPoints.push(new THREE.Vector2(r, y));
  }
  crystalPoints.push(new THREE.Vector2(1.46, -0.02));
  crystalPoints.push(new THREE.Vector2(1.4, -0.02));
  for (let i = 15; i >= 0; i--) {
    const t = i / 16;
    const r = t * 1.4;
    const y = 0.05 * Math.cos(t * Math.PI * 0.45) - 0.015;
    crystalPoints.push(new THREE.Vector2(r, y));
  }
  const crystalGeo = track(new THREE.LatheGeometry(crystalPoints, 48));
  crystalGeo.rotateX(Math.PI / 2);
  const crystalMesh = new THREE.Mesh(crystalGeo, sapphireMat);
  crystalMesh.position.z = 0.25;
  crystalMesh.renderOrder = 12;
  layers.crystal.add(crystalMesh);

  // Crystal gasket ring
  const gasketGeo = track(new THREE.TorusGeometry(1.46, 0.02, 12, 48));
  const gasketMat = track(
    new THREE.MeshStandardMaterial({ color: 0x181a1f, roughness: 0.75, metalness: 0.1 }),
  );
  const gasketMesh = new THREE.Mesh(gasketGeo, gasketMat);
  gasketMesh.position.z = 0.21;
  layers.crystal.add(gasketMesh);

  // =========================================================================
  // 2. FLUTED / TACHYMETER BEZEL (Z = +0.18)
  // =========================================================================
  const bezelProfile = [
    new THREE.Vector2(1.45, 0.02),
    new THREE.Vector2(1.74, 0.02),
    new THREE.Vector2(1.78, 0.08),
    new THREE.Vector2(1.72, 0.16),
    new THREE.Vector2(1.47, 0.16),
    new THREE.Vector2(1.45, 0.02),
  ];
  const bezelGeo = track(new THREE.LatheGeometry(bezelProfile, 64));
  bezelGeo.rotateX(Math.PI / 2);
  const bezelMesh = new THREE.Mesh(bezelGeo, bezelMetalMat);
  bezelMesh.position.z = 0.1;
  bezelMesh.castShadow = !isSoftwareGl;
  bezelMesh.receiveShadow = !isSoftwareGl;
  layers.bezel.add(bezelMesh);

  // Tachymeter insert ring on top face of bezel
  const insertGeo = track(new THREE.RingGeometry(1.48, 1.71, 64));
  // Remap UVs so planar ring maps 0..1 centered on texture
  const uvAttr = insertGeo.attributes.uv;
  const posAttr = insertGeo.attributes.position;
  for (let i = 0; i < posAttr.count; i++) {
    const px = posAttr.getX(i);
    const py = posAttr.getY(i);
    uvAttr.setXY(i, px / 3.6 + 0.5, py / 3.6 + 0.5);
  }
  const insertMesh = new THREE.Mesh(insertGeo, bezelInsertMat);
  insertMesh.position.z = 0.264;
  layers.bezel.add(insertMesh);

  // 60 fluted bezel grip teeth via InstancedMesh
  const notchGeo = track(new THREE.BoxGeometry(0.035, 0.04, 0.075));
  const bezelNotches = new THREE.InstancedMesh(notchGeo, polishedMetalMat, 60);
  const dummy = new THREE.Object3D();
  for (let i = 0; i < 60; i++) {
    const a = (i / 60) * Math.PI * 2;
    dummy.position.set(Math.cos(a) * 1.77, Math.sin(a) * 1.77, 0.185);
    dummy.rotation.set(0, 0, a);
    dummy.updateMatrix();
    bezelNotches.setMatrixAt(i, dummy.matrix);
  }
  bezelNotches.computeBoundingSphere();
  layers.bezel.add(bezelNotches);

  // =========================================================================
  // 3. HANDS & APPLIED INDICES (Z = +0.11)
  // =========================================================================
  // 12 Applied faceted baton indices via InstancedMesh
  const indexGeo = track(new THREE.BoxGeometry(0.055, 0.21, 0.035));
  const indicesMesh = new THREE.InstancedMesh(indexGeo, handMat, 12);
  for (let i = 0; i < 12; i++) {
    const a = (i / 12) * Math.PI * 2;
    const isCardinal = i % 3 === 0;
    dummy.position.set(Math.sin(a) * 1.18, Math.cos(a) * 1.18, 0.09);
    dummy.rotation.set(0, 0, -a);
    dummy.scale.set(isCardinal ? 1.35 : 1, isCardinal ? 1.15 : 1, 1);
    dummy.updateMatrix();
    indicesMesh.setMatrixAt(i, dummy.matrix);
  }
  indicesMesh.computeBoundingSphere();
  layers.hands.add(indicesMesh);

  // Hour, Minute, Second Hands
  const hourHandGroup = new THREE.Group();
  hourHandGroup.position.z = 0.115;
  const hourMesh = new THREE.Mesh(
    track(createDauphineHandGeometry(0.76, 0.11)),
    handMat,
  );
  hourHandGroup.add(hourMesh);
  layers.hands.add(hourHandGroup);

  const minuteHandGroup = new THREE.Group();
  minuteHandGroup.position.z = 0.14;
  const minuteMesh = new THREE.Mesh(
    track(createDauphineHandGeometry(1.12, 0.085)),
    handMat,
  );
  minuteHandGroup.add(minuteMesh);
  layers.hands.add(minuteHandGroup);

  const secondHandGroup = new THREE.Group();
  secondHandGroup.position.z = 0.165;
  const secondNeedle = new THREE.Mesh(
    track(new THREE.BoxGeometry(0.02, 1.48, 0.014)),
    secondHandMat,
  );
  secondNeedle.position.y = 0.42;
  const secondCap = new THREE.Mesh(
    track(new THREE.CylinderGeometry(0.055, 0.055, 0.04, 24)),
    secondHandMat,
  );
  secondCap.rotation.x = Math.PI / 2;
  secondHandGroup.add(secondNeedle, secondCap);
  layers.hands.add(secondHandGroup);

  // 3 Sub-dial hands
  const subHands: THREE.Object3D[] = [];
  const subCoords: Array<[number, number]> = [
    [0.51, 0],
    [0, -0.52],
    [-0.51, 0],
  ];
  const subHandGeo = track(new THREE.BoxGeometry(0.016, 0.24, 0.012));
  for (const [sx, sy] of subCoords) {
    const subGrp = new THREE.Group();
    subGrp.position.set(sx, sy, 0.105);
    const subMesh = new THREE.Mesh(subHandGeo, secondHandMat);
    subMesh.position.y = 0.09;
    subGrp.add(subMesh);
    layers.hands.add(subGrp);
    subHands.push(subGrp);
  }

  // =========================================================================
  // 4. SUNBURST / GUILLOCHE DIAL PLATE (Z = +0.06..+0.09)
  // =========================================================================
  const dialBackingGeo = track(new THREE.CylinderGeometry(1.42, 1.42, 0.035, 80));
  dialBackingGeo.rotateX(Math.PI / 2);
  const dialBacking = new THREE.Mesh(dialBackingGeo, polishedMetalMat);
  dialBacking.position.z = 0.062;
  layers.dial.add(dialBacking);

  // Upright planar dial face so 12 o'clock HOLOLOGY text and sub-dials align cleanly
  const dialFaceGeo = track(new THREE.CircleGeometry(1.41, 80));
  const dialFace = new THREE.Mesh(dialFaceGeo, dialMat);
  dialFace.position.z = 0.082;
  dialFace.receiveShadow = !isSoftwareGl;
  layers.dial.add(dialFace);

  // Raised metallic chapter ring around dial edge
  const chapterGeo = track(new THREE.TorusGeometry(1.38, 0.032, 16, 80));
  const chapterRing = new THREE.Mesh(chapterGeo, polishedMetalMat);
  chapterRing.position.z = 0.088;
  layers.dial.add(chapterRing);

  // 3 Sub-dial metallic trim rings
  const subRingGeo = track(new THREE.TorusGeometry(0.31, 0.012, 12, 36));
  for (const [sx, sy] of subCoords) {
    const ring = new THREE.Mesh(subRingGeo, handMat);
    ring.position.set(sx, sy, 0.088);
    layers.dial.add(ring);
  }

  // =========================================================================
  // 5. CALIBRE H-01 MECHANICAL MOVEMENT (Z = -0.15..+0.03)
  // =========================================================================
  // Mainplate base
  const mainplateGeo = track(new THREE.CylinderGeometry(1.36, 1.36, 0.045, 64));
  mainplateGeo.rotateX(Math.PI / 2);
  const mainplate = new THREE.Mesh(mainplateGeo, mainplateMat);
  mainplate.position.z = -0.07;
  layers.movement.add(mainplate);

  // Cotes de Geneve Bridges
  const bridge1Geo = track(
    createBridgeGeometry([
      [-1.08, 0.25],
      [-0.25, 1.12],
      [0.62, 0.98],
      [0.92, 0.35],
      [0.18, 0.08],
      [-0.82, -0.02],
    ]),
  );
  const bridge1 = new THREE.Mesh(bridge1Geo, bridgeMat);
  bridge1.position.z = -0.135;
  layers.movement.add(bridge1);

  const bridge2Geo = track(
    createBridgeGeometry([
      [-1.02, -0.22],
      [-0.18, -0.16],
      [0.14, -0.92],
      [-0.68, -0.98],
    ]),
  );
  const bridge2 = new THREE.Mesh(bridge2Geo, bridgeMat);
  bridge2.position.z = -0.115;
  layers.movement.add(bridge2);

  // 5 Meshing Custom Spur Gears (clear of dial backing when assembled, proud of mainplate when exploded)
  const gearSpecs = [
    { teeth: 28, outer: 0.44, root: 0.38, bore: 0.09, x: -0.42, y: 0.42, z: -0.005, mat: brassGearMat, ratio: 0.5 },
    { teeth: 20, outer: 0.31, root: 0.26, bore: 0.07, x: 0.22, y: 0.45, z: 0.005, mat: steelGearMat, ratio: -0.7 },
    { teeth: 24, outer: 0.36, root: 0.31, bore: 0.08, x: 0.48, y: -0.14, z: -0.01, mat: brassGearMat, ratio: 0.58 },
    { teeth: 18, outer: 0.26, root: 0.21, bore: 0.06, x: 0.0, y: 0.0, z: 0.015, mat: brassGearMat, ratio: -1.1 },
    { teeth: 22, outer: 0.33, root: 0.28, bore: 0.07, x: -0.45, y: -0.35, z: 0.0, mat: steelGearMat, ratio: 0.85 },
  ];

  const gears: Array<{ mesh: THREE.Object3D; ratio: number }> = [];
  for (const g of gearSpecs) {
    const geo = track(createSpurGearGeometry(g.teeth, g.outer, g.root, g.bore, 0.04));
    const mesh = new THREE.Mesh(geo, g.mat);
    mesh.position.set(g.x, g.y, g.z);
    layers.movement.add(mesh);
    gears.push({ mesh, ratio: g.ratio });
  }

  // Balance Wheel + Hairspring Assembly at 6 o'clock (0.28, -0.66)
  const balanceWheelGroup = new THREE.Group();
  balanceWheelGroup.position.set(0.28, -0.66, 0.005);
  const balanceRim = new THREE.Mesh(
    track(new THREE.TorusGeometry(0.32, 0.028, 12, 36)),
    brassGearMat,
  );
  const balanceSpoke1 = new THREE.Mesh(
    track(new THREE.BoxGeometry(0.62, 0.032, 0.025)),
    brassGearMat,
  );
  const balanceSpoke2 = new THREE.Mesh(
    track(new THREE.BoxGeometry(0.032, 0.62, 0.025)),
    brassGearMat,
  );
  // Hairspring Archimedes spiral
  const spiralPts: THREE.Vector3[] = [];
  for (let i = 0; i <= 48; i++) {
    const t = i / 48;
    const ang = t * Math.PI * 6;
    const rad = 0.04 + t * 0.16;
    spiralPts.push(new THREE.Vector3(Math.cos(ang) * rad, Math.sin(ang) * rad, 0.025));
  }
  const spiralCurve = new THREE.CatmullRomCurve3(spiralPts);
  const hairspring = new THREE.Mesh(
    track(new THREE.TubeGeometry(spiralCurve, 48, 0.006, 6, false)),
    bluedScrewMat,
  );
  balanceWheelGroup.add(balanceRim, balanceSpoke1, balanceSpoke2, hairspring);
  layers.movement.add(balanceWheelGroup);

  // Synthetic Ruby Jewels (InstancedMesh)
  const rubyGeo = track(new THREE.CylinderGeometry(0.042, 0.042, 0.03, 16));
  rubyGeo.rotateX(Math.PI / 2);
  const rubyCoords: Array<[number, number, number]> = [
    [-0.42, 0.42, -0.09],
    [0.22, 0.45, -0.09],
    [0.48, -0.14, -0.09],
    [0.0, 0.0, -0.08],
    [-0.45, -0.35, -0.09],
    [0.28, -0.66, -0.12],
    [-0.12, 0.85, -0.09],
  ];
  const rubies = new THREE.InstancedMesh(rubyGeo, rubyMat, rubyCoords.length);
  rubyCoords.forEach(([rx, ry, rz], idx) => {
    dummy.position.set(rx, ry, rz);
    dummy.rotation.set(0, 0, 0);
    dummy.scale.set(1, 1, 1);
    dummy.updateMatrix();
    rubies.setMatrixAt(idx, dummy.matrix);
  });
  rubies.computeBoundingSphere();
  layers.movement.add(rubies);

  // Blued Steel Screws (InstancedMesh)
  const screwGeo = track(new THREE.CylinderGeometry(0.032, 0.032, 0.024, 12));
  screwGeo.rotateX(Math.PI / 2);
  const screwCoords: Array<[number, number, number]> = [
    [-0.85, 0.2, -0.14],
    [-0.25, 0.98, -0.14],
    [0.6, 0.82, -0.14],
    [0.82, 0.35, -0.14],
    [-0.85, -0.28, -0.12],
    [-0.65, -0.82, -0.12],
    [0.05, -0.82, -0.12],
    [0.88, -0.5, -0.08],
    [0.95, -0.15, -0.08],
  ];
  const screws = new THREE.InstancedMesh(screwGeo, bluedScrewMat, screwCoords.length);
  screwCoords.forEach(([sx, sy, sz], idx) => {
    dummy.position.set(sx, sy, sz);
    dummy.rotation.set(0, 0, 0);
    dummy.scale.set(1, 1, 1);
    dummy.updateMatrix();
    screws.setMatrixAt(idx, dummy.matrix);
  });
  screws.computeBoundingSphere();
  layers.movement.add(screws);

  // Automatic Winding Rotor on rear of movement
  const rotorGroup = new THREE.Group();
  rotorGroup.position.z = -0.19;
  const rotorMesh = new THREE.Mesh(track(createRotorGeometry()), rotorMat);
  const rotorHub = new THREE.Mesh(
    track(new THREE.CylinderGeometry(0.18, 0.18, 0.07, 24)).rotateX(Math.PI / 2),
    polishedMetalMat,
  );
  rotorGroup.add(rotorMesh, rotorHub);
  layers.movement.add(rotorGroup);

  // =========================================================================
  // 6. MIDDLE CASE, LUGS, CROWN & PUSHERS (Z = -0.12)
  // =========================================================================
  const caseProfile = [
    new THREE.Vector2(1.44, -0.22),
    new THREE.Vector2(1.7, -0.22),
    new THREE.Vector2(1.76, -0.18),
    new THREE.Vector2(1.83, -0.09),
    new THREE.Vector2(1.86, 0.0),
    new THREE.Vector2(1.85, 0.1),
    new THREE.Vector2(1.78, 0.2),
    new THREE.Vector2(1.72, 0.24),
    new THREE.Vector2(1.44, 0.24),
    new THREE.Vector2(1.44, -0.22),
  ];
  const caseBandGeo = track(new THREE.LatheGeometry(caseProfile, 96));
  caseBandGeo.rotateX(Math.PI / 2);
  const caseBand = new THREE.Mesh(caseBandGeo, caseMetalMat);
  caseBand.castShadow = !isSoftwareGl;
  caseBand.receiveShadow = !isSoftwareGl;
  layers.caseMiddle.add(caseBand);

  // 4 Sculpted Lugs
  const lugGeo = track(createLugGeometry());
  const lugConfigs = [
    { x: -0.78, y: 1.56, rz: 0.08, rx: 0.18 },
    { x: 0.78, y: 1.56, rz: -0.08, rx: 0.18 },
    { x: -0.78, y: -1.56, rz: Math.PI - 0.08, rx: -0.18 },
    { x: 0.78, y: -1.56, rz: Math.PI + 0.08, rx: -0.18 },
  ];
  for (const l of lugConfigs) {
    const lug = new THREE.Mesh(lugGeo, caseMetalMat);
    lug.position.set(l.x, l.y, -0.14);
    lug.rotation.set(l.rx, 0, l.rz);
    lug.castShadow = !isSoftwareGl;
    layers.caseMiddle.add(lug);
  }

  // Knurled Winding Crown at 3 o'clock
  const crownGroup = new THREE.Group();
  crownGroup.position.set(1.98, 0, 0.02);
  const crownStem = new THREE.Mesh(
    track(new THREE.CylinderGeometry(0.08, 0.08, 0.22, 16)).rotateZ(Math.PI / 2),
    polishedMetalMat,
  );
  crownStem.position.x = -0.1;
  const crownBody = new THREE.Mesh(
    track(new THREE.CylinderGeometry(0.21, 0.19, 0.16, 24)).rotateZ(Math.PI / 2),
    polishedMetalMat,
  );
  crownBody.position.x = 0.04;
  crownGroup.add(crownStem, crownBody);
  layers.caseMiddle.add(crownGroup);

  // 2 Chronograph Pushers at 2 o'clock & 4 o'clock
  const pusherGeo = track(new THREE.CylinderGeometry(0.11, 0.11, 0.24, 20));
  pusherGeo.rotateZ(Math.PI / 2);
  for (const angleDeg of [32, -32]) {
    const rad = (angleDeg * Math.PI) / 180;
    const pusher = new THREE.Mesh(pusherGeo, polishedMetalMat);
    pusher.position.set(Math.cos(rad) * 1.92, Math.sin(rad) * 1.92, 0.02);
    pusher.rotation.z = rad;
    layers.caseMiddle.add(pusher);
  }

  // =========================================================================
  // 7. EXHIBITION SAPPHIRE CASEBACK (Z = -0.26)
  // =========================================================================
  const casebackRingProfile = [
    new THREE.Vector2(1.26, -0.05),
    new THREE.Vector2(1.66, -0.05),
    new THREE.Vector2(1.72, -0.02),
    new THREE.Vector2(1.74, 0.02),
    new THREE.Vector2(1.68, 0.06),
    new THREE.Vector2(1.62, 0.07),
    new THREE.Vector2(1.26, 0.07),
    new THREE.Vector2(1.26, -0.05),
  ];
  const casebackRingGeo = track(new THREE.LatheGeometry(casebackRingProfile, 96));
  casebackRingGeo.rotateX(Math.PI / 2);
  const casebackRing = new THREE.Mesh(casebackRingGeo, caseMetalMat);
  casebackRing.position.z = -0.26;
  layers.caseback.add(casebackRing);

  // Rear exhibition sapphire window
  const rearGlassGeo = track(new THREE.CylinderGeometry(1.27, 1.27, 0.03, 48));
  rearGlassGeo.rotateX(Math.PI / 2);
  const rearGlass = new THREE.Mesh(rearGlassGeo, sapphireMat);
  rearGlass.position.z = -0.26;
  rearGlass.renderOrder = 11;
  layers.caseback.add(rearGlass);

  // =========================================================================
  // 8. ARTICULATED BRACELET LINKS (Upper 12h & Lower 6h)
  // =========================================================================
  const centerLinkGeo = track(new THREE.BoxGeometry(0.54, 0.34, 0.16));
  const sideLinkGeo = track(new THREE.BoxGeometry(0.32, 0.34, 0.16));

  const buildBraceletHalf = (dir: 1 | -1) => {
    const half = new THREE.Group();
    for (let i = 0; i < 4; i++) {
      const linkRow = new THREE.Group();
      const t = i / 3;
      const yPos = dir * (2.22 + i * 0.36);
      const zCurve = -0.18 - i * i * 0.085;
      const tiltX = dir * (0.18 + t * 0.45);
      const taper = 1 - t * 0.14;

      const center = new THREE.Mesh(centerLinkGeo, polishedMetalMat);
      const left = new THREE.Mesh(sideLinkGeo, caseMetalMat);
      left.position.x = -0.45;
      const right = new THREE.Mesh(sideLinkGeo, caseMetalMat);
      right.position.x = 0.45;

      linkRow.add(center, left, right);
      linkRow.position.set(0, yPos, zCurve);
      linkRow.rotation.x = tiltX;
      linkRow.scale.set(taper, 1, 1);
      half.add(linkRow);
    }
    return half;
  };

  layers.bracelet.add(buildBraceletHalf(1), buildBraceletHalf(-1));

  // Tag all meshes in each layer with userData.layerKey and enable raycast layer 1
  (Object.entries(layers) as Array<[WatchLayerKey, THREE.Group]>).forEach(
    ([key, grp]) => {
      grp.traverse((child) => {
        child.userData.layerKey = key;
        if ((child as THREE.Mesh).isMesh) {
          child.layers.enable(1);
        }
      });
    },
  );

  // Subtle gold inspection datum ring that follows the active/inspected layer
  const inspectionRingGeo = track(new THREE.TorusGeometry(1.98, 0.014, 12, 72));
  const inspectionRingMat = track(
    new THREE.MeshBasicMaterial({
      color: 0xc9a66b,
      transparent: true,
      opacity: 0.85,
    }),
  );
  const inspectionRing = new THREE.Mesh(inspectionRingGeo, inspectionRingMat);
  inspectionRing.visible = false;
  root.add(inspectionRing);

  // Initial time display (classic horology 10:10 aesthetic plus live seconds sweep!)
  const baseHourAngle = -((10 + 10 / 60) / 12) * Math.PI * 2;
  const baseMinuteAngle = -(10 / 60) * Math.PI * 2;
  hourHandGroup.rotation.z = baseHourAngle;
  minuteHandGroup.rotation.z = baseMinuteAngle;

  let highlightedLayer: WatchLayerKey | null = null;

  return {
    root,
    layers,
    animatedParts: {
      hourHand: hourHandGroup,
      minuteHand: minuteHandGroup,
      secondHand: secondHandGroup,
      subHands,
      gears,
      balanceWheel: balanceWheelGroup,
      rotor: rotorGroup,
    },
    applyFinish: (preset: WatchFinishPreset) => {
      caseMetalMat.color.setHex(preset.caseColor);
      caseMetalMat.metalness = preset.metalness;
      caseMetalMat.roughness = preset.roughness;

      polishedMetalMat.color.setHex(preset.caseColor);
      bezelMetalMat.color.setHex(preset.bezelColor);
      bezelMetalMat.metalness = preset.metalness;

      handMat.color.setHex(preset.handColor);
      secondHandMat.color.setHex(preset.secondHandColor);
      rotorMat.color.setHex(preset.rotorColor);

      const newDialTex = createDialTexture(preset, maxAnisotropy);
      const newBezelTex = createBezelTachymeterTexture(preset, maxAnisotropy);
      dialMat.map = newDialTex;
      dialMat.needsUpdate = true;
      bezelInsertMat.map = newBezelTex;
      bezelInsertMat.needsUpdate = true;

      currentDialTex.dispose();
      currentBezelTex.dispose();
      currentDialTex = newDialTex;
      currentBezelTex = newBezelTex;
    },
    setHighlightedLayer: (layerKey: WatchLayerKey | null) => {
      highlightedLayer = layerKey;
      inspectionRing.visible = layerKey !== null;
    },
    updateMovement: (elapsedSeconds: number, explosionFactor: number) => {
      // Live sweeping chronograph seconds hand
      const secAngle = -(elapsedSeconds % 60) * ((Math.PI * 2) / 60);
      secondHandGroup.rotation.z = secAngle;
      minuteHandGroup.rotation.z = baseMinuteAngle - elapsedSeconds * 0.0017;
      hourHandGroup.rotation.z = baseHourAngle - elapsedSeconds * 0.00014;

      subHands[0].rotation.z = -elapsedSeconds * 0.12;
      subHands[1].rotation.z = -elapsedSeconds * 0.02;
      subHands[2].rotation.z = secAngle;

      // Meshing gear train rotation
      for (const g of gears) {
        g.mesh.rotation.z = elapsedSeconds * g.ratio;
      }

      // Oscillating balance wheel (sinusoidal beat)
      balanceWheelGroup.rotation.z = Math.sin(elapsedSeconds * 10.5) * 0.65;

      // Winding rotor gentle pendulum + subtle response to explosion
      rotorGroup.rotation.z =
        Math.sin(elapsedSeconds * 0.85) * 0.38 + explosionFactor * 0.45;

      if (highlightedLayer) {
        const targetGrp = layers[highlightedLayer];
        inspectionRing.position.set(0, targetGrp.position.y, targetGrp.position.z);
        const s = 1 + Math.sin(elapsedSeconds * 4) * 0.015;
        inspectionRing.scale.set(s, s, 1);
      }
    },
    dispose: () => {
      currentDialTex.dispose();
      currentBezelTex.dispose();
      for (const d of disposables) {
        d.dispose();
      }
    },
  };
}
