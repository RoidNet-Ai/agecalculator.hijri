import 'package:material_ui/material_ui.dart';

/// Lightweight EN/AR string table. All user-facing text goes through here.
class Strings {
  Strings(this.code);
  final String code;

  bool get isArabic => code == 'ar';

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  Map<String, String> get _t => _table[code] ?? _table['en']!;

  String t(String key, [Map<String, String> args = const {}]) {
    var value = _t[key] ?? _table['en']![key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return value;
  }

  /// Formats a count with its unit, using correct Arabic plural forms.
  String count(String unit, int n) {
    final num = group(n);
    if (!isArabic) {
      final one = _unitsEn[unit]![0];
      final other = _unitsEn[unit]![1];
      return '$num ${n == 1 ? one : other}';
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
    return parts.join(isArabic ? '، ' : ', ');
  }

  String group(int n) {
    final s = n.abs().toString();
    final buf = StringBuffer(n < 0 ? '-' : '');
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String gregorianMonth(int m) => (isArabic ? _gMonthsAr : _gMonthsEn)[m - 1];
  String hijriMonth(int m) => (isArabic ? _hMonthsAr : _hMonthsEn)[m - 1];

  /// ISO weekday: 1 = Monday ... 7 = Sunday.
  String weekday(int isoDay) => (isArabic ? _daysAr : _daysEn)[isoDay - 1];
  String zodiac(int index) => (isArabic ? _zodiacAr : _zodiacEn)[index];

  String gregorianDate(DateTime d) =>
      '${d.day} ${gregorianMonth(d.month)} ${d.year}';

  String hijriDate(int y, int m, int d) =>
      isArabic ? '$d ${hijriMonth(m)} $y هـ' : '$d ${hijriMonth(m)} $y AH';

  String fullGregorian(DateTime d) => '${weekday(d.weekday)}، ${gregorianDate(d)}';

  static const _unitsEn = <String, List<String>>{
    'year': ['year', 'years'],
    'month': ['month', 'months'],
    'day': ['day', 'days'],
  };

  // Arabic forms: one, two, 3-10, 11+.
  static const _unitsAr = <String, List<String>>{
    'year': ['سنة واحدة', 'سنتان', 'سنوات', 'سنة'],
    'month': ['شهر واحد', 'شهران', 'أشهر', 'شهراً'],
    'day': ['يوم واحد', 'يومان', 'أيام', 'يوماً'],
  };

  static const _gMonthsEn = [
    'January', 'February', 'March', 'April', 'May', 'June', 'July',
    'August', 'September', 'October', 'November', 'December',
  ];
  static const _gMonthsAr = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو',
    'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  static const _hMonthsEn = [
    'Muharram', 'Safar', "Rabi' al-Awwal", "Rabi' al-Thani",
    'Jumada al-Awwal', 'Jumada al-Thani', 'Rajab', "Sha'ban", 'Ramadan',
    'Shawwal', "Dhu al-Qi'dah", 'Dhu al-Hijjah',
  ];
  static const _hMonthsAr = [
    'محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى',
    'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة',
    'ذو الحجة',
  ];
  static const _daysEn = [
    'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday',
    'Sunday',
  ];
  static const _daysAr = [
    'الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد',
  ];
  static const _zodiacEn = [
    'Aries', 'Taurus', 'Gemini', 'Cancer', 'Leo', 'Virgo', 'Libra',
    'Scorpio', 'Sagittarius', 'Capricorn', 'Aquarius', 'Pisces',
  ];
  static const _zodiacAr = [
    'الحمل', 'الثور', 'الجوزاء', 'السرطان', 'الأسد', 'العذراء', 'الميزان',
    'العقرب', 'القوس', 'الجدي', 'الدلو', 'الحوت',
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
      'emptyBody':
          'Pick a date of birth in the Gregorian or Hijri calendar. You get your age in both calendars, your next birthdays and more.',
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
      'shareAge':
          '{name} is {age} old ({hijriAge} in Hijri). Born {birth}.\nNext birthday in {days}.\nCalculated with {app}',
      'shareAgeMe': 'I am {age} old ({hijriAge} in Hijri). Born {birth}.\nCalculated with {app}',

      // People
      'peopleTitle': 'Birthdays',
      'peopleEmptyTitle': 'No birthdays yet',
      'peopleEmptyBody':
          'Save birthdays of family and friends. They are sorted by who is next.',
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
      'adjustMinus': '{n} day(s)',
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
      'emptyBody':
          'اختر تاريخ الميلاد بالتقويم الميلادي أو الهجري. تحصل على عمرك بالتقويمين وموعد عيد ميلادك القادم وأكثر.',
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
      'shareAge':
          'عمر {name} {age} ({hijriAge} بالهجري). تاريخ الميلاد {birth}.\nعيد الميلاد القادم بعد {days}.\nحُسب بتطبيق {app}',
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
      'adjustMinus': '{n} يوم',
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
    },
  };
}

extension Tr on BuildContext {
  Strings get s => Strings.of(this);
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);
}
