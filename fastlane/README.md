Store metadata (fastlane layout), metadata-only upload.
- metadata/android/<locale>/: supply (title, short_description, full_description, changelogs/<versionCode>.txt, images). Changelog file name = versionCode 3 (v1.0.2 plan); rename to match the release.
- metadata/<locale>/: deliver (name, subtitle, description, keywords, release_notes, promotional_text). Apple keywords are comma separated, 100 chars max.
- screenshots/<locale>/: iPhone 6.9in-class 1290x2796 frames; header.png (3840x1646) and search.png (1920x1280) are the Apple creative-asset images, uploaded in App Store Connect (deliver does not handle them).
Languages (all supported by the app UI): en-US, ar (ar-SA on Apple), tr, ur, id, fr-FR. Apple and Play both support all six.

iOS metadata: `fastlane/metadata/ios/<locale>/` is the canonical iOS source; top-level `fastlane/metadata/<locale>/` dirs are synced copies of it.
