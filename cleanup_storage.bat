@echo off
echo ========================================
echo FLUTTER PROJECT STORAGE CLEANUP
echo ========================================
echo.

echo Current directory: %cd%
echo.

echo ========================================
echo OPTION 1: Clean Flutter Build Files
echo ========================================
echo This will delete build files (safe - regenerates automatically)
echo.
choice /C YN /M "Clean Flutter build files"
if errorlevel 2 goto skip_flutter
if errorlevel 1 (
    echo Cleaning Flutter build files...
    flutter clean
    echo Done!
)
:skip_flutter

echo.
echo ========================================
echo OPTION 2: Clean Pub Cache
echo ========================================
echo This cleans downloaded packages cache (~500 MB)
echo They will re-download when needed
echo.
choice /C YN /M "Clean pub cache"
if errorlevel 2 goto skip_pub
if errorlevel 1 (
    echo Cleaning pub cache...
    flutter pub cache clean
    echo Done!
)
:skip_pub

echo.
echo ========================================
echo OPTION 3: Delete Old Emulator Snapshots
echo ========================================
echo WARNING: This will delete emulator save states
echo Emulators will cold boot (takes longer)
echo But saves 2-5 GB of space
echo.
choice /C YN /M "Delete emulator snapshots"
if errorlevel 2 goto skip_emulator
if errorlevel 1 (
    echo Deleting emulator snapshots...
    cd %USERPROFILE%\.android\avd
    for /d %%d in (*) do (
        if exist "%%d\snapshots" (
            echo Deleting %%d\snapshots...
            rmdir /s /q "%%d\snapshots"
        )
    )
    cd %~dp0
    echo Done!
)
:skip_emulator

echo.
echo ========================================
echo OPTION 4: Clear Gradle Cache (Android)
echo ========================================
echo This clears Android build cache (~1-2 GB)
echo.
choice /C YN /M "Clear Gradle cache"
if errorlevel 2 goto skip_gradle
if errorlevel 1 (
    echo Clearing Gradle cache...
    if exist "%USERPROFILE%\.gradle\caches" (
        rmdir /s /q "%USERPROFILE%\.gradle\caches"
        echo Done!
    ) else (
        echo No Gradle cache found.
    )
)
:skip_gradle

echo.
echo ========================================
echo CLEANUP SUMMARY
echo ========================================
echo.
echo Checking current project size...
powershell -Command "Get-ChildItem -Path . -Recurse -File -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum | ForEach-Object { 'Project size: {0:N2} MB' -f ($_.Sum / 1MB) }"

echo.
echo ========================================
echo DONE!
echo ========================================
echo.
echo To rebuild your app, run:
echo   flutter pub get
echo   flutter run
echo.
pause
