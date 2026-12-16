import 'package:material_ui/material_ui.dart';

import 'strings_fr.dart';
import 'strings_id.dart';
import 'strings_tr.dart';
import 'strings_ur.dart';

/// Lightweight EN/AR string table. All user-facing text goes through here.
class Strings {
  Strings(this.code);
  final String code;

  bool get isArabic => code == 'ar';

  /// All keys of a language table (English is the reference).
  static Iterable<String> keysFor(String code) =>
      (_table[code] ?? _extra[code] ?? _table['en']!).keys;

  /// True when [code] has its own entry for [key] (no English fallback).
  static bool hasKey(String code, String key) =>
      (_table[code] ?? _extra[code] ?? const {}).containsKey(key);

  /// Right-to-left languages.
  bool get isRtl => code == 'ar' || code == 'ur';

  static const supportedCodes = ['en', 'ar', 'tr', 'ur', 'id', 'fr'];

  /// Native language names, shown as-is in the language picker.
  static const nativeNames = {
    'en': 'English',
    'ar': 'العربية',
    'tr': 'Türkçe',
    'ur': 'اردو',
    'id': 'Bahasa Indonesia',
    'fr': 'Français',
  };

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  Map<String, String> get _t => _table[code] ?? _extra[code] ?? _table['en']!;

  String t(String key, [Map<String, String> args = const {}]) {
    var value = _t[key] ?? _table['en']![key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return value;
  }

  /// Formats a count with its unit, using correct Arabic plural forms.
  String count(String unit, int n) {
    final num = group(n);
    if (!isArabic) {
      final forms = (_units[code] ?? _units['en']!)[unit]!;
      // French treats 0 and 1 as singular.
      final singular = code == 'fr' ? n < 2 : n == 1;
      return '$num ${singular ? forms[0] : forms[1]}';
    }
    final f = _unitsAr[unit]!; // one, two, few, many
    if (n == 1) return f[0];
    if (n == 2) return f[1];
    final r = n % 100;
    if (r >= 3 && r <= 10) return '$num ${f[2]}';
    return '$num ${f[3]}';
  }

  /// Joins non-zero parts (years, months, days) of an age.
  String ageText(int years, int months, int days) {
    final parts = <String>[
      if (years > 0) count('year', years),
      if (months > 0) count('month', months),
      if (days > 0) count('day', days),
    ];
    if (parts.isEmpty) return count('day', 0);
    return parts.join(isRtl ? '، ' : ', ');
  }

  String get _thousands => switch (code) {
    'tr' || 'id' => '.',
    'fr' => '\u202f',
    _ => ',',
  };

  String group(int n) {
    final s = n.abs().toString();
    final buf = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(_thousands);
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String gregorianMonth(int m) => (_gMonths[code] ?? _gMonthsEn)[m - 1];
  String hijriMonth(int m) => (_hMonths[code] ?? _hMonthsEn)[m - 1];

  /// ISO weekday: 1 = Monday ... 7 = Sunday.
  String weekday(int isoDay) => (_days[code] ?? _daysEn)[isoDay - 1];
  String zodiac(int index) => (_zodiacs[code] ?? _zodiacEn)[index];

  String gregorianDate(DateTime d) =>
      '${d.day} ${gregorianMonth(d.month)} ${d.year}';

  String hijriDate(int y, int m, int d) => switch (code) {
    'ar' => '$d ${hijriMonth(m)} $y هـ',
    'ur' => '$d ${hijriMonth(m)} $y ھ',
    'tr' || 'id' => '$d ${hijriMonth(m)} $y H',
    _ => '$d ${hijriMonth(m)} $y AH',
  };

  String fullGregorian(DateTime d) =>
      '${weekday(d.weekday)}${isRtl ? '،' : ','} ${gregorianDate(d)}';

  static const _units = <String, Map<String, List<String>>>{
    'en': {
      'year': ['year', 'years'],
      'month': ['month', 'months'],
      'day': ['day', 'days'],
    },
    'tr': {
      'year': ['yıl', 'yıl'],
      'month': ['ay', 'ay'],
      'day': ['gün', 'gün'],
    },
    'id': {
      'year': ['tahun', 'tahun'],
      'month': ['bulan', 'bulan'],
      'day': ['hari', 'hari'],
    },
    'fr': {
      'year': ['an', 'ans'],
      'month': ['mois', 'mois'],
      'day': ['jour', 'jours'],
    },
    'ur': {
      'year': ['سال', 'سال'],
      'month': ['مہینہ', 'مہینے'],
      'day': ['دن', 'دن'],
    },
  };

  // Arabic forms: one, two, 3-10, 11+.
  static const _unitsAr = <String, List<String>>{
    'year': ['سنة واحدة', 'سنتان', 'سنوات', 'سنة'],
    'month': ['شهر واحد', 'شهران', 'أشهر', 'شهراً'],
    'day': ['يوم واحد', 'يومان', 'أيام', 'يوماً'],
  };

  static const _gMonths = <String, List<String>>{
    'ar': _gMonthsAr,
    'tr': [
      'Ocak',
      'Şubat',
      'Mart',
      'Nisan',
      'Mayıs',
      'Haziran',
      'Temmuz',
      'Ağustos',
      'Eylül',
      'Ekim',
      'Kasım',
      'Aralık',
    ],
    'id': [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ],
    'fr': [
      'janvier',
      'février',
      'mars',
      'avril',
      'mai',
      'juin',
      'juillet',
      'août',
      'septembre',
      'octobre',
      'novembre',
      'décembre',
    ],
    'ur': [
      'جنوری',
      'فروری',
      'مارچ',
      'اپریل',
      'مئی',
      'جون',
      'جولائی',
      'اگست',
      'ستمبر',
      'اکتوبر',
      'نومبر',
      'دسمبر',
    ],
  };

  static const _hMonths = <String, List<String>>{
    'ar': _hMonthsAr,
    'tr': [
      'Muharrem',
      'Safer',
      'Rebiülevvel',
      'Rebiülahir',
      'Cemaziyelevvel',
      'Cemaziyelahir',
      'Recep',
      'Şaban',
      'Ramazan',
      'Şevval',
      'Zilkade',
      'Zilhicce',
    ],
    'id': [
      'Muharam',
      'Safar',
      'Rabiulawal',
      'Rabiulakhir',
      'Jumadilawal',
      'Jumadilakhir',
      'Rajab',
      'Syakban',
      'Ramadan',
      'Syawal',
      'Zulkaidah',
      'Zulhijah',
    ],
    'fr': [
      'Mouharram',
      'Safar',
      'Rabi\u2019 al-awwal',
      'Rabi\u2019 ath-thani',
      'Joumada al-oula',
      'Joumada ath-thania',
      'Rajab',
      'Chaabane',
      'Ramadan',
      'Chawwal',
      'Dhou al-qi\u2019da',
      'Dhou al-hijja',
    ],
    'ur': [
      'محرم',
      'صفر',
      'ربیع الاول',
      'ربیع الثانی',
      'جمادی الاول',
      'جمادی الثانی',
      'رجب',
      'شعبان',
      'رمضان',
      'شوال',
      'ذوالقعدہ',
      'ذوالحجہ',
    ],
  };

  static const _days = <String, List<String>>{
    'ar': _daysAr,
    'tr': [
      'Pazartesi',
      'Salı',
      'Çarşamba',
      'Perşembe',
      'Cuma',
      'Cumartesi',
      'Pazar',
    ],
    'id': ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'],
    'fr': [
      'lundi',
      'mardi',
      'mercredi',
      'jeudi',
      'vendredi',
      'samedi',
      'dimanche',
    ],
    'ur': ['پیر', 'منگل', 'بدھ', 'جمعرات', 'جمعہ', 'ہفتہ', 'اتوار'],
  };

  static const _zodiacs = <String, List<String>>{
    'ar': _zodiacAr,
    'tr': [
      'Koç',
      'Boğa',
      'İkizler',
      'Yengeç',
      'Aslan',
      'Başak',
      'Terazi',
      'Akrep',
      'Yay',
      'Oğlak',
      'Kova',
      'Balık',
    ],
    'id': [
      'Aries',
      'Taurus',
      'Gemini',
      'Cancer',
      'Leo',
      'Virgo',
      'Libra',
      'Scorpio',
      'Sagitarius',
      'Capricorn',
      'Aquarius',
      'Pisces',
    ],
    'fr': [
      'Bélier',
      'Taureau',
      'Gémeaux',
      'Cancer',
      'Lion',
      'Vierge',
      'Balance',
      'Scorpion',
      'Sagittaire',
      'Capricorne',
      'Verseau',
      'Poissons',
    ],
    'ur': [
      'حمل',
      'ثور',
      'جوزا',
      'سرطان',
      'اسد',
      'سنبلہ',
      'میزان',
      'عقرب',
      'قوس',
      'جدی',
      'دلو',
      'حوت',
    ],
  };

  static const Map<String, Map<String, String>> _extra = {
    'tr': stringsTr,
    'id': stringsId,
    'fr': stringsFr,
    'ur': stringsUr,
  };

  static const _gMonthsEn = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];
  static const _gMonthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];
  static const _hMonthsEn = [
    'Muharram',
    'Safar',
    "Rabi' al-Awwal",
    "Rabi' al-Thani",
    'Jumada al-Awwal',
    'Jumada al-Thani',
    'Rajab',
    "Sha'ban",
    'Ramadan',
    'Shawwal',
    "Dhu al-Qi'dah",
    'Dhu al-Hijjah',
  ];
  static const _hMonthsAr = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];
  static const _daysEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const _daysAr = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  static const _zodiacEn = [
    'Aries',
    'Taurus',
    'Gemini',
    'Cancer',
    'Leo',
    'Virgo',
    'Libra',
    'Scorpio',
    'Sagittarius',
    'Capricorn',
    'Aquarius',
    'Pisces',
  ];
  static const _zodiacAr = [
    'الحمل',
    'الثور',
    'الجوزاء',
    'السرطان',
    'الأسد',
    'العذراء',
    'الميزان',
    'العقرب',
    'القوس',
    'الجدي',
    'الدلو',
    'الحوت',
  ];

  static const Map<String, Map<String, String>> _table = {
    'en': {
      'appName': 'Age Calculator: Hijri & Date',
      'appShort': 'Age Calculator',
      'tabCalculator': 'Age',
      'tabPeople': 'Birthdays',
      'tabConvert': 'Convert',
      'tabSettings': 'Settings',
      'splashPreparing': 'Preparing the calendars',
      'splashLoadingData': 'Loading your birthdays',
      'splashReady': 'Ready',
      'pressBackAgain': 'Press back again to exit',

      // Calculator
      'dateOfBirth': 'Date of birth',
      'chooseBirth': 'Choose date of birth',
      'ageOn': 'Age on',
      'today': 'Today',
      'gregorian': 'Gregorian',
      'hijri': 'Hijri',
      'enterIn': 'Enter in',
      'emptyTitle': 'Find your exact age',
      'emptyBody': 'Pick a date of birth in the Gregorian or Hijri calendar. You get your age in both calendars, your next birthdays and more.',
      'birthAfterTarget': 'The date of birth is after the "age on" date.',
      'gregorianAge': 'Gregorian',
      'hijriAge': 'Hijri',
      'birthdayToday': 'Happy birthday! Today is your birthday.',
      'nextBirthdays': 'Next birthdays',
      'inDays': 'In {days}',
      'turning': 'Turning {age}',
      'birthdayIsToday': 'Today!',
      'totalLived': 'Time lived',
      'months': 'Months',
      'weeks': 'Weeks',
      'days': 'Days',
      'hours': 'Hours',
      'minutes': 'Minutes',
      'seconds': 'Seconds',
      'milestonesTitle': 'Milestones',
      'aboutBirth': 'About your birth',
      'bornOn': 'Born on',
      'hijriDate': 'Hijri date',
      'zodiacSign': 'Zodiac sign',
      'tenThousandDay': '10,000th day',
      'tenThousandPassed': '{date} (passed)',
      'tenThousandSoon': '{date} (in {days})',
      'yearProgress': 'Progress to next birthday',
      'saveBirthday': 'Save birthday',
      'share': 'Share',
      'nameHint': 'Name',
      'save': 'Save',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'saved': 'Saved to Birthdays',
      'shareAge': '{name} is {age} old ({hijriAge} in Hijri). Born {birth}.\nNext birthday in {days}.\nCalculated with {app}',
      'shareAgeMe': 'I am {age} old ({hijriAge} in Hijri). Born {birth}.\nCalculated with {app}',

      // People
      'peopleTitle': 'Birthdays',
      'peopleEmptyTitle': 'No birthdays yet',
      'peopleEmptyBody': 'Save birthdays of family and friends. They are sorted by who is next.',
      'addPerson': 'Add birthday',
      'editPerson': 'Edit birthday',
      'deleteConfirm': 'Delete this birthday?',
      'nameRequired': 'Enter a name',
      'dateRequired': 'Choose a date of birth',

      // Convert
      'convertTitle': 'Date converter',
      'gregorianToHijri': 'Gregorian to Hijri',
      'hijriToGregorian': 'Hijri to Gregorian',
      'pickDate': 'Pick a date',
      'result': 'Result',
      'todayIs': 'Today',
      'copy': 'Copy',
      'copied': 'Copied',
      'eventsTitle': 'Islamic occasions',
      'event_newYear': 'Islamic New Year',
      'event_ashura': 'Day of Ashura',
      'event_ramadan': 'Ramadan begins',
      'event_eidFitr': 'Eid al-Fitr',
      'event_arafah': 'Day of Arafah',
      'event_eidAdha': 'Eid al-Adha',
      'differenceTitle': 'Days between two dates',
      'fromDate': 'From',
      'toDate': 'To',
      'totalDaysApart': '{days} apart in total',
      'secondsLived': 'Seconds lived (live)',
      'sortBy': 'Sort',
      'sortNext': 'Next birthday',
      'sortName': 'Name',
      'sortAge': 'Age',
      'shareCard': 'Share age card',
      'cardCaption': 'My age today',
      'remindersTitle': 'Birthday reminders',
      'remindersOn': 'Remind me the day before and on the day',
      'remindersDenied':
          'Notifications are off. Turn them on in system settings.',
      'reminderTitle': 'Birthday reminder',
      'reminderToday': '{name}: birthday today',
      'reminderTomorrow': '{name}: birthday tomorrow',
      'remindMe': 'Remind me',

      // Hijri picker
      'day': 'Day',
      'month': 'Month',
      'year': 'Year',
      'ok': 'OK',
      'invalidDate': 'This day does not exist in that month',

      // Settings
      'settingsTitle': 'Settings',
      'sectionCalendar': 'Calendar',
      'hijriAdjustTitle': 'Hijri date adjustment',
      'hijriAdjustSub':
          'Shift the Hijri date by days to match your country (moon sighting).',
      'adjustNone': 'No adjustment',
      'adjustPlus': '+{n} day(s)',
      'adjustMinus': '-{n} day(s)',
      'calendarNote':
          'Hijri dates follow the Umm al-Qura calendar (1356-1500 AH).',
      'sectionGeneral': 'General',
      'language': 'Language',
      'langSystem': 'System default',
      'langEn': 'English',
      'langAr': 'العربية',
      'theme': 'Theme',
      'themeSystem': 'System default',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'sectionSupport': 'Support',
      'rateApp': 'Rate the app',
      'shareApp': 'Share the app',
      'shareText': 'Check out {name}: {url}',
      'feedback': 'Send feedback',
      'feedbackHint': 'Tell us what to improve',
      'feedbackThanks': 'Thank you for your feedback',
      'send': 'Send',
      'ourApps': 'More apps',
      'ourChannel': 'WhatsApp channel',
      'notifChannelName': 'Birthday reminders',
      'ourChannelSub': 'News and new apps',
      'sectionLegal': 'Legal',
      'privacyPolicy': 'Privacy policy',
      'termsOfUse': 'Terms of use',
      'licenses': 'Open source licenses',
      'developedBy': 'Developed by RoidNet',
      'customAppPitch': 'Need a custom app or website for your business?',
      'contactWhatsapp': 'WhatsApp',
      'website': 'Website',
      'version': 'Version {version}',
      'privacyNote': 'Everything stays on your phone. No account, no tracking of your dates.',
      'backupTitle': 'Backup',
      'backupAction': 'Back up birthdays',
      'backupSub': 'Save your birthdays as a file',
      'backupShareAction': 'Share file',
      'backupCopyAction': 'Copy text',
      'backupCopied': 'Backup copied to clipboard',
      'restorePickFile': 'Pick a file',
      'restoreAction': 'Restore birthdays',
      'restoreSub': 'Paste a backup to add its birthdays',
      'restoreHint': 'Paste backup text here',
      'pasteAction': 'Paste',
      'restoreOk': '{n} birthdays restored',
      'restoreBad': 'This is not a valid backup',
      'famousTitle': 'Famous people born on this day',
      'famousSource': 'Source: Wikidata. Names and birth years only.',
      'updateTitle': 'New update available',
      'updateMsg': 'Version {v} is available with improvements. Please update.',
      'updateLater': 'Later',
      'updateNow': 'Update now',
      'removeAds': 'Remove ads',
      'removeAdsBody':
          'Remove ads for good with a one-time purchase. No account needed.',
      'removeAdsBuy': 'Remove ads ({price})',
      'restorePurchases': 'Restore purchases',
      'restoreDone': 'Your purchase was restored',
      'restoreNone': 'No purchase to restore',
      'storeUnavailable': 'Store is not available right now',
      'notNow': 'Not now',
      'quizTitle': 'Practice quiz',
      'quizStart': 'Start 10 questions',
      'quizDone': 'Session finished',
      'quizScore': '{c} of {n} correct',
      'quizAgain': 'New session',
      'quizNext': 'Next',
      'quizFinish': 'Finish',
      'quizProgress': 'Question {i} of {n}',
      'quizSource': 'Source',
      'quizSrcApp': 'App rules and the in-app content',
      'supportCopied': 'No mail app found. The support address was copied: {email}',
      'removeAdsOnce': 'One-time purchase, no subscription.',
      'edit': 'Edit',
      'deleteConfirmNamed': 'Delete {name}?',
      'rewardedTitle': 'No ads for 24 hours',
      'rewardedBody': 'Watch a short video and use the app with no ads today.',
      'rewardedWatch': 'Watch',
      'rewardedDone': 'Done: no ads for 24 hours',
      'rewardedFailed': 'The video did not load. Try again later.',
      'discountTitle': 'Special offer',
      'discountBody': 'Remove ads for good, now for less. One-time purchase.',
      'feb29Note': 'February 29 birthdays are shown on February 28 in non-leap years.',
      'catAll': 'All topics',
      'catHijri': 'Hijri calendar',
      'catAge': 'Age',
      'catConcepts': 'Concepts',
      'tabQuiz': 'Quiz',
    },
    'ar': {
      'appName': 'حاسبة العمر - هجري وميلادي',
      'appShort': 'حاسبة العمر',
      'tabCalculator': 'العمر',
      'tabPeople': 'أعياد الميلاد',
      'tabConvert': 'تحويل',
      'tabSettings': 'الإعدادات',
      'splashPreparing': 'نجهّز التقويمين',
      'splashLoadingData': 'نحمّل أعياد الميلاد',
      'splashReady': 'جاهز',
      'pressBackAgain': 'اضغط رجوع مرة أخرى للخروج',

      'dateOfBirth': 'تاريخ الميلاد',
      'chooseBirth': 'اختر تاريخ الميلاد',
      'ageOn': 'العمر في تاريخ',
      'today': 'اليوم',
      'gregorian': 'ميلادي',
      'hijri': 'هجري',
      'enterIn': 'الإدخال بالتقويم',
      'emptyTitle': 'اعرف عمرك بالضبط',
      'emptyBody': 'اختر تاريخ الميلاد بالتقويم الميلادي أو الهجري. تحصل على عمرك بالتقويمين وموعد عيد ميلادك القادم وأكثر.',
      'birthAfterTarget': 'تاريخ الميلاد بعد تاريخ حساب العمر.',
      'gregorianAge': 'بالميلادي',
      'hijriAge': 'بالهجري',
      'birthdayToday': 'كل عام وأنت بخير! اليوم عيد ميلادك.',
      'nextBirthdays': 'أعياد الميلاد القادمة',
      'inDays': 'بعد {days}',
      'turning': 'يكمل {age} سنة',
      'birthdayIsToday': 'اليوم!',
      'totalLived': 'المدة التي عشتها',
      'months': 'أشهر',
      'weeks': 'أسابيع',
      'days': 'أيام',
      'hours': 'ساعات',
      'minutes': 'دقائق',
      'seconds': 'ثوانٍ',
      'milestonesTitle': 'محطات في عمرك',
      'aboutBirth': 'عن يوم ميلادك',
      'bornOn': 'وُلدت يوم',
      'hijriDate': 'التاريخ الهجري',
      'zodiacSign': 'البرج',
      'tenThousandDay': 'اليوم رقم 10,000',
      'tenThousandPassed': '{date} (مضى)',
      'tenThousandSoon': '{date} (بعد {days})',
      'yearProgress': 'التقدم نحو عيد الميلاد القادم',
      'saveBirthday': 'احفظ عيد الميلاد',
      'share': 'مشاركة',
      'nameHint': 'الاسم',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'delete': 'حذف',
      'saved': 'تم الحفظ في أعياد الميلاد',
      'shareAge': 'عمر {name} {age} ({hijriAge} بالهجري). تاريخ الميلاد {birth}.\nعيد الميلاد القادم بعد {days}.\nحُسب بتطبيق {app}',
      'shareAgeMe': 'عمري {age} ({hijriAge} بالهجري). تاريخ ميلادي {birth}.\nحُسب بتطبيق {app}',

      'peopleTitle': 'أعياد الميلاد',
      'peopleEmptyTitle': 'لا توجد أعياد ميلاد بعد',
      'peopleEmptyBody':
          'احفظ تواريخ ميلاد العائلة والأصدقاء. تُرتَّب حسب الأقرب موعداً.',
      'addPerson': 'إضافة عيد ميلاد',
      'editPerson': 'تعديل عيد الميلاد',
      'deleteConfirm': 'حذف عيد الميلاد هذا؟',
      'nameRequired': 'اكتب الاسم',
      'dateRequired': 'اختر تاريخ الميلاد',

      'convertTitle': 'محوّل التاريخ',
      'gregorianToHijri': 'من ميلادي إلى هجري',
      'hijriToGregorian': 'من هجري إلى ميلادي',
      'pickDate': 'اختر تاريخاً',
      'result': 'النتيجة',
      'todayIs': 'اليوم',
      'copy': 'نسخ',
      'copied': 'تم النسخ',
      'eventsTitle': 'المناسبات الإسلامية',
      'event_newYear': 'رأس السنة الهجرية',
      'event_ashura': 'يوم عاشوراء',
      'event_ramadan': 'بداية رمضان',
      'event_eidFitr': 'عيد الفطر',
      'event_arafah': 'يوم عرفة',
      'event_eidAdha': 'عيد الأضحى',
      'differenceTitle': 'الأيام بين تاريخين',
      'fromDate': 'من',
      'toDate': 'إلى',
      'totalDaysApart': 'الفرق بالأيام: {days}',
      'secondsLived': 'الثواني التي عشتها (مباشر)',
      'sortBy': 'ترتيب',
      'sortNext': 'أقرب عيد ميلاد',
      'sortName': 'الاسم',
      'sortAge': 'العمر',
      'shareCard': 'مشاركة بطاقة العمر',
      'cardCaption': 'عمري اليوم',
      'remindersTitle': 'تذكير أعياد الميلاد',
      'remindersOn': 'ذكّرني قبل اليوم بيوم وفي اليوم نفسه',
      'remindersDenied': 'الإشعارات متوقفة. فعّلها من إعدادات النظام.',
      'reminderTitle': 'تذكير عيد ميلاد',
      'reminderToday': '{name}: عيد ميلاده اليوم',
      'reminderTomorrow': '{name}: عيد ميلاده غداً',
      'remindMe': 'ذكّرني',

      'day': 'اليوم',
      'month': 'الشهر',
      'year': 'السنة',
      'ok': 'موافق',
      'invalidDate': 'هذا اليوم غير موجود في هذا الشهر',

      'settingsTitle': 'الإعدادات',
      'sectionCalendar': 'التقويم',
      'hijriAdjustTitle': 'تعديل التاريخ الهجري',
      'hijriAdjustSub':
          'قدّم أو أخّر التاريخ الهجري بالأيام ليناسب بلدك (رؤية الهلال).',
      'adjustNone': 'بدون تعديل',
      'adjustPlus': '+{n} يوم',
      'adjustMinus': '-{n} يوم',
      'calendarNote': 'التاريخ الهجري حسب تقويم أم القرى (1356-1500 هـ).',
      'sectionGeneral': 'عام',
      'language': 'اللغة',
      'langSystem': 'لغة النظام',
      'langEn': 'English',
      'langAr': 'العربية',
      'theme': 'المظهر',
      'themeSystem': 'حسب النظام',
      'themeLight': 'فاتح',
      'themeDark': 'داكن',
      'sectionSupport': 'الدعم',
      'rateApp': 'قيّم التطبيق',
      'shareApp': 'شارك التطبيق',
      'shareText': 'جرّب {name}: {url}',
      'feedback': 'أرسل ملاحظاتك',
      'feedbackHint': 'اكتب ما تريد تحسينه',
      'feedbackThanks': 'شكراً لملاحظاتك',
      'send': 'إرسال',
      'ourApps': 'تطبيقات أخرى',
      'ourChannel': 'قناة واتساب',
      'notifChannelName': 'تذكيرات أعياد الميلاد',
      'ourChannelSub': 'أخبار وتطبيقات جديدة',
      'sectionLegal': 'قانوني',
      'privacyPolicy': 'سياسة الخصوصية',
      'termsOfUse': 'شروط الاستخدام',
      'licenses': 'تراخيص المصادر المفتوحة',
      'developedBy': 'تطوير RoidNet',
      'customAppPitch': 'تحتاج تطبيقاً أو موقعاً مخصصاً لعملك؟',
      'contactWhatsapp': 'واتساب',
      'website': 'الموقع',
      'version': 'الإصدار {version}',
      'privacyNote': 'كل شيء يبقى على هاتفك. بدون حساب وبدون تتبّع لتواريخك.',
      'backupTitle': 'النسخ الاحتياطي',
      'backupAction': 'نسخ احتياطي لأعياد الميلاد',
      'backupSub': 'احفظ أعياد الميلاد في ملف',
      'backupShareAction': 'مشاركة ملف',
      'backupCopyAction': 'نسخ النص',
      'backupCopied': 'نُسخت النسخة الاحتياطية إلى الحافظة',
      'restorePickFile': 'اختر ملفاً',
      'restoreAction': 'استعادة أعياد الميلاد',
      'restoreSub': 'الصق نسخة احتياطية لإضافة أعياد ميلادها',
      'restoreHint': 'الصق نص النسخة الاحتياطية هنا',
      'pasteAction': 'لصق',
      'restoreOk': 'تمت استعادة {n} من أعياد الميلاد',
      'restoreBad': 'هذه ليست نسخة احتياطية صالحة',
      'famousTitle': 'مشاهير وُلدوا في هذا اليوم',
      'famousSource': 'المصدر: ويكي بيانات. الأسماء وسنوات الميلاد فقط.',
      'updateTitle': 'تحديث جديد متوفر',
      'updateMsg': 'يتوفر الإصدار {v} مع تحسينات. يرجى التحديث.',
      'updateLater': 'لاحقاً',
      'updateNow': 'حدّث الآن',
      'removeAds': 'إزالة الإعلانات',
      'removeAdsBody': 'أزل الإعلانات نهائياً بدفعة واحدة. بدون حساب.',
      'removeAdsBuy': 'إزالة الإعلانات ({price})',
      'restorePurchases': 'استعادة المشتريات',
      'restoreDone': 'تمت استعادة مشترياتك',
      'restoreNone': 'لا توجد مشتريات لاستعادتها',
      'storeUnavailable': 'المتجر غير متاح حالياً',
      'notNow': 'ليس الآن',
      'quizTitle': 'اختبار تدريبي',
      'quizStart': 'ابدأ 10 أسئلة',
      'quizDone': 'انتهت الجلسة',
      'quizScore': '{c} من {n} صحيحة',
      'quizAgain': 'جلسة جديدة',
      'quizNext': 'التالي',
      'quizFinish': 'إنهاء',
      'quizProgress': 'السؤال {i} من {n}',
      'quizSource': 'المصدر',
      'quizSrcApp': 'قواعد التطبيق ومحتواه',
      'supportCopied': 'لم يُعثر على تطبيق بريد. نُسخ عنوان الدعم: {email}',
      'removeAdsOnce': 'شراء لمرة واحدة، بلا اشتراك.',
      'edit': 'تعديل',
      'deleteConfirmNamed': 'حذف {name}؟',
      'rewardedTitle': 'بلا إعلانات 24 ساعة',
      'rewardedBody': 'شاهد فيديو قصيرًا واستعمل التطبيق اليوم بلا إعلانات.',
      'rewardedWatch': 'شاهد',
      'rewardedDone': 'تم: بلا إعلانات 24 ساعة',
      'rewardedFailed': 'لم يُحمَّل الفيديو. حاول بعد قليل.',
      'discountTitle': 'عرض خاص',
      'discountBody': 'أزل الإعلانات نهائيًا، الآن بسعر أقل. شراء لمرة واحدة.',
      'feb29Note': 'تظهر أعياد ميلاد 29 فبراير في 28 فبراير في السنوات غير الكبيسة.',
      'catAll': 'كل المواضيع',
      'catHijri': 'التقويم الهجري',
      'catAge': 'العمر',
      'catConcepts': 'المفاهيم',
      'tabQuiz': 'اختبار',
    },
  };
}

extension Tr on BuildContext {
  Strings get s => Strings.of(this);
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);
}
