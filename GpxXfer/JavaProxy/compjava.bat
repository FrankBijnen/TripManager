@echo off
setlocal

:: ============================================================================
:: 1. CONFIGURE
:: ============================================================================
set JDK_BIN="C:\Program Files\Eclipse Adoptium\jdk-21.0.7.6-hotspot\bin"
set ANDROID_JAR=C:\Users\Public\Documents\Embarcadero\Studio\37.0\CatalogRepository\AndroidSDK-37.0.60542.8024\platforms\android-35\android.jar
set FMX_JAR="C:\Program Files (x86)\Embarcadero\Studio\37.0\lib\android\release\fmx.jar"

set JAVA_SRC=Java\com\TDBware\app\IntentProxyActivity.java
set OUT_DIR=Java_build
set JAR_NAME=IntentProxy.jar

:: ============================================================================
:: 2. CHECK
:: ============================================================================
if not exist %JDK_BIN%\javac.exe (
    echo [ERROR] javac.exe not found: %JDK_BIN%
    pause
    exit /b 1
)

if not exist %ANDROID_JAR% (
    echo [ERROR] android.jar not found: %ANDROID_JAR%
    pause
    exit /b 1
)

if not exist %FMX_JAR% (
    echo [ERROR] fmx.jar not found: %FMX_JAR%
    pause
    exit /b 1
)

:: ============================================================================
:: 3. COMPILE 
:: ============================================================================
echo Clean up old build...
if exist %OUT_DIR% rmdir /s /q "%OUT_DIR%"
mkdir %OUT_DIR%

echo Compiling %JAVA_SRC%...
%JDK_BIN%\javac.exe -source 1.8 -target 1.8 -cp %FMX_JAR% -bootclasspath %ANDROID_JAR% -d %OUT_DIR% %JAVA_SRC%
if errorlevel 1 (
    echo [ERROR] Compile failed!
    pause
    exit /b 1
)

echo Pack to %JAR_NAME%...
%JDK_BIN%\jar.exe cf %JAR_NAME% -C %OUT_DIR% .
if errorlevel 1 (
    echo [ERROR] create .jar failed!
    pause
    exit /b 1
)

echo.
echo [SUCCES] %JAR_NAME% has been created!
