export type FinishId = 'titanium' | 'rose-gold' | 'obsidian' | 'platinum' | 'champagne';

export type WatchCategory = 'All' | 'Chronographs' | 'Tourbillons' | 'Complications';

export interface WatchFinishPreset {
  id: FinishId;
  label: string;
  swatchHex: string;
  caseColor: number;
  bezelColor: number;
  dialColor: string;
  dialSecondary: string;
  handColor: number;
  secondHandColor: number;
  metalness: number;
  roughness: number;
  rotorColor: number;
}

export interface WatchProduct {
  id: string;
  sku: string;
  name: string;
  subtitle: string;
  category: Exclude<WatchCategory, 'All'>;
  tier: 'featured' | 'atelier';
  price: number;
  finishId: FinishId;
  image: string;
  editionNote: string;
  caliber: string;
  diameterMm: number;
  powerReserveHours: number;
  waterResistanceM: number;
  jewels: number;
  frequencyVph: number;
  description: string;
}

export const FINISH_PRESETS: Record<FinishId, WatchFinishPreset> = {
  titanium: {
    id: 'titanium',
    label: 'Brushed Titanium',
    swatchHex: '#8C929A',
    caseColor: 0x9aa0a8,
    bezelColor: 0x262930,
    dialColor: '#12151B',
    dialSecondary: '#1C2029',
    handColor: 0xe6c896,
    secondHandColor: 0xd4af6a,
    metalness: 0.92,
    roughness: 0.24,
    rotorColor: 0xc9a66b,
  },
  'rose-gold': {
    id: 'rose-gold',
    label: '18k Rose Gold',
    swatchHex: '#D19A7A',
    caseColor: 0xd99e7c,
    bezelColor: 0xd99e7c,
    dialColor: '#1A1311',
    dialSecondary: '#2A1D19',
    handColor: 0xf0c7aa,
    secondHandColor: 0xe08d63,
    metalness: 0.96,
    roughness: 0.16,
    rotorColor: 0xd99e7c,
  },
  obsidian: {
    id: 'obsidian',
    label: 'Obsidian Ceramic',
    swatchHex: '#252830',
    caseColor: 0x22252c,
    bezelColor: 0x16181d,
    dialColor: '#0D1016',
    dialSecondary: '#171C26',
    handColor: 0xe8edf2,
    secondHandColor: 0x7ec8e3,
    metalness: 0.65,
    roughness: 0.28,
    rotorColor: 0x454c59,
  },
  platinum: {
    id: 'platinum',
    label: '950 Platinum',
    swatchHex: '#D8DCE2',
    caseColor: 0xdde1e7,
    bezelColor: 0xdde1e7,
    dialColor: '#E7E3DA',
    dialSecondary: '#D5D0C5',
    handColor: 0x1d4e89,
    secondHandColor: 0x1d4e89,
    metalness: 0.98,
    roughness: 0.14,
    rotorColor: 0xcfd4dc,
  },
  champagne: {
    id: 'champagne',
    label: 'Champagne Two-Tone',
    swatchHex: '#C9A66B',
    caseColor: 0xc8ccd2,
    bezelColor: 0xd4b072,
    dialColor: '#222428',
    dialSecondary: '#2E3137',
    handColor: 0xe8cb8c,
    secondHandColor: 0xc93b3b,
    metalness: 0.94,
    roughness: 0.19,
    rotorColor: 0xd4b072,
  },
};

export const WATCH_CATALOG: WatchProduct[] = [
  {
    id: 'chronomaster-h01',
    sku: 'HL-CHR-01',
    name: 'Chronomaster H-01 Obsidian',
    subtitle: 'Grade 5 Titanium · Column-Wheel Chronograph',
    category: 'Chronographs',
    tier: 'featured',
    price: 14800,
    finishId: 'titanium',
    image: '/src/assets/images/watch_chronograph_obsidian_1796994869224.jpg',
    editionNote: 'Prepared to Order',
    caliber: 'Column-Wheel Automatic',
    diameterMm: 41,
    powerReserveHours: 72,
    waterResistanceM: 100,
    jewels: 31,
    frequencyVph: 28800,
    description:
      'Grade 5 brushed titanium housing a deep sunburst anthracite dial, triple recessed counters, and an exhibition sapphire caseback displaying the column-wheel automatic movement. Sourced, inspected, and prepared individually upon client order.',
  },
  {
    id: 'tourbillon-souverain',
    sku: 'HL-TRB-02',
    name: 'Tourbillon Souverain Squelette',
    subtitle: '18k Rose Gold · Openworked Flying Tourbillon',
    category: 'Tourbillons',
    tier: 'featured',
    price: 42500,
    finishId: 'rose-gold',
    image: '/src/assets/images/watch_tourbillon_rosegold_1796994869358.jpg',
    editionNote: 'Limited Allocation',
    caliber: 'Manual Flying Tourbillon',
    diameterMm: 40,
    powerReserveHours: 80,
    waterResistanceM: 50,
    jewels: 33,
    frequencyVph: 21600,
    description:
      'Sculpted 18k rose gold architecture suspending an openworked gear train and a 60-second flying tourbillon cage beneath domed sapphire. Procured exclusively on request with pre-dispatch inspection.',
  },
  {
    id: 'classique-guilloche',
    sku: 'HL-CMP-03',
    name: 'Classique Guilloché 950',
    subtitle: '950 Platinum · Engine-Turned Silver Dial',
    category: 'Complications',
    tier: 'featured',
    price: 21400,
    finishId: 'platinum',
    image: '/src/assets/images/watch_dress_platinum_1796994869149.jpg',
    editionNote: 'Prepared to Order',
    caliber: 'Ultra-Thin Hand-Wound',
    diameterMm: 39,
    powerReserveHours: 65,
    waterResistanceM: 30,
    jewels: 27,
    frequencyVph: 28800,
    description:
      'An ultra-thin 950 platinum dress reference pairing silver barleycorn guilloché texture with blued steel hands and a hand-stitched alligator strap. Sourced, verified, and fitted to your wrist sizing upon order.',
  },
  {
    id: 'abyssal-ceramic',
    sku: 'HL-CHR-04',
    name: 'Abyssal Ceramic Chronometer',
    subtitle: 'Sintered Zirconia Ceramic · 200m Diver',
    category: 'Chronographs',
    tier: 'atelier',
    price: 11900,
    finishId: 'obsidian',
    image: '/src/assets/images/watch_diver_ceramic_1796994868646.jpg',
    editionNote: 'Sourced on Request',
    caliber: 'Automatic Chronometer Diver',
    diameterMm: 42,
    powerReserveHours: 70,
    waterResistanceM: 200,
    jewels: 29,
    frequencyVph: 28800,
    description:
      'Micro-blasted black zirconia ceramic with a free-sprung balance movement, unidirectional sapphire bezel, and glacier-blue Super-LumiNova indices. Individually procured and pressure-verified before shipment.',
  },
  {
    id: 'meridian-gmt',
    sku: 'HL-CMP-05',
    name: 'Meridian Dual-Time GMT',
    subtitle: 'Champagne Gold & Steel · 24-Hour Bezel',
    category: 'Complications',
    tier: 'atelier',
    price: 16200,
    finishId: 'champagne',
    image: '/src/assets/images/watch_gmt_champagne_1796994869902.jpg',
    editionNote: 'Sourced on Request',
    caliber: 'Automatic Traveler GMT',
    diameterMm: 40.5,
    powerReserveHours: 72,
    waterResistanceM: 150,
    jewels: 30,
    frequencyVph: 28800,
    description:
      'Designed for transcontinental travel with an independent jumping local hour hand, crimson-tipped 24-hour GMT pointer, and warm champagne gold center links. Prepared and bracelet-sized upon client order.',
  },
];

export const ATELIER_IMAGE = '/src/assets/images/atelier_caliber_macro_1796994870053.jpg';
