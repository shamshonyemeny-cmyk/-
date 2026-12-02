@echo off
chcp 65001 >nul
echo ============================================
echo   بناء ملف APK لتطبيق Studio - استوديو
echo ============================================
echo.

where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo [خطأ] لم يتم العثور على أداة Flutter في هذا الجهاز.
    echo يرجى تثبيت Flutter SDK أولاً أو استخدام GitHub Actions لبناء الـ APK مجاناً.
    pause
    exit /b 1
)

echo 1) تجهيز ملفات الأندرويد...
call flutter create . --platforms=android
if exist "android\app\src\main\kotlin\com\example" rmdir /s /q "android\app\src\main\kotlin\com\example"

echo 2) تحميل المكتبات...
call flutter pub get

echo 3) بناء ملف التثبيت APK...
call flutter build apk --release

if %errorlevel% equ 0 (
    echo.
    echo [تم بنجاح!] تم إنشاء ملف APK في المسار:
    echo build\app\outputs\flutter-apk\app-release.apk
    explorer "build\app\outputs\flutter-apk"
) else (
    echo.
    echo [فشل البناء] يرجى مراجعة الرسالة أعلاه.
)
pause
