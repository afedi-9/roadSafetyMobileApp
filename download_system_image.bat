@echo off
cd /d "%LOCALAPPDATA%\Android\Sdk\cmdline-tools\latest\bin"
sdkmanager.bat --install "system-images;android-34;google_apis_playstore;x86_64"
pause
