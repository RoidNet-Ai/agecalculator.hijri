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
    this.src,
    this.q,
    this.choices,
    this.answer,
    this.expl, {
    this.l10n = const {},
  });

  final String id;
  final String cat;

  /// Short name of the source the answer is grounded in.
  final String src;

  /// English question text (fallback for languages without a translation).
  final String q;
  final List<String> choices;
  final int answer;
  final String expl;

  /// Per-language content, keyed by language code ('ar', 'tr', ...).
  final Map<String, QContent> l10n;

  /// Content in [code], falling back to English.
  QContent forLang(String code) => l10n[code] ?? QContent(q, choices, expl);
}

/// Localized display name for a source label. Proper names (Britannica,
/// timeanddate.com) stay as-is; the Quran citation and the Umm al-Qura
/// calendar get per-language forms so non-English UIs read naturally.
String localizedSrc(String src, String code) {
  switch (src) {
    case 'Quran 9:36':
      const m = {
        'ar': 'القرآن 9:36',
        'tr': "Kur'an 9:36",
        'ur': 'قرآن 9:36',
        'id': "Al-Qur'an 9:36",
        'fr': 'Coran 9:36',
      };
      return m[code] ?? src;
    case 'Umm al-Qura calendar':
      const m = {
        'ar': 'تقويم أم القرى',
        'tr': "Ümmü'l-Kura takvimi",
        'ur': 'ام القری کیلنڈر',
        'id': 'Kalender Umm al-Qura',
        'fr': 'Calendrier Umm al-Qura',
      };
      return m[code] ?? src;
    default:
      return src;
  }
}

final questions = <Q>[
  Q(
    'h01',
    'hijri',
    'Umm al-Qura calendar',
    'What is the Hijri calendar based on?',
    ['The sun', 'The seasons', 'The moon', 'The tides'],
    2,
    'Hijri months follow the lunar cycle.',
    l10n: {
      'ar': QContent(
        'على ماذا يعتمد التقويم الهجري؟',
        ['الشمس', 'الفصول', 'القمر', 'المد والجزر'],
        'الأشهر الهجرية تتبع الدورة القمرية.',
      ),
      'tr': QContent(
        'Hicri takvim neye dayanır?',
        ['Güneşe', 'Mevsimlere', 'Aya', 'Gelgitlere'],
        'Hicri aylar ay döngüsünü izler.',
      ),
      'ur': QContent(
        'ہجری تقویم کس چیز پر مبنی ہے؟',
        ['سورج پر', 'موسموں پر', 'چاند پر', 'جزر و مد پر'],
        'ہجری مہینے چاند کے چکر کی پیروی کرتے ہیں۔',
      ),
      'id': QContent(
        'Kalender Hijriah didasarkan pada apa?',
        ['Matahari', 'Musim', 'Bulan', 'Pasang surut'],
        'Bulan-bulan Hijriah mengikuti siklus bulan.',
      ),
      'fr': QContent(
        "Sur quoi repose le calendrier hégirien?",
        ['Le soleil', 'Les saisons', 'La lune', 'Les marées'],
        'Les mois hégiriens suivent le cycle lunaire.',
      ),
    },
  ),
  Q(
    'h02',
    'hijri',
    'Umm al-Qura calendar',
    'How many days does a Hijri year usually have?',
    ['354 or 355 days', '365 or 366 days', '360 days exactly', 'About 400 days'],
    0,
    'Twelve lunar months total 354 or 355 days.',
    l10n: {
      'ar': QContent(
        'كم عدد أيام السنة الهجرية عادة؟',
        ['354 أو 355 يوماً', '365 أو 366 يوماً', '360 يوماً بالضبط', 'نحو 400 يوم'],
        'اثنا عشر شهراً قمرياً مجموعها 354 أو 355 يوماً.',
      ),
      'tr': QContent(
        'Bir Hicri yıl genellikle kaç gündür?',
        ['354 veya 355 gün', '365 veya 366 gün', 'Tam 360 gün', 'Yaklaşık 400 gün'],
        'On iki kameri ay toplam 354 veya 355 gündür.',
      ),
      'ur': QContent(
        'ہجری سال میں عام طور پر کتنے دن ہوتے ہیں؟',
        ['354 یا 355 دن', '365 یا 366 دن', 'بالکل 360 دن', 'تقریباً 400 دن'],
        'بارہ قمری مہینوں کا مجموعہ 354 یا 355 دن ہوتا ہے۔',
      ),
      'id': QContent(
        'Berapa hari biasanya dalam satu tahun Hijriah?',
        ['354 atau 355 hari', '365 atau 366 hari', 'Tepat 360 hari', 'Sekitar 400 hari'],
        'Dua belas bulan qamariah berjumlah 354 atau 355 hari.',
      ),
      'fr': QContent(
        "Combien de jours compte généralement une année hégirienne?",
        ['354 ou 355 jours', '365 ou 366 jours', 'Exactement 360 jours', 'Environ 400 jours'],
        'Douze mois lunaires totalisent 354 ou 355 jours.',
      ),
    },
  ),
  Q(
    'h03',
    'hijri',
    'Umm al-Qura calendar',
    'How long is a Hijri month?',
    ['Always 30 days', '28 or 29 days', '30 or 31 days', '29 or 30 days'],
    3,
    'Each Hijri month has 29 or 30 days.',
    l10n: {
      'ar': QContent(
        'كم طول الشهر الهجري؟',
        ['30 يوماً دائماً', '28 أو 29 يوماً', '30 أو 31 يوماً', '29 أو 30 يوماً'],
        'كل شهر هجري يتكون من 29 أو 30 يوماً.',
      ),
      'tr': QContent(
        'Bir Hicri ay ne kadar sürer?',
        ['Her zaman 30 gün', '28 veya 29 gün', '30 veya 31 gün', '29 veya 30 gün'],
        'Her Hicri ay 29 veya 30 gündür.',
      ),
      'ur': QContent(
        'ہجری مہینہ کتنے دن کا ہوتا ہے؟',
        ['ہمیشہ 30 دن', '28 یا 29 دن', '30 یا 31 دن', '29 یا 30 دن'],
        'ہر ہجری مہینہ 29 یا 30 دن کا ہوتا ہے۔',
      ),
      'id': QContent(
        'Berapa lama satu bulan Hijriah?',
        ['Selalu 30 hari', '28 atau 29 hari', '30 atau 31 hari', '29 atau 30 hari'],
        'Setiap bulan Hijriah terdiri dari 29 atau 30 hari.',
      ),
      'fr': QContent(
        "Quelle est la durée d'un mois hégirien?",
        ['Toujours 30 jours', '28 ou 29 jours', '30 ou 31 jours', '29 ou 30 jours'],
        'Chaque mois hégirien compte 29 ou 30 jours.',
      ),
    },
  ),
  Q(
    'h04',
    'hijri',
    'Encyclopaedia Britannica',
    'Which month begins the Hijri year?',
    ['Ramadan', 'Muharram', 'Shawwal', 'Rajab'],
    1,
    'Muharram is the first month of the Hijri year.',
    l10n: {
      'ar': QContent(
        'ما الشهر الذي تبدأ به السنة الهجرية؟',
        ['رمضان', 'محرم', 'شوال', 'رجب'],
        'محرم هو الشهر الأول من السنة الهجرية.',
      ),
      'tr': QContent(
        'Hicri yıl hangi ayla başlar?',
        ['Ramazan', 'Muharrem', 'Şevval', 'Receb'],
        'Muharrem, Hicri yılın ilk ayıdır.',
      ),
      'ur': QContent(
        'ہجری سال کس مہینے سے شروع ہوتا ہے؟',
        ['رمضان', 'محرم', 'شوال', 'رجب'],
        'محرم ہجری سال کا پہلا مہینہ ہے۔',
      ),
      'id': QContent(
        'Bulan apa yang mengawali tahun Hijriah?',
        ['Ramadan', 'Muharam', 'Syawal', 'Rajab'],
        'Muharam adalah bulan pertama tahun Hijriah.',
      ),
      'fr': QContent(
        "Quel mois ouvre l'année hégirienne?",
        ['Ramadan', 'Mouharram', 'Chawwal', 'Rajab'],
        "Mouharram est le premier mois de l'année hégirienne.",
      ),
    },
  ),
  Q(
    'h05',
    'hijri',
    'Encyclopaedia Britannica',
    'In which month do Muslims fast?',
    ['Muharram', 'Shaban', 'Ramadan', 'Shawwal'],
    2,
    'Ramadan, the ninth month, is the month of fasting.',
    l10n: {
      'ar': QContent(
        'في أي شهر يصوم المسلمون؟',
        ['محرم', 'شعبان', 'رمضان', 'شوال'],
        'رمضان، الشهر التاسع، هو شهر الصيام.',
      ),
      'tr': QContent(
        'Müslümanlar hangi ayda oruç tutar?',
        ['Muharrem', 'Şaban', 'Ramazan', 'Şevval'],
        'Dokuzuncu ay olan Ramazan oruç ayıdır.',
      ),
      'ur': QContent(
        'مسلمان کس مہینے روزے رکھتے ہیں؟',
        ['محرم', 'شعبان', 'رمضان', 'شوال'],
        'رمضان، نواں مہینہ، روزوں کا مہینہ ہے۔',
      ),
      'id': QContent(
        'Pada bulan apa umat Muslim berpuasa?',
        ['Muharam', 'Syakban', 'Ramadan', 'Syawal'],
        'Ramadan, bulan kesembilan, adalah bulan puasa.',
      ),
      'fr': QContent(
        'En quel mois les musulmans jeûnent-ils?',
        ['Mouharram', 'Chaabane', 'Ramadan', 'Chawwal'],
        'Le ramadan, neuvième mois, est le mois du jeûne.',
      ),
    },
  ),
  Q(
    'h06',
    'hijri',
    'Encyclopaedia Britannica',
    'In which month is Hajj performed?',
    ['Dhu al-Hijjah', 'Dhu al-Qadah', 'Rajab', 'Safar'],
    0,
    'Hajj takes place in Dhu al-Hijjah, the twelfth month.',
    l10n: {
      'ar': QContent(
        'في أي شهر يؤدى الحج؟',
        ['ذو الحجة', 'ذو القعدة', 'رجب', 'سفر'],
        'يؤدى الحج في ذي الحجة، الشهر الثاني عشر.',
      ),
      'tr': QContent(
        'Hac hangi ayda yapılır?',
        ['Zilhicce', 'Zilkade', 'Receb', 'Safer'],
        'Hac, on ikinci ay olan Zilhiccede yapılır.',
      ),
      'ur': QContent(
        'حج کس مہینے ادا کیا جاتا ہے؟',
        ['ذوالحجہ', 'ذوالقعدہ', 'رجب', 'صفر'],
        'حج بارہویں مہینے ذوالحجہ میں ہوتا ہے۔',
      ),
      'id': QContent(
        'Pada bulan apa haji dilaksanakan?',
        ['Zulhijah', 'Zulkaidah', 'Rajab', 'Safar'],
        'Haji dilaksanakan pada Zulhijah, bulan kedua belas.',
      ),
      'fr': QContent(
        'En quel mois le hajj est-il accompli?',
        ['Dhou al-hijja', 'Dhou al-qada', 'Rajab', 'Safar'],
        'Le hajj a lieu en dhou al-hijja, le douzième mois.',
      ),
    },
  ),
  Q(
    'h07',
    'hijri',
    'Encyclopaedia Britannica',
    'The Hijri era starts from which event?',
    ['The birth of the Prophet', 'The first revelation', 'The conquest of Makkah', 'The migration to Madinah'],
    3,
    'Year 1 AH counts from the Hijrah to Madinah in 622 CE.',
    l10n: {
      'ar': QContent(
        'من أي حدث يبدأ التأريخ الهجري؟',
        ['مولد النبي', 'نزول الوحي الأول', 'فتح مكة', 'الهجرة إلى المدينة'],
        'تبدأ السنة الأولى الهجرية من الهجرة إلى المدينة عام 622 م.',
      ),
      'tr': QContent(
        'Hicri takvim hangi olayla başlar?',
        ['Peygamberin doğumu', 'İlk vahiy', 'Mekkenin fethi', 'Medineye hicret'],
        'Hicri 1. yıl, 622 yılındaki Medine hicretiyle başlar.',
      ),
      'ur': QContent(
        'ہجری سن کی شروعات کس واقعے سے ہوتی ہے؟',
        ['ولادتِ نبی', 'پہلی وحی', 'فتح مکہ', 'مدینہ کی طرف ہجرت'],
        'پہلا ہجری سال 622ء میں مدینہ کی ہجرت سے شروع ہوتا ہے۔',
      ),
      'id': QContent(
        'Tahun Hijriah dimulai dari peristiwa apa?',
        ['Kelahiran Nabi', 'Wahyu pertama', 'Penaklukan Makkah', 'Hijrah ke Madinah'],
        'Tahun 1 Hijriah dihitung dari hijrah ke Madinah pada 622 M.',
      ),
      'fr': QContent(
        "À partir de quel événement l'ère hégirienne commence-t-elle?",
        ['La naissance du Prophète', 'La première révélation', 'La conquête de La Mecque', 'La migration vers Médine'],
        "L'année 1 de l'hégire part de la migration vers Médine en 622.",
      ),
    },
  ),
  Q(
    'h08',
    'hijri',
    'Encyclopaedia Britannica',
    'In which Gregorian year did the first Hijri year begin?',
    ['632 CE', '622 CE', '610 CE', '570 CE'],
    1,
    'The first Hijri year began in 622 CE.',
    l10n: {
      'ar': QContent(
        'في أي سنة ميلادية بدأت السنة الهجرية الأولى؟',
        ['632 م', '622 م', '610 م', '570 م'],
        'بدأت السنة الهجرية الأولى عام 622 م.',
      ),
      'tr': QContent(
        'İlk Hicri yıl hangi miladi yılda başladı?',
        ['632', '622', '610', '570'],
        'İlk Hicri yıl 622 yılında başladı.',
      ),
      'ur': QContent(
        'پہلا ہجری سال کس عیسوی سال میں شروع ہوا؟',
        ['632ء', '622ء', '610ء', '570ء'],
        'پہلا ہجری سال 622ء میں شروع ہوا۔',
      ),
      'id': QContent(
        'Pada tahun Masehi berapa tahun Hijriah pertama dimulai?',
        ['632 M', '622 M', '610 M', '570 M'],
        'Tahun Hijriah pertama dimulai pada 622 M.',
      ),
      'fr': QContent(
        'En quelle année grégorienne la première année hégirienne a-t-elle commencé?',
        ['632', '622', '610', '570'],
        'La première année hégirienne a commencé en 622.',
      ),
    },
  ),
  Q(
    'h09',
    'hijri',
    'Umm al-Qura calendar',
    'The Umm al-Qura calendar is published in:',
    ['The Ottoman archives', 'Al-Azhar in Egypt', 'Saudi Arabia', 'The United Nations'],
    2,
    'The official Umm al-Qura calendar is published in Saudi Arabia.',
    l10n: {
      'ar': QContent(
        'أين يصدر تقويم أم القرى؟',
        ['الأرشيف العثماني', 'الأزهر في مصر', 'المملكة العربية السعودية', 'الأمم المتحدة'],
        'يصدر تقويم أم القرى الرسمي في المملكة العربية السعودية.',
      ),
      'tr': QContent(
        'Ümmül Kura takvimi nerede yayımlanır?',
        ['Osmanlı arşivlerinde', 'Mısır El-Ezherinde', 'Suudi Arabistanda', 'Birleşmiş Milletlerde'],
        'Resmi Ümmül Kura takvimi Suudi Arabistanda yayımlanır.',
      ),
      'ur': QContent(
        'ام القری تقویم کہاں جاری ہوتا ہے؟',
        ['عثمانی ریکارڈ میں', 'مصر کے الازہر میں', 'سعودی عرب میں', 'اقوام متحدہ میں'],
        'سرکاری ام القری تقویم سعودی عرب میں جاری ہوتا ہے۔',
      ),
      'id': QContent(
        'Kalender Umm al-Qura diterbitkan di:',
        ['Arsip Utsmaniyah', 'Al-Azhar di Mesir', 'Arab Saudi', 'Perserikatan Bangsa-Bangsa'],
        'Kalender resmi Umm al-Qura diterbitkan di Arab Saudi.',
      ),
      'fr': QContent(
        'Où le calendrier Oumm al-Qoura est-il publié?',
        ['Les archives ottomanes', 'Al-Azhar en Égypte', 'En Arabie saoudite', "Les Nations unies"],
        'Le calendrier officiel Oumm al-Qoura est publié en Arabie saoudite.',
      ),
    },
  ),
  Q(
    'h10',
    'hijri',
    'Encyclopaedia Britannica',
    'Traditionally, a new Hijri month starts with:',
    ['The sighting of the new crescent', 'The full moon', 'The spring equinox', 'The first Friday'],
    0,
    'Months traditionally begin when the new crescent is sighted.',
    l10n: {
      'ar': QContent(
        'تقليدياً، يبدأ الشهر الهجري الجديد بـ:',
        ['رؤية الهلال الجديد', 'اكتمال القمر', 'الاعتدال الربيعي', 'أول جمعة'],
        'تبدأ الأشهر تقليدياً عند رؤية الهلال الجديد.',
      ),
      'tr': QContent(
        'Geleneksel olarak yeni bir Hicri ay neyle başlar?',
        ['Yeni hilalin görülmesiyle', 'Dolunayla', 'Bahar ekinoksuyla', 'İlk Cuma ile'],
        'Aylar geleneksel olarak yeni hilal görülünce başlar.',
      ),
      'ur': QContent(
        'روایتی طور پر نیا ہجری مہینہ کس سے شروع ہوتا ہے؟',
        ['نئے ہلال کی رؤیت سے', 'پورے چاند سے', 'بہار کے اعتدال سے', 'پہلے جمعے سے'],
        'روایتی طور پر مہینے نئے ہلال کی رؤیت سے شروع ہوتے ہیں۔',
      ),
      'id': QContent(
        'Secara tradisional, bulan Hijriah baru dimulai dengan:',
        ['Terlihatnya hilal baru', 'Bulan purnama', 'Ekuinoks musim semi', 'Jumat pertama'],
        'Bulan secara tradisional dimulai saat hilal baru terlihat.',
      ),
      'fr': QContent(
        'Traditionnellement, un nouveau mois hégirien commence par:',
        ['L’observation du nouveau croissant', 'La pleine lune', "L'équinoxe de printemps", 'Le premier vendredi'],
        'Les mois commencent traditionnellement à l’observation du nouveau croissant.',
      ),
    },
  ),
  Q(
    'h11',
    'hijri',
    'Encyclopaedia Britannica',
    'Which month comes right after Ramadan?',
    ['Shaban', 'Rajab', 'Muharram', 'Shawwal'],
    3,
    'Shawwal follows Ramadan.',
    l10n: {
      'ar': QContent(
        'ما الشهر الذي يأتي بعد رمضان مباشرة؟',
        ['شعبان', 'رجب', 'محرم', 'شوال'],
        'يأتي شوال بعد رمضان.',
      ),
      'tr': QContent(
        'Ramazandan hemen sonra hangi ay gelir?',
        ['Şaban', 'Receb', 'Muharrem', 'Şevval'],
        'Ramazanı Şevval izler.',
      ),
      'ur': QContent(
        'رمضان کے فوراً بعد کون سا مہینہ آتا ہے؟',
        ['شعبان', 'رجب', 'محرم', 'شوال'],
        'رمضان کے بعد شوال آتا ہے۔',
      ),
      'id': QContent(
        'Bulan apa yang datang tepat setelah Ramadan?',
        ['Syakban', 'Rajab', 'Muharam', 'Syawal'],
        'Syawal mengikuti Ramadan.',
      ),
      'fr': QContent(
        'Quel mois suit immédiatement le ramadan?',
        ['Chaabane', 'Rajab', 'Mouharram', 'Chawwal'],
        'Chawwal suit le ramadan.',
      ),
    },
  ),
  Q(
    'h12',
    'hijri',
    'Encyclopaedia Britannica',
    'Eid al-Fitr is celebrated on:',
    ['10 Dhu al-Hijjah', '1 Shawwal', '1 Muharram', '27 Ramadan'],
    1,
    'Eid al-Fitr falls on 1 Shawwal, after Ramadan ends.',
    l10n: {
      'ar': QContent(
        'متى يحتفل بعيد الفطر؟',
        ['10 ذو الحجة', '1 شوال', '1 محرم', '27 رمضان'],
        'يصادف عيد الفطر في 1 شوال بعد انتهاء رمضان.',
      ),
      'tr': QContent(
        'Ramazan Bayramı ne zaman kutlanır?',
        ['10 Zilhicce', '1 Şevval', '1 Muharrem', '27 Ramazan'],
        'Ramazan Bayramı, Ramazan bitince 1 Şevvalde kutlanır.',
      ),
      'ur': QContent(
        'عید الفطر کب منائی جاتی ہے؟',
        ['10 ذوالحجہ', '1 شوال', '1 محرم', '27 رمضان'],
        'عید الفطر رمضان کے ختم ہونے پر 1 شوال کو ہوتی ہے۔',
      ),
      'id': QContent(
        'Idulfitri dirayakan pada:',
        ['10 Zulhijah', '1 Syawal', '1 Muharam', '27 Ramadan'],
        'Idulfitri jatuh pada 1 Syawal, setelah Ramadan berakhir.',
      ),
      'fr': QContent(
        "Quand l'Aïd al-Fitr est-il célébré?",
        ['10 dhou al-hijja', '1 chawwal', '1 mouharram', '27 ramadan'],
        "L'Aïd al-Fitr tombe le 1 chawwal, à la fin du ramadan.",
      ),
    },
  ),
  Q(
    'h13',
    'hijri',
    'Encyclopaedia Britannica',
    'Eid al-Adha falls on:',
    ['1 Shawwal', '10 Muharram', '10 Dhu al-Hijjah', '12 Rabi al-Awwal'],
    2,
    'Eid al-Adha is on 10 Dhu al-Hijjah, during Hajj.',
    l10n: {
      'ar': QContent(
        'متى يصادف عيد الأضحى؟',
        ['1 شوال', '10 محرم', '10 ذو الحجة', '12 ربيع الأول'],
        'عيد الأضحى في 10 ذو الحجة خلال موسم الحج.',
      ),
      'tr': QContent(
        'Kurban Bayramı ne zamandır?',
        ['1 Şevval', '10 Muharrem', '10 Zilhicce', '12 Rebiülevvel'],
        'Kurban Bayramı hac döneminde 10 Zilhiccededir.',
      ),
      'ur': QContent(
        'عید الاضحی کب ہوتی ہے؟',
        ['1 شوال', '10 محرم', '10 ذوالحجہ', '12 ربیع الاول'],
        'عید الاضحی حج کے دوران 10 ذوالحجہ کو ہوتی ہے۔',
      ),
      'id': QContent(
        'Iduladha jatuh pada:',
        ['1 Syawal', '10 Muharam', '10 Zulhijah', '12 Rabiulawal'],
        'Iduladha pada 10 Zulhijah, selama musim haji.',
      ),
      'fr': QContent(
        "Quand tombe l'Aïd al-Adha?",
        ['1 chawwal', '10 mouharram', '10 dhou al-hijja', '12 rabia al-awwal'],
        "L'Aïd al-Adha a lieu le 10 dhou al-hijja, pendant le hajj.",
      ),
    },
  ),
  Q(
    'h14',
    'hijri',
    'Encyclopaedia Britannica',
    'The Day of Ashura is:',
    ['10 Muharram', '27 Rajab', '15 Shaban', '1 Ramadan'],
    0,
    'Ashura is observed on 10 Muharram.',
    l10n: {
      'ar': QContent(
        'يوم عاشوراء هو:',
        ['10 محرم', '27 رجب', '15 شعبان', '1 رمضان'],
        'عاشوراء في 10 محرم.',
      ),
      'tr': QContent(
        'Aşure günü ne zamandır?',
        ['10 Muharrem', '27 Receb', '15 Şaban', '1 Ramazan'],
        'Aşure 10 Muharremdedir.',
      ),
      'ur': QContent(
        'یوم عاشورا کب ہوتا ہے؟',
        ['10 محرم', '27 رجب', '15 شعبان', '1 رمضان'],
        'عاشورا 10 محرم کو ہوتا ہے۔',
      ),
      'id': QContent(
        'Hari Asyura adalah:',
        ['10 Muharam', '27 Rajab', '15 Syakban', '1 Ramadan'],
        'Asyura diperingati pada 10 Muharam.',
      ),
      'fr': QContent(
        'Quel est le jour de Achoura?',
        ['10 mouharram', '27 rajab', '15 chaabane', '1 ramadan'],
        'Achoura est observé le 10 mouharram.',
      ),
    },
  ),
  Q(
    'h15',
    'hijri',
    'Encyclopaedia Britannica',
    'Traditionally, a Hijri day begins at:',
    ['Midnight', 'Sunrise', 'Noon', 'Sunset'],
    3,
    'In Islamic tradition the new day starts at sunset.',
    l10n: {
      'ar': QContent(
        'تقليدياً، يبدأ اليوم الهجري عند:',
        ['منتصف الليل', 'شروق الشمس', 'الظهر', 'غروب الشمس'],
        'في التقليد الإسلامي يبدأ اليوم الجديد عند غروب الشمس.',
      ),
      'tr': QContent(
        'Geleneksel olarak Hicri gün ne zaman başlar?',
        ['Gece yarısı', 'Gün doğumu', 'Öğlen', 'Gün batımı'],
        'İslami gelenekte yeni gün gün batımında başlar.',
      ),
      'ur': QContent(
        'روایتی طور پر ہجری دن کب شروع ہوتا ہے؟',
        ['آدھی رات', 'طلوع آفتاب', 'دوپہر', 'غروب آفتاب'],
        'اسلامی روایت میں نیا دن غروب آفتاب سے شروع ہوتا ہے۔',
      ),
      'id': QContent(
        'Secara tradisional, hari Hijriah dimulai pada:',
        ['Tengah malam', 'Matahari terbit', 'Siang hari', 'Matahari terbenam'],
        'Dalam tradisi Islam, hari baru dimulai saat matahari terbenam.',
      ),
      'fr': QContent(
        'Traditionnellement, une journée hégirienne commence à:',
        ['Minuit', 'Le lever du soleil', 'Midi', 'Au coucher du soleil'],
        'Dans la tradition islamique, le jour nouveau commence au coucher du soleil.',
      ),
    },
  ),
  Q(
    'h16',
    'hijri',
    'timeanddate.com',
    'Compared with the Gregorian year, the Hijri year is:',
    ['About 30 days longer', 'About 11 days shorter', 'Exactly the same', 'About 40 days shorter'],
    1,
    'A lunar year of about 354 days is roughly 11 days shorter.',
    l10n: {
      'ar': QContent(
        'مقارنة بالسنة الميلادية، السنة الهجرية:',
        ['أطول بنحو 30 يوماً', 'أقصر بنحو 11 يوماً', 'متساوية تماماً', 'أقصر بنحو 40 يوماً'],
        'السنة القمرية البالغة نحو 354 يوماً أقصر بنحو 11 يوماً.',
      ),
      'tr': QContent(
        'Hicri yıl Miladi yıla kıyasla:',
        ['Yaklaşık 30 gün daha uzun', 'Yaklaşık 11 gün daha kısa', 'Tamamen aynı', 'Yaklaşık 40 gün daha kısa'],
        'Yaklaşık 354 günlük kameri yıl yaklaşık 11 gün daha kısadır.',
      ),
      'ur': QContent(
        'عیسوی سال کے مقابلے میں ہجری سال:',
        ['تقریباً 30 دن لمبا', 'تقریباً 11 دن چھوٹا', 'بالکل برابر', 'تقریباً 40 دن چھوٹا'],
        'تقریباً 354 دن کا قمری سال تقریباً 11 دن چھوٹا ہوتا ہے۔',
      ),
      'id': QContent(
        'Dibandingkan tahun Masehi, tahun Hijriah:',
        ['Sekitar 30 hari lebih panjang', 'Sekitar 11 hari lebih pendek', 'Sama persis', 'Sekitar 40 hari lebih pendek'],
        'Tahun qamariah sekitar 354 hari, lebih pendek sekitar 11 hari.',
      ),
      'fr': QContent(
        "Comparée à l'année grégorienne, l'année hégirienne est:",
        ["Plus longue d'environ 30 jours", "Plus courte d'environ 11 jours", 'Exactement identique', "Plus courte d'environ 40 jours"],
        "Une année lunaire d'environ 354 jours est plus courte d'environ 11 jours.",
      ),
    },
  ),
  Q(
    'h17',
    'hijri',
    'Quran 9:36',
    'Which of these is one of the four sacred months?',
    ['Shawwal', 'Shaban', 'Rajab', 'Safar'],
    2,
    'Muharram, Rajab, Dhu al-Qadah and Dhu al-Hijjah are the sacred months.',
    l10n: {
      'ar': QContent(
        'أي من هذه الأشهر من الأشهر الحرم الأربعة؟',
        ['شوال', 'شعبان', 'رجب', 'سفر'],
        'الأشهر الحرم هي محرم ورجب وذو القعدة وذو الحجة.',
      ),
      'tr': QContent(
        'Bunlardan hangisi dört haram aydan biridir?',
        ['Şevval', 'Şaban', 'Receb', 'Safer'],
        'Haram aylar Muharrem, Receb, Zilkade ve Zilhiccedir.',
      ),
      'ur': QContent(
        'ان میں سے کون سا حرمت والے مہینوں میں سے ہے؟',
        ['شوال', 'شعبان', 'رجب', 'صفر'],
        'حرمت والے مہینے محرم، رجب، ذوالقعدہ اور ذوالحجہ ہیں۔',
      ),
      'id': QContent(
        'Manakah yang termasuk empat bulan haram?',
        ['Syawal', 'Syakban', 'Rajab', 'Safar'],
        'Bulan-bulan haram adalah Muharam, Rajab, Zulkaidah, dan Zulhijah.',
      ),
      'fr': QContent(
        'Lequel de ces mois est un des quatre mois sacrés?',
        ['Chawwal', 'Chaabane', 'Rajab', 'Safar'],
        'Les mois sacrés sont mouharram, rajab, dhou al-qada et dhou al-hijja.',
      ),
    },
  ),
  Q(
    'a01',
    'age',
    'timeanddate.com',
    'Your age in years counts:',
    ['Days lived so far', 'Months since birth', 'Every sunrise seen', 'Your completed years since birth'],
    3,
    'Age in years increases on each birthday, counting completed years.',
    l10n: {
      'ar': QContent(
        'عمرك بالسنوات يحسب:',
        ['الأيام التي عشتها', 'الأشهر منذ الولادة', 'كل شروق شهدته', 'السنوات المكتملة منذ ميلادك'],
        'يزداد العمر بالسنوات في كل عيد ميلاد، محتسباً السنوات المكتملة.',
      ),
      'tr': QContent(
        'Yıl olarak yaşınız neyi sayar?',
        ['Yaşanan günleri', 'Doğumdan beri geçen ayları', 'Görülen her gün doğumunu', 'Doğumdan beri tamamlanan yılları'],
        'Yıl olarak yaş her doğum gününde artar ve tamamlanan yılları sayar.',
      ),
      'ur': QContent(
        'آپ کی عمر سالوں میں کیا شمار کرتی ہے؟',
        ['گزرے ہوئے دن', 'پیدائش کے بعد کے مہینے', 'ہر دیکھا ہوا طلوع آفتاب', 'پیدائش کے بعد کے مکمل سال'],
        'سالوں میں عمر ہر سالگرہ پر بڑھتی ہے اور مکمل سال شمار کرتی ہے۔',
      ),
      'id': QContent(
        'Usia Anda dalam tahun menghitung:',
        ['Hari yang telah dijalani', 'Bulan sejak lahir', 'Setiap matahari terbit', 'Tahun penuh sejak lahir'],
        'Usia dalam tahun bertambah setiap ulang tahun, menghitung tahun yang selesai.',
      ),
      'fr': QContent(
        "Votre âge en années compte:",
        ['Les jours vécus', 'Les mois depuis la naissance', 'Chaque lever de soleil vu', 'Vos années révolues depuis la naissance'],
        "L'âge en années augmente à chaque anniversaire, en comptant les années révolues.",
      ),
    },
  ),
  Q(
    'a02',
    'age',
    'timeanddate.com',
    'In non-leap years, people born on February 29 often celebrate on:',
    ['February 28', 'March 3', 'February 27', 'No day at all'],
    0,
    'February 28 (or March 1) is the common substitute in non-leap years.',
    l10n: {
      'ar': QContent(
        'في السنوات غير الكبيسة، متى يحتفل مواليد 29 فبراير غالباً؟',
        ['28 فبراير', '3 مارس', '27 فبراير', 'لا يحتفلون إطلاقاً'],
        '28 فبراير (أو 1 مارس) هو البديل الشائع في السنوات غير الكبيسة.',
      ),
      'tr': QContent(
        'Artık olmayan yıllarda 29 Şubatta doğanlar genelde ne zaman kutlar?',
        ['28 Şubat', '3 Mart', '27 Şubat', 'Hiçbir gün'],
        '28 Şubat (veya 1 Mart) artık olmayan yıllarda yaygın alternatiftir.',
      ),
      'ur': QContent(
        'لیپ سال کے علاوہ دیگر سالوں میں 29 فروری کو پیدا ہونے والے اکثر کب مناتے ہیں؟',
        ['28 فروری', '3 مارچ', '27 فروری', 'کسی دن نہیں'],
        'غیر لیپ سالوں میں 28 فروری (یا 1 مارچ) عام متبادل ہے۔',
      ),
      'id': QContent(
        'Pada tahun non-kabisat, orang yang lahir 29 Februari sering merayakan pada:',
        ['28 Februari', '3 Maret', '27 Februari', 'Tidak merayakan sama sekali'],
        '28 Februari (atau 1 Maret) adalah pengganti umum pada tahun non-kabisat.',
      ),
      'fr': QContent(
        'Les années non bissextiles, les personnes nées un 29 février fêtent souvent:',
        ['Le 28 février', 'Le 3 mars', 'Le 27 février', 'Aucun jour'],
        'Le 28 février (ou le 1er mars) est le remplacement courant les années non bissextiles.',
      ),
    },
  ),
  Q(
    'a03',
    'age',
    'timeanddate.com',
    'A person born in 2000 turns 25 in:',
    ['2024', '2025', '2026', '2030'],
    1,
    '2000 plus 25 years gives 2025.',
    l10n: {
      'ar': QContent(
        'الشخص المولود عام 2000 يتم 25 عاماً في:',
        ['2024', '2025', '2026', '2030'],
        'عام 2000 زائد 25 عاماً يساوي 2025.',
      ),
      'tr': QContent(
        '2000 doğumlu biri hangi yıl 25 yaşına girer?',
        ['2024', '2025', '2026', '2030'],
        '2000 artı 25 yıl 2025 eder.',
      ),
      'ur': QContent(
        '2000 میں پیدا ہوا شخص کس سال 25 سال کا ہوگا؟',
        ['2024', '2025', '2026', '2030'],
        '2000 میں 25 سال جمع کرنے پر 2025 بنتا ہے۔',
      ),
      'id': QContent(
        'Orang yang lahir tahun 2000 berusia 25 tahun pada:',
        ['2024', '2025', '2026', '2030'],
        'Tahun 2000 ditambah 25 tahun menghasilkan 2025.',
      ),
      'fr': QContent(
        'Une personne née en 2000 fête ses 25 ans en:',
        ['2024', '2025', '2026', '2030'],
        '2000 plus 25 ans donne 2025.',
      ),
    },
  ),
  Q(
    'a04',
    'age',
    'timeanddate.com',
    'Most Gregorian leap years happen every:',
    ['2 years', '3 years', '4 years', '8 years'],
    2,
    'Leap years come every 4 years, with century exceptions.',
    l10n: {
      'ar': QContent(
        'تتكرر السنوات الكبيسة الميلادية غالباً كل:',
        ['سنتين', '3 سنوات', '4 سنوات', '8 سنوات'],
        'تأتي السنة الكبيسة كل 4 سنوات مع استثناءات السنوات المئوية.',
      ),
      'tr': QContent(
        'Miladi artık yıllar genellikle kaç yılda bir olur?',
        ['2 yılda bir', '3 yılda bir', '4 yılda bir', '8 yılda bir'],
        'Artık yıllar, yüzyıl istisnalarıyla, 4 yılda bir gelir.',
      ),
      'ur': QContent(
        'عیسوی لیپ سال عموماً کتنے سال بعد آتے ہیں؟',
        ['ہر 2 سال', 'ہر 3 سال', 'ہر 4 سال', 'ہر 8 سال'],
        'لیپ سال صدیوں کی مستثنیات کے ساتھ ہر 4 سال بعد آتا ہے۔',
      ),
      'id': QContent(
        'Tahun kabisat Masehi umumnya terjadi setiap:',
        ['2 tahun', '3 tahun', '4 tahun', '8 tahun'],
        'Tahun kabisat datang setiap 4 tahun, dengan pengecualian tahun abad.',
      ),
      'fr': QContent(
        'La plupart des années bissextiles grégoriennes reviennent tous les:',
        ['2 ans', '3 ans', '4 ans', '8 ans'],
        'Les années bissextiles reviennent tous les 4 ans, avec des exceptions séculaires.',
      ),
    },
  ),
  Q(
    'a05',
    'age',
    'timeanddate.com',
    'Which of these years was NOT a leap year?',
    ['2000', '2016', '2024', '1900'],
    3,
    'Century years are not leap years unless divisible by 400.',
    l10n: {
      'ar': QContent(
        'أي من هذه السنوات لم تكن كبيسة؟',
        ['2000', '2016', '2024', '1900'],
        'السنوات المئوية ليست كبيسة إلا إذا قبلت القسمة على 400.',
      ),
      'tr': QContent(
        'Bu yıllardan hangisi artık yıl DEĞİLDİ?',
        ['2000', '2016', '2024', '1900'],
        'Yüzyıl yılları, 400 ile bölünmedikçe artık yıl değildir.',
      ),
      'ur': QContent(
        'ان میں سے کون سا سال لیپ سال نہیں تھا؟',
        ['2000', '2016', '2024', '1900'],
        'صدی کے سال لیپ سال نہیں ہوتے جب تک 400 سے تقسیم نہ ہوں۔',
      ),
      'id': QContent(
        'Manakah tahun yang BUKAN tahun kabisat?',
        ['2000', '2016', '2024', '1900'],
        'Tahun abad bukan kabisat kecuali habis dibagi 400.',
      ),
      'fr': QContent(
        "Laquelle de ces années N'ÉTAIT PAS bissextile?",
        ['2000', '2016', '2024', '1900'],
        "Les années séculaires ne sont bissextiles que si elles sont divisibles par 400.",
      ),
    },
  ),
  Q(
    'a06',
    'age',
    'timeanddate.com',
    'A baby reaches 12 months of age at:',
    ['Their first birthday', 'Their second birthday', 'One hundred days old', 'The next new moon'],
    0,
    'Twelve months old means one year, reached at the first birthday.',
    l10n: {
      'ar': QContent(
        'يبلغ الطفل 12 شهراً من العمر عند:',
        ['عيد ميلاده الأول', 'عيد ميلاده الثاني', 'عمر المئة يوم', 'الهلال التالي'],
        'عمر 12 شهراً يعني سنة واحدة، وتكتمل في عيد الميلاد الأول.',
      ),
      'tr': QContent(
        'Bir bebek 12 aylık olur:',
        ['İlk doğum gününde', 'İkinci doğum gününde', 'Yüz günlükken', 'Bir sonraki yeni ayda'],
        'On iki aylık olmak bir yıl demektir ve ilk doğum gününde tamamlanır.',
      ),
      'ur': QContent(
        'بچہ 12 ماہ کا کب ہوتا ہے؟',
        ['پہلی سالگرہ پر', 'دوسری سالگرہ پر', 'سو دن کا ہو کر', 'اگلے نئے چاند پر'],
        'بارہ ماہ کا مطلب ایک سال ہے جو پہلی سالگرہ پر پورا ہوتا ہے۔',
      ),
      'id': QContent(
        'Bayi mencapai usia 12 bulan pada:',
        ['Ulang tahun pertama', 'Ulang tahun kedua', 'Usia seratus hari', 'Bulan baru berikutnya'],
        'Dua belas bulan berarti satu tahun, tercapai pada ulang tahun pertama.',
      ),
      'fr': QContent(
        'Un bébé atteint 12 mois à:',
        ['Son premier anniversaire', 'Son deuxième anniversaire', 'Cent jours', 'La prochaine nouvelle lune'],
        'Douze mois correspondent à un an, atteint au premier anniversaire.',
      ),
    },
  ),
  Q(
    'a07',
    'age',
    'timeanddate.com',
    'A one-year-old child has lived about:',
    ['100 days', '365 days', '500 days', '30 days'],
    1,
    'One year is 365 days, or 366 in a leap year.',
    l10n: {
      'ar': QContent(
        'الطفل الذي عمره سنة عاش نحو:',
        ['100 يوم', '365 يوماً', '500 يوم', '30 يوماً'],
        'السنة الواحدة 365 يوماً، أو 366 في السنة الكبيسة.',
      ),
      'tr': QContent(
        'Bir yaşındaki çocuk yaklaşık kaç gün yaşamıştır?',
        ['100 gün', '365 gün', '500 gün', '30 gün'],
        'Bir yıl 365 gündür; artık yılda 366 gün.',
      ),
      'ur': QContent(
        'ایک سال کے بچے نے تقریباً کتنے دن گزارے ہیں؟',
        ['100 دن', '365 دن', '500 دن', '30 دن'],
        'ایک سال 365 دن کا ہوتا ہے، لیپ سال میں 366۔',
      ),
      'id': QContent(
        'Anak berusia satu tahun telah hidup sekitar:',
        ['100 hari', '365 hari', '500 hari', '30 hari'],
        'Satu tahun adalah 365 hari, atau 366 pada tahun kabisat.',
      ),
      'fr': QContent(
        "Un enfant d'un an a vécu environ:",
        ['100 jours', '365 jours', '500 jours', '30 jours'],
        'Une année compte 365 jours, ou 366 les années bissextiles.',
      ),
    },
  ),
  Q(
    'a08',
    'age',
    'timeanddate.com',
    'Born 10 March 1990; on 5 January 2025 this person is:',
    ['35 years old', '36 years old', '34 years old', '33 years old'],
    2,
    'The March 2025 birthday has not happened yet, so 34.',
    l10n: {
      'ar': QContent(
        'من وُلد في 10 مارس 1990، كم عمره في 5 يناير 2025؟',
        ['35 عاماً', '36 عاماً', '34 عاماً', '33 عاماً'],
        'عيد ميلاد مارس 2025 لم يحن بعد، فيكون العمر 34 عاماً.',
      ),
      'tr': QContent(
        '10 Mart 1990 doğumlu biri 5 Ocak 2025 tarihinde kaç yaşındadır?',
        ['35 yaşında', '36 yaşında', '34 yaşında', '33 yaşında'],
        'Mart 2025 doğum günü henüz gelmedi, yani 34 yaşında.',
      ),
      'ur': QContent(
        '10 مارچ 1990 کو پیدا ہوا شخص 5 جنوری 2025 کو کتنے سال کا ہے؟',
        ['35 سال', '36 سال', '34 سال', '33 سال'],
        'مارچ 2025 کی سالگرہ ابھی نہیں آئی، اس لیے 34 سال۔',
      ),
      'id': QContent(
        'Lahir 10 Maret 1990; pada 5 Januari 2025 orang ini berusia:',
        ['35 tahun', '36 tahun', '34 tahun', '33 tahun'],
        'Ulang tahun Maret 2025 belum tiba, jadi 34 tahun.',
      ),
      'fr': QContent(
        'Né le 10 mars 1990; le 5 janvier 2025, cette personne a:',
        ['35 ans', '36 ans', '34 ans', '33 ans'],
        "L'anniversaire de mars 2025 n'est pas encore passé, donc 34 ans.",
      ),
    },
  ),
  Q(
    'a09',
    'age',
    'timeanddate.com',
    'A Gregorian year has:',
    ['354 days', '360 days', '12 lunar months', '365 or 366 days'],
    3,
    'Gregorian years have 365 days, or 366 in leap years.',
    l10n: {
      'ar': QContent(
        'السنة الميلادية تتكون من:',
        ['354 يوماً', '360 يوماً', '12 شهراً قمرياً', '365 أو 366 يوماً'],
        'السنة الميلادية 365 يوماً، أو 366 في السنوات الكبيسة.',
      ),
      'tr': QContent(
        'Bir Miladi yılda kaç gün vardır?',
        ['354 gün', '360 gün', '12 kameri ay', '365 veya 366 gün'],
        'Miladi yıllar 365 gündür; artık yıllarda 366 gün.',
      ),
      'ur': QContent(
        'عیسوی سال میں کتنے دن ہوتے ہیں؟',
        ['354 دن', '360 دن', '12 قمری مہینے', '365 یا 366 دن'],
        'عیسوی سال 365 دن کا ہوتا ہے، لیپ سال میں 366۔',
      ),
      'id': QContent(
        'Satu tahun Masehi terdiri dari:',
        ['354 hari', '360 hari', '12 bulan qamariah', '365 atau 366 hari'],
        'Tahun Masehi 365 hari, atau 366 pada tahun kabisat.',
      ),
      'fr': QContent(
        'Une année grégorienne compte:',
        ['354 jours', '360 jours', '12 mois lunaires', '365 ou 366 jours'],
        'Les années grégoriennes ont 365 jours, ou 366 les années bissextiles.',
      ),
    },
  ),
  Q(
    'a10',
    'age',
    'Umm al-Qura calendar',
    'One Hijri year after 1 Muharram 1445 is:',
    ['1 Muharram 1446', '1 Ramadan 1446', '1 Muharram 1447', '30 Dhu al-Hijjah 1446'],
    0,
    'The same date one year later: 1 Muharram 1446.',
    l10n: {
      'ar': QContent(
        'بعد سنة هجرية كاملة من 1 محرم 1445 يكون التاريخ:',
        ['1 محرم 1446', '1 رمضان 1446', '1 محرم 1447', '30 ذو الحجة 1446'],
        'التاريخ نفسه بعد سنة: 1 محرم 1446.',
      ),
      'tr': QContent(
        '1 Muharrem 1445 tarihinden bir Hicri yıl sonrası:',
        ['1 Muharrem 1446', '1 Ramazan 1446', '1 Muharrem 1447', '30 Zilhicce 1446'],
        'Bir yıl sonraki aynı tarih: 1 Muharrem 1446.',
      ),
      'ur': QContent(
        '1 محرم 1445 سے ایک ہجری سال بعد تاریخ ہوگی:',
        ['1 محرم 1446', '1 رمضان 1446', '1 محرم 1447', '30 ذوالحجہ 1446'],
        'ایک سال بعد وہی تاریخ: 1 محرم 1446۔',
      ),
      'id': QContent(
        'Satu tahun Hijriah setelah 1 Muharam 1445 adalah:',
        ['1 Muharam 1446', '1 Ramadan 1446', '1 Muharam 1447', '30 Zulhijah 1446'],
        'Tanggal yang sama satu tahun kemudian: 1 Muharam 1446.',
      ),
      'fr': QContent(
        'Une année hégirienne après le 1 mouharram 1445, on est le:',
        ['1 mouharram 1446', '1 ramadan 1446', '1 mouharram 1447', '30 dhou al-hijja 1446'],
        'La même date un an plus tard: 1 mouharram 1446.',
      ),
    },
  ),
  Q(
    'a11',
    'age',
    'timeanddate.com',
    'On your birthday, your age increases by:',
    ['2 years', '1 year', '10 years', 'It stays the same'],
    1,
    'Each birthday adds exactly one year to your age.',
    l10n: {
      'ar': QContent(
        'في عيد ميلادك يزداد عمرك بمقدار:',
        ['سنتين', 'سنة واحدة', '10 سنوات', 'يبقى كما هو'],
        'كل عيد ميلاد يضيف سنة واحدة بالضبط إلى عمرك.',
      ),
      'tr': QContent(
        'Doğum gününüzde yaşınız ne kadar artar?',
        ['2 yıl', '1 yıl', '10 yıl', 'Aynı kalır'],
        'Her doğum günü yaşınıza tam bir yıl ekler.',
      ),
      'ur': QContent(
        'آپ کی سالگرہ پر عمر کتنی بڑھ جاتی ہے؟',
        ['2 سال', '1 سال', '10 سال', 'ویسی ہی رہتی ہے'],
        'ہر سالگرہ عمر میں بالکل ایک سال کا اضافہ کرتی ہے۔',
      ),
      'id': QContent(
        'Pada hari ulang tahun, usia Anda bertambah:',
        ['2 tahun', '1 tahun', '10 tahun', 'Tetap sama'],
        'Setiap ulang tahun menambah tepat satu tahun pada usia Anda.',
      ),
      'fr': QContent(
        'À votre anniversaire, votre âge augmente de:',
        ['2 ans', '1 an', '10 ans', 'Il ne change pas'],
        'Chaque anniversaire ajoute exactement un an à votre âge.',
      ),
    },
  ),
  Q(
    'x01',
    'concepts',
    'Encyclopaedia Britannica',
    'A lunar calendar follows:',
    ['The seasons', 'The sun', 'The phases of the moon', 'The tides'],
    2,
    'Lunar calendars count months by the phases of the moon.',
    l10n: {
      'ar': QContent(
        'التقويم القمري يتبع:',
        ['الفصول', 'الشمس', 'أطوار القمر', 'المد والجزر'],
        'التقاويم القمرية تحسب الأشهر وفق أطوار القمر.',
      ),
      'tr': QContent(
        'Kameri takvim neyi izler?',
        ['Mevsimleri', 'Güneşi', 'Ayın evrelerini', 'Gelgitleri'],
        'Kameri takvimler ayları ayın evrelerine göre sayar.',
      ),
      'ur': QContent(
        'قمری تقویم کس چیز کی پیروی کرتا ہے؟',
        ['موسموں کی', 'سورج کی', 'چاند کے اطوار کی', 'جزر و مد کی'],
        'قمری تقویم مہینے چاند کے اطوار سے شمار کرتا ہے۔',
      ),
      'id': QContent(
        'Kalender lunar mengikuti:',
        ['Musim', 'Matahari', 'Fase-fase bulan', 'Pasang surut'],
        'Kalender lunar menghitung bulan berdasarkan fase bulan.',
      ),
      'fr': QContent(
        'Un calendrier lunaire suit:',
        ['Les saisons', 'Le soleil', 'Les phases de la lune', 'Les marées'],
        'Les calendriers lunaires comptent les mois selon les phases de la lune.',
      ),
    },
  ),
  Q(
    'x02',
    'concepts',
    'Encyclopaedia Britannica',
    'A solar calendar follows:',
    ['The new moon', 'The stars', 'The tides', 'The orbit of Earth around the Sun'],
    3,
    'Solar calendars follow the position of Earth around the Sun.',
    l10n: {
      'ar': QContent(
        'التقويم الشمسي يتبع:',
        ['الهلال الجديد', 'النجوم', 'المد والجزر', 'مدار الأرض حول الشمس'],
        'التقاويم الشمسية تتبع موقع الأرض في مدارها حول الشمس.',
      ),
      'tr': QContent(
        'Güneş takvimi neyi izler?',
        ['Yeni ayı', 'Yıldızları', 'Gelgitleri', 'Dünyanın Güneş çevresindeki yörüngesini'],
        'Güneş takvimleri Dünyanın Güneş çevresindeki konumunu izler.',
      ),
      'ur': QContent(
        'شمسی تقویم کس چیز کی پیروی کرتا ہے؟',
        ['نئے چاند کی', 'ستاروں کی', 'جزر و مد کی', 'سورج کے گرد زمین کے مدار کی'],
        'شمسی تقویم سورج کے گرد زمین کے مقام کی پیروی کرتا ہے۔',
      ),
      'id': QContent(
        'Kalender surya mengikuti:',
        ['Bulan baru', 'Bintang-bintang', 'Pasang surut', 'Orbit Bumi mengelilingi Matahari'],
        'Kalender surya mengikuti posisi Bumi mengelilingi Matahari.',
      ),
      'fr': QContent(
        'Un calendrier solaire suit:',
        ['La nouvelle lune', 'Les étoiles', 'Les marées', 'L’orbite de la Terre autour du Soleil'],
        'Les calendriers solaires suivent la position de la Terre autour du Soleil.',
      ),
    },
  ),
  Q(
    'x03',
    'concepts',
    'Encyclopaedia Britannica',
    'The Gregorian calendar is a:',
    ['Solar calendar', 'Lunar calendar', 'Lunisolar calendar', 'Stellar calendar'],
    0,
    'The Gregorian calendar is a solar calendar.',
    l10n: {
      'ar': QContent(
        'التقويم الميلادي هو تقويم:',
        ['شمسي', 'قمري', 'شمسي قمري', 'نجمي'],
        'التقويم الميلادي تقويم شمسي.',
      ),
      'tr': QContent(
        'Miladi takvim nasıl bir takvimdir?',
        ['Güneş takvimi', 'Kameri takvim', 'Güneş-Ay takvimi', 'Yıldız takvimi'],
        'Miladi takvim bir güneş takvimidir.',
      ),
      'ur': QContent(
        'گریگورین تقویم کس قسم کا تقویم ہے؟',
        ['شمسی تقویم', 'قمری تقویم', 'شمسی قمری تقویم', 'نجومی تقویم'],
        'گریگورین تقویم ایک شمسی تقویم ہے۔',
      ),
      'id': QContent(
        'Kalender Gregorian adalah kalender:',
        ['Surya', 'Lunar', 'Lunisolar', 'Bintang'],
        'Kalender Gregorian adalah kalender surya.',
      ),
      'fr': QContent(
        'Le calendrier grégorien est un calendrier:',
        ['Solaire', 'Lunaire', 'Lunisolaire', 'Stellaire'],
        'Le calendrier grégorien est un calendrier solaire.',
      ),
    },
  ),
  Q(
    'x04',
    'concepts',
    'Encyclopaedia Britannica',
    'The traditional Chinese calendar is:',
    ['Purely lunar', 'Lunisolar', 'Purely solar', 'Based on tides'],
    1,
    'It combines lunar months with solar terms: a lunisolar calendar.',
    l10n: {
      'ar': QContent(
        'التقويم الصيني التقليدي هو تقويم:',
        ['قمري بحت', 'شمسي قمري', 'شمسي بحت', 'قائم على المد'],
        'يجمع بين الأشهر القمرية والمواسم الشمسية: تقويم شمسي قمري.',
      ),
      'tr': QContent(
        'Geleneksel Çin takvimi nasıldır?',
        ['Tamamen kameri', 'Güneş-Ay birleşik', 'Tamamen güneşsel', 'Gelgit esaslı'],
        'Kameri ayları güneş dönemleriyle birleştirir: birleşik bir takvimdir.',
      ),
      'ur': QContent(
        'روایتی چینی تقویم کیا ہے؟',
        ['محض قمری', 'شمسی قمری', 'محض شمسی', 'جزر و مد پر مبنی'],
        'یہ قمری مہینوں اور شمسی موسموں کو ملاتا ہے: شمسی قمری تقویم۔',
      ),
      'id': QContent(
        'Kalender tradisional Tionghoa adalah:',
        ['Lunar murni', 'Lunisolar', 'Surya murni', 'Berdasarkan pasang surut'],
        'Menggabungkan bulan lunar dengan istilah surya: kalender lunisolar.',
      ),
      'fr': QContent(
        'Le calendrier chinois traditionnel est:',
        ['Purement lunaire', 'Lunisolaire', 'Purement solaire', 'Basé sur les marées'],
        'Il combine mois lunaires et termes solaires: un calendrier lunisolaire.',
      ),
    },
  ),
  Q(
    'x05',
    'concepts',
    'Encyclopaedia Britannica',
    'The mean Gregorian year is about:',
    ['354 days', '360 days', '365.24 days', '400 days'],
    2,
    'The Gregorian average is about 365.24 days.',
    l10n: {
      'ar': QContent(
        'متوسط السنة الميلادية نحو:',
        ['354 يوماً', '360 يوماً', '365.24 يوماً', '400 يوم'],
        'متوسط السنة الميلادية نحو 365.24 يوماً.',
      ),
      'tr': QContent(
        'Ortalama Miladi yıl yaklaşık kaç gündür?',
        ['354 gün', '360 gün', '365.24 gün', '400 gün'],
        'Miladi ortalama yaklaşık 365.24 gündür.',
      ),
      'ur': QContent(
        'اوسط گریگورین سال تقریباً کتنے دن کا ہوتا ہے؟',
        ['354 دن', '360 دن', '365.24 دن', '400 دن'],
        'گریگورین اوسط تقریباً 365.24 دن ہے۔',
      ),
      'id': QContent(
        'Rata-rata tahun Gregorian sekitar:',
        ['354 hari', '360 hari', '365.24 hari', '400 hari'],
        'Rata-rata Gregorian sekitar 365.24 hari.',
      ),
      'fr': QContent(
        "L'année grégorienne moyenne fait environ:",
        ['354 jours', '360 jours', '365.24 jours', '400 jours'],
        "La moyenne grégorienne est d'environ 365.24 jours.",
      ),
    },
  ),
  Q(
    'x06',
    'concepts',
    'NASA',
    'One lunar cycle, new moon to new moon, is about:',
    ['27 days', '30.5 days', '28 days', '29.5 days'],
    3,
    'The synodic month averages about 29.5 days.',
    l10n: {
      'ar': QContent(
        'الدورة القمرية من هلال إلى هلال تستغرق نحو:',
        ['27 يوماً', '30.5 يوماً', '28 يوماً', '29.5 يوماً'],
        'الشهر الاقتراني يبلغ في المتوسط نحو 29.5 يوماً.',
      ),
      'tr': QContent(
        'Bir ay döngüsü, yeni aydan yeni aya, yaklaşık kaç gündür?',
        ['27 gün', '30.5 gün', '28 gün', '29.5 gün'],
        'Kavuşum ayı ortalama yaklaşık 29.5 gündür.',
      ),
      'ur': QContent(
        'چاند کا ایک چکر، نئے چاند سے نئے چاند تک، تقریباً کتنے دن کا ہے؟',
        ['27 دن', '30.5 دن', '28 دن', '29.5 دن'],
        'قمری مہینہ اوسطاً تقریباً 29.5 دن کا ہوتا ہے۔',
      ),
      'id': QContent(
        'Satu siklus bulan, dari bulan baru ke bulan baru, sekitar:',
        ['27 hari', '30.5 hari', '28 hari', '29.5 hari'],
        'Bulan sinodik rata-rata sekitar 29.5 hari.',
      ),
      'fr': QContent(
        'Un cycle lunaire, de nouvelle lune en nouvelle lune, dure environ:',
        ['27 jours', '30.5 jours', '28 jours', '29.5 jours'],
        "Le mois synodique dure en moyenne environ 29.5 jours.",
      ),
    },
  ),
  Q(
    'x07',
    'concepts',
    'timeanddate.com',
    'The extra day in a Gregorian leap year is added to:',
    ['February', 'January', 'December', 'July'],
    0,
    'The leap day is February 29.',
    l10n: {
      'ar': QContent(
        'يضاف اليوم الزائد في السنة الكبيسة الميلادية إلى شهر:',
        ['فبراير', 'يناير', 'ديسمبر', 'يوليو'],
        'اليوم الكبيس هو 29 فبراير.',
      ),
      'tr': QContent(
        'Miladi artık yıldaki ek gün hangi aya eklenir?',
        ['Şubat', 'Ocak', 'Aralık', 'Temmuz'],
        'Artık gün 29 Şubattır.',
      ),
      'ur': QContent(
        'گریگورین لیپ سال کا اضافی دن کس مہینے میں ہوتا ہے؟',
        ['فروری', 'جنوری', 'دسمبر', 'جولائی'],
        'لیپ کا دن 29 فروری ہے۔',
      ),
      'id': QContent(
        'Hari tambahan pada tahun kabisat Gregorian ditambahkan ke:',
        ['Februari', 'Januari', 'Desember', 'Juli'],
        'Hari kabisat adalah 29 Februari.',
      ),
      'fr': QContent(
        "Le jour supplémentaire d'une année bissextile est ajouté à:",
        ['Février', 'Janvier', 'Décembre', 'Juillet'],
        'Le jour bissextile est le 29 février.',
      ),
    },
  ),
  Q(
    'x08',
    'concepts',
    'Encyclopaedia Britannica',
    'The Gregorian calendar replaced which older calendar?',
    ['The Hijri calendar', 'The Julian calendar', 'The Persian calendar', 'The Roman numeral system'],
    1,
    'The Gregorian reform of 1582 replaced the Julian calendar.',
    l10n: {
      'ar': QContent(
        'أي تقويم أقدم حل محله التقويم الميلادي؟',
        ['التقويم الهجري', 'التقويم اليولياني', 'التقويم الفارسي', 'الأرقام الرومانية'],
        'أصلاح عام 1582 الميلادي حل محل التقويم اليولياني.',
      ),
      'tr': QContent(
        'Miladi takvim hangi eski takvimin yerini aldı?',
        ['Hicri takvim', 'Jülyen takvimi', 'Fars takvimi', 'Roma rakamları'],
        '1582 Gregoryen reformu Jülyen takviminin yerini aldı.',
      ),
      'ur': QContent(
        'گریگورین تقویم نے کس پرانے تقویم کی جگہ لی؟',
        ['ہجری تقویم', 'جولین تقویم', 'فارسی تقویم', 'رومی اعداد'],
        '1582ء کی گریگورین اصلاح نے جولین تقویم کی جگہ لی۔',
      ),
      'id': QContent(
        'Kalender Gregorian menggantikan kalender lama yang mana?',
        ['Kalender Hijriah', 'Kalender Julian', 'Kalender Persia', 'Angka Romawi'],
        'Reformasi Gregorian 1582 menggantikan kalender Julian.',
      ),
      'fr': QContent(
        'Quel ancien calendrier le calendrier grégorien a-t-il remplacé?',
        ['Le calendrier hégirien', 'Le calendrier julien', 'Le calendrier persan', 'Les chiffres romains'],
        'La réforme grégorienne de 1582 a remplacé le calendrier julien.',
      ),
    },
  ),
  Q(
    'x09',
    'concepts',
    'Encyclopaedia Britannica',
    'In 1582, the Gregorian reform:',
    ['Added a month', 'Removed the leap day', 'Skipped 10 days to realign the calendar', 'Changed the week to 6 days'],
    2,
    'Ten days were skipped in October 1582 to realign with the seasons.',
    l10n: {
      'ar': QContent(
        'في عام 1582، أصلاح التقويم الميلادي:',
        ['أضاف شهراً', 'ألغى اليوم الكبيس', 'حذف 10 أيام لإعادة ضبط التقويم', 'جعل الأسبوع 6 أيام'],
        'حُذفت عشرة أيام من أكتوبر 1582 لإعادة التقويم إلى مواكبة الفصول.',
      ),
      'tr': QContent(
        '1582deki Gregoryen reformu ne yaptı?',
        ['Bir ay ekledi', 'Artık günü kaldırdı', 'Takvimi hizalamak için 10 gün atladı', 'Haftayı 6 güne çıkardı'],
        'Mevsimlerle hizalamak için Ekim 1582de on gün atlandı.',
      ),
      'ur': QContent(
        '1582ء میں گریگورین اصلاح نے کیا کیا؟',
        ['ایک مہینہ بڑھایا', 'لیپ کا دن ختم کیا', 'تقویم درست کرنے کے لیے 10 دن حذف کیے', 'ہفتہ 6 دن کا کر دیا'],
        'موسموں سے ہم آہنگی کے لیے اکتوبر 1582ء میں دس دن حذف کیے گئے۔',
      ),
      'id': QContent(
        'Pada 1582, reformasi Gregorian:',
        ['Menambah satu bulan', 'Menghapus hari kabisat', 'Melompati 10 hari untuk meluruskan kalender', 'Mengubah pekan menjadi 6 hari'],
        'Sepuluh hari dilompati pada Oktober 1582 untuk menyelaraskan dengan musim.',
      ),
      'fr': QContent(
        'En 1582, la réforme grégorienne a:',
        ['Ajouté un mois', 'Supprimé le jour bissextile', 'Sauté 10 jours pour réaligner le calendrier', 'Ramené la semaine à 6 jours'],
        "Dix jours ont été sautés en octobre 1582 pour réaligner le calendrier sur les saisons.",
      ),
    },
  ),
  Q(
    'x10',
    'concepts',
    'timeanddate.com',
    'Why do Hijri months drift through the seasons?',
    ['Because of leap seconds', 'Because of time zones', 'Because of the equinoxes', 'Because the lunar year is shorter than the solar year'],
    3,
    'A lunar year is about 11 days shorter, so months shift each year.',
    l10n: {
      'ar': QContent(
        'لماذا تتنقل الأشهر الهجرية عبر الفصول؟',
        ['بسبب الثواني الكبيسة', 'بسبب المناطق الزمنية', 'بسبب الاعتدالين', 'لأن السنة القمرية أقصر من السنة الشمسية'],
        'السنة القمرية أقصر بنحو 11 يوماً، لذا تتقدم الأشهر كل عام.',
      ),
      'tr': QContent(
        'Hicri aylar neden mevsimler arasında kayar?',
        ['Artık saniyeler yüzünden', 'Saat dilimleri yüzünden', 'Ekinokslar yüzünden', 'Kameri yıl güneş yılından kısa olduğu için'],
        'Kameri yıl yaklaşık 11 gün daha kısadır, bu yüzden aylar her yıl kayar.',
      ),
      'ur': QContent(
        'ہجری مہینے موسموں میں کیوں منتقل ہوتے رہتے ہیں؟',
        ['لیپ سیکنڈز کی وجہ سے', 'ٹائم زونز کی وجہ سے', 'اعتدالین کی وجہ سے', 'کیونکہ قمری سال شمسی سال سے چھوٹا ہے'],
        'قمری سال تقریباً 11 دن چھوٹا ہے، اس لیے مہینے ہر سال پیچھے ہٹتے ہیں۔',
      ),
      'id': QContent(
        'Mengapa bulan-bulan Hijriah bergeser melintasi musim?',
        ['Karena detik kabisat', 'Karena zona waktu', 'Karena ekuinoks', 'Karena tahun lunar lebih pendek dari tahun surya'],
        'Tahun lunar sekitar 11 hari lebih pendek, sehingga bulan bergeser setiap tahun.',
      ),
      'fr': QContent(
        'Pourquoi les mois hégiriens glissent-ils à travers les saisons?',
        ['À cause des secondes intercalaires', 'À cause des fuseaux horaires', 'À cause des équinoxes', "Parce que l'année lunaire est plus courte que l'année solaire"],
        "L'année lunaire est plus courte d'environ 11 jours, donc les mois se décalent chaque année.",
      ),
    },
  ),
];
