class Q {
  const Q(this.id, this.cat, this.q, this.choices, this.answer, this.expl, this.src);
  final String id;
  final String cat;
  final String q;
  final List<String> choices;
  final int answer;
  final String expl;
  final String src;
}

const _app = 'App rules (lib/core/calendar) and the in-app content';

final questions = <Q>[
  Q('h01','hijri','The Hijri calendar here is:',['a lunar guess','the old Persian calendar','the Umm al-Qura calendar','a solar calendar'],2,'The app uses the official Umm al-Qura table.',_app),
  Q('h02','hijri','The Umm al-Qura table here covers:',['1900 to 2100 AH','1 to 100 AH','2000 to 3000 AH','1356 to 1500 AH'],3,'Inside 1356-1500 AH the official table applies.',_app),
  Q('h03','hijri','The Hijri year is based on:',['the sun','the seasons','the moon','the tides'],2,'Hijri months follow the lunar cycle.',_app),
  Q('h04','hijri','A Hijri year has about:',['365 days','354 days','400 days','300 days'],1,'Twelve lunar months give about 354 days.',_app),
  Q('h05','hijri','A Hijri month has:',['28 or 29 days','29 or 30 days','30 or 31 days','always 30 days'],1,'Lunar months run 29 or 30 days.',_app),
  Q('h06','hijri','An adjustment shifts the Hijri date by:',['whole months','whole days','whole years','whole weeks'],1,'Moon-sighting differences move the date by whole days.',_app),
  Q('h07','hijri','Hijri total months are:',['years + months','years x 12 + months','years x 10 + months','months only'],1,'Total months = years x 12 plus months.',_app),
  Q('h08','hijri','The Hijri and Gregorian dates here show:',['side by side','Hijri only','Gregorian only','neither'],0,'Both calendars show side by side.',_app),
  Q('h09','hijri','The first Hijri month is:',['Ramadan','Shawwal','Muharram','Dhu al-Hijja'],2,'The Hijri year starts with Muharram.',_app),
  Q('h10','hijri','The Hijri calendar counts from:',['the Hijra','the solstice','a coronation','an eclipse'],0,'Hijri years count from the Hijra.',_app),
  Q('a01','age','Age in years counts:',['the started years count','months only','completed years only','weeks only'],2,'Age counts the completed years first.',_app),
  Q('a02','age','After the years, the app counts:',['months and days','hours and minutes','weeks only','seconds'],0,'The remainder splits into months and days.',_app),
  Q('a03','age','A birthday countdown counts:',['all the days since your birth','whole years','lunar months','days to the next birthday'],3,'The countdown runs to the next birthday.',_app),
  Q('a04','age','Total months of age are:',['years + months','years x 12 + months','months plus the days','days / 7'],1,'Total months = years x 12 plus months.',_app),
  Q('a05','age','A person born in February 2000 turns 26 in:',['2025','2027','2026','2024'],2,'2000 + 26 = 2026.',_app),
  Q('a06','age','The people tab stores:',['your phone contacts','photos','messages','saved birthdays'],3,'Save birthdays to track ages for each person.',_app),
  Q('a07','age','The convert tab turns:',['Gregorian into Hijri dates','whole years into weeks only','days into hours','months into seconds'],0,'Convert any date between the two calendars.',_app),
  Q('a08','age','Age at a past date uses:',['the current day only','any chosen date','next year only','midnight only'],1,'Pick a date to see the age then.',_app),
  Q('a09','age','Exact age needs:',['the birth date','the birth hospital','the birth weight','the birth time zone'],0,'The birth date alone gives the exact age.',_app),
  Q('a10','age','A one-year-old is in their:',['first year','second year','third year','tenth month'],1,'After one completed year, the second year begins.',_app),
  Q('x01','concepts','Your saved birthdays stay:',['in the cloud','with contacts','on a server','on the device'],3,'Works offline, no account; data stays on the device.',_app),
  Q('x02','concepts','This app gives:',['horoscopes','official legal documents','exact calendar ages','star charts'],2,'Exact ages in both calendars from the birth date.',_app),
  Q('x03','concepts','The app languages include:',['only English','only Arabic','English, Arabic, Turkish, Urdu, Indonesian and French','only French'],2,'Six languages, with full right-to-left layout for Arabic and Urdu.',_app),
  Q('x04','concepts','The backup tab lets you:',['post online','sync contacts','print family photo albums','keep a copy of your data'],3,'Back up the saved data and restore it later.',_app),
  Q('x05','concepts','Famous birthdays in the app are:',['your contacts','public and religious holidays','built-in reference dates','prayer times'],2,'A built-in list of famous birthdays for reference.',_app),
  Q('x06','concepts','This app needs:',['an internet link','a phone sync','a subscription','no account'],3,'No account, no sign-up; works offline.',_app),
  Q('x07','concepts','Notifications can remind you of:',['the daily prayer times','upcoming birthdays','appointments','sales'],1,'Birthday reminders come from the saved people.',_app),
  Q('x08','concepts','A sensible use of this app is:',['checking a Hijri birthday','filing documents','reading horoscopes','planning weekly family meals'],0,'Check ages and birthdays in either calendar.',_app),
  Q('x09','concepts','The share option sends:',['the age summary','your full contact list','your location','the whole app'],0,'Share the age summary with someone.',_app),
  Q('x10','concepts','Results here are:',['rough estimates only','rounded to weeks','random','exact by calendar'],3,'Calendar arithmetic gives exact dates.',_app),
  Q('h11','hijri','In this app, December 1, 2026 converts to the Hijri date:',['1448-06-12','1447-06-21','1448-12-21','1448-06-21'],3,'The Umm al-Qura table gives 1448-06-21 for 2026-12-01.',_app),
  Q('h12','hijri','In this app, 1 Muharram 1448 falls on:',['June 26, 2025','January 1, 2026','December 1, 2026','June 16, 2026'],3,'The table maps 1448-01-01 to 2026-06-16.',_app),
  Q('h13','hijri','In this app, the month of Ramadan 1447 has:',['28 days','29 days','31 days','30 days'],3,'The table gives Ramadan 1447 a length of 30 days.',_app),
  Q('h14','hijri','In this app, the Hijri year 1447 totals:',['355 days','353 days','354 days','356 days'],0,'Summing the twelve months of 1447 in the table gives 355 days.',_app),
  Q('h15','hijri','In this app, Muharram 1448 has:',['29 days','28 days','30 days','31 days'],0,'The table gives Muharram 1448 a length of 29 days.',_app),
  Q('a11','age','In this app, someone born on January 1, 2000 was born in the Hijri month of:',['Ramadan 1420','Muharram 1420','Shawwal 1420','Ramadan 1421'],0,'The table converts 2000-01-01 to 1420-09-24, in Ramadan 1420.',_app),
  Q('h16','hijri','The year pickers in this app offer Hijri years from:',['1356 to 1500','1300 to 1500','1000 to 2000','1400 to 1450'],1,'The pickers allow 1300 to 1500 AH; the official table itself covers 1356-1500.',_app),
  Q('h17','hijri','Outside the Umm al-Qura table range, this app converts dates using:',['no conversion at all','GPS moon sighting','a tabular civil calendar','the Julian calendar'],2,'Outside 1356-1500 AH a tabular civil calendar approximates the date.',_app),
];
