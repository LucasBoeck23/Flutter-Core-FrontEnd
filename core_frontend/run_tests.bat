@echo off
setlocal
cd /d "%~dp0"

echo ============================================
echo  1/3 - flutter analyze
echo ============================================
call flutter analyze --no-pub
if errorlevel 1 (
  echo.
  echo [analyze falhou] abortando.
  exit /b 1
)

echo.
echo ============================================
echo  2/3 - flutter test --coverage
echo ============================================
call flutter test --coverage --no-pub
if errorlevel 1 (
  echo.
  echo [testes falharam] abortando.
  exit /b 1
)

echo.
echo ============================================
echo  3/3 - gerando relatorio HTML
echo ============================================
call dart run tool/coverage_report.dart
if errorlevel 1 (
  echo.
  echo [geracao do HTML falhou] abortando.
  exit /b 1
)

echo.
echo ============================================
echo  abrindo coverage/html/index.html
echo ============================================
start "" "coverage\html\index.html"

endlocal
