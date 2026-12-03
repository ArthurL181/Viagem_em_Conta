@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0"
set "PATH=C:\src\flutter\bin;%PATH%"
set "ADB=%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe"
set "LOG=%~dp0execucao.txt"
echo ===== EXECUCAO %date% %time% ===== > "%LOG%"

if not exist "%LOCALAPPDATA%\Android\sdk\ndk\28.2.13676358\source.properties" (
  echo NDK 28.2.13676358 nao instalado >> "%LOG%"
  echo.
  echo FALTA O NDK 28.2.13676358 - instale pelo Android Studio:
  echo SDK Manager - aba SDK Tools - marque Show Package Details
  echo NDK Side by side - marque 28.2.13676358 - Apply
  pause
  exit /b 1
)
echo NDK ok >> "%LOG%"
echo.
echo [1/4] Abrindo o emulador Pixel_8...
call flutter emulators --launch Pixel_8 >> "%LOG%" 2>&1

echo.
echo [2/4] Esperando o Android terminar de iniciar...
"%ADB%" wait-for-device
set "TENT=0"
:boot
set "BOOT="
for /f "delims=" %%B in ('%ADB% shell getprop sys.boot_completed 2^>nul') do set "BOOT=%%B"
if "!BOOT!"=="1" goto :pronto
set /a TENT+=1
if !TENT! GEQ 60 (
  echo Emulador nao terminou de iniciar em 5 minutos >> "%LOG%"
  echo O emulador nao terminou de iniciar. Abra-o pelo Android Studio e rode este script de novo.
  pause
  exit /b 1
)
timeout /t 5 >nul
goto :boot
:pronto
echo emulador iniciado >> "%LOG%"
call flutter devices >> "%LOG%" 2>&1

echo.
echo [3/4] Compilando o APK de debug - a primeira vez baixa o Gradle e demora bastante...
echo ===== BUILD APK DEBUG ===== >> "%LOG%"
call flutter build apk --debug >> "%LOG%" 2>&1
set "RC=!errorlevel!"
echo build exit=!RC! >> "%LOG%"
if not "!RC!"=="0" (
  echo.
  echo A compilacao falhou - me avise, vou ler o execucao.txt.
  pause
  exit /b 1
)

echo.
echo [4/4] Rodando o app no emulador, renderizador Skia. Deixe esta janela aberta.
echo Teclas: r = recarregar, R = reiniciar, q = sair
echo ===== FLUTTER RUN ===== >> "%LOG%"
call flutter run -d emulator --no-enable-impeller
echo run exit=!errorlevel! >> "%LOG%"
pause
