@echo off
rem ============================================================
rem  Сборка ScattererReflectionRange: C#-плагин. DLL копируется в GameData\ScattererReflectionRange\ этой директории.
rem
rem  Переменные:
rem    BUILD_CONFIG       конфигурация C# (Debug|Release), по умолчанию Release
rem ============================================================
setlocal
cd /d "%~dp0"

if "%BUILD_CONFIG%"=="" set BUILD_CONFIG=Release

echo [1/1] Building C# plugin (%BUILD_CONFIG%)...
where dotnet >nul 2>nul
if not errorlevel 1 goto build_dotnet
rem Нет dotnet — MSBuild из Visual Studio.
set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
for /f "usebackq tokens=*" %%i in (`"%VSWHERE%" -latest -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe 2^>nul`) do set "MSBUILD=%%i"
if not defined MSBUILD (
    echo [ERROR] Neither dotnet nor MSBuild found.
    exit /b 1
)
echo Using MSBuild: %MSBUILD%
"%MSBUILD%" "src\ScattererReflectionRange.csproj" /restore /p:Configuration=%BUILD_CONFIG% /v:minimal
goto built
:build_dotnet
dotnet build "src\ScattererReflectionRange.csproj" -c %BUILD_CONFIG% -v minimal
:built
if errorlevel 1 (
    echo.
    echo [ERROR] C# build failed. Check KSP reachability.
    exit /b 1
)

echo.
echo ============================================================
echo  DONE.
echo  Plugin: GameData\ScattererReflectionRange\ScattererReflectionRange.dll
echo ============================================================
endlocal
exit /b 0
