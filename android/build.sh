#!/usr/bin/env bash
# Build the Space Shooter APK entirely on-device (no Android Studio, no SDK).
# Requires: aapt2, d8, zipalign, apksigner, keytool, zip  (all Termux packages)
set -euo pipefail

cd "$(dirname "$0")"

ROOT=".."
BUILD="build"
JAR="libs/android.jar"
VERSION_NAME="2.1.0"
OUT="SpaceShooter-${VERSION_NAME}.apk"

KEYSTORE="${KEYSTORE:-$HOME/keys/space-shooter.jks}"
KEY_ALIAS="${KEY_ALIAS:-spaceshooter}"
KS_PASS_FILE="${KS_PASS_FILE:-$HOME/keys/space-shooter-password.txt}"

for tool in aapt2 d8 zipalign apksigner keytool javac zip python3; do
  command -v "$tool" >/dev/null || { echo "missing tool: $tool" >&2; exit 1; }
done

[ -f "$JAR" ] || { echo "missing $JAR (Android platform jar)" >&2; exit 1; }

echo "==> icon set"
python3 make-icon.py >/dev/null

echo "==> bundling game"
mkdir -p assets
cp "$ROOT/index.html" assets/index.html

echo "==> signing key"
mkdir -p "$(dirname "$KEYSTORE")"
if [ ! -f "$KEYSTORE" ]; then
  if [ -f "$KS_PASS_FILE" ]; then
    KS_PASS="$(cat "$KS_PASS_FILE")"
  else
    KS_PASS="$(python3 -c 'import secrets; print(secrets.token_urlsafe(24))')"
    printf '%s' "$KS_PASS" > "$KS_PASS_FILE"
    chmod 600 "$KS_PASS_FILE"
  fi
  keytool -genkeypair -keystore "$KEYSTORE" -alias "$KEY_ALIAS" \
    -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=sp3, O=sp3, C=US" \
    -storepass "$KS_PASS" -keypass "$KS_PASS" >/dev/null 2>&1
  echo "    created $KEYSTORE (password in $KS_PASS_FILE)"
fi
KS_PASS="${KS_PASS:-$(cat "$KS_PASS_FILE" 2>/dev/null || true)}"

echo "==> resources"
rm -rf "$BUILD"
mkdir -p "$BUILD/gen" "$BUILD/classes" "$BUILD/dex"
aapt2 compile --dir res -o "$BUILD/res.zip"
aapt2 link -o "$BUILD/base.apk" -I "$JAR" \
  --manifest AndroidManifest.xml \
  "$BUILD/res.zip" -A assets \
  --java "$BUILD/gen" \
  --min-sdk-version 21 --target-sdk-version 34 \
  --version-code 2100 --version-name "$VERSION_NAME"

echo "==> code"
javac -source 8 -target 8 -classpath "$JAR" -d "$BUILD/classes" \
  src/com/sp3/spaceshooter/MainActivity.java \
  "$BUILD/gen/com/sp3/spaceshooter/R.java" 2>&1 | grep -v "bootstrap class path" || true
d8 --lib "$JAR" --min-api 21 --output "$BUILD/dex" \
  "$BUILD"/classes/com/sp3/spaceshooter/*.class
(cd "$BUILD/dex" && zip -q ../base.apk classes.dex)

echo "==> align + sign"
zipalign -f -p 4 "$BUILD/base.apk" "$BUILD/aligned.apk"
apksigner sign --ks "$KEYSTORE" --ks-key-alias "$KEY_ALIAS" \
  --ks-pass "pass:$KS_PASS" --key-pass "pass:$KS_PASS" \
  --out "$BUILD/$OUT" "$BUILD/aligned.apk"
apksigner verify --verbose "$BUILD/$OUT" | head -5

cp "$BUILD/$OUT" "$BUILD/space-shooter-latest.apk"
echo
echo "APK: $PWD/$BUILD/$OUT ($(du -h "$BUILD/$OUT" | cut -f1))"
