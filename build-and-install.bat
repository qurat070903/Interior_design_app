@echo off
echo Building APK...
cd android
call gradlew assembleDebug
cd ..
echo.
echo Installing on device...
adb install -r android\app\build\outputs\flutter-apk\app-debug.apk
echo.
echo ✓ Done! App installed successfully.
pause