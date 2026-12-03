@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul
cd /d "%~dp0"
set "LOG=%~dp0instalacao.txt"
set "AS_URL=https://edgedl.me.gvt1.com/android/studio/install/2026.2.2.11/android-studio-rabbit2-patch3-windows.exe"
set "AS_EXE=C:\src\android-studio-instalador.exe"
set "FL_ZIP=C:\src\flutter_sdk.zip"
echo ===== INSTALACAO v3 %date% %time% ===== > "%LOG%"
if not exist "C:\src" mkdir "C:\src"

rem ---------------------------------------------------------------
echo.
echo [1/5] Android Studio
if exist "C:\Program Files\Android\Android Studio\bin\studio64.exe" (
  echo Android Studio ja instalado >> "%LOG%"
  echo Android Studio ja instalado, pulando.
  goto :flutter
)
call :baixar "%AS_URL%" "%AS_EXE%"
if errorlevel 1 goto :falhou
echo Abrindo o instalador do Android Studio - avance com Next ate o fim.
start /wait "" "%AS_EXE%"
echo instalador android studio exit=!errorlevel! >> "%LOG%"

rem ---------------------------------------------------------------
:flutter
echo.
echo [2/5] Flutter stable
if exist "C:\src\flutter\bin\flutter.bat" (
  echo Flutter ja existia >> "%LOG%"
  echo Flutter ja instalado, pulando.
  goto :path
)
if exist "C:\src\flutter" (
  echo ATENCAO: C:\src\flutter incompleto >> "%LOG%"
  echo ATENCAO: a pasta C:\src\flutter existe mas esta incompleta. Apague-a e rode de novo.
  goto :falhou
)
set "URL="
for /f "usebackq delims=" %%U in (`powershell -NoProfile -Command "$j=Invoke-RestMethod 'https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json'; $h=$j.current_release.stable; $r=@($j.releases.Where({$_.hash -eq $h}))[0]; $j.base_url + '/' + $r.archive"`) do set "URL=%%U"
if "!URL!"=="" set "URL=https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.50.1-stable.zip"
echo URL flutter=!URL! >> "%LOG%"
call :baixar "!URL!" "%FL_ZIP%"
if errorlevel 1 goto :falhou
echo Extraindo para C:\src\flutter - pode levar alguns minutos...
tar -xf "%FL_ZIP%" -C "C:\src"
echo extracao exit=!errorlevel! >> "%LOG%"
if not exist "C:\src\flutter\bin\flutter.bat" (
  echo Extracao falhou >> "%LOG%"
  echo A extracao falhou - o zip pode estar corrompido. Apague C:\src\flutter_sdk.zip e rode de novo.
  goto :falhou
)
del "%FL_ZIP%"

rem ---------------------------------------------------------------
:path
echo.
echo [3/5] PATH do usuario
powershell -NoProfile -Command "$p=[Environment]::GetEnvironmentVariable('Path','User'); if(-not $p){$p=''}; if($p -notlike '*C:\src\flutter\bin*'){ [Environment]::SetEnvironmentVariable('Path', ($p.TrimEnd(';') + ';C:\src\flutter\bin').TrimStart(';'), 'User'); 'PATH atualizado' } else { 'PATH ja continha o Flutter' }" >> "%LOG%" 2>&1
set "PATH=C:\src\flutter\bin;%PATH%"

echo.
echo [4/5] flutter --version - primeira execucao baixa o Dart...
echo ===== FLUTTER VERSION ===== >> "%LOG%"
call flutter --version >> "%LOG%" 2>&1

echo.
echo [5/5] flutter doctor -v
echo ===== FLUTTER DOCTOR ===== >> "%LOG%"
call flutter doctor -v >> "%LOG%" 2>&1
echo ===== FIM OK ===== >> "%LOG%"
echo.
echo Pronto. Resultado salvo em instalacao.txt - pode fechar esta janela.
pause
exit /b 0

rem ---------------------------------------------------------------
rem Baixa com retomada: se a conexao cair, continua de onde parou.
rem --ssl-no-revoke: so desliga a consulta de revogacao, que a sua rede bloqueia.
rem O certificado do site continua sendo verificado.
:baixar
set "TENT=0"
:baixar_loop
set /a TENT+=1
echo Download %~nx2 - tentativa !TENT! de 30
curl.exe -L --fail --ssl-no-revoke -C - --retry 5 --retry-delay 3 --connect-timeout 30 --speed-limit 1024 --speed-time 60 -o "%~2" "%~1"
set "RC=!errorlevel!"
if "!RC!"=="0" (
  echo download %~nx2 OK >> "%LOG%"
  exit /b 0
)
echo download %~nx2 tentativa !TENT! falhou codigo !RC! >> "%LOG%"
if !TENT! GEQ 30 exit /b 1
timeout /t 5 >nul
goto :baixar_loop

:falhou
echo ===== FIM COM FALHA ===== >> "%LOG%"
echo.
echo Algo falhou - veja instalacao.txt e me avise.
pause
exit /b 1
