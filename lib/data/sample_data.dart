import 'package:flutter/material.dart';

import '../models.dart';

/// Placeholder content for the MVP (same idea as the mock-ups).
/// In Sprint 1 this list can come from a real library / backend.
const List<CrochetPattern> samplePatterns = [
  CrochetPattern(
    id: 'granny_pouch',
    name: LText('Granny Square Pouch', 'جراب غراني سكوير'),
    description: LText(
      'A lovely pouch made from classic granny squares. Perfect for daily use or as a handmade gift.',
      'جراب جميل مصنوع من مربعات الغراني الكلاسيكية. مثالي للاستخدام اليومي أو كهدية يدوية الصنع.',
    ),
    level: 0,
    hoursMin: 2,
    hoursMax: 3,
    category: 'bags',
    yarnWeight: 4,
    rows: 24,
    hook: '4.0 mm',
    color: Color(0xFFC27BA0),
    images: [
      'assets/images/pouch_sunflower.jpg',
      'assets/images/pouch_navy.jpg',
    ],
    colors: LText('Dusty Pink, Cream', 'وردي مغبرّ، كريمي'),
    other: LText(
      'Scissors, yarn needle, stitch markers, zipper (optional)',
      'مقص، إبرة خياطة، علّامات غرز، سحّاب (اختياري)',
    ),
    techniques: ['mr', 'ch', 'dc', 'sl st'],
  ),
  CrochetPattern(
    id: 'chunky_cardigan',
    name: LText('Chunky Cardigan', 'كارديغان سميك'),
    description: LText(
      'A cosy oversized cardigan built from big granny squares.',
      'كارديغان دافئ واسع مبني من مربعات غراني كبيرة.',
    ),
    level: 2,
    hoursMin: 8,
    hoursMax: 12,
    category: 'wearables',
    yarnWeight: 5,
    rows: 120,
    hook: '6.5 mm',
    color: Color(0xFF8E5A74),
    images: ['assets/images/cardigan.jpg'],
    colors: LText('Cream, Brown', 'كريمي، بني'),
    other: LText(
      'Scissors, yarn needle, stitch markers',
      'مقص، إبرة خياطة، علّامات غرز',
    ),
    techniques: ['mr', 'ch', 'dc', 'tr', 'sl st'],
  ),
  CrochetPattern(
    id: 'sunflower_bag',
    name: LText('Sunflower Granny Bag', 'حقيبة غراني عباد الشمس'),
    description: LText(
      'A bright tote made of sunflower granny squares.',
      'حقيبة مشرقة مصنوعة من مربعات عباد الشمس.',
    ),
    level: 1,
    hoursMin: 4,
    hoursMax: 6,
    category: 'bags',
    yarnWeight: 4,
    rows: 60,
    hook: '4.5 mm',
    color: Color(0xFF9CB59A),
    images: ['assets/images/sunflower_bag.jpg'],
    colors: LText('Sage Green, Yellow, Brown', 'أخضر مريمي، أصفر، بني'),
    other: LText(
      'Scissors, yarn needle, lining fabric (optional)',
      'مقص، إبرة خياطة، قماش بطانة (اختياري)',
    ),
    techniques: ['mr', 'ch', 'dc', 'sl st'],
  ),
  CrochetPattern(
    id: 'baby_dino',
    name: LText('Baby Dino', 'ديناصور صغير'),
    description: LText(
      'A tiny amigurumi dinosaur, ideal as a keychain.',
      'ديناصور أميغورومي صغير، مثالي كميدالية مفاتيح.',
    ),
    level: 0,
    hoursMin: 2,
    hoursMax: 4,
    category: 'toys',
    yarnWeight: 3,
    rows: 30,
    hook: '3.0 mm',
    color: Color(0xFF7FA66E),
    images: ['assets/images/baby_dino.jpg'],
    colors: LText('Green, Yellow', 'أخضر، أصفر'),
    other: LText(
      'Safety eyes, fiberfill, yarn needle',
      'عيون أمان، حشوة، إبرة خياطة',
    ),
    techniques: ['mr', 'sc', 'sl st'],
  ),
  CrochetPattern(
    id: 'daisy_tote',
    name: LText('Daisy Tote Bag', 'حقيبة الأقحوان'),
    description: LText(
      'A cheerful tote covered in daisy squares.',
      'حقيبة مبهجة مغطاة بمربعات الأقحوان.',
    ),
    level: 1,
    hoursMin: 3,
    hoursMax: 5,
    category: 'bags',
    yarnWeight: 4,
    rows: 50,
    hook: '4.0 mm',
    color: Color(0xFFE08FB4),
    images: ['assets/images/daisy_tote.jpg'],
    colors: LText('Pink, White, Yellow', 'وردي، أبيض، أصفر'),
    other: LText('Scissors, yarn needle', 'مقص، إبرة خياطة'),
    techniques: ['mr', 'ch', 'dc', 'sl st'],
  ),
  CrochetPattern(
    id: 'tulip_coaster',
    name: LText('Tulip Coaster', 'قاعدة كوب التوليب'),
    description: LText(
      'A quick round coaster with a tulip border.',
      'قاعدة كوب دائرية سريعة بحافة على شكل توليب.',
    ),
    level: 0,
    hoursMin: 1,
    hoursMax: 2,
    category: 'home',
    yarnWeight: 4,
    rows: 12,
    hook: '4.0 mm',
    color: Color(0xFFB68DB5),
    images: ['assets/images/tulip_coaster.jpg'],
    colors: LText('Green, Cream, Pink', 'أخضر، كريمي، وردي'),
    other: LText('Scissors, yarn needle', 'مقص، إبرة خياطة'),
    techniques: ['mr', 'ch', 'dc', 'sl st'],
  ),
  CrochetPattern(
    id: 'cute_octopus',
    name: LText('Cute Octopus', 'أخطبوط لطيف'),
    description: LText(
      'A small, soft octopus toy with curly arms.',
      'لعبة أخطبوط صغيرة وناعمة بأذرع ملتفة.',
    ),
    level: 0,
    hoursMin: 2,
    hoursMax: 4,
    category: 'toys',
    yarnWeight: 3,
    rows: 28,
    hook: '3.0 mm',
    color: Color(0xFF8FB4D9),
    images: ['assets/images/cute_octopus.jpg'],
    colors: LText('Blue, Pink', 'أزرق، وردي'),
    other: LText(
      'Safety eyes, fiberfill, yarn needle',
      'عيون أمان، حشوة، إبرة خياطة',
    ),
    techniques: ['mr', 'sc', 'sl st'],
  ),
  CrochetPattern(
    id: 'granny_bag',
    name: LText('Granny Square Bag', 'حقيبة غراني سكوير'),
    description: LText(
      'A classic shoulder bag made of granny squares in a diagonal layout.',
      'حقيبة كتف كلاسيكية من مربعات الغراني بتصميم قطري.',
    ),
    level: 1,
    hoursMin: 5,
    hoursMax: 7,
    category: 'bags',
    yarnWeight: 4,
    rows: 45,
    hook: '4.0 mm',
    color: Color(0xFFA0634F),
    images: [
      'assets/images/granny_bag_brown.jpg',
      'assets/images/granny_bag_blue.jpg',
    ],
    colors: LText('Brown, Cream', 'بني، كريمي'),
    other: LText(
      'Scissors, yarn needle, stitch markers',
      'مقص، إبرة خياطة، علّامات غرز',
    ),
    techniques: ['mr', 'ch', 'dc', 'sl st'],
  ),
];

CrochetPattern? patternById(String id) {
  for (final p in samplePatterns) {
    if (p.id == id) return p;
  }
  return null;
}

/// Generic steps per category (placeholder content).
const Map<String, List<LText>> _steps = {
  'bags': [
    LText(
      'Make the granny squares: start with a magic ring and work rounds of dc.',
      'اصنع مربعات الغراني: ابدأ بحلقة سحرية واعمل جولات من الغرز المزدوجة.',
    ),
    LText(
      'Join the squares together with slip stitches.',
      'اربط المربعات معًا بغرز الوصل.',
    ),
    LText(
      'Add the handles, weave in the ends and finish.',
      'أضف المقابض وأخفِ الأطراف وأنهِ العمل.',
    ),
  ],
  'toys': [
    LText(
      'Start with a magic ring and work the body in rounds.',
      'ابدأ بحلقة سحرية واعمل الجسم في جولات.',
    ),
    LText(
      'Stuff lightly as you close the body.',
      'احشُ بخفة أثناء إغلاق الجسم.',
    ),
    LText(
      'Make the small parts, sew them on and add the eyes.',
      'اصنع الأجزاء الصغيرة وخِطها وأضف العينين.',
    ),
  ],
  'wearables': [
    LText('Make all the squares or panels.', 'اصنع كل المربعات أو الألواح.'),
    LText(
      'Join the pieces into the body and sleeves.',
      'اربط القطع لتكوين الجسم والأكمام.',
    ),
    LText('Add the edging and weave in the ends.', 'أضف الحافة وأخفِ الأطراف.'),
  ],
  'home': [
    LText('Start with a magic ring.', 'ابدأ بحلقة سحرية.'),
    LText(
      'Work increasing rounds until the piece is the right size.',
      'اعمل جولات متزايدة حتى يصبح الحجم مناسبًا.',
    ),
    LText(
      'Add the decorative border and weave in the ends.',
      'أضف الحافة الزخرفية وأخفِ الأطراف.',
    ),
  ],
};

List<LText> stepsFor(String category) => _steps[category] ?? _steps['home']!;

// ---- Crochet guide data (readable offline) ----

class Stitch {
  final String abbr;
  final LText name;
  const Stitch(this.abbr, this.name);
}

const List<Stitch> stitchTable = [
  Stitch('mr', LText('Magic ring', 'حلقة سحرية')),
  Stitch('ch', LText('Chain', 'غرزة السلسلة')),
  Stitch('sl st', LText('Slip stitch', 'غرزة وصل')),
  Stitch('sc', LText('Single crochet', 'غرزة مفردة')),
  Stitch('hdc', LText('Half double crochet', 'نصف غرزة مزدوجة')),
  Stitch('dc', LText('Double crochet', 'غرزة مزدوجة')),
  Stitch('tr', LText('Treble crochet', 'غرزة ثلاثية')),
];

Stitch? stitchByAbbr(String a) {
  for (final s in stitchTable) {
    if (s.abbr == a) return s;
  }
  return null;
}

class YarnWeightInfo {
  final int weight;
  final LText name;
  final String hookRange;
  const YarnWeightInfo(this.weight, this.name, this.hookRange);
}

const List<YarnWeightInfo> yarnWeightTable = [
  YarnWeightInfo(3, LText('Light / DK', 'خفيف / DK'), '4.5 – 5.5 mm'),
  YarnWeightInfo(
    4,
    LText('Medium / Worsted', 'متوسط / Worsted'),
    '5.5 – 6.5 mm',
  ),
  YarnWeightInfo(5, LText('Bulky', 'سميك'), '6.5 – 9 mm'),
];

class HookSize {
  final String mm;
  final String us;
  const HookSize(this.mm, this.us);
}

const List<HookSize> hookSizeTable = [
  HookSize('2.25 mm', 'B-1'),
  HookSize('2.75 mm', 'C-2'),
  HookSize('3.25 mm', 'D-3'),
  HookSize('3.5 mm', 'E-4'),
  HookSize('3.75 mm', 'F-5'),
  HookSize('4.0 mm', 'G-6'),
  HookSize('4.5 mm', '7'),
  HookSize('5.0 mm', 'H-8'),
  HookSize('5.5 mm', 'I-9'),
  HookSize('6.0 mm', 'J-10'),
  HookSize('6.5 mm', 'K-10.5'),
  HookSize('8.0 mm', 'L-11'),
  HookSize('9.0 mm', 'M/N-13'),
];

class Tutorial {
  final LText title;
  final String image;
  final String url; // opens in YouTube (or the browser)
  final String source; // channel credit shown on the card
  final String duration; // typed by hand ('' = not shown)
  const Tutorial(this.title, this.image, this.url, this.source, this.duration);

  /// Cover = the video's own YouTube thumbnail (needs internet).
  /// [image] is the offline fallback.
  String get thumbnail =>
      'https://i.ytimg.com/vi/${Uri.parse(url).queryParameters['v'] ?? ''}/hqdefault.jpg';
}

// Videos by Oombawka Design Crochet (free beginner series). The app only
// links to them, it does not copy or embed them.
const List<Tutorial> tutorialTable = [
  Tutorial(
    LText('Slip knot & starting chain', 'عقدة البداية وسلسلة البداية'),
    'assets/images/tut_slipknot.jpg',
    'https://www.youtube.com/watch?v=KTC7nweVPzQ',
    'Oombawka Design Crochet',
    '3:12',
  ),
  Tutorial(
    LText('Double crochet (dc)', 'الغرزة المزدوجة (dc)'),
    'assets/images/tut_dc.jpg',
    'https://www.youtube.com/watch?v=ap4vJWSIYzU',
    'Oombawka Design Crochet',
    '', // TODO: type the length shown on YouTube, e.g. '5:40'
  ),
  Tutorial(
    LText('Magic ring', 'الحلقة السحرية'),
    'assets/images/tut_magicring.jpg',
    'https://www.youtube.com/watch?v=rzusD6zLML4',
    'Oombawka Design Crochet',
    '6:25',
  ),
];
