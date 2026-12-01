@echo off
setlocal
cd /d "%~dp0"
set "zip=packages\7-Zip.CommandLine.18.1.0\tools\7za.exe"
set "vswhere=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%vswhere%" goto error
for /f "usebackq delims=" %%I in (`"%vswhere%" -latest -requires Microsoft.Component.MSBuild -find MSBuild\**\Bin\MSBuild.exe`) do if not defined msbuild set "msbuild=%%I"
if not defined msbuild goto error
if not "%~1"=="" (
    powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0Configure-GoogleDriveOAuth.ps1" -ClientJson "%~1"
    if errorlevel 1 goto error
) else (
    powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0Configure-GoogleDriveOAuth.ps1"
    if errorlevel 1 goto error
)
for /f "tokens=2 delims=^"" %%V in ('findstr /L /C:"AssemblyInformationalVersion(" KeeAnywhere\Properties\AssemblyInfo.cs') do set "version=%%V"
if not defined version goto error
if not exist build\dist mkdir build\dist
"%msbuild%" KeeAnywhere.sln -t:restore -p:RestorePackagesConfig=true
if errorlevel 1 goto error
"%msbuild%" KeeAnywhere.sln /p:Configuration=Release /t:Clean,Build /fl /flp:logfile=build\build.log
if errorlevel 1 goto error
dotnet test KeeAnywhere.Tests\KeeAnywhere.Tests.csproj --configuration Release --no-build
if errorlevel 1 goto error
copy /Y KeeAnywhere\bin\Release\KeeAnywhere.plgx "build\dist\KeeAnywhere-GDrive-%version%.plgx" >nul
if errorlevel 1 goto error
pushd KeeAnywhere\bin\Release
..\..\..\%zip% a -tzip "..\..\..\build\dist\KeeAnywhere-GDrive-%version%.zip" -x!*.plgx -x!*.pdb -x!*.xml -x!*.config -x!KeePass.*
set "ziperror=%errorlevel%"
popd
if not "%ziperror%"=="0" goto error
echo Built local DLL ZIP and PLGX in build\dist.
exit /b 0
:error
echo Build failed. See the error above.
exit /b 1
