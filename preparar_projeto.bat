@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
set "PATH=C:\src\flutter\bin;%PATH%"
set "LOG=%~dp0preparacao.txt"
echo ===== PREPARACAO %date% %time% ===== > "%LOG%"

echo.
echo [1/5] Licencas do Android - digite y e Enter em todas as perguntas
call flutter doctor --android-licenses
echo licencas exit=%errorlevel% >> "%LOG%"

echo.
echo [2/5] Gerando as pastas android e ios - nao apaga o lib\
echo ===== FLUTTER CREATE ===== >> "%LOG%"
call flutter create --project-name viagem_em_conta --org br.com.viagememconta --platforms android,ios . >> "%LOG%" 2>&1

echo.
echo [3/5] flutter pub get
echo ===== PUB GET ===== >> "%LOG%"
call flutter pub get >> "%LOG%" 2>&1

echo.
echo [4/5] flutter analyze
echo ===== ANALYZE ===== >> "%LOG%"
call flutter analyze >> "%LOG%" 2>&1

echo.
echo [5/5] Doctor, emuladores e dispositivos
echo ===== DOCTOR ===== >> "%LOG%"
call flutter doctor -v >> "%LOG%" 2>&1
echo ===== EMULATORS ===== >> "%LOG%"
call flutter emulators >> "%LOG%" 2>&1
echo ===== DEVICES ===== >> "%LOG%"
call flutter devices >> "%LOG%" 2>&1
echo ===== FIM ===== >> "%LOG%"

echo.
echo Pronto. Resultado salvo em preparacao.txt - pode fechar esta janela.
pause
