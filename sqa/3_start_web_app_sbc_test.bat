@echo off
cd /d "%~dp0.."
echo Starting Street Bowl web app on http://localhost:8081 against street-bowl-cafe-dev...
flutter run -d web-server --web-port 8081 --dart-define=SUPABASE_URL=https://xffhkuqhuoonenevbihk.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable__mcNA8pDvPOqZwe34ew-hA_-czBa9tD
pause
