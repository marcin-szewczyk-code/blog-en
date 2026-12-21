@echo off
cd /d "%~dp0"
if not exist framed mkdir framed

magick mogrify -path framed -bordercolor "#d0d0d0" -border 2x2 -quality 95 *.webp

pause