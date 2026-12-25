"""The copy on each store frame, read by tools/store_frames.py and by the copy gates.

One file holds the words and the pixels: the compositor draws from CONFIG here, and
store-sheet/checks/price_gate.py reads the same CONFIG to check that no frame carries
a price or a free claim. The copy used to live in store/frames_copy.json, which the
gate could not read.

The locale keys are the store directory names, not the app's short codes: the Turkish
set moved from tr/ to tr-TR/ and the copy kept the old key, so a re-run wrote a new tr/
folder and left tr-TR/ untouched. CAPTURE_CODE maps a key to the capture file code.
"""

CONFIG = {
    "frames": {
        'en-US': [
            {
                "capture": 'calculator',
                "pill": 'AGE CALCULATOR',
                "lines": [[('Hijri And Gregorian Age', False)]],
                "sub": 'Exact years, months and days',
            },
            {
                "capture": 'calculator_lower',
                "pill": 'LIFE IN NUMBERS',
                "lines": [[('Every Milestone Counted', False)]],
                "sub": 'Days, hours and special dates',
            },
            {
                "capture": 'people',
                "pill": 'BIRTHDAY COUNTDOWN',
                "lines": [[('All Your Birthdays', False)]],
                "sub": 'Days until each one',
            },
            {
                "capture": 'convert',
                "pill": 'DATE CONVERTER',
                "lines": [[('Convert Dates Both Ways', False)]],
                "sub": 'Gregorian to Hijri and back',
            },
            {
                "capture": 'convert_events',
                "pill": 'DATE CALCULATOR',
                "lines": [[('Days Between Two Dates', False)]],
                "sub": 'Plus Islamic occasions',
            },
            {
                "capture": 'person',
                "pill": 'BIRTHDAY RECORD',
                "lines": [[('One Birthday, Two Calendars', False)]],
                "sub": 'Ages in Hijri and Gregorian',
            },
            {
                "capture": 'settings',
                "pill": 'HIJRI CALENDAR',
                "lines": [[('Adjust Your Hijri Date', False)]],
                "sub": 'Match your country',
            },
        ],
        'ar': [
            {
                "capture": 'calculator',
                "pill": 'حاسبة العمر',
                "lines": [[('عمرك بالهجري والميلادي', False)]],
                "sub": 'سنوات وأشهر وأيام بدقة',
            },
            {
                "capture": 'calculator_lower',
                "pill": 'عمرك بالأرقام',
                "lines": [[('كل مناسبة في عمرك', False)]],
                "sub": 'أيام وساعات وتواريخ مميزة',
            },
            {
                "capture": 'people',
                "pill": 'عدّاد أعياد الميلاد',
                "lines": [[('كل أعياد ميلادك', False)]],
                "sub": 'الأيام المتبقية لكل واحد',
            },
            {
                "capture": 'convert',
                "pill": 'محوّل التاريخ',
                "lines": [[('حوّل التواريخ بالاتجاهين', False)]],
                "sub": 'من ميلادي إلى هجري والعكس',
            },
            {
                "capture": 'convert_events',
                "pill": 'حاسبة التواريخ',
                "lines": [[('الأيام بين تاريخين', False)]],
                "sub": 'مع المناسبات الإسلامية',
            },
            {
                "capture": 'person',
                "pill": 'سجل الميلاد',
                "lines": [[('عيد ميلاد واحد وتقويمان', False)]],
                "sub": 'العمر بالهجري والميلادي معاً',
            },
            {
                "capture": 'settings',
                "pill": 'التقويم الهجري',
                "lines": [[('اضبط تاريخك الهجري', False)]],
                "sub": 'يوافق بلدك',
            },
        ],
        'fr-FR': [
            {
                "capture": 'calculator',
                "pill": "CALCULATEUR D'ÂGE",
                "lines": [[('Âge Hégirien Et Grégorien', False)]],
                "sub": 'Années, mois et jours exacts',
            },
            {
                "capture": 'calculator_lower',
                "pill": 'LA VIE EN CHIFFRES',
                "lines": [[('Chaque Étape Comptée', False)]],
                "sub": 'Jours, heures et dates clés',
            },
            {
                "capture": 'people',
                "pill": 'COMPTE À REBOURS',
                "lines": [[('Tous Tes Anniversaires', False)]],
                "sub": 'Jours restants pour chacun',
            },
            {
                "capture": 'convert',
                "pill": 'CONVERTISSEUR',
                "lines": [[('Convertis Dans Les 2 Sens', False)]],
                "sub": 'Grégorien vers hégirien',
            },
            {
                "capture": 'convert_events',
                "pill": 'CALCUL DE DATES',
                "lines": [[('Jours Entre Deux Dates', False)]],
                "sub": 'Fêtes islamiques incluses',
            },
            {
                "capture": 'person',
                "pill": 'FICHE ANNIVERSAIRE',
                "lines": [[('Un Anniversaire, Deux Calendriers', False)]],
                "sub": 'Âge hégirien et grégorien',
            },
            {
                "capture": 'settings',
                "pill": 'CALENDRIER HÉGIRIEN',
                "lines": [[('Ajuste Ta Date Hégirienne', False)]],
                "sub": 'Selon ton pays',
            },
        ],
        'id': [
            {
                "capture": 'calculator',
                "pill": 'KALKULATOR USIA',
                "lines": [[('Usia Hijriah & Masehi', False)]],
                "sub": 'Tahun, bulan, hari tepat',
            },
            {
                "capture": 'calculator_lower',
                "pill": 'HIDUP DALAM ANGKA',
                "lines": [[('Setiap Tonggak Terhitung', False)]],
                "sub": 'Hari, jam, tanggal istimewa',
            },
            {
                "capture": 'people',
                "pill": 'HITUNG MUNDUR',
                "lines": [[('Semua Ulang Tahunmu', False)]],
                "sub": 'Hari menuju tiap tahun',
            },
            {
                "capture": 'convert',
                "pill": 'KONVERTER TANGGAL',
                "lines": [[('Konversi Dua Arah', False)]],
                "sub": 'Masehi ke Hijriah dan balik',
            },
            {
                "capture": 'convert_events',
                "pill": 'KALKULATOR TANGGAL',
                "lines": [[('Hari Antar Dua Tanggal', False)]],
                "sub": 'Plus hari besar Islam',
            },
            {
                "capture": 'person',
                "pill": 'CATATAN ULANG TAHUN',
                "lines": [[('Satu Ulang Tahun, Dua Kalender', False)]],
                "sub": 'Usia Hijriah dan Masehi sekaligus',
            },
            {
                "capture": 'settings',
                "pill": 'KALENDER HIJRIAH',
                "lines": [[('Atur Tanggal Hijriah', False)]],
                "sub": 'Sesuaikan dengan negaramu',
            },
        ],
        'tr-TR': [
            {
                "capture": 'calculator',
                "pill": 'YAŞ HESAPLAMA',
                "lines": [[('Hicri ve Miladi Yaşın', False)]],
                "sub": 'Tam yıl, ay ve gün',
            },
            {
                "capture": 'calculator_lower',
                "pill": 'RAKAMLARLA ÖMÜR',
                "lines": [[('Her Dönüm Noktası', False)]],
                "sub": 'Gün, saat ve özel tarihler',
            },
            {
                "capture": 'people',
                "pill": 'GERİ SAYIM',
                "lines": [[('Tüm Doğum Günlerin', False)]],
                "sub": 'Her birine kalan gün',
            },
            {
                "capture": 'convert',
                "pill": 'TARİH ÇEVİRİCİ',
                "lines": [[('Tarihleri İki Yönde Çevir', False)]],
                "sub": 'Miladiden Hicriye, geri',
            },
            {
                "capture": 'convert_events',
                "pill": 'TARİH HESAPLAMA',
                "lines": [[('İki Tarih Arası Gün', False)]],
                "sub": 'İslami günler de dahil',
            },
            {
                "capture": 'person',
                "pill": 'DOĞUM GÜNÜ KAYDI',
                "lines": [[('Bir Doğum Günü, İki Takvim', False)]],
                "sub": 'Hicri ve miladi yaş birlikte',
            },
            {
                "capture": 'settings',
                "pill": 'HİCRİ TAKVİM',
                "lines": [[('Hicri Tarihi Ayarla', False)]],
                "sub": 'Ülkene göre ayarla',
            },
        ],
        'ur': [
            {
                "capture": 'calculator',
                "pill": 'عمر کیلکولیٹر',
                "lines": [[('ہجری اور عیسوی عمر', False)]],
                "sub": 'درست سال، مہینے اور دن',
            },
            {
                "capture": 'calculator_lower',
                "pill": 'اعداد میں عمر',
                "lines": [[('ہر سنگِ میل شمار', False)]],
                "sub": 'دن، گھنٹے اور خاص تاریخیں',
            },
            {
                "capture": 'people',
                "pill": 'سالگرہ کاؤنٹ ڈاؤن',
                "lines": [[('تمام سالگرہیں', False)]],
                "sub": 'ہر ایک تک باقی دن',
            },
            {
                "capture": 'convert',
                "pill": 'تاریخ کنورٹر',
                "lines": [[('تاریخ دونوں طرف بدلیں', False)]],
                "sub": 'عیسوی سے ہجری اور واپس',
            },
            {
                "capture": 'convert_events',
                "pill": 'تاریخ کیلکولیٹر',
                "lines": [[('دو تاریخوں کے درمیان دن', False)]],
                "sub": 'اسلامی مواقع بھی',
            },
            {
                "capture": 'person',
                "pill": 'سالگرہ ریکارڈ',
                "lines": [[('ایک سالگرہ، دو تقویم', False)]],
                "sub": 'ہجری اور عیسوی عمر ایک ساتھ',
            },
            {
                "capture": 'settings',
                "pill": 'ہجری کیلنڈر',
                "lines": [[('ہجری تاریخ ایڈجسٹ کریں', False)]],
                "sub": 'اپنے ملک کے مطابق',
            },
        ],
    },
}


def as_frames():
    """The frame copy per locale, for a caller that wants only the words."""
    return CONFIG["frames"]
