@echo off
chcp 65001 >nul
cd /d "%~dp0"
set "ADB=%LOCALAPPDATA%\Android\sdk\platform-tools\adb.exe"
echo Coletando informacoes do emulador...
"%ADB%" devices > "%~dp0log_emulador.txt" 2>&1
echo ===== APP EM PRIMEIRO PLANO ===== >> "%~dp0log_emulador.txt"
"%ADB%" shell dumpsys activity activities | findstr /i "mResumedActivity topResumedActivity" >> "%~dp0log_emulador.txt" 2>&1
echo ===== PROCESSO DO APP ===== >> "%~dp0log_emulador.txt"
"%ADB%" shell pidof br.com.viagememconta.viagem_em_conta >> "%~dp0log_emulador.txt" 2>&1
echo ===== LOGCAT FLUTTER E ERROS ===== >> "%~dp0log_emulador.txt"
"%ADB%" logcat -d -t 3000 flutter:V AndroidRuntime:E *:E >> "%~dp0log_emulador.txt" 2>&1
"%ADB%" exec-out screencap -p > "%~dp0tela_emulador.png"
echo.
echo Pronto. Pode fechar esta janela.
pause
