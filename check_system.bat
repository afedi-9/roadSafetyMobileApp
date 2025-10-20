@echo off
echo ========================================
echo SYSTEM PERFORMANCE CHECK
echo ========================================
echo.

echo Checking RAM...
systeminfo | findstr /C:"Total Physical Memory"
systeminfo | findstr /C:"Available Physical Memory"
echo.

echo Checking CPU...
wmic cpu get name
wmic cpu get NumberOfCores
wmic cpu get NumberOfLogicalProcessors
echo.

echo Checking Flutter...
flutter doctor -v
echo.

echo Checking Connected Devices...
flutter devices
echo.

echo ========================================
echo RECOMMENDATIONS:
echo ========================================
echo 1. Use physical device if available
echo 2. Close unnecessary applications
echo 3. Run: flutter run --release
echo 4. Create lighter emulator (Pixel 5, 2GB RAM)
echo.
pause
