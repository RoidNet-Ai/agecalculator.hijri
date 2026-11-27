#!/usr/bin/env bash
# Writes android/app/google-services.json from the Firebase project using the
# FIREBASE_SA_JSON secret. The file is gitignored and never committed.
set -euo pipefail
: "${SA_JSON:?SA_JSON not set}"
PROJECT="${FIREBASE_PROJECT:-roidnet-ai}"
PKG="${ANDROID_PACKAGE:-com.roidnet.agecalculator.hijri}"
KEY="$(mktemp)"; umask 077
printf '%s' "$SA_JSON" > "$KEY"
if ! jq -e . "$KEY" >/dev/null 2>&1; then printf '%s' "$SA_JSON" | base64 -d > "$KEY"; fi
gcloud auth activate-service-account --key-file="$KEY" >/dev/null 2>&1
TOKEN=$(gcloud auth print-access-token --scopes=https://www.googleapis.com/auth/cloud-platform,https://www.googleapis.com/auth/firebase 2>/dev/null || gcloud auth print-access-token)
echo "::add-mask::$TOKEN"
API=https://firebase.googleapis.com/v1beta1
APP=$(curl -sf -H "Authorization: Bearer $TOKEN" "$API/projects/$PROJECT/androidApps" | jq -r --arg p "$PKG" '[.apps[]? | select(.packageName==$p) | .appId][0] // empty')
[ -n "$APP" ] || { echo "Android app $PKG is not registered in $PROJECT"; exit 1; }
curl -sf -H "Authorization: Bearer $TOKEN" "$API/projects/$PROJECT/androidApps/$APP/config" | jq -r '.configFileContents' | base64 -d > android/app/google-services.json
rm -f "$KEY"
echo "google-services.json written for $PKG (not committed)"
