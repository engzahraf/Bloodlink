@echo off
setlocal enabledelayedexpansion

echo ======================================================================
echo          BloodLink Client Launcher - RECIPIENT Role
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

REM 2. Compile latest source files and ensure bin directory exists
if not exist "%~dp0bin" mkdir "%~dp0bin"
echo [*] Checking and compiling BloodLink source files...
cd /d "%~dp0"
"%JAVAC_CMD%" -encoding UTF-8 -cp "%~dp0lib\sqlite-jdbc-3.51.3.0.jar" -sourcepath src -d "%~dp0bin" src\com\bloodlink\server\ServerMain.java src\com\bloodlink\client\Main.java src\com\bloodlink\database\DatabaseInitializer.java
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Compilation failed with error code %ERRORLEVEL%!
    pause
    exit /b %ERRORLEVEL%
)
echo [*] Compilation completed successfully.

REM 3. Ask for Server Laptop IPv4 Address
set "SERVER_IP=127.0.0.1"
if not "%~1"=="" (
    set "SERVER_IP=%~1"
    goto SERVER_IP_READY
)

echo(
echo Enter the IPv4 address of the Server Laptop (Laptop 1).
echo Press ENTER to use the default localhost [127.0.0.1].
echo(
set "INPUT_IP="
set /p "INPUT_IP=Server Laptop IPv4 [127.0.0.1]: "

if not "!INPUT_IP!"=="" set "SERVER_IP=!INPUT_IP!"

:SERVER_IP_READY
set "SERVER_IP=!SERVER_IP:"=!"
set "SERVER_IP=!SERVER_IP: =!"
if "!SERVER_IP!"=="" set "SERVER_IP=127.0.0.1"

echo(
echo [*] Target Server: !SERVER_IP!:9090
echo [*] Role Context:  RECIPIENT
echo [*] Starting BloodLink Client UI...
echo [*] In the login window:
echo     - Sign in with an existing RECIPIENT account.
echo     - Or click 'Register Now' to register a new RECIPIENT account.
echo(

"%JAVA_CMD%" -cp "%~dp0bin;%~dp0lib\sqlite-jdbc-3.51.3.0.jar" com.bloodlink.client.Main --host !SERVER_IP! --port 9090

if %ERRORLEVEL% NEQ 0 (
    echo(
    echo [NOTICE] Client application closed with exit code %ERRORLEVEL%.
    pause
)
endlocal
