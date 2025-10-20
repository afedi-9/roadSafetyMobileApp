@echo off
echo ========================================
echo LAUNCHING PIXEL 3a WITH OPTIMIZATIONS
echo ========================================
echo.

echo Closing any running emulators...
taskkill /F /IM qemu-system-x86_64.exe 2>nul
timeout /t 2 /nobreak >nul

echo.
echo Launching Pixel 3a emulator...
echo This may take 30-60 seconds...
echo.

start "" flutter emulators --launch pixel_3a

echo.
echo Waiting for emulator to boot...
timeout /t 30 /nobreak

echo.
echo Checking devices...
flutter devices

echo.
echo Ready to run app!
echo Run this command:
echo flutter run -d emulator-5554
echo.
pause
