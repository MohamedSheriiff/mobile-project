@echo off
setlocal
cd /d "%~dp0"
echo [1/4] Checking Flutter...
flutter --version || goto :error
echo [2/4] Generating missing platform folders (Android, Web, Windows)...
flutter create --platforms=android,web,windows . || goto :error
echo [3/4] Installing Dart packages...
flutter pub get || goto :error
echo [4/4] Connecting this app to your Firebase project...
where flutterfire >nul 2>nul
if errorlevel 1 (
  echo FlutterFire CLI is not installed. Installing it now...
  dart pub global activate flutterfire_cli || goto :error
)
flutterfire configure || goto :error
echo.
echo Setup finished. Run: flutter run
pause
exit /b 0
:error
echo.
echo Setup stopped because a command failed. Read the error above.
pause
exit /b 1
