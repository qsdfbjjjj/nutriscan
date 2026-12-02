@echo off
chcp 65001 >nul
rem Неделя 14: подписанная release-сборка с обфускацией.
rem Нужен android\key.properties (см. docs\SETUP_RU.md).
set PATH=%PATH%;C:\src\flutter\bin
call flutter build appbundle --release --obfuscate --split-debug-info=build\symbols
call flutter build apk --release --obfuscate --split-debug-info=build\symbols
echo.
echo AAB: build\app\outputs\bundle\release\app-release.aab
echo APK: build\app\outputs\flutter-apk\app-release.apk
pause
