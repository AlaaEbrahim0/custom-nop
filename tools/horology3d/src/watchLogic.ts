import type { FinishId, WatchCategory, WatchProduct } from '../data/watches';

export type WatchLayerKey =
  | 'crystal'
  | 'bezel'
  | 'hands'
  | 'dial'
  | 'movement'
  | 'caseMiddle'
  | 'caseback'
  | 'bracelet';

export type CameraPreset = 'hero' | 'profile' | 'caliber' | 'caseback';

export type StrapOption = 'Integrated Bracelet' | 'Matte Alligator Strap';

export const WRIST_SIZES_MM = [165, 175, 185, 195] as const;
export type WristSizeMm = (typeof WRIST_SIZES_MM)[number];

export const STRAP_OPTIONS: StrapOption[] = [
  'Integrated Bracelet',
  'Matte Alligator Strap',
];

export interface LayerDetailInfo {
  key: WatchLayerKey;
  label: string;
  material: string;
  tolerance: string;
  summary: string;
}

export const LAYER_DETAILS: Record<WatchLayerKey, LayerDetailInfo> = {
  crystal: {
    key: 'crystal',
    label: 'Domed Sapphire Crystal',
    material: 'Lab-Grown Corundum · Dual AR',
    tolerance: '2,000 Vickers · 1.8 mm Camber',
    summary:
      'Double-domed sapphire ground with diamond abrasives and coated internally against glare across grazing angles.',
  },
  bezel: {
    key: 'bezel',
    label: 'Tachymeter Bezel',
    material: 'Fluted Alloy & Engraved Scale',
    tolerance: '60 Grip Facets · ±0.01 mm',
    summary:
      'Step-chamfered bezel ring with laser-engraved tachymeter telemetry and 60 precision-milled perimeter flutes.',
  },
  hands: {
    key: 'hands',
    label: 'Dauphine Hands & Indices',
    material: 'Diamond-Cut Faceted Metal',
    tolerance: '0.02 mm Coaxial Clearance',
    summary:
      'Hand-poised hour, minute, and counterweighted sweep seconds hands floating above 12 applied baton markers.',
  },
  dial: {
    key: 'dial',
    label: 'Guilloché Sunburst Dial',
    material: 'Galvanic Brass · Triple Counters',
    tolerance: '0.45 mm Plate Thickness',
    summary:
      'Engine-turned concentric snailing inside recessed 30-minute, 12-hour, and running seconds sub-registers.',
  },
  movement: {
    key: 'movement',
    label: 'Mechanical Caliber',
    material: 'Rhodium Bridges · Brass Gear Train',
    tolerance: '28,800 vph · 31 Ruby Jewels',
    summary:
      'Exposed automatic chronograph gear train showcasing striped bridges, free-sprung balance, and blued screws.',
  },
  caseMiddle: {
    key: 'caseMiddle',
    label: 'Monobloc Middle Case',
    material: 'CNC-Milled & Satin-Brushed',
    tolerance: '100m Rated Case Architecture',
    summary:
      'Ergonomically curved lugs paired with twin chronograph piston pushers and a screw-down fluted winding crown.',
  },
  caseback: {
    key: 'caseback',
    label: 'Exhibition Caseback',
    material: 'Threaded Ring & Rear Sapphire',
    tolerance: '6-Notch Sealed Crystal',
    summary:
      'Full-diameter optical sapphire window revealing the skeletonized winding rotor and oscillating escapement.',
  },
  bracelet: {
    key: 'bracelet',
    label: 'Articulated Link Assembly',
    material: '3-Link Tapered Architecture',
    tolerance: 'Sized 165–195 mm',
    summary:
      'Brushed outer links and mirror-chamfered center links curved to drape effortlessly around the wrist.',
  },
};

export interface ScrollChapter {
  index: number;
  code: string;
  title: string;
  subtitle: string;
  componentFocus: string;
  specLabel: string;
  specValue: string;
  highlightLayer: WatchLayerKey | 'all';
}

export interface LayerOffset {
  z: number;
  y: number;
  rotY: number;
}

export type LayerOffsetsMap = Record<WatchLayerKey, LayerOffset>;

export interface CameraOrbitTarget {
  azimuth: number;
  polar: number;
  radius: number;
  targetX: number;
  targetY: number;
}

export interface CartItem {
  watch: WatchProduct;
  quantity: number;
  wristSizeMm?: WristSizeMm;
  strapOption?: StrapOption;
}

export interface CheckoutFormInput {
  fullName: string;
  email: string;
  address: string;
  city: string;
  postalCode: string;
}

export interface CheckoutValidationResult {
  valid: boolean;
  errors: Partial<Record<keyof CheckoutFormInput, string>>;
}

export interface ConciergeFormInput {
  fullName: string;
  email: string;
  referenceId: string;
  preferredCity: string;
  notes: string;
}

export interface ConciergeValidationResult {
  valid: boolean;
  errors: Partial<Record<keyof ConciergeFormInput, string>>;
}

export const SCROLL_CHAPTERS: ScrollChapter[] = [
  {
    index: 0,
    code: '01',
    title: 'Mechanical Architecture',
    subtitle:
      'Scroll down to separate 248 mechanical components and explore how a modern automatic chronograph works from crystal to clasp.',
    componentFocus: 'Visual Anatomy Showcase',
    specLabel: 'Case Architecture',
    specValue: '41.0 × 11.4 mm',
    highlightLayer: 'all',
  },
  {
    index: 1,
    code: '02',
    title: 'Sapphire & Tachymeter',
    subtitle:
      'A double-domed corundum sapphire crystal lifts smoothly clear of the stepped bezel and engraved tachymeter track.',
    componentFocus: 'Domed Crystal & Bezel Ring',
    specLabel: 'Hardness Rating',
    specValue: '2,000 Vickers · Mohs 9',
    highlightLayer: 'crystal',
  },
  {
    index: 2,
    code: '03',
    title: 'Guilloché Dial & Hands',
    subtitle:
      'Diamond-cut dauphine hands and applied indices float above the radial sunburst dial plate and recessed sub-registers.',
    componentFocus: 'Hands, Indices & Sunburst Dial',
    specLabel: 'Hand Clearance',
    specValue: '0.02 mm Coaxial',
    highlightLayer: 'dial',
  },
  {
    index: 3,
    code: '04',
    title: 'Escapement & Gear Train',
    subtitle:
      'Full axial separation reveals striped movement bridges, meshing brass gears, ruby bearings, and the oscillating balance wheel.',
    componentFocus: 'Mechanical Movement Study',
    specLabel: 'Oscillation Rate',
    specValue: '28,800 vph · 4 Hz',
    highlightLayer: 'movement',
  },
  {
    index: 4,
    code: '05',
    title: 'Monobloc Case & Rotor',
    subtitle:
      'Orbit through the side profile to view the sculpted lugs, fluted crown, and openworked rotor behind the sapphire caseback.',
    componentFocus: 'Case Band, Crown & Rotor',
    specLabel: 'Power Reserve',
    specValue: '72 Hours Automatic',
    highlightLayer: 'caseback',
  },
  {
    index: 5,
    code: '06',
    title: 'Coaxial Reassembly',
    subtitle:
      'As you finish the chapter, every component glides smoothly back along its central axis into a unified silhouette.',
    componentFocus: 'Complete Silhouette',
    specLabel: 'Exhibition Format',
    specValue: 'Interactive Scroll Study',
    highlightLayer: 'all',
  },
];

export function clamp01(value: number): number {
  if (!Number.isFinite(value)) return 0;
  if (value < 0) return 0;
  if (value > 1) return 1;
  return value;
}

export function smoothstep(edge0: number, edge1: number, x: number): number {
  if (edge0 === edge1) return x < edge0 ? 0 : 1;
  const t = clamp01((x - edge0) / (edge1 - edge0));
  return t * t * (3 - 2 * t);
}

/**
 * Maps continuous scroll progress (0..1) to an explosion factor (0..1 -> 0).
 */
export function computeExplosionFromScroll(scrollProgress: number): number {
  const p = clamp01(scrollProgress);
  if (p <= 0.06) return 0;
  if (p < 0.42) {
    return smoothstep(0.06, 0.42, p);
  }
  if (p <= 0.68) {
    return 1 - 0.12 * smoothstep(0.42, 0.68, p);
  }
  if (p < 0.93) {
    return 0.88 * (1 - smoothstep(0.68, 0.93, p));
  }
  return 0;
}

export function computeActiveChapterIndex(scrollProgress: number): number {
  const p = clamp01(scrollProgress);
  if (p < 0.14) return 0;
  if (p < 0.31) return 1;
  if (p < 0.48) return 2;
  if (p < 0.68) return 3;
  if (p < 0.84) return 4;
  return 5;
}

/**
 * Computes staggered 3D axial offsets for all 8 watch subsystems.
 */
export function computeLayerOffsets(explosionFactor: number): LayerOffsetsMap {
  const e = clamp01(explosionFactor);
  const frontLead = smoothstep(0.0, 0.85, e);
  const midLead = smoothstep(0.08, 0.95, e);
  const rearLead = smoothstep(0.04, 0.92, e);

  const norm = (v: number) => (v === 0 ? 0 : v);

  return {
    crystal: { z: norm(3.65 * frontLead), y: norm(0.08 * frontLead), rotY: 0 },
    bezel: { z: norm(2.65 * frontLead), y: norm(0.05 * frontLead), rotY: 0 },
    hands: { z: norm(1.85 * midLead), y: norm(0.03 * midLead), rotY: 0 },
    dial: { z: norm(1.12 * midLead), y: norm(0.01 * midLead), rotY: 0 },
    movement: { z: 0, y: 0, rotY: 0 },
    caseMiddle: { z: norm(-1.25 * rearLead), y: norm(-0.02 * rearLead), rotY: 0 },
    caseback: { z: norm(-2.35 * rearLead), y: norm(-0.05 * rearLead), rotY: 0 },
    bracelet: { z: norm(-3.05 * rearLead), y: norm(-0.08 * rearLead), rotY: 0 },
  };
}

export function computeCameraOrbit(
  scrollProgress: number,
  preset: CameraPreset | null,
): CameraOrbitTarget {
  if (preset === 'hero') {
    return { azimuth: 0.38, polar: 1.32, radius: 8.4, targetX: -0.65, targetY: -0.05 };
  }
  if (preset === 'profile') {
    return { azimuth: 1.36, polar: 1.44, radius: 9.2, targetX: -0.45, targetY: -0.05 };
  }
  if (preset === 'caliber') {
    return { azimuth: -0.65, polar: 1.22, radius: 7.8, targetX: -0.55, targetY: 0 };
  }
  if (preset === 'caseback') {
    return { azimuth: Math.PI - 0.35, polar: 1.34, radius: 8.4, targetX: 0.5, targetY: -0.05 };
  }

  const p = clamp01(scrollProgress);
  if (p < 0.25) {
    const t = smoothstep(0, 0.25, p);
    return {
      azimuth: 0.32 + 0.58 * t,
      polar: 1.32 + 0.08 * t,
      radius: 8.5 + 0.9 * t,
      targetX: -0.75 - 0.15 * t,
      targetY: -0.05,
    };
  }
  if (p < 0.55) {
    const t = smoothstep(0.25, 0.55, p);
    return {
      azimuth: 0.9 + 0.45 * t,
      polar: 1.4 + 0.06 * t,
      radius: 9.4 + 0.35 * t,
      targetX: -0.9 + 0.1 * t,
      targetY: -0.05,
    };
  }
  if (p < 0.8) {
    const t = smoothstep(0.55, 0.8, p);
    return {
      azimuth: 1.35 + 1.4 * t,
      polar: 1.46 - 0.12 * t,
      radius: 9.75 - 0.9 * t,
      targetX: -0.8 + 1.25 * t,
      targetY: -0.05,
    };
  }
  const t = smoothstep(0.8, 1.0, p);
  return {
    azimuth: 2.75 - 2.43 * t,
    polar: 1.34 - 0.02 * t,
    radius: 8.85 - 0.35 * t,
    targetX: 0.45 - 1.2 * t,
    targetY: -0.05,
  };
}

export function getWatchForFinish(
  watches: WatchProduct[],
  finishId: FinishId,
): WatchProduct {
  return watches.find((w) => w.finishId === finishId) ?? watches[0];
}

export function filterWatches(
  watches: WatchProduct[],
  category: WatchCategory,
): WatchProduct[] {
  if (category === 'All') return watches;
  return watches.filter((w) => w.category === category);
}

export function calculateCartTotals(items: CartItem[]): {
  itemCount: number;
  subtotal: number;
  insuredShipping: number;
  total: number;
} {
  let itemCount = 0;
  let subtotal = 0;
  for (const item of items) {
    const qty = Math.max(0, Math.floor(item.quantity));
    itemCount += qty;
    subtotal += item.watch.price * qty;
  }
  const insuredShipping = 0;
  return {
    itemCount,
    subtotal,
    insuredShipping,
    total: subtotal + insuredShipping,
  };
}

export function formatCurrency(amount: number): string {
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency: 'USD',
    maximumFractionDigits: 0,
  }).format(amount);
}

export function validateCheckoutForm(
  input: CheckoutFormInput,
): CheckoutValidationResult {
  const errors: Partial<Record<keyof CheckoutFormInput, string>> = {};

  if (!input.fullName.trim() || input.fullName.trim().length < 2) {
    errors.fullName = 'Please enter your full name.';
  }
  const emailTrim = input.email.trim();
  if (!emailTrim || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailTrim)) {
    errors.email = 'Please enter a valid email address.';
  }
  if (!input.address.trim() || input.address.trim().length < 5) {
    errors.address = 'Please enter a valid street address.';
  }
  if (!input.city.trim() || input.city.trim().length < 2) {
    errors.city = 'Please enter your city.';
  }
  if (!input.postalCode.trim() || input.postalCode.trim().length < 3) {
    errors.postalCode = 'Please enter a valid postal code.';
  }

  return {
    valid: Object.keys(errors).length === 0,
    errors,
  };
}

export function validateConciergeForm(
  input: ConciergeFormInput,
): ConciergeValidationResult {
  const errors: Partial<Record<keyof ConciergeFormInput, string>> = {};

  if (!input.fullName.trim() || input.fullName.trim().length < 2) {
    errors.fullName = 'Please enter your full name.';
  }
  const emailTrim = input.email.trim();
  if (!emailTrim || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(emailTrim)) {
    errors.email = 'Please enter a valid email address.';
  }
  if (!input.preferredCity.trim() || input.preferredCity.trim().length < 2) {
    errors.preferredCity = 'Please specify a boutique city or virtual salon.';
  }

  return {
    valid: Object.keys(errors).length === 0,
    errors,
  };
}

export type CurrencyCode = 'USD' | 'CHF' | 'EUR';
export type StoreLocale = 'en' | 'ar';

const CURRENCY_RATES: Record<CurrencyCode, number> = {
  USD: 1,
  CHF: 0.88,
  EUR: 0.92,
};

export function formatPrice(
  amountUsd: number,
  currency: CurrencyCode = 'USD',
): string {
  const converted = Math.round(amountUsd * CURRENCY_RATES[currency]);
  return new Intl.NumberFormat('en-US', {
    style: 'currency',
    currency,
    maximumFractionDigits: 0,
  }).format(converted);
}

export function searchWatches(
  watches: WatchProduct[],
  query: string,
  category: WatchCategory = 'All',
): WatchProduct[] {
  const base = filterWatches(watches, category);
  const q = query.trim().toLowerCase();
  if (!q) return base;
  return base.filter(
    (w) =>
      w.name.toLowerCase().includes(q) ||
      w.sku.toLowerCase().includes(q) ||
      w.subtitle.toLowerCase().includes(q) ||
      w.caliber.toLowerCase().includes(q) ||
      w.category.toLowerCase().includes(q),
  );
}

export function toggleWishlistIds(ids: string[], watchId: string): string[] {
  if (ids.includes(watchId)) {
    return ids.filter((id) => id !== watchId);
  }
  return [...ids, watchId];
}

export function validateNewsletterEmail(email: string): {
  valid: boolean;
  error?: string;
} {
  const trimmed = email.trim();
  if (!trimmed || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(trimmed)) {
    return { valid: false, error: 'Please enter a valid email address.' };
  }
  return { valid: true };
}

export interface DepartmentTileInfo {
  index: string;
  name: string;
  nameAr: string;
  note: string;
  noteAr: string;
  category: WatchCategory;
  finishId: FinishId;
  image: string;
}

export const DEPARTMENT_TILES: DepartmentTileInfo[] = [
  {
    index: '01 · DRAWER',
    name: 'Column-Wheel Chronographs',
    nameAr: 'كرونوغراف بعجلة الأعمدة',
    note: 'Coaxial Grade 5 titanium chronographs engineered for split-second actuation and openworked sapphire clarity.',
    noteAr: 'ساعات تيتانيوم من الدرجة الخامسة مصممة بدقة عالية ووضوح الياقوت.',
    category: 'Chronographs',
    finishId: 'titanium',
    image: '/src/assets/images/watch_chronograph_obsidian_1796994869224.jpg',
  },
  {
    index: '02 · DRAWER',
    name: 'Flying Tourbillons',
    nameAr: 'التوربيون الطائر',
    note: '18k rose gold openworked cages executing one complete revolution every sixty seconds.',
    noteAr: 'قفص توربيون مكشوف من الذهب الوردي عيار ١٨ قيراطاً.',
    category: 'Tourbillons',
    finishId: 'rose-gold',
    image: '/src/assets/images/watch_tourbillon_rosegold_1796994869358.jpg',
  },
  {
    index: '03 · DRAWER',
    name: '950 Platinum Guilloché',
    nameAr: 'البلاتين المنقوش ٩٥٠',
    note: 'Engine-turned barleycorn silver dials paired with flame-blued steel dauphine hands.',
    noteAr: 'موانئ فضية منقوشة يدوياً مع عقارب فولاذية مزينة باللهب الأزرق.',
    category: 'Complications',
    finishId: 'platinum',
    image: '/src/assets/images/watch_dress_platinum_1796994869149.jpg',
  },
  {
    index: '04 · DRAWER',
    name: '200m Ceramic Divers',
    nameAr: 'ساعات الغوص السيراميكية',
    note: 'Micro-blasted zirconia ceramic engineered with glacier-blue Super-LumiNova.',
    noteAr: 'سيراميك زركونيا مع إضاءة عالية الوضوح في الأعماق.',
    category: 'Chronographs',
    finishId: 'obsidian',
    image: '/src/assets/images/watch_diver_ceramic_1796994868646.jpg',
  },
  {
    index: '05 · DRAWER',
    name: 'Dual-Time GMT',
    nameAr: 'التوقيت المزدوج GMT',
    note: 'Jumping local hour pointer and champagne gold two-tone architectural bracelet.',
    noteAr: 'مؤشر ساعة محلي قافز وسوار ثنائي اللون من الذهب الشامبانيا.',
    category: 'Complications',
    finishId: 'champagne',
    image: '/src/assets/images/watch_gmt_champagne_1796994869902.jpg',
  },
];

