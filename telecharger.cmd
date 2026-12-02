@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1

set "SCRIPT_FILE=%~dp0telecharger"
if not exist "%SCRIPT_FILE%" (
    echo Erreur : fichier introuvable : "%SCRIPT_FILE%"
    echo "%cmdcmdline:"=%" | "%SystemRoot%\System32\findstr.exe" /i /c:" /c" >nul && pause
    exit /b 1
)

set "GIT_BASH="
set "GIT_ROOT="

if exist "%ProgramFiles%\Git\bin\bash.exe" (
    set "GIT_BASH=%ProgramFiles%\Git\bin\bash.exe"
    set "GIT_ROOT=%ProgramFiles%\Git"
    goto :found_bash
)
if exist "%ProgramFiles(x86)%\Git\bin\bash.exe" (
    set "GIT_BASH=%ProgramFiles(x86)%\Git\bin\bash.exe"
    set "GIT_ROOT=%ProgramFiles(x86)%\Git"
    goto :found_bash
)
if exist "%LOCALAPPDATA%\Programs\Git\bin\bash.exe" (
    set "GIT_BASH=%LOCALAPPDATA%\Programs\Git\bin\bash.exe"
    set "GIT_ROOT=%LOCALAPPDATA%\Programs\Git"
    goto :found_bash
)
if exist "%USERPROFILE%\scoop\apps\git\current\bin\bash.exe" (
    set "GIT_BASH=%USERPROFILE%\scoop\apps\git\current\bin\bash.exe"
    set "GIT_ROOT=%USERPROFILE%\scoop\apps\git\current"
    goto :found_bash
)
if defined ChocolateyInstall if exist "%ChocolateyInstall%\lib\git\tools\bin\bash.exe" (
    set "GIT_BASH=%ChocolateyInstall%\lib\git\tools\bin\bash.exe"
    set "GIT_ROOT=%ChocolateyInstall%\lib\git\tools"
    goto :found_bash
)

for /f "delims=" %%G in ('where git.exe 2^>nul') do (
    call :try_git_dir "%%~dpG"
    if defined GIT_BASH goto :found_bash
)

for /f "delims=" %%B in ('where bash.exe 2^>nul') do (
    echo "%%~fB" | "%SystemRoot%\System32\findstr.exe" /i /c:"\Windows\System32\bash.exe" /c:"\WindowsApps\bash.exe" >nul
    if errorlevel 1 (
        set "GIT_BASH=%%~fB"
        goto :found_bash
    )
)

echo.
echo [Erreur] Git Bash (bash.exe) est introuvable sur ce PC Windows.
echo.
echo Pour installer automatiquement Git Bash, Python, FFmpeg, yt-dlp, aria2 et telecharger,
echo ouvrez PowerShell et executez :
echo.
echo   irm https://raw.githubusercontent.com/noumedemtamiflorian/telecharger/main/install.ps1 ^| iex
echo.
echo Ou installez Git for Windows manuellement : https://git-scm.com/download/win
echo.
echo "%cmdcmdline:"=%" | "%SystemRoot%\System32\findstr.exe" /i /c:" /c" >nul && pause
exit /b 1

:try_git_dir
set "GDIR=%~1"
if exist "%GDIR%bash.exe" (
    set "GIT_BASH=%GDIR%bash.exe"
    for %%R in ("%GDIR%..") do set "GIT_ROOT=%%~fR"
    goto :eof
)
if exist "%GDIR%..\bin\bash.exe" (
    for %%B in ("%GDIR%..\bin\bash.exe") do set "GIT_BASH=%%~fB"
    for %%R in ("%GDIR%..") do set "GIT_ROOT=%%~fR"
    goto :eof
)
if exist "%GDIR%..\..\bin\bash.exe" (
    for %%B in ("%GDIR%..\..\bin\bash.exe") do set "GIT_BASH=%%~fB"
    for %%R in ("%GDIR%..\..") do set "GIT_ROOT=%%~fR"
    goto :eof
)
goto :eof

:found_bash
if defined GIT_ROOT if exist "%GIT_ROOT%\mingw64\bin" set "PATH=%GIT_ROOT%\mingw64\bin;%PATH%"
if defined GIT_ROOT if exist "%GIT_ROOT%\usr\bin" set "PATH=%GIT_ROOT%\usr\bin;%PATH%"

set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"

"%GIT_BASH%" "%SCRIPT_FILE%" %*
set "EXIT_CODE=%ERRORLEVEL%"

if not "%EXIT_CODE%"=="0" (
    echo "%cmdcmdline:"=%" | "%SystemRoot%\System32\findstr.exe" /i /c:" /c" >nul && pause
)
exit /b %EXIT_CODE%
