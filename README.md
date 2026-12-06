# Age Calculator: Hijri & Date (حاسبة العمر - هجري وميلادي)

Offline age calculator for Android with the Gregorian and Hijri (Umm al-Qura)
calendars side by side, in Arabic (RTL) and English.

- **Package:** `com.roidnet.agecalculator.hijri`
- **Store title (EN):** Age Calculator: Hijri & Date
- **Store title (AR):** حاسبة العمر - هجري وميلادي

## Features

- Exact age in years, months and days in both calendars
- Enter the date of birth in either calendar; age on any date, not only today
- Next Gregorian and Hijri birthdays with countdown and progress
- Time lived: months, weeks, days, hours, minutes
- Birth weekday, Hijri date, zodiac sign, 10,000th day
- Saved birthdays sorted by who is next, with share
- Gregorian/Hijri date converter
- Practice quiz: 38 questions with explanations and sources
- Hijri date adjustment (-2..+2 days) for moon-sighting differences
- Works fully offline, no account, data stays on the phone

## Hijri accuracy

Dates between 1356 and 1500 AH (1937-2077 CE) use the Umm al-Qura table from
the `hijri` package. Outside that range a tabular civil calendar is used,
within about a day of the observed calendar.

## Structure

- `lib/core/calendar`: pure Dart date logic (`AgeReport`, `HijriCal`), unit tested
- `lib/core/l10n`: EN/AR strings with Arabic plural forms
- `lib/core/config`: `AppConfig`, `AdConfig` and `IAPConfig` (ads and payments are placeholders, nothing wired)
- `lib/features`: calculator, people, convert, quiz, settings, splash

## CI

- `ci.yml`: analyze, test and a debug-signed release APK on every push to `main`
- `android_release.yml`: manual signed release (needs the KEYSTORE_* secrets; Telegram delivery needs the TELEGRAM_* secrets)
- Store screenshots: `GENERATE_SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens`

Versioning: `pubspec.yaml` 1.0.0+1 is a placeholder; `android_release.yml` sets version name/code from its manual workflow inputs at build time (internal builds have used vc3-vc6).
