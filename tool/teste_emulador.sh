#!/usr/bin/env bash
set -x
PKG=br.com.imperiodigital.comandarapida
adb install -r build/app/outputs/flutter-apk/app-offline-release.apk || exit 11
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER $PKG | tee launcher.txt
grep -q "$PKG" launcher.txt || exit 12
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 15
adb shell pidof $PKG | tee pid.txt
test -s pid.txt || exit 13
adb shell dumpsys activity activities > activities.txt
grep -m2 -E "topResumedActivity|mResumedActivity" activities.txt | tee resumed.txt
grep -q "$PKG" resumed.txt || exit 14
# Espera a tela inicial carregar de verdade (dump vazio = ainda abrindo).
for i in $(seq 1 12); do
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml ui-inicial.xml >/dev/null 2>&1
  grep -oE '(text|content-desc)="[^"]*"' ui-inicial.xml | sort -u > textos-inicial.txt
  grep -q "Comanda Eletrônica Grátis" textos-inicial.txt && break
  sleep 5
done
cat textos-inicial.txt
adb exec-out screencap -p > tela-inicial-claro.png
# Tradução pt-BR: a tela inicial não pode mostrar os textos antigos em inglês.
if grep -qiE 'Welcome to Open POS|How do you want to start|Set up my shop|Try a sample shop' textos-inicial.txt; then
  echo "TELA INICIAL AINDA EM INGLES" | tee traducao.txt
  exit 17
fi
echo "sem textos em ingles na tela inicial" | tee traducao.txt
# Nome novo (palavra buscada) tem que aparecer na tela inicial.
grep -q "Comanda Eletrônica Grátis" textos-inicial.txt || { echo "NOME NOVO NAO APARECEU NA TELA INICIAL"; exit 18; }
adb logcat -d > logcat.txt
grep -iE "FATAL EXCEPTION" logcat.txt > crash.txt || true
test ! -s crash.txt || exit 15
adb shell cmd uimode night yes
sleep 3
adb shell am force-stop $PKG
adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1
sleep 12
adb shell pidof $PKG || exit 16
adb exec-out screencap -p > tela-inicial-escuro.png
adb shell uiautomator dump /sdcard/ui.xml
adb pull /sdcard/ui.xml ui-escuro.xml
adb shell cmd uimode night no
echo "TESTE-EMULADOR-OK" | tee resultado.txt
