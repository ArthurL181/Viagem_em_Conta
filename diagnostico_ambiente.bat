@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "LOG=%~dp0diagnostico.txt"
echo Rodando diagnostico... pode levar alguns minutos.
(
echo ===== DATA =====
date /t
time /t
echo ===== WHERE =====
where flutter
where dart
where java
where git
where adb
echo ===== PASTAS COMUNS DO FLUTTER =====
dir /b C:\src 2>nul
dir /b C:\flutter 2>nul
dir /b "%USERPROFILE%\flutter" 2>nul
dir /b "%USERPROFILE%\dev" 2>nul
echo ===== VARIAVEIS =====
echo JAVA_HOME=%JAVA_HOME%
echo ANDROID_HOME=%ANDROID_HOME%
echo ANDROID_SDK_ROOT=%ANDROID_SDK_ROOT%
echo ===== ANDROID STUDIO / SDK =====
dir /b "C:\Program Files\Android" 2>nul
dir /b "%LOCALAPPDATA%\Android\Sdk" 2>nul
echo ===== JAVA =====
java -version 2>&1
echo ===== GIT =====
git --version
echo ===== FLUTTER VERSION =====
call flutter --version
echo ===== DART VERSION =====
call dart --version
echo ===== FLUTTER DOCTOR =====
call flutter doctor -v
echo ===== FLUTTER DEVICES =====
call flutter devices
echo ===== FLUTTER EMULATORS =====
call flutter emulators
echo ===== ADB DEVICES =====
adb devices
echo ===== FIM =====
) > "%LOG%" 2>&1
echo.
echo Pronto. Resultado salvo em diagnostico.txt - pode fechar esta janela.
pause
