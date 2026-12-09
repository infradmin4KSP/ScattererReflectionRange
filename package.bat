@echo off
rem ============================================================
rem  Релизный архив ScattererReflectionRange: dist\ScattererReflectionRange-<версия>.zip
rem
rem  Сначала сборка в Release, затем в архив, в GameData\ScattererReflectionRange\: ScattererReflectionRange.dll,
rem  LICENSE, ScattererReflectionRange.version, README.md, README_EN.md, CHANGELOG.md, CHANGELOG_EN.md.
rem  Версия — из <Version> в src\ScattererReflectionRange.csproj; из неё же создаётся ScattererReflectionRange.version (для KSP-AVC, им ещё кто-то пользуется? ¯\_(ツ)_/¯ ).
rem ============================================================
setlocal
cd /d "%~dp0"

set BUILD_CONFIG=Release
call "%~dp0build-all.bat"
if errorlevel 1 (
    echo [ERROR] Build failed - nothing packaged.
    exit /b 1
)

set "VERSION="
set "CSPROJ=src\ScattererReflectionRange.csproj"
for /f "usebackq delims=" %%v in (`powershell -NoProfile -Command "(Select-Xml -Path '%CSPROJ%' -XPath '//Version').Node.InnerText"`) do set "VERSION=%%v"
if not defined VERSION (
    echo [ERROR] ^<Version^> not found in ScattererReflectionRange.csproj.
    exit /b 1
)
rem Числа major.minor.patch; суффикс (1.1.0-beta) в .version не идёт — только в имя архива.
for /f "tokens=1-3 delims=.-+" %%a in ("%VERSION%") do (
    set "V_MAJOR=%%a"
    set "V_MINOR=%%b"
    set "V_PATCH=%%c"
)
if not defined V_PATCH set "V_PATCH=0"

set "SRC=GameData\ScattererReflectionRange"
set "STAGE=dist\stage"
set "MOD=%STAGE%\GameData\ScattererReflectionRange"
set "ZIP=dist\ScattererReflectionRange-%VERSION%.zip"

if exist "%STAGE%" rmdir /s /q "%STAGE%"
if exist "%ZIP%" del /q "%ZIP%"
mkdir "%MOD%"

call :put "%SRC%\ScattererReflectionRange.dll" "%MOD%\" || exit /b 1
call :put "LICENSE" "%MOD%\" || exit /b 1
call :put "README.md" "%MOD%\" || exit /b 1
call :put "README_EN.md" "%MOD%\" || exit /b 1
call :put "CHANGELOG.md" "%MOD%\" || exit /b 1
call :put "CHANGELOG_EN.md" "%MOD%\" || exit /b 1

rem KSP-AVC: версия мода и совместимые версии KSP.
> "%MOD%\ScattererReflectionRange.version" (
    echo {
    echo   "NAME": "ScattererReflectionRange",
    echo   "VERSION": { "MAJOR": %V_MAJOR%, "MINOR": %V_MINOR%, "PATCH": %V_PATCH%, "BUILD": 0 },
    echo   "KSP_VERSION": { "MAJOR": 1, "MINOR": 12, "PATCH": 5 },
    echo   "KSP_VERSION_MIN": { "MAJOR": 1, "MINOR": 12, "PATCH": 5 },
    echo   "KSP_VERSION_MAX": { "MAJOR": 1, "MINOR": 12, "PATCH": 5 }
    echo }
)

rem Архив — через tar.exe из Windows (bsdtar): по -a он делает zip; tar из Git Bash (GNU) zip делать не умеет и пишет обычный tar.
pushd "%STAGE%"
"%SystemRoot%\System32\tar.exe" -a -c -f "..\ScattererReflectionRange-%VERSION%.zip" GameData
set "TAR_ERR=%errorlevel%"
popd
if not "%TAR_ERR%"=="0" (
    echo [ERROR] Zip creation failed.
    exit /b 1
)
rmdir /s /q "%STAGE%"

echo.
echo ============================================================
echo  Package: %ZIP%
echo ============================================================
"%SystemRoot%\System32\tar.exe" -t -f "%ZIP%"
endlocal
exit /b 0

rem Копирование файла %1 в папку %2; нет файла — ошибка с его именем.
:put
if not exist "%~1" (
    echo [ERROR] Missing: %~1 - nothing packaged.
    exit /b 1
)
copy /y "%~1" "%~2" >nul
exit /b %errorlevel%
