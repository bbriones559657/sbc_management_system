@echo off
cd /d "%~dp0.."
set ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe
if not exist "%ADB%" set ADB=adb
echo Building release APK against street-bowl-cafe-dev (takes a few minutes)...
if not exist sqa\results mkdir sqa\results
call flutter build apk --release --dart-define=SUPABASE_URL=https://xffhkuqhuoonenevbihk.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable__mcNA8pDvPOqZwe34ew-hA_-czBa9tD > sqa\results\apk_build_log.txt 2>&1
echo Build exit code: %ERRORLEVEL% >> sqa\results\apk_build_log.txt
echo Installing on the tablet...
"%ADB%" install -r build\app\outputs\flutter-apk\app-release.apk >> sqa\results\apk_build_log.txt 2>&1
copy /y build\app\outputs\flutter-apk\app-release.apk sqa\results\app-release.apk >nul
echo DONE >> sqa\results\apk_build_log.txt
type sqa\results\apk_build_log.txt | more
pause
