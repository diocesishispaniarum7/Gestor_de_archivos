@echo off
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0build_windows_installer.ps1" %*
set RESULT=%ERRORLEVEL%
if not "%RESULT%"=="0" (
    echo.
    echo No se pudo generar el instalador.
)
pause
exit /b %RESULT%
