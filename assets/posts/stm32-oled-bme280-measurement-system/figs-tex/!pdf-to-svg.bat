@echo off
setlocal
cd /d "%~dp0"
where pdftocairo >nul 2>&1 || (
    echo ERROR: pdftocairo not found. Install Poppler and add it to PATH.
    exit /b 1
)
if not exist "*.pdf" (
    echo No PDF files found.
    exit /b 0
)
for %%F in (*.pdf) do (
    echo Converting "%%F"...
    pdftocairo -svg -f 1 -l 1 "%%F" "%%~nF.svg"
    if errorlevel 1 exit /b 1
)
echo Done.
exit /b 0
