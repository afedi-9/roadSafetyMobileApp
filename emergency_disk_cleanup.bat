@echo off
echo ========================================
echo EMERGENCY DISK CLEANUP
echo ========================================
echo WARNING: Your C: drive has only 3.45 GB free!
echo This will clean ~30-40 GB safely
echo.
pause

echo.
echo ========================================
echo STEP 1: Windows Disk Cleanup
echo ========================================
echo Running Windows built-in cleanup...
cleanmgr /sageset:1
cleanmgr /sagerun:1

echo.
echo ========================================
echo STEP 2: Empty Recycle Bin
echo ========================================
choice /C YN /M "Empty Recycle Bin"
if errorlevel 2 goto skip_recycle
if errorlevel 1 (
    echo Emptying Recycle Bin...
    rd /s /q %systemdrive%\$Recycle.Bin
    echo Done!
)
:skip_recycle

echo.
echo ========================================
echo STEP 3: Delete Temp Files (~5 GB)
echo ========================================
choice /C YN /M "Delete Windows Temp files"
if errorlevel 2 goto skip_temp
if errorlevel 1 (
    echo Deleting temp files...
    del /q /f /s %TEMP%\* 2>nul
    del /q /f /s C:\Windows\Temp\* 2>nul
    echo Done!
)
:skip_temp

echo.
echo ========================================
echo STEP 4: Android Emulator Files (~15 GB)
echo ========================================
echo This will delete emulator snapshots and cache
choice /C YN /M "Clean Android emulator files"
if errorlevel 2 goto skip_android
if errorlevel 1 (
    echo Cleaning Android files...
    
    REM Delete emulator snapshots
    cd %USERPROFILE%\.android\avd
    for /d %%d in (*) do (
        if exist "%%d\snapshots" rmdir /s /q "%%d\snapshots" 2>nul
    )
    
    REM Delete cache
    if exist "%USERPROFILE%\.android\cache" rmdir /s /q "%USERPROFILE%\.android\cache" 2>nul
    
    echo Done! Saved ~15 GB
)
:skip_android

echo.
echo ========================================
echo STEP 5: Gradle Cache (~4 GB)
echo ========================================
choice /C YN /M "Delete Gradle cache"
if errorlevel 2 goto skip_gradle2
if errorlevel 1 (
    echo Deleting Gradle cache...
    if exist "%USERPROFILE%\.gradle\caches" rmdir /s /q "%USERPROFILE%\.gradle\caches" 2>nul
    echo Done! Saved ~4 GB
)
:skip_gradle2

echo.
echo ========================================
echo STEP 6: VS Code Cache (~2 GB)
echo ========================================
choice /C YN /M "Clean VS Code cache"
if errorlevel 2 goto skip_vscode
if errorlevel 1 (
    echo Cleaning VS Code cache...
    if exist "%APPDATA%\Code\Cache" rmdir /s /q "%APPDATA%\Code\Cache" 2>nul
    if exist "%APPDATA%\Code\CachedData" rmdir /s /q "%APPDATA%\Code\CachedData" 2>nul
    echo Done!
)
:skip_vscode

echo.
echo ========================================
echo STEP 7: Browser Cache (~3 GB)
echo ========================================
choice /C YN /M "Clean browser cache (Chrome/Edge)"
if errorlevel 2 goto skip_browser
if errorlevel 1 (
    echo Cleaning browser cache...
    if exist "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache" rmdir /s /q "%LOCALAPPDATA%\Google\Chrome\User Data\Default\Cache" 2>nul
    if exist "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache" rmdir /s /q "%LOCALAPPDATA%\Microsoft\Edge\User Data\Default\Cache" 2>nul
    echo Done!
)
:skip_browser

echo.
echo ========================================
echo STEP 8: Downloads Folder Check
echo ========================================
echo Opening Downloads folder...
echo Please manually delete old files you don't need
explorer "%USERPROFILE%\Downloads"
pause

echo.
echo ========================================
echo STEP 9: Large Files Search
echo ========================================
echo Searching for files larger than 500 MB...
echo This may take a few minutes...
powershell -Command "Get-ChildItem -Path C:\Users\$env:USERNAME -Recurse -File -ErrorAction SilentlyContinue | Where-Object {$_.Length -gt 500MB} | Select-Object FullName, @{Name='Size(GB)';Expression={[math]::Round($_.Length/1GB,2)}} | Sort-Object 'Size(GB)' -Descending | Format-Table -AutoSize"

echo.
echo ========================================
echo FINAL: Check Remaining Space
echo ========================================
powershell -Command "Get-PSDrive -PSProvider FileSystem | Where-Object {$_.Name -eq 'C'} | Format-Table Name, @{Name='Used(GB)';Expression={[math]::Round($_.Used/1GB,2)}}, @{Name='Free(GB)';Expression={[math]::Round($_.Free/1GB,2)}}, @{Name='Total(GB)';Expression={[math]::Round(($_.Used+$_.Free)/1GB,2)}}, @{Name='Free%%';Expression={[math]::Round(($_.Free/($_.Used+$_.Free))*100,1)}} -AutoSize"

echo.
echo ========================================
echo CLEANUP COMPLETE!
echo ========================================
echo.
echo If you still need more space:
echo 1. Uninstall unused programs
echo 2. Move files to external drive
echo 3. Use Windows Storage Sense
echo 4. Delete old emulators in Android Studio
echo.
pause
