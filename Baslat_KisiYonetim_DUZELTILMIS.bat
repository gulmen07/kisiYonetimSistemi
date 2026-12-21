@echo off
setlocal EnableExtensions
title KISI REHBERI - BASLATICI (DUZELTILMIS)

rem NORMAL WINDOWS BAT: no admin privileges and no security bypasses.
rem Put this BAT beside backend_api, mobile_app and apk folders.
set "ROOT=%~dp0"
set "APK=%ROOT%apk\kisi-rehberi.apk"
set "PACKAGE=com.yusufgulmen.kisi_rehberi"

echo =====================================================
echo KISI REHBERI - WINDOWS BASLATICI
 echo =====================================================
echo.

if not exist "%ROOT%backend_api\PersonsApi.csproj" goto BAD_FOLDER
if not exist "%APK%" goto BAD_FOLDER
where curl.exe >nul 2>&1
if errorlevel 1 goto NO_CURL

rem Start the API only if it is not already responding.
echo [1/4] API kontrol: http://127.0.0.1:5000/api/persons
curl.exe -s -f --max-time 3 -o NUL "http://127.0.0.1:5000/api/persons"
if not errorlevel 1 goto API_READY

where dotnet >nul 2>&1
if errorlevel 1 goto NO_DOTNET
dotnet --list-sdks | findstr /b /c:"10." >nul
if errorlevel 1 goto NO_DOTNET10

echo API baslatiliyor. Ayrica bir pencere acilacak.
start "KYS - Backend API" /D "%ROOT%backend_api" cmd.exe /k "dotnet run --launch-profile http"
call :WAIT_API
if errorlevel 1 goto API_FAILED

:API_READY
echo API yanit veriyor.
echo.

rem Locate adb without altering Windows environment variables.
echo [2/4] Android SDK kontrol ediliyor...
set "ADB="
if exist "%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe" set "ADB=%LOCALAPPDATA%\Android\Sdk\platform-tools\adb.exe"
if not defined ADB if defined ANDROID_SDK_ROOT if exist "%ANDROID_SDK_ROOT%\platform-tools\adb.exe" set "ADB=%ANDROID_SDK_ROOT%\platform-tools\adb.exe"
if not defined ADB if defined ANDROID_HOME if exist "%ANDROID_HOME%\platform-tools\adb.exe" set "ADB=%ANDROID_HOME%\platform-tools\adb.exe"
if not defined ADB for /f "delims=" %%P in ('where adb.exe 2^>nul') do if not defined ADB set "ADB=%%P"
if not defined ADB goto NO_ADB
"%ADB%" start-server >nul 2>&1
call :FIND_EMULATOR
if defined DEVICE goto EMULATOR_READY

rem If no emulator is running, try starting an existing AVD.
set "EMU="
if exist "%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe" set "EMU=%LOCALAPPDATA%\Android\Sdk\emulator\emulator.exe"
if not defined EMU if defined ANDROID_SDK_ROOT if exist "%ANDROID_SDK_ROOT%\emulator\emulator.exe" set "EMU=%ANDROID_SDK_ROOT%\emulator\emulator.exe"
if not defined EMU if defined ANDROID_HOME if exist "%ANDROID_HOME%\emulator\emulator.exe" set "EMU=%ANDROID_HOME%\emulator\emulator.exe"
if not defined EMU goto NO_EMULATOR

set "AVDFILE=%TEMP%\kys_avds_%RANDOM%_%RANDOM%.txt"
"%EMU%" -list-avds >"%AVDFILE%" 2>nul
set "AVD="
rem Prefer a Pixel 8 profile when one is available.
for /f "usebackq delims=" %%V in (`findstr /I /C:"Pixel_8_2" "%AVDFILE%"`) do if not defined AVD set "AVD=%%V"
if not defined AVD for /f "usebackq delims=" %%V in (`findstr /I /C:"Pixel_8" "%AVDFILE%"`) do if not defined AVD set "AVD=%%V"
if not defined AVD for /f "usebackq delims=" %%V in ("%AVDFILE%") do if not defined AVD set "AVD=%%V"
del /q "%AVDFILE%" >nul 2>&1
if not defined AVD goto NO_EMULATOR

echo [3/4] Android emulotoru baslatiliyor: %AVD%
start "KYS - Android Emulator" "%EMU%" -avd "%AVD%"
call :WAIT_EMULATOR
if errorlevel 1 goto EMULATOR_FAILED

:EMULATOR_READY
echo [3/4] Android emulotor bulundu: %DEVICE%
call :WAIT_ANDROID
if errorlevel 1 goto ANDROID_FAILED

rem Try a non-destructive update first.
echo.
echo [4/4] APK yukleniyor (mevcut veriler korunmaya calisiliyor)...
set "LOG=%TEMP%\kys_install_%RANDOM%_%RANDOM%.txt"
"%ADB%" -s "%DEVICE%" install -r "%APK%" >"%LOG%" 2>&1
set "INSTALL_RC=%ERRORLEVEL%"
type "%LOG%"
if "%INSTALL_RC%"=="0" goto LAUNCH

rem Different signing keys block an update; never uninstall silently.
findstr /C:"INSTALL_FAILED_UPDATE_INCOMPATIBLE" "%LOG%" >nul 2>&1
if errorlevel 1 goto APK_FAILED

echo.
echo ------------------------------------------------------
echo Mevcut uygulamanin dijital imzasi bu APK'dan farkli.
echo Yenisi kurulmadan once ESKI uygulama kaldirilmali.
echo DIKKAT: Kaldirma, emulotor icindeki bu uygulamaya ait
 echo YEREL VERILERI KALICI OLARAK SILER.
echo Sunucudaki SQLite kisi kayitlarini silmez.
echo.
echo Eski uygulamanin yerel verileri gerekli ise burada
 echo kapatin ve once verilerinizi yedekleyin.
echo ------------------------------------------------------
echo.
set "CONFIRM="
set /p "CONFIRM=Silip yeni APK'yi kurmak icin SIL yazin; vazgecmek icin Enter: "
if /I not "%CONFIRM%"=="SIL" goto USER_CANCELLED

echo Eski uygulama kaldiriliyor...
"%ADB%" -s "%DEVICE%" uninstall "%PACKAGE%"
if errorlevel 1 goto UNINSTALL_FAILED

echo Yeni APK yukleniyor...
"%ADB%" -s "%DEVICE%" install "%APK%"
if errorlevel 1 goto APK_FAILED

:LAUNCH
echo.
echo Uygulama baslatiliyor...
"%ADB%" -s "%DEVICE%" shell am start -n "%PACKAGE%/.MainActivity"
if errorlevel 1 goto START_FAILED

echo.
echo =====================================================
echo BASARILI: KISI REHBERI EMULOTORDE BASLATILDI.
echo API: http://localhost:5000/swagger
echo Backend penceresini sunum boyunca acik tutun.
echo =====================================================
pause
exit /b 0

:WAIT_API
for /l %%N in (1,1,45) do (
    curl.exe -s -f --max-time 2 -o NUL "http://127.0.0.1:5000/api/persons"
    if not errorlevel 1 exit /b 0
    timeout /t 2 /nobreak >nul
)
exit /b 1

:FIND_EMULATOR
set "DEVICE="
set "DEVICEFILE=%TEMP%\kys_devices_%RANDOM%_%RANDOM%.txt"
"%ADB%" devices >"%DEVICEFILE%" 2>nul
for /f "tokens=1,2" %%A in ('findstr /B /C:"emulator-" "%DEVICEFILE%"') do if /I "%%B"=="device" if not defined DEVICE set "DEVICE=%%A"
del /q "%DEVICEFILE%" >nul 2>&1
exit /b 0

:WAIT_EMULATOR
for /l %%N in (1,1,90) do (
    call :FIND_EMULATOR
    if defined DEVICE exit /b 0
    timeout /t 2 /nobreak >nul
)
exit /b 1

:WAIT_ANDROID
for /l %%N in (1,1,90) do (
    "%ADB%" -s "%DEVICE%" shell getprop sys.boot_completed | findstr /B /C:"1" >nul 2>&1
    if not errorlevel 1 exit /b 0
    timeout /t 2 /nobreak >nul
)
exit /b 1

:BAD_FOLDER
echo HATA: Baslatici yanlis klasorde.
echo BAT dosyasini backend_api ve apk klasorleri ile ayni yere koyun.
goto FAILED
:NO_CURL
echo HATA: Windows curl.exe bulunamadi.
goto FAILED
:NO_DOTNET
echo HATA: .NET SDK kurulu degil.
goto FAILED
:NO_DOTNET10
echo HATA: .NET 10 SDK bulunamadi.
goto FAILED
:API_FAILED
echo HATA: API 5000 portunda yanit vermedi.
echo Ayrica acilan backend penceresini kontrol edin.
goto FAILED
:NO_ADB
echo HATA: adb.exe bulunamadi. Android SDK Platform-Tools kurulumu gerekir.
goto FAILED
:NO_EMULATOR
echo HATA: Android emulotor bulunamadi. Device Manager'dan Pixel 8'i acin.
goto FAILED
:EMULATOR_FAILED
echo HATA: Emulotor baslatilamadi. Device Manager'dan elle acin.
goto FAILED
:ANDROID_FAILED
echo HATA: Android emulotor acilisi tamamlanmadi.
goto FAILED
:USER_CANCELLED
echo ISLEM IPTAL EDILDI. Eski uygulama korunuyor.
pause
exit /b 0
:UNINSTALL_FAILED
echo HATA: Eski uygulama kaldirilamadi.
goto FAILED
:APK_FAILED
echo HATA: APK yuklenemedi. Yukaridaki hatayi kontrol edin.
goto FAILED
:START_FAILED
echo HATA: APK kuruldu ama uygulama baslatilamadi.
goto FAILED
:FAILED
echo.
echo Windows guvenlik ayarlari degistirilmedi.
pause
exit /b 1
