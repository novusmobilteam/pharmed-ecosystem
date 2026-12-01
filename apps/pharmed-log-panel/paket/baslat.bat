@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title PharMed Log Paneli

set "PORT=8080"
if exist "ayarlar.txt" for /f "usebackq eol=# tokens=1,* delims==" %%a in ("ayarlar.txt") do set "%%a=%%b"
set "PANEL_PORT=%PORT%"
rem Client/manager gibi sistem proxy ortam degiskenleri kullanilmaz; backend dogrudan aranir.
set "HTTP_PROXY=" & set "HTTPS_PROXY=" & set "ALL_PROXY="

if not exist "caddy.exe" (
  echo [HATA] caddy.exe bulunamadi. Paketin tum dosyalarini ayni klasore kopyalayin.
  pause
  exit /b 1
)

echo PharMed Log Paneli
echo   Adres: http://127.0.0.1:%PANEL_PORT%
echo.
echo Bu pencere acik kaldigi surece panel calisir. Kapatmak icin pencereyi kapatin.
echo.

start "" cmd /c "timeout /t 2 /nobreak >nul & start "" http://127.0.0.1:%PANEL_PORT%"
caddy.exe run --config Caddyfile --adapter caddyfile

echo.
echo [HATA] Panel sunucusu durdu. Yukaridaki mesaji kontrol edin.
echo   "address already in use": ayarlar.txt icindeki PORT baska bir uygulama tarafindan kullaniliyor.
pause
