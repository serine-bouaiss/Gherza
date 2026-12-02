import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';

/// Every text of the app in English [0] and Arabic [1].
const Map<String, List<String>> _strings = {
  // Navigation
  'home': ['Home', 'الرئيسية'],
  'explore': ['Explore', 'استكشف'],
  'projects': ['Projects', 'مشاريعي'],
  'stash': ['Stash', 'المخزون'],
  'profile': ['Profile', 'حسابي'],
  // Home
  'greet_morning': ['Good morning', 'صباح الخير'],
  'greet_afternoon': ['Good afternoon', 'مساء الخير'],
  'greet_evening': ['Good evening', 'مساء الخير'],
  'tagline': ["Let's keep your creativity going.", 'لنواصل إبداعك.'],
  'current_project': ['Current project', 'المشروع الحالي'],
  'continue_project': ['Continue Project', 'متابعة المشروع'],
  'no_project': [
    'No project in progress yet. Pick a pattern to start!',
    'لا يوجد مشروع قيد التنفيذ. اختر نمطًا لتبدأ!',
  ],
  'browse_patterns': ['Browse patterns', 'تصفّح الأنماط'],
  'row_of': ['Row {a} of {b}', 'الصف {a} من {b}'],
  'spent': ['{t} spent', 'الوقت المستغرق {t}'],
  'for_you': ['For you', 'لك'],
  'see_all': ['See all', 'عرض الكل'],
  'pin_hint': [
    'Pin more patterns you love to get better recommendations.',
    'ثبّت المزيد من الأنماط التي تحبها للحصول على توصيات أفضل.',
  ],
  // Explore
  'all_patterns': ['All patterns', 'كل الأنماط'],
  'saved_tab': ['Saved', 'المحفوظة'],
  'search_hint': ['Search patterns...', 'ابحث عن الأنماط...'],
  'no_results': ['No patterns found', 'لا توجد أنماط'],
  'filters': ['Filters', 'التصفية'],
  'reset': ['Reset', 'إعادة ضبط'],
  'difficulty': ['Difficulty', 'المستوى'],
  'time_needed': ['Time needed', 'الوقت اللازم'],
  'category': ['Category', 'الفئة'],
  'yarn_weight': ['Yarn weight', 'سُمك الخيط'],
  'stash_only': [
    'Only patterns I can make with my stash',
    'أنماط يمكنني تنفيذها بمخزوني فقط',
  ],
  'clear_all': ['Clear all', 'مسح الكل'],
  'show_patterns': ['Show {n} patterns', 'عرض {n} نمطًا'],
  'beginner': ['Beginner', 'مبتدئ'],
  'intermediate': ['Intermediate', 'متوسط'],
  'advanced': ['Advanced', 'متقدم'],
  'cat_bags': ['Bags', 'حقائب'],
  'cat_toys': ['Toys', 'ألعاب'],
  'cat_wearables': ['Wearables', 'ملبوسات'],
  'cat_home': ['Home', 'المنزل'],
  'w3': ['Light (3)', 'خفيف (3)'],
  'w4': ['Medium (4)', 'متوسط (4)'],
  'w5': ['Bulky (5)', 'سميك (5)'],
  't0': ['< 2h', 'أقل من 2 س'],
  't1': ['2–4h', '2–4 س'],
  't2': ['4–8h', '4–8 س'],
  't3': ['8h+', '+8 س'],
  // Pattern detail
  'overview': ['Overview', 'نظرة عامة'],
  'materials': ['Materials', 'المواد'],
  'techniques': ['Techniques', 'التقنيات'],
  'instructions': ['Instructions', 'التعليمات'],
  'save': ['Save', 'حفظ'],
  'saved_btn': ['Saved', 'محفوظ'],
  'start_project': ['Start Project', 'ابدأ المشروع'],
  'project_started': ['Project started!', 'بدأ المشروع!'],
  'already_started': [
    'You already have this project in progress.',
    'هذا المشروع قيد التنفيذ بالفعل.',
  ],
  'rows': ['Rows', 'الصفوف'],
  'hook': ['Hook', 'الإبرة'],
  'yarn_label': ['Yarn', 'الخيط'],
  'colors_label': ['Colors', 'الألوان'],
  'hook_label': ['Hook', 'الإبرة'],
  'other_label': ['Other', 'أخرى'],
  // Projects
  'in_progress': ['In Progress', 'قيد التنفيذ'],
  'completed': ['Completed', 'مكتملة'],
  'stats': ['{a} in progress · {b} completed', '{a} قيد التنفيذ · {b} مكتملة'],
  'started_on': ['Started on {d}', 'بدأ في {d}'],
  'row_counter': ['Row Counter', 'عدّاد الصفوف'],
  'timer': ['Timer', 'المؤقت'],
  'start_timer': ['Start', 'ابدأ'],
  'pause': ['Pause', 'إيقاف مؤقت'],
  'resume': ['Resume', 'استئناف'],
  'mark_done': ['Mark as completed', 'تحديد كمكتمل'],
  'delete': ['Delete', 'حذف'],
  'time_spent': ['Time spent', 'الوقت المستغرق'],
  'no_in_progress': [
    'No projects in progress. Start one from a pattern!',
    'لا توجد مشاريع قيد التنفيذ. ابدأ واحدًا من نمط!',
  ],
  'no_completed': ['No completed projects yet.', 'لا توجد مشاريع مكتملة بعد.'],
  'confirm_delete': ['Delete this project?', 'حذف هذا المشروع؟'],
  'cancel': ['Cancel', 'إلغاء'],
  // Stash
  'yarn_tab': ['Yarn', 'الخيوط'],
  'tools_tab': ['Hooks & Tools', 'الإبر والأدوات'],
  'empty_stash': [
    'Your stash is empty. Tap + to add yarn.',
    'مخزونك فارغ. اضغط + لإضافة خيط.',
  ],
  'empty_tools': [
    'No tools yet. Tap + to add a hook or tool.',
    'لا توجد أدوات. اضغط + لإضافة إبرة أو أداة.',
  ],
  'add_yarn': ['Add Yarn', 'إضافة خيط'],
  'name': ['Name', 'الاسم'],
  'color': ['Color', 'اللون'],
  'weight': ['Weight', 'السُمك'],
  'quantity': ['Quantity', 'الكمية'],
  'g': ['g', 'غ'],
  'save_yarn': ['Save Yarn', 'حفظ الخيط'],
  'name_required': ['Please enter a name', 'أدخل الاسم'],
  'qty_invalid': ['Enter a valid quantity', 'أدخل كمية صحيحة'],
  'add_tool': ['Add tool', 'إضافة أداة'],
  'tool_hint': ['e.g. 4.0 mm hook', 'مثال: إبرة 4.0 ملم'],
  'add': ['Add', 'إضافة'],
  'col_pink': ['Dusty Pink', 'وردي مغبرّ'],
  'col_cream': ['Cream', 'كريمي'],
  'col_sage': ['Sage Green', 'أخضر مريمي'],
  'col_blue': ['Sky Blue', 'أزرق سماوي'],
  'col_yellow': ['Yellow', 'أصفر'],
  'col_purple': ['Lilac', 'بنفسجي فاتح'],
  'col_white': ['White', 'أبيض'],
  'col_black': ['Black', 'أسود'],
  // Profile
  'guest': ['Guest', 'ضيف'],
  'pinned': ['Pinned', 'مثبّتة'],
  'my_pins': ['My Pins', 'مثبّتاتي'],
  'no_pins': ['No saved patterns yet.', 'لا توجد أنماط محفوظة بعد.'],
  'crochet_guide': ['Crochet Guide', 'دليل الكروشيه'],
  // Guide
  'tutorials': ['Tutorials', 'الدروس'],
  'stitches': ['Stitches', 'الغرز'],
  'yarn_weights': ['Yarn Weights', 'سُمك الخيوط'],
  'hook_sizes': ['Hook Sizes', 'مقاسات الإبر'],
  'basic_tech': ['Basic Techniques', 'التقنيات الأساسية'],
  'coming_soon': ['Video · coming soon', 'فيديو · قريبًا'],
  'hook_note': [
    'Sizes can vary slightly between brands.',
    'قد تختلف المقاسات قليلًا بين العلامات التجارية.',
  ],
  'yarn_note': [
    'Typical hook range. Bags are often worked with a smaller hook for a tighter fabric.',
    'مدى الإبرة المعتاد. تُصنع الحقائب غالبًا بإبرة أصغر لنسيج أكثر إحكامًا.',
  ],
  // Settings
  'settings': ['Settings', 'الإعدادات'],
  'dark_mode': ['Dark mode', 'الوضع الداكن'],
  'language': ['Language', 'اللغة'],
  'display_name': ['Your name', 'اسمك'],
  'about': ['Gherza v0.1 (MVP)', 'Gherza الإصدار 0.1 (نسخة أولية)'],
  // Onboarding
  'tagline_short': ['Your crochet companion', 'رفيقك في عالم الكروشيه'],
  'choose_language': ['Choose your language', 'اختر لغتك'],
  'skill_level': ['Your skill level', 'مستواك في الكروشيه'],
  'lvl_beginner_sub': ["I'm just starting out", 'أبدأ للتو'],
  'lvl_intermediate_sub': ['I know the basic stitches', 'أعرف الغرز الأساسية'],
  'lvl_advanced_sub': ['I read patterns with ease', 'أقرأ الأنماط بسهولة'],
  'continue': ['Continue', 'متابعة'],
  'skip': ['Skip for now', 'تخطي الآن'],
  // Active project
  'current_step': ['Current step', 'الخطوة الحالية'],
  'step_of': ['Step {a} of {b}', 'الخطوة {a} من {b}'],
  'percent_done': ['{p}% complete', 'اكتمل {p}%'],
  'notes': ['Notes', 'ملاحظات'],
  'note_hint': ['Add a note for this project...', 'أضف ملاحظة لهذا المشروع...'],
  'previous': ['Previous', 'السابق'],
  'next_step': ['Next step', 'الخطوة التالية'],
  // Profile / misc
  'my_patterns': ['My Patterns', 'أنماطي'],
  'my_stitches': ['My Stitches', 'غرزي'],
  'feature_soon': ['Coming soon', 'قريبًا'],
  'photo_soon': [
    'Adding your own photo is coming soon.',
    'إضافة صورتك الخاصة قريبًا.',
  ],
  // Settings
  'units': ['Units', 'الوحدات'],
  'grams_full': ['Grams (g)', 'غرام (غ)'],
  'stitch_terms': ['Stitch terms', 'مصطلحات الغرز'],
  'us_terms': ['US', 'أمريكية'],
  'backup_title': [
    'Save your progress across devices',
    'احفظ تقدمك على كل أجهزتك',
  ],
  'backup_sub': [
    'Email only, no password',
    'بريد إلكتروني فقط، بدون كلمة مرور',
  ],
  'device_only': ['This device only', 'على هذا الجهاز فقط'],
};

extension L10n on BuildContext {
  bool get isAr => Provider.of<AppState>(this, listen: false).isArabic;

  /// Translate a key into the current language.
  String tr(String key) => (_strings[key] ?? [key, key])[isAr ? 1 : 0];
}

String fmtClock(int sec) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(sec ~/ 3600)}:${two((sec % 3600) ~/ 60)}:${two(sec % 60)}';
}

String fmtDuration(BuildContext c, int sec) {
  final h = sec ~/ 3600;
  final m = (sec % 3600) ~/ 60;
  if (c.isAr) return h > 0 ? '$h س $m د' : '$m د';
  return h > 0 ? '${h}h ${m}m' : '${m}m';
}
