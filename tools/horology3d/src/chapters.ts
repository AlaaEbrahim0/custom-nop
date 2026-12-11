export type Locale = 'en' | 'ar';

export interface StageChapter {
  code: string;
  eyebrow: string;
  titlePre: string;
  titleEm: string;
  subtitle: string;
}

type ChapterSet = StageChapter[];

export const CHAPTERS: Record<Locale, ChapterSet> = {
  en: [
    {
      code: '01',
      eyebrow: 'Exploded View',
      titlePre: 'Mechanical ',
      titleEm: 'Elegance',
      subtitle:
        'Scroll to separate the watch into its layers — crystal, dial, movement, case and bracelet — then watch it reassemble into one silhouette.',
    },
    {
      code: '02',
      eyebrow: 'Proportion & Light',
      titlePre: 'Sculpted in ',
      titleEm: 'Motion',
      subtitle:
        'Every component drifts smoothly open as you scroll, revealing the interplay of bezel, faceted sapphire and dial finish.',
    },
    {
      code: '03',
      eyebrow: 'Visual Depth',
      titlePre: 'Dial & ',
      titleEm: 'Hands',
      subtitle:
        'Radial tones, recessed counters and slender hands sit above the movement, the face the catalogue photographs first.',
    },
    {
      code: '04',
      eyebrow: 'Inner Rhythm',
      titlePre: 'Heart of ',
      titleEm: 'Horology',
      subtitle:
        'At full separation the gear train and oscillating balance show the mechanical work that sits behind every dial.',
    },
    {
      code: '05',
      eyebrow: 'Case & Bracelet',
      titlePre: 'Built to ',
      titleEm: 'Last',
      subtitle:
        'The middle case, crown and articulated links separate last, the parts that carry the watch on the wrist.',
    },
    {
      code: '06',
      eyebrow: 'Unified Silhouette',
      titlePre: 'Ready to ',
      titleEm: 'Discover',
      subtitle:
        'Everything glides back together — continue below to browse the catalogue by brand and tier.',
    },
  ],
  ar: [
    {
      code: '01',
      eyebrow: 'عرض مُفكّك',
      titlePre: 'أناقة ',
      titleEm: 'ميكانيكية',
      subtitle:
        'مرّر للأسفل لتفكيك الساعة إلى طبقاتها — الكريستال والميناء والحركة والعلبة والسوار — ثم شاهدها تعود قطعة واحدة.',
    },
    {
      code: '02',
      eyebrow: 'التوازن والضوء',
      titlePre: 'نحتٌ في ',
      titleEm: 'الحركة',
      subtitle: 'تتباعد الأجزاء بانسيابية أثناء التمرير لتبرز تناسق الإطار والكريستال وتفاصيل الميناء.',
    },
    {
      code: '03',
      eyebrow: 'عمق التصميم',
      titlePre: 'الميناء ',
      titleEm: 'والعقارب',
      subtitle: 'درجات اللون وتفاصيل الموانئ الفرعية تعكس الروح الكلاسيكية التي تميز كل ساعة في مجموعتنا.',
    },
    {
      code: '04',
      eyebrow: 'النبض الداخلي',
      titlePre: 'روح ',
      titleEm: 'الساعات',
      subtitle: 'في أقصى تباعد، تتجلى التروس والحركة الدوارة كتعبير بصري عن براعة الهندسة الميكانيكية.',
    },
    {
      code: '05',
      eyebrow: 'العلبة والسوار',
      titlePre: 'مصنوعة ',
      titleEm: 'لتدوم',
      subtitle: 'تنفصل العلبة والتاج ووصلات السوار في النهاية، وهي الأجزاء التي تحمل الساعة على المعصم.',
    },
    {
      code: '06',
      eyebrow: 'الشكل المكتمل',
      titlePre: 'جاهزة ',
      titleEm: 'للاقتناء',
      subtitle: 'يعود التصميم ليتجمع في هيئة متكاملة — واصل التمرير لاستعراض المجموعة حسب الماركة والفئة.',
    },
  ],
};
