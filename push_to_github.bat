@echo off
echo ========================================================
echo PUSH GODDATAX IOS OB56 KE GITHUB & TRIGGER BUILD IPA
echo ========================================================
set PATH=C:\Users\layan\AppData\Local\MinGit\cmd;C:\Users\layan\AppData\Local\gh\bin;%PATH%
cd /d "C:\Users\layan\Downloads\GodDataX IOS OB56"

git status
git log -1 --oneline

echo.
echo Mencoba push ke origin main...
git push origin main

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================================
    echo BERHASIL PUSH KE GITHUB!
    echo Workflow GitHub Actions otomatis mulai meng-compile IPA.
    echo Pantau proses build di:
    echo https://github.com/Shidqi123/GodDataX-IOS-OB56/actions
    echo ========================================================
) else (
    echo.
    echo Push membutuhkan autentikasi GitHub.
    echo Jika belum login, jalankan: gh auth login
)
pause
