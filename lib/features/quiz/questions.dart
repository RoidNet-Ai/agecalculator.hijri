/// Localized content of one quiz question.
class QContent {
  const QContent(this.q, this.choices, this.expl);
  final String q;
  final List<String> choices;
  final String expl;
}

class Q {
  const Q(
    this.id,
    this.cat,
    this.q,
    this.choices,
    this.answer,
    this.expl, {
    this.l10n = const {},
  });

  final String id;
  final String cat;

  /// English question text (fallback for languages without a translation).
  final String q;
  final List<String> choices;
  final int answer;
  final String expl;

  /// Per-language content, keyed by language code ('ar', ...).
  final Map<String, QContent> l10n;

  /// String-table key for the source label shown under the explanation.
  String get src => 'quizSrcApp';

  /// Content in [code], falling back to English.
  QContent forLang(String code) => l10n[code] ?? QContent(q, choices, expl);
}

final questions = <Q>[
  Q(
    'h01',
    'hijri',
    'The Hijri calendar here is:',
    [
      'a lunar guess',
      'the old Persian calendar',
      'the Umm al-Qura calendar',
      'a solar calendar',
    ],
    2,
    'The app uses the official Umm al-Qura table.',
    l10n: {
      'ar': QContent(
        'التقويم الهجري المستخدم هنا هو:',
        [
          'تخمين قمري',
          'التقويم الفارسي القديم',
          'تقويم أم القرى',
          'تقويم شمسي',
        ],
        'يستخدم التطبيق جدول أم القرى الرسمي.',
      ),
    },
  ),
  Q(
    'h02',
    'hijri',
    'The Umm al-Qura table here covers:',
    ['1900 to 2100 AH', '1 to 100 AH', '2000 to 3000 AH', '1356 to 1500 AH'],
    3,
    'Inside 1356-1500 AH the official table applies.',
    l10n: {
      'ar': QContent(
        'يغطي جدول أم القرى هنا:',
        [
          'من 1900 إلى 2100 هـ',
          'من 1 إلى 100 هـ',
          'من 2000 إلى 3000 هـ',
          'من 1356 إلى 1500 هـ',
        ],
        'ضمن الفترة من 1356 إلى 1500 هـ يطبق الجدول الرسمي.',
      ),
    },
  ),
  Q(
    'h03',
    'hijri',
    'The Hijri year is based on:',
    ['the sun', 'the seasons', 'the moon', 'the tides'],
    2,
    'Hijri months follow the lunar cycle.',
    l10n: {
      'ar': QContent(
        'السنة الهجرية مبنية على:',
        ['الشمس', 'الفصول', 'القمر', 'المد والجزر'],
        'الأشهر الهجرية تتبع الدورة القمرية.',
      ),
    },
  ),
  Q(
    'h04',
    'hijri',
    'A Hijri year has about:',
    ['365 days', '354 days', '400 days', '300 days'],
    1,
    'Twelve lunar months give about 354 days.',
    l10n: {
      'ar': QContent(
        'السنة الهجرية تتكون من نحو:',
        ['365 يوماً', '354 يوماً', '400 يوم', '300 يوم'],
        'اثنا عشر شهراً قمرياً تعطي نحو 354 يوماً.',
      ),
    },
  ),
  Q(
    'h05',
    'hijri',
    'A Hijri month has:',
    ['28 or 29 days', '29 or 30 days', '30 or 31 days', 'always 30 days'],
    1,
    'Lunar months run 29 or 30 days.',
    l10n: {
      'ar': QContent(
        'الشهر الهجري يتكون من:',
        ['28 أو 29 يوماً', '29 أو 30 يوماً', '30 أو 31 يوماً', '30 يوماً دائماً'],
        'الأشهر القمرية تكون 29 أو 30 يوماً.',
      ),
    },
  ),
  Q(
    'h06',
    'hijri',
    'An adjustment shifts the Hijri date by:',
    ['whole months', 'whole days', 'whole years', 'whole weeks'],
    1,
    'Moon-sighting differences move the date by whole days.',
    l10n: {
      'ar': QContent(
        'التعديل يغير التاريخ الهجري بمقدار:',
        ['أشهر كاملة', 'أيام كاملة', 'سنوات كاملة', 'أسابيع كاملة'],
        'اختلافات رؤية الهلال تحرك التاريخ بأيام كاملة.',
      ),
    },
  ),
  Q(
    'h07',
    'hijri',
    'Hijri total months are:',
    [
      'years + months',
      'years x 12 + months',
      'years x 10 + months',
      'months only',
    ],
    1,
    'Total months = years x 12 plus months.',
    l10n: {
      'ar': QContent(
        'إجمالي الأشهر الهجرية يساوي:',
        [
          'السنوات زائد الأشهر',
          'السنوات مضروبة في 12 زائد الأشهر',
          'السنوات مضروبة في 10 زائد الأشهر',
          'الأشهر فقط',
        ],
        'إجمالي الأشهر يساوي السنوات مضروبة في 12 زائد الأشهر.',
      ),
    },
  ),
  Q(
    'h08',
    'hijri',
    'The Hijri and Gregorian dates here show:',
    ['side by side', 'Hijri only', 'Gregorian only', 'neither'],
    0,
    'Both calendars show side by side.',
    l10n: {
      'ar': QContent(
        'يعرض التطبيق التاريخين الهجري والميلادي:',
        ['جنباً إلى جنب', 'الهجري فقط', 'الميلادي فقط', 'لا يعرضهما'],
        'يظهر التقويمان جنباً إلى جنب.',
      ),
    },
  ),
  Q(
    'h09',
    'hijri',
    'The first Hijri month is:',
    ['Ramadan', 'Shawwal', 'Muharram', 'Dhu al-Hijja'],
    2,
    'The Hijri year starts with Muharram.',
    l10n: {
      'ar': QContent(
        'أول شهر هجري هو:',
        ['رمضان', 'شوال', 'محرم', 'ذو الحجة'],
        'تبدأ السنة الهجرية بشهر محرم.',
      ),
    },
  ),
  Q(
    'h10',
    'hijri',
    'The Hijri calendar counts from:',
    ['the Hijra', 'the solstice', 'a coronation', 'an eclipse'],
    0,
    'Hijri years count from the Hijra.',
    l10n: {
      'ar': QContent(
        'يبدأ عد السنوات الهجرية من:',
        ['الهجرة', 'الانقلاب الشمسي', 'تتويج ملك', 'كسوف'],
        'تبدأ السنوات الهجرية من الهجرة النبوية.',
      ),
    },
  ),
  Q(
    'a01',
    'age',
    'Age in years counts:',
    [
      'the started years count',
      'months only',
      'completed years only',
      'weeks only',
    ],
    2,
    'Age counts the completed years first.',
    l10n: {
      'ar': QContent(
        'العمر بالسنوات يحسب:',
        [
          'عدد السنوات التي بدأت',
          'الأشهر فقط',
          'السنوات المكتملة فقط',
          'الأسابيع فقط',
        ],
        'يحسب العمر السنوات المكتملة أولاً.',
      ),
    },
  ),
  Q(
    'a02',
    'age',
    'After the years, the app counts:',
    ['months and days', 'hours and minutes', 'weeks only', 'seconds'],
    0,
    'The remainder splits into months and days.',
    l10n: {
      'ar': QContent(
        'بعد السنوات يحسب التطبيق:',
        ['الأشهر والأيام', 'الساعات والدقائق', 'الأسابيع فقط', 'الثواني'],
        'يقسم الباقي إلى أشهر وأيام.',
      ),
    },
  ),
  Q(
    'a03',
    'age',
    'A birthday countdown counts:',
    [
      'all the days since your birth',
      'whole years',
      'lunar months',
      'days to the next birthday',
    ],
    3,
    'The countdown runs to the next birthday.',
    l10n: {
      'ar': QContent(
        'العد التنازلي لعيد الميلاد يحسب:',
        [
          'كل الأيام منذ ولادتك',
          'سنوات كاملة',
          'أشهر قمرية',
          'الأيام حتى عيد الميلاد التالي',
        ],
        'يستمر العد حتى عيد الميلاد التالي.',
      ),
    },
  ),
  Q(
    'a04',
    'age',
    'Total months of age are:',
    [
      'years + months',
      'years x 12 + months',
      'months plus the days',
      'days / 7',
    ],
    1,
    'Total months = years x 12 plus months.',
    l10n: {
      'ar': QContent(
        'إجمالي أشهر العمر يساوي:',
        [
          'السنوات زائد الأشهر',
          'السنوات مضروبة في 12 زائد الأشهر',
          'الأشهر زائد الأيام',
          'الأيام مقسومة على 7',
        ],
        'إجمالي الأشهر يساوي السنوات مضروبة في 12 زائد الأشهر.',
      ),
    },
  ),
  Q(
    'a05',
    'age',
    'A person born in February 2000 turns 26 in:',
    ['2025', '2027', '2026', '2024'],
    2,
    '2000 + 26 = 2026.',
    l10n: {
      'ar': QContent(
        'من ولد في فبراير 2000 يتم 26 عاماً في:',
        ['2025', '2027', '2026', '2024'],
        '2000 زائد 26 يساوي 2026.',
      ),
    },
  ),
  Q(
    'a06',
    'age',
    'The people tab stores:',
    ['your phone contacts', 'photos', 'messages', 'saved birthdays'],
    3,
    'Save birthdays to track ages for each person.',
    l10n: {
      'ar': QContent(
        'يخزن تبويب الأشخاص:',
        [
          'جهات اتصال هاتفك',
          'الصور',
          'الرسائل',
          'أعياد الميلاد المحفوظة',
        ],
        'احفظ أعياد الميلاد لمتابعة عمر كل شخص.',
      ),
    },
  ),
  Q(
    'a07',
    'age',
    'The convert tab turns:',
    [
      'Gregorian into Hijri dates',
      'whole years into weeks only',
      'days into hours',
      'months into seconds',
    ],
    0,
    'Convert any date between the two calendars.',
    l10n: {
      'ar': QContent(
        'تبويب التحويل يحول:',
        [
          'التواريخ الميلادية إلى هجرية',
          'السنوات الكاملة إلى أسابيع فقط',
          'الأيام إلى ساعات',
          'الأشهر إلى ثوانٍ',
        ],
        'حول أي تاريخ بين التقويمين.',
      ),
    },
  ),
  Q(
    'a08',
    'age',
    'Age at a past date uses:',
    [
      'the current day only',
      'any chosen date',
      'next year only',
      'midnight only',
    ],
    1,
    'Pick a date to see the age then.',
    l10n: {
      'ar': QContent(
        'حساب العمر في تاريخ ماضٍ يستخدم:',
        [
          'اليوم الحالي فقط',
          'أي تاريخ تختاره',
          'السنة التالية فقط',
          'منتصف الليل فقط',
        ],
        'اختر تاريخاً لترى العمر حينها.',
      ),
    },
  ),
  Q(
    'a09',
    'age',
    'Exact age needs:',
    [
      'the birth date',
      'the birth hospital',
      'the birth weight',
      'the birth time zone',
    ],
    0,
    'The birth date alone gives the exact age.',
    l10n: {
      'ar': QContent(
        'العمر الدقيق يحتاج إلى:',
        [
          'تاريخ الميلاد',
          'مستشفى الولادة',
          'وزن الولادة',
          'المنطقة الزمنية للولادة',
        ],
        'تاريخ الميلاد وحده يكفي لحساب العمر الدقيق.',
      ),
    },
  ),
  Q(
    'a10',
    'age',
    'A one-year-old is in their:',
    ['first year', 'second year', 'third year', 'tenth month'],
    1,
    'After one completed year, the second year begins.',
    l10n: {
      'ar': QContent(
        'الطفل الذي أتم عاماً واحداً هو في:',
        ['عامه الأول', 'عامه الثاني', 'عامه الثالث', 'شهره العاشر'],
        'بعد اكتمال السنة الأولى تبدأ السنة الثانية.',
      ),
    },
  ),
  Q(
    'x01',
    'concepts',
    'Your saved birthdays stay:',
    ['in the cloud', 'with contacts', 'on a server', 'on the device'],
    3,
    'Works offline, no account; data stays on the device.',
    l10n: {
      'ar': QContent(
        'تبقى أعياد الميلاد المحفوظة:',
        ['في السحابة', 'مع جهات الاتصال', 'على خادم', 'على الجهاز'],
        'يعمل دون إنترنت ودون حساب، وتبقى البيانات على الجهاز.',
      ),
    },
  ),
  Q(
    'x02',
    'concepts',
    'This app gives:',
    [
      'horoscopes',
      'official legal documents',
      'exact calendar ages',
      'star charts',
    ],
    2,
    'Exact ages in both calendars from the birth date.',
    l10n: {
      'ar': QContent(
        'يقدم هذا التطبيق:',
        [
          'الأبراج',
          'مستندات قانونية رسمية',
          'أعماراً دقيقة بالتقويمين',
          'خرائط النجوم',
        ],
        'أعمار دقيقة بالتقويمين انطلاقاً من تاريخ الميلاد.',
      ),
    },
  ),
  Q(
    'x03',
    'concepts',
    'The app languages include:',
    [
      'only English',
      'only Arabic',
      'English, Arabic, Turkish, Urdu, Indonesian and French',
      'only French',
    ],
    2,
    'Six languages, with full right-to-left layout for Arabic and Urdu.',
    l10n: {
      'ar': QContent(
        'لغات التطبيق تشمل:',
        [
          'الإنجليزية فقط',
          'العربية فقط',
          'الإنجليزية والعربية والتركية والأردية والإندونيسية والفرنسية',
          'الفرنسية فقط',
        ],
        'ست لغات مع واجهة كاملة من اليمين إلى اليسار للعربية والأردية.',
      ),
    },
  ),
  Q(
    'x04',
    'concepts',
    'The backup tab lets you:',
    [
      'post online',
      'sync contacts',
      'print family photo albums',
      'keep a copy of your data',
    ],
    3,
    'Back up the saved data and restore it later.',
    l10n: {
      'ar': QContent(
        'يتيح لك تبويب النسخ الاحتياطي:',
        [
          'النشر على الإنترنت',
          'مزامنة جهات الاتصال',
          'طباعة ألبومات صور العائلة',
          'الاحتفاظ بنسخة من بياناتك',
        ],
        'انسخ بياناتك المحفوظة واستعدها لاحقاً.',
      ),
    },
  ),
  Q(
    'x05',
    'concepts',
    'Famous birthdays in the app are:',
    [
      'your contacts',
      'public and religious holidays',
      'built-in reference dates',
      'prayer times',
    ],
    2,
    'A built-in list of famous birthdays for reference.',
    l10n: {
      'ar': QContent(
        'أعياد ميلاد المشاهير في التطبيق هي:',
        [
          'جهات اتصالك',
          'عطلات عامة ودينية',
          'تواريخ مرجعية مدمجة',
          'أوقات الصلاة',
        ],
        'قائمة مدمجة بأعياد ميلاد المشاهير للاطلاع.',
      ),
    },
  ),
  Q(
    'x06',
    'concepts',
    'This app needs:',
    ['an internet link', 'a phone sync', 'a subscription', 'no account'],
    3,
    'No account, no sign-up; works offline.',
    l10n: {
      'ar': QContent(
        'يحتاج هذا التطبيق إلى:',
        ['اتصال بالإنترنت', 'مزامنة الهاتف', 'اشتراك', 'لا يحتاج إلى حساب'],
        'لا حساب ولا تسجيل، ويعمل دون إنترنت.',
      ),
    },
  ),
  Q(
    'x07',
    'concepts',
    'Notifications can remind you of:',
    ['the daily prayer times', 'upcoming birthdays', 'appointments', 'sales'],
    1,
    'Birthday reminders come from the saved people.',
    l10n: {
      'ar': QContent(
        'يمكن للإشعارات أن تذكرك بـ:',
        [
          'أوقات الصلاة اليومية',
          'أعياد الميلاد القادمة',
          'المواعيد',
          'التخفيضات',
        ],
        'تأتي تذكيرات أعياد الميلاد من الأشخاص المحفوظين.',
      ),
    },
  ),
  Q(
    'x08',
    'concepts',
    'A sensible use of this app is:',
    [
      'checking a Hijri birthday',
      'filing documents',
      'reading horoscopes',
      'planning weekly family meals',
    ],
    0,
    'Check ages and birthdays in either calendar.',
    l10n: {
      'ar': QContent(
        'استخدام مناسب لهذا التطبيق هو:',
        [
          'التحقق من عيد ميلاد هجري',
          'حفظ المستندات',
          'قراءة الأبراج',
          'التخطيط لوجبات العائلة الأسبوعية',
        ],
        'تحقق من الأعمار وأعياد الميلاد في كلا التقويمين.',
      ),
    },
  ),
  Q(
    'x09',
    'concepts',
    'The share option sends:',
    [
      'the age summary',
      'your full contact list',
      'your location',
      'the whole app',
    ],
    0,
    'Share the age summary with someone.',
    l10n: {
      'ar': QContent(
        'خيار المشاركة يرسل:',
        [
          'ملخص العمر',
          'قائمة جهات اتصالك كاملة',
          'موقعك',
          'التطبيق كله',
        ],
        'شارك ملخص العمر مع من تريد.',
      ),
    },
  ),
  Q(
    'x10',
    'concepts',
    'Results here are:',
    ['rough estimates only', 'rounded to weeks', 'random', 'exact by calendar'],
    3,
    'Calendar arithmetic gives exact dates.',
    l10n: {
      'ar': QContent(
        'النتائج هنا:',
        [
          'تقديرات تقريبية فقط',
          'مقربة إلى أسابيع',
          'عشوائية',
          'دقيقة حسب التقويم',
        ],
        'الحساب التقويمي يعطي تواريخ دقيقة.',
      ),
    },
  ),
  Q(
    'h11',
    'hijri',
    'In this app, December 1, 2026 converts to the Hijri date:',
    ['1448-06-12', '1447-06-21', '1448-12-21', '1448-06-21'],
    3,
    'The Umm al-Qura table gives 1448-06-21 for 2026-12-01.',
    l10n: {
      'ar': QContent(
        'في هذا التطبيق، يقابل 1 ديسمبر 2026 التاريخ الهجري:',
        ['1448-06-12', '1447-06-21', '1448-12-21', '1448-06-21'],
        'يعطي جدول أم القرى التاريخ 1448-06-21 لتاريخ 2026-12-01.',
      ),
    },
  ),
  Q(
    'h12',
    'hijri',
    'In this app, 1 Muharram 1448 falls on:',
    ['June 26, 2025', 'January 1, 2026', 'December 1, 2026', 'June 16, 2026'],
    3,
    'The table maps 1448-01-01 to 2026-06-16.',
    l10n: {
      'ar': QContent(
        'في هذا التطبيق، يوافق 1 محرم 1448:',
        ['26 يونيو 2025', '1 يناير 2026', '1 ديسمبر 2026', '16 يونيو 2026'],
        'يقابل الجدول 1448-01-01 تاريخ 2026-06-16.',
      ),
    },
  ),
  Q(
    'h13',
    'hijri',
    'In this app, the month of Ramadan 1447 has:',
    ['28 days', '29 days', '31 days', '30 days'],
    3,
    'The table gives Ramadan 1447 a length of 30 days.',
    l10n: {
      'ar': QContent(
        'في هذا التطبيق، عدد أيام شهر رمضان 1447 هو:',
        ['28 يوماً', '29 يوماً', '31 يوماً', '30 يوماً'],
        'يعطي الجدول لرمضان 1447 طولاً قدره 30 يوماً.',
      ),
    },
  ),
  Q(
    'h14',
    'hijri',
    'In this app, the Hijri year 1447 totals:',
    ['355 days', '353 days', '354 days', '356 days'],
    0,
    'Summing the twelve months of 1447 in the table gives 355 days.',
    l10n: {
      'ar': QContent(
        'في هذا التطبيق، مجموع أيام السنة الهجرية 1447 هو:',
        ['355 يوماً', '353 يوماً', '354 يوماً', '356 يوماً'],
        'جمع أشهر سنة 1447 الاثني عشر في الجدول يعطي 355 يوماً.',
      ),
    },
  ),
  Q(
    'h15',
    'hijri',
    'In this app, Muharram 1448 has:',
    ['29 days', '28 days', '30 days', '31 days'],
    0,
    'The table gives Muharram 1448 a length of 29 days.',
    l10n: {
      'ar': QContent(
        'في هذا التطبيق، عدد أيام محرم 1448 هو:',
        ['29 يوماً', '28 يوماً', '30 يوماً', '31 يوماً'],
        'يعطي الجدول لمحرم 1448 طولاً قدره 29 يوماً.',
      ),
    },
  ),
  Q(
    'a11',
    'age',
    'In this app, someone born on January 1, 2000 was born in the Hijri month of:',
    ['Ramadan 1420', 'Muharram 1420', 'Shawwal 1420', 'Ramadan 1421'],
    0,
    'The table converts 2000-01-01 to 1420-09-24, in Ramadan 1420.',
    l10n: {
      'ar': QContent(
        'في هذا التطبيق، من ولد في 1 يناير 2000 ولد في الشهر الهجري:',
        ['رمضان 1420', 'محرم 1420', 'شوال 1420', 'رمضان 1421'],
        'يحول الجدول تاريخ 2000-01-01 إلى 1420-09-24 أي في رمضان 1420.',
      ),
    },
  ),
  Q(
    'h16',
    'hijri',
    'The year pickers in this app offer Hijri years from:',
    ['1356 to 1500', '1300 to 1500', '1000 to 2000', '1400 to 1450'],
    1,
    'The pickers allow 1300 to 1500 AH; the official table itself covers 1356-1500.',
    l10n: {
      'ar': QContent(
        'تتيح منتقيات السنوات في هذا التطبيق السنوات الهجرية من:',
        ['1356 إلى 1500', '1300 إلى 1500', '1000 إلى 2000', '1400 إلى 1450'],
        'تتيح المنتقيات من 1300 إلى 1500 هـ، بينما يغطي الجدول الرسمي نفسه من 1356 إلى 1500 هـ.',
      ),
    },
  ),
  Q(
    'h17',
    'hijri',
    'Outside the Umm al-Qura table range, this app converts dates using:',
    [
      'no conversion at all',
      'GPS moon sighting',
      'a tabular civil calendar',
      'the Julian calendar',
    ],
    2,
    'Outside 1356-1500 AH a tabular civil calendar approximates the date.',
    l10n: {
      'ar': QContent(
        'خارج نطاق جدول أم القرى يحول التطبيق التواريخ باستخدام:',
        [
          'لا يوجد تحويل إطلاقاً',
          'رؤية الهلال عبر الأقمار الصناعية',
          'تقويم مدني جدولي',
          'التقويم اليوليوسي',
        ],
        'خارج الفترة من 1356 إلى 1500 هـ يقرب التقويم المدني الجدولي التاريخ.',
      ),
    },
  ),
];
