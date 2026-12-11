import * as THREE from 'three';
import type { WatchFinishPreset } from '../data/watches';

export function createDialTexture(
  preset: WatchFinishPreset,
  maxAnisotropy: number,
): THREE.CanvasTexture {
  const size = 1024;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  const cx = size / 2;
  const cy = size / 2;
  const radius = size * 0.48;

  // Base radial sunburst gradient
  const grad = ctx.createRadialGradient(cx, cy, 10, cx, cy, radius);
  grad.addColorStop(0, preset.dialSecondary);
  grad.addColorStop(0.55, preset.dialColor);
  grad.addColorStop(1, preset.dialSecondary);
  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, size, size);

  const isLightDial = preset.id === 'platinum';
  const inkPrimary = isLightDial ? '#15181F' : '#F2EFE9';
  const inkMuted = isLightDial ? 'rgba(21,24,31,0.52)' : 'rgba(242,239,233,0.48)';
  const accentHex =
    preset.id === 'platinum'
      ? '#1D4E89'
      : preset.id === 'obsidian'
        ? '#7EC8E3'
        : '#D4AF6A';

  // Subtle guilloche / sunburst radial lines
  ctx.save();
  ctx.translate(cx, cy);
  for (let i = 0; i < 180; i++) {
    const a = (i / 180) * Math.PI * 2;
    ctx.beginPath();
    ctx.moveTo(Math.cos(a) * 40, Math.sin(a) * 40);
    ctx.lineTo(Math.cos(a) * radius, Math.sin(a) * radius);
    ctx.strokeStyle = isLightDial
      ? 'rgba(0,0,0,0.028)'
      : 'rgba(255,255,255,0.03)';
    ctx.lineWidth = 1.5;
    ctx.stroke();
  }

  // Concentric engine-turned micro rings
  for (let r = 80; r < radius - 70; r += 7) {
    ctx.beginPath();
    ctx.arc(0, 0, r, 0, Math.PI * 2);
    ctx.strokeStyle = isLightDial
      ? 'rgba(0,0,0,0.025)'
      : 'rgba(255,255,255,0.02)';
    ctx.lineWidth = 1;
    ctx.stroke();
  }
  ctx.restore();

  // Outer minute / 1/5th-second precision track
  ctx.save();
  ctx.translate(cx, cy);
  for (let i = 0; i < 240; i++) {
    const a = (i / 240) * Math.PI * 2 - Math.PI / 2;
    const isMajor = i % 20 === 0;
    const isMinute = i % 4 === 0;
    const rOuter = radius - 14;
    const rInner = isMajor ? rOuter - 24 : isMinute ? rOuter - 16 : rOuter - 8;

    ctx.beginPath();
    ctx.moveTo(Math.cos(a) * rInner, Math.sin(a) * rInner);
    ctx.lineTo(Math.cos(a) * rOuter, Math.sin(a) * rOuter);
    ctx.strokeStyle = isMajor ? accentHex : isMinute ? inkPrimary : inkMuted;
    ctx.lineWidth = isMajor ? 4 : isMinute ? 2 : 1;
    ctx.stroke();
  }

  // Sub-dials at 3, 6, 9 o'clock
  const subDials = [
    { x: 175, y: 0, label: '30', ticks: 30, nums: ['30', '10', '20'] },
    { x: 0, y: 180, label: '12', ticks: 12, nums: ['12', '3', '6', '9'] },
    { x: -175, y: 0, label: '60', ticks: 60, nums: ['60', '20', '40'] },
  ];

  for (const sub of subDials) {
    ctx.save();
    ctx.translate(sub.x, sub.y);

    // Recessed sub-dial fill
    const subGrad = ctx.createRadialGradient(0, 0, 5, 0, 0, 108);
    subGrad.addColorStop(0, preset.dialSecondary);
    subGrad.addColorStop(1, preset.dialColor);
    ctx.beginPath();
    ctx.arc(0, 0, 108, 0, Math.PI * 2);
    ctx.fillStyle = subGrad;
    ctx.fill();

    ctx.lineWidth = 3;
    ctx.strokeStyle = accentHex;
    ctx.stroke();

    // Concentric snailing
    for (let sr = 18; sr < 95; sr += 6) {
      ctx.beginPath();
      ctx.arc(0, 0, sr, 0, Math.PI * 2);
      ctx.strokeStyle = isLightDial
        ? 'rgba(0,0,0,0.04)'
        : 'rgba(255,255,255,0.04)';
      ctx.lineWidth = 1;
      ctx.stroke();
    }

    // Sub-dial ticks
    for (let t = 0; t < sub.ticks; t++) {
      const ta = (t / sub.ticks) * Math.PI * 2 - Math.PI / 2;
      const major = t % Math.max(1, sub.ticks / 6) === 0;
      ctx.beginPath();
      ctx.moveTo(Math.cos(ta) * (major ? 78 : 88), Math.sin(ta) * (major ? 78 : 88));
      ctx.lineTo(Math.cos(ta) * 100, Math.sin(ta) * 100);
      ctx.strokeStyle = major ? inkPrimary : inkMuted;
      ctx.lineWidth = major ? 2.5 : 1.2;
      ctx.stroke();
    }

    ctx.fillStyle = inkPrimary;
    ctx.font = '600 20px "Plus Jakarta Sans", sans-serif';
    ctx.textAlign = 'center';
    ctx.textBaseline = 'middle';
    ctx.fillText(sub.nums[0], 0, -56);
    ctx.restore();
  }

  // Brand typography at 12 o'clock
  ctx.fillStyle = inkPrimary;
  ctx.font = '600 34px "Cormorant Garamond", Georgia, serif';
  ctx.textAlign = 'center';
  ctx.fillText('HOLOLOGY', 0, -185);

  ctx.fillStyle = accentHex;
  ctx.font = '500 13px "Plus Jakarta Sans", sans-serif';
  ctx.fillText('AUTOMATIC CHRONOGRAPH', 0, -155);

  ctx.fillStyle = inkMuted;
  ctx.font = '500 12px "JetBrains Mono", monospace';
  ctx.fillText('CURATED HOROLOGY', 0, 325);

  ctx.restore();

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.anisotropy = maxAnisotropy;
  texture.needsUpdate = true;
  return texture;
}

export function createBezelTachymeterTexture(
  preset: WatchFinishPreset,
  maxAnisotropy: number,
): THREE.CanvasTexture {
  const size = 1024;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;
  const cx = size / 2;
  const cy = size / 2;

  const isLightBezel = preset.id === 'platinum' || preset.id === 'rose-gold' || preset.id === 'champagne';
  const bg =
    preset.id === 'rose-gold'
      ? '#241814'
      : preset.id === 'platinum'
        ? '#1C222B'
        : preset.id === 'champagne'
          ? '#B89558'
          : '#16181E';
  const fg =
    preset.id === 'champagne'
      ? '#141518'
      : preset.id === 'rose-gold'
        ? '#F2CFAF'
        : isLightBezel
          ? '#ECE8DF'
          : '#D9C398';

  ctx.fillStyle = bg;
  ctx.fillRect(0, 0, size, size);

  ctx.save();
  ctx.translate(cx, cy);

  // Minute / tachymeter ticks along inner & outer ring
  const markers: Array<{ deg: number; label: string }> = [
    { deg: 0, label: '60' },
    { deg: 30, label: '500' },
    { deg: 52, label: '400' },
    { deg: 75, label: '300' },
    { deg: 105, label: '240' },
    { deg: 135, label: '200' },
    { deg: 165, label: '160' },
    { deg: 195, label: '140' },
    { deg: 225, label: '120' },
    { deg: 255, label: '100' },
    { deg: 285, label: '90' },
    { deg: 315, label: '80' },
    { deg: 340, label: '70' },
  ];

  for (let i = 0; i < 120; i++) {
    const a = (i / 120) * Math.PI * 2 - Math.PI / 2;
    const major = i % 10 === 0;
    ctx.beginPath();
    ctx.moveTo(Math.cos(a) * (major ? 410 : 422), Math.sin(a) * (major ? 410 : 422));
    ctx.lineTo(Math.cos(a) * 435, Math.sin(a) * 435);
    ctx.strokeStyle = fg;
    ctx.lineWidth = major ? 3 : 1.5;
    ctx.stroke();
  }

  ctx.fillStyle = fg;
  ctx.font = '600 26px "JetBrains Mono", monospace';
  ctx.textAlign = 'center';
  ctx.textBaseline = 'middle';

  for (const m of markers) {
    const rad = ((m.deg - 90) * Math.PI) / 180;
    const r = 462;
    ctx.save();
    ctx.translate(Math.cos(rad) * r, Math.sin(rad) * r);
    ctx.rotate(rad + Math.PI / 2);
    ctx.fillText(m.label, 0, 0);
    ctx.restore();
  }

  ctx.restore();

  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.anisotropy = maxAnisotropy;
  texture.needsUpdate = true;
  return texture;
}

export function createCotesDeGeneveTexture(
  maxAnisotropy: number,
): { map: THREE.CanvasTexture; bumpMap: THREE.CanvasTexture } {
  const size = 512;
  const colorCanvas = document.createElement('canvas');
  colorCanvas.width = size;
  colorCanvas.height = size;
  const cCtx = colorCanvas.getContext('2d')!;

  const bumpCanvas = document.createElement('canvas');
  bumpCanvas.width = size;
  bumpCanvas.height = size;
  const bCtx = bumpCanvas.getContext('2d')!;

  const stripeCount = 12;
  const stripeW = size / stripeCount;

  for (let i = 0; i < stripeCount; i++) {
    const x = i * stripeW;
    const gradC = cCtx.createLinearGradient(x, 0, x + stripeW, 0);
    gradC.addColorStop(0, '#B9BEC7');
    gradC.addColorStop(0.5, '#E2E6ED');
    gradC.addColorStop(1, '#AEB4BE');
    cCtx.fillStyle = gradC;
    cCtx.fillRect(x, 0, stripeW, size);

    const gradB = bCtx.createLinearGradient(x, 0, x + stripeW, 0);
    gradB.addColorStop(0, '#606060');
    gradB.addColorStop(0.5, '#EFEFEF');
    gradB.addColorStop(1, '#555555');
    bCtx.fillStyle = gradB;
    bCtx.fillRect(x, 0, stripeW, size);

    // Subtle curved abrasive arcs inside each Geneva stripe
    bCtx.strokeStyle = 'rgba(255,255,255,0.12)';
    bCtx.lineWidth = 1;
    for (let y = -size; y < size * 2; y += 10) {
      bCtx.beginPath();
      bCtx.arc(x + stripeW / 2, y, stripeW * 0.75, 0.2, Math.PI - 0.2);
      bCtx.stroke();
    }
  }

  const map = new THREE.CanvasTexture(colorCanvas);
  map.colorSpace = THREE.SRGBColorSpace;
  map.wrapS = map.wrapT = THREE.RepeatWrapping;
  map.anisotropy = maxAnisotropy;

  const bumpMap = new THREE.CanvasTexture(bumpCanvas);
  bumpMap.wrapS = bumpMap.wrapT = THREE.RepeatWrapping;
  bumpMap.anisotropy = maxAnisotropy;

  return { map, bumpMap };
}

export function createBrushedMetalBumpTexture(
  maxAnisotropy: number,
): THREE.CanvasTexture {
  const size = 512;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  ctx.fillStyle = '#808080';
  ctx.fillRect(0, 0, size, size);

  for (let y = 0; y < size; y++) {
    const shade = 110 + ((y * 37) % 36);
    ctx.fillStyle = `rgb(${shade},${shade},${shade})`;
    ctx.fillRect(0, y, size, 1);
  }

  const texture = new THREE.CanvasTexture(canvas);
  texture.wrapS = texture.wrapT = THREE.RepeatWrapping;
  texture.repeat.set(2, 2);
  texture.anisotropy = maxAnisotropy;
  return texture;
}

export function createContactShadowTexture(): THREE.CanvasTexture {
  const size = 256;
  const canvas = document.createElement('canvas');
  canvas.width = size;
  canvas.height = size;
  const ctx = canvas.getContext('2d')!;

  const grad = ctx.createRadialGradient(
    size / 2,
    size / 2,
    size * 0.06,
    size / 2,
    size / 2,
    size * 0.48,
  );
  grad.addColorStop(0, 'rgba(0,0,0,0.65)');
  grad.addColorStop(0.5, 'rgba(0,0,0,0.28)');
  grad.addColorStop(1, 'rgba(0,0,0,0)');

  ctx.fillStyle = grad;
  ctx.fillRect(0, 0, size, size);

  const texture = new THREE.CanvasTexture(canvas);
  texture.needsUpdate = true;
  return texture;
}
