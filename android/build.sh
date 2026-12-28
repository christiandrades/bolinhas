#!/usr/bin/env bash
# Gera o APK do Bolinhas sem Android Studio nem Android SDK.
# Precisa só de Java 17+, Python 3, curl e unzip. Uso: ./build.sh
set -euo pipefail
cd "$(dirname "$0")"

TOOLS=.ferramentas
OUT=build
KEYSTORE=${KEYSTORE:-chave/bolhinhas.p12}
KEYPASS=${KEYPASS:?defina KEYPASS com a senha da chave, ex.: KEYPASS=suasenha ./build.sh}
ALIAS=bolhinhas
MAVEN=https://repo1.maven.org/maven2

baixar() { # url destino
  [ -f "$2" ] && return
  echo "baixando $(basename "$2")"
  curl -sSfL --retry 5 --retry-delay 10 -o "$2.tmp" "$1" && mv "$2.tmp" "$2"
}

mkdir -p "$TOOLS"
baixar "$MAVEN/org/apktool/apktool-lib/3.0.3/apktool-lib-3.0.3.jar" "$TOOLS/apktool-lib.jar"
baixar "$MAVEN/com/jakewharton/android/repackaged/dalvik-dx/16.0.1/dalvik-dx-16.0.1.jar" "$TOOLS/dx.jar"
baixar "$MAVEN/com/android/tools/build/apksig/2.3.0/apksig-2.3.0.jar" "$TOOLS/apksig.jar"
baixar "$MAVEN/com/google/android/android/4.1.1.4/android-4.1.1.4.jar" "$TOOLS/android.jar"

case "$(uname -s)" in
  Darwin) AAPT_SRC=prebuilt/macosx/aapt2 ;;
  *)      AAPT_SRC=prebuilt/linux/aapt2 ;;
esac
if [ ! -x "$TOOLS/aapt2" ]; then
  unzip -o -q -j "$TOOLS/apktool-lib.jar" "$AAPT_SRC" -d "$TOOLS"
  unzip -o -q -j "$TOOLS/apktool-lib.jar" prebuilt/android-framework.jar -d "$TOOLS"
  chmod +x "$TOOLS/aapt2"
fi
AAPT2="$TOOLS/aapt2"

rm -rf "$OUT" && mkdir -p "$OUT/classes" assets

echo "1/6 copiando o jogo"
python3 tools/preparar_html.py ../index.html assets/index.html

echo "2/6 compilando recursos"
"$AAPT2" compile --dir res -o "$OUT/res.zip"
"$AAPT2" link -I "$TOOLS/android-framework.jar" --manifest AndroidManifest.xml \
  -A assets -o "$OUT/base.apk" "$OUT/res.zip"

echo "3/6 compilando Java"
javac -nowarn -Xlint:-options --release 8 -cp "$TOOLS/android.jar" \
  -d "$OUT/classes" $(find java -name '*.java')

echo "4/6 gerando classes.dex"
java -cp "$TOOLS/dx.jar" com.android.dx.command.Main --dex --min-sdk-version=24 \
  --output="$OUT/classes.dex" "$OUT/classes"

echo "5/6 montando e alinhando"
python3 tools/zipalign.py "$OUT/base.apk" "$OUT/unsigned.apk" "$OUT/classes.dex"

echo "6/6 assinando"
if [ ! -f "$KEYSTORE" ]; then
  mkdir -p "$(dirname "$KEYSTORE")"
  keytool -genkeypair -keystore "$KEYSTORE" -storetype PKCS12 -storepass "$KEYPASS" \
    -keypass "$KEYPASS" -alias "$ALIAS" -keyalg RSA -keysize 2048 -validity 10000 \
    -dname "CN=Bolinhas" >/dev/null
fi
mkdir -p "$OUT/signer"
javac -nowarn -cp "$TOOLS/apksig.jar" -d "$OUT/signer" tools/SignApk.java
java --add-exports java.base/sun.security.x509=ALL-UNNAMED --add-exports java.base/sun.security.pkcs=ALL-UNNAMED --add-exports java.base/sun.security.util=ALL-UNNAMED \
  -cp "$TOOLS/apksig.jar:$OUT/signer" SignApk "$KEYSTORE" "$KEYPASS" "$ALIAS" \
  "$OUT/unsigned.apk" "$OUT/Bolinhas.apk"
python3 tools/zipalign.py check "$OUT/Bolinhas.apk"

echo "pronto: $OUT/Bolinhas.apk"
