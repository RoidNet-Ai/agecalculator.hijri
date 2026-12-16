# Competitor study — Age Calculator: Hijri & Date (2026-12-17)

Direct rivals checked on Google Play (ratings/reviews, Dec 2026):
- التقويم الهجري والميلادي (com.saudicalendars.calendar_app) — 4.7, ~47.9K reviews.
- Hijri Calendar - Taqweemee (ws.xsoh.taqwemee) — 4.68, ~39K reviews, 1M+ installs.
- Hijri Islamic Calendar (com.shradhika.islamic.calendar.vs) — 4.18, ~3.4K reviews, 1M+ installs.
- Um al-Qura Calendar (com.abuhadi.umalquracal) — 3.0, 429 reviews.

## Repeated negative-review gaps -> how this app beats each
1. "Wrong Hijri date / wrong conversion / converter got worse after update"
   (saudicalendars, Taqweemee, shradhika reviews).
   Ours: official Umm al-Qura tables inside 1356-1500 AH with the two
   known package errors corrected (1427, 1446 Jumada lengths), tabular
   calendar outside, one shared conversion everywhere, a moon-sighting
   day adjustment for local differences, and tests pinning official
   dates + a round-trip sweep (test/hijri_accuracy_sweep_test.dart,
   test/umm_qura_override_test.dart, test/hijri_unification_test.dart).
2. "Too many ads / most of the screen covered / excessive ads"
   (saudicalendars, shradhika reviews).
   Ours: banner collapses when unfilled and sits above a slim 64dp bar,
   interstitial only at natural breaks with a 3-minute cap and never in
   the first minute, app-open only after a real absence, and a visible
   rewarded option: watch one video, no ads for 24 hours. Pro removes
   everything forever.
3. "Paid to remove ads, asked to pay again" (Taqweemee 1-star).
   Ours: entitlement checked from RevenueCat customer info on every
   start + restore button on the paywall and in settings; one-time
   purchase, no subscription, no account.
4. "Freezes moving between months / must reopen" (saudicalendars).
   Ours: fully offline, no network on the core path, release-build
   emulator smoke test in CI before any APK is sent.
5. "Missing occasions/events list" (Taqweemee feature requests).
   Ours: Islamic events card in Convert, famous birthdays, saved
   people with next-birthday countdowns (Gregorian + Hijri), reminders,
   home-screen widget, shareable age card, quiz — in 6 languages
   (en/ar/tr/ur/id/fr), Latin digits everywhere.

## Pricing
Rivals are free with ads; remove-ads is a small one-time purchase.
Ours: one-time pro_lifetime (store-priced, $2.99 class) plus a real
cheaper pro_lifetime_discount shown when the first paywall is closed.
Best value: more features (people, reminders, widget, quiz, 6
languages) at the same one-time class price, no subscription.
