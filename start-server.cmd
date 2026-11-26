@echo off
setlocal enabledelayedexpansion

echo ======================================================================
echo           BloodLink TCP Server Launcher (Central Host)
echo ======================================================================

REM 1. Locate Java and Javac compilers
set "JAVA_CMD=java"
set "JAVAC_CMD=javac"
if exist "%~dp0tools\zulu17.38.21-ca-jdk17.0.5-win_x64\bin\java.exe" (
    set "JAVA_CMD=%~dp0tools\zulu17.38.21-ca-jdk17.0.5-win_x64\bin\java.exe"
    set "JAVAC_CMD=%~dp0tools\zulu17.38.21-ca-jdk17.0.5-win_x64\bin\javac.exe"
)

REM Verify Java installation
"%JAVA_CMD%" -version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Java runtime not found! Please ensure Java 11+ is installed and on your PATH.
    pause
    exit /b 1
)

REM 2. Ensure bin directory exists
if not exist "%~dp0bin" mkdir "%~dp0bin"

REM 3. Compile Java source files
echo(
echo [*] Checking and compiling BloodLink server and database sources...
cd /d "%~dp0"
"%JAVAC_CMD%" -encoding UTF-8 -cp "%~dp0lib\sqlite-jdbc-3.51.3.0.jar" -sourcepath src -d "%~dp0bin" src\com\bloodlink\server\ServerMain.java src\com\bloodlink\client\Main.java src\com\bloodlink\database\DatabaseInitializer.java
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Compilation failed with error code %ERRORLEVEL%!
    pause
    exit /b %ERRORLEVEL%
)
echo [*] Compilation completed successfully.

REM 4. Detect and display local network configuration
set "PORT=9090"
if not "%~1"=="" set "PORT=%~1"

echo(
echo ======================================================================
echo   BLOODLINK SERVER IS READY AND LISTENING ON PORT %PORT%
echo ======================================================================
echo   Listening on: 0.0.0.0:%PORT% (All Network Interfaces)
echo(
echo   Detected IPv4 address(es) on this Server Laptop:
for /f "tokens=2 delims=:" %%A in ('ipconfig ^| findstr /i "IPv4"') do (
    set "RAW_IP=%%A"
    set "CLEAN_IP=!RAW_IP: =!"
    echo     -^> !CLEAN_IP!
)
echo(
echo   THREE-LAPTOP LAN DEMO INSTRUCTIONS:
echo   1. Keep this command terminal OPEN while the demonstration is running.
echo   2. Ensure Laptop 2 (Donor) and Laptop 3 (Recipient/Admin) are connected
echo      to the SAME Wi-Fi network or mobile hotspot as this laptop.
echo   3. On Laptop 2 and Laptop 3, run start-donor.cmd, start-recipient.cmd,
echo      or start-admin.cmd and enter one of the IPv4 addresses above.
echo   4. If prompted by Windows Defender Firewall, click 'Allow Access'
echo      for Java on Private networks.
echo ======================================================================
echo(

"%JAVA_CMD%" -cp "%~dp0bin;%~dp0lib\sqlite-jdbc-3.51.3.0.jar" com.bloodlink.server.ServerMain %PORT%

if %ERRORLEVEL% NEQ 0 (
    echo(
    echo [NOTICE] Server terminated with exit code %ERRORLEVEL%.
    pause
)
endlocal
