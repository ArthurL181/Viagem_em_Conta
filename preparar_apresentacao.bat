@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0"
set "PATH=C:\src\flutter\bin;%PATH%"
set "SDK=%LOCALAPPDATA%\Android\sdk"
set "ADB=%SDK%\platform-tools\adb.exe"
set "PKG=br.com.viagememconta.viagem_em_conta"
set "LOG=%~dp0apresentacao.txt"
echo ===== PREPARAR APRESENTACAO %date% %time% ===== > "%LOG%"

echo.
echo [1/5] Verificando a aceleracao de hardware do emulador...
echo ===== ACCEL CHECK ===== >> "%LOG%"
"%SDK%\emulator\emulator.exe" -accel-check >> "%LOG%" 2>&1

echo.
echo [2/5] Conferindo se o emulador esta ligado...
"%ADB%" get-state >nul 2>&1
if errorlevel 1 (
  echo Abrindo o emulador Pixel_8...
  call flutter emulators --launch Pixel_8 >> "%LOG%" 2>&1
  "%ADB%" wait-for-device
)
set "TENT=0"
:boot
set "BOOT="
for /f "delims=" %%B in ('%ADB% shell getprop sys.boot_completed 2^>nul') do set "BOOT=%%B"
if "!BOOT!"=="1" goto :ligado
set /a TENT+=1
if !TENT! GEQ 90 (
  echo Emulador nao iniciou >> "%LOG%"
  echo O emulador nao terminou de iniciar. Abra-o pelo Android Studio e rode de novo.
  pause
  exit /b 1
)
timeout /t 5 >nul
goto :boot
:ligado
echo emulador ligado >> "%LOG%"

echo.
echo [3/5] Gerando o APK em modo RELEASE - leva alguns minutos, so desta vez...
echo ===== BUILD RELEASE ===== >> "%LOG%"
call flutter build apk --release >> "%LOG%" 2>&1
if errorlevel 1 (
  echo build release FALHOU >> "%LOG%"
  echo A compilacao falhou - me avise, vou ler o apresentacao.txt.
  pause
  exit /b 1
)

echo.
echo [4/5] Instalando no emulador...
echo ===== INSTALL ===== >> "%LOG%"
"%ADB%" install -r "build\app\outputs\flutter-apk\app-release.apk" >> "%LOG%" 2>&1
echo install exit=!errorlevel! >> "%LOG%"

echo.
echo [5/5] Abrindo o app...
"%ADB%" shell monkey -p %PKG% -c android.intent.category.LAUNCHER 1 >> "%LOG%" 2>&1
echo ===== FIM ===== >> "%LOG%"

echo.
echo Pronto. O app Viagem em Conta esta instalado no emulador.
echo Na apresentacao, basta tocar no icone dele - nao precisa rodar nada.
pause
