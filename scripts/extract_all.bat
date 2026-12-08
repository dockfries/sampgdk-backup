@echo off
rem Extracts open.mp server natives from the open.mp Pawn include directory.
rem
rem Usage: extract_all.bat [path-to-open.mp-include-dir]
rem   e.g. extract_all.bat "C:\path\to\open.mp\Server\qawno\include"
rem
rem If no directory is given the deps/omp-stdlib submodule is used, so a
rem plain `extract_all.bat` works after `git submodule update --init`.
setlocal EnableDelayedExpansion
rem Run from this script's directory so the relative paths below (and the
rem plain `python extract_omp_natives.py` call) work wherever it is checked out.
cd /d "%~dp0"

if "%~1"=="" (
  set "INC=%~dp0..\deps\omp-stdlib"
  if not exist "!INC!" (
    echo Error: deps\omp-stdlib not found. Run:
    echo   git submodule update --init deps/omp-stdlib
    exit /b 1
  )
) else (
  set "INC=%~1"
)
set OUT=%~dp0..\extracted_natives
if not exist %OUT% mkdir %OUT%

rem Only extract open.mp server natives (omp_*.inc and a_*.inc).
rem Pawn standard library includes (float.inc, string.inc, file.inc,
rem time.inc, core.inc, console.inc, datagram.inc, args.inc) are NOT
rem server natives and must be excluded.
for %%f in ("!INC!\omp_*.inc") do (
  echo === %%f ===
  python extract_omp_natives.py "%%f" "%OUT%\%%~nf.idl"
)
for %%f in ("!INC!\a_*.inc") do (
  echo === %%f ===
  python extract_omp_natives.py "%%f" "%OUT%\%%~nf.idl"
)

echo DONE
