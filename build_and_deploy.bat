@echo off
setlocal enabledelayedexpansion

echo.
echo ============================================================
echo   FreelanceFlow - Build and Deploy Frontend
echo ============================================================
echo.

:: ── Set base path ────────────────────────────────────────────
set "BASE=C:\Users\GAURVI\OneDrive\Documents\Desktop\mpj project\freelanceflow"
set "FRONTEND=%BASE%\frontend"
set "STATIC=%BASE%\src\main\resources\static"
set "DIST=%FRONTEND%\dist"

:: ── Step 1: Confirm paths exist ───────────────────────────────
echo [1/4] Checking project paths...
if not exist "%FRONTEND%" (
    echo ERROR: Frontend folder not found at:
    echo        %FRONTEND%
    echo        Check that the path is correct.
    pause
    exit /b 1
)
if not exist "%STATIC%" (
    echo ERROR: Static folder not found at:
    echo        %STATIC%
    pause
    exit /b 1
)
echo       OK - Paths found.
echo.

:: ── Step 2: Build the frontend ────────────────────────────────
echo [2/4] Building frontend with Vite...
echo       This may take 30-60 seconds...
echo.
cd /d "%FRONTEND%"

:: Try npm run build first
call npm run build
if %errorlevel% neq 0 (
    echo.
    echo       npm run build failed. Trying npx vite build...
    call npx vite build
    if %errorlevel% neq 0 (
        echo.
        echo ERROR: Build failed. Please check the error above.
        echo.
        echo Common fixes:
        echo   1. Make sure Node.js is installed: node --version
        echo   2. Try running: npm install --legacy-peer-deps
        echo      then run this script again.
        pause
        exit /b 1
    )
)

echo.
echo       Build successful!
echo.

:: ── Step 3: Verify dist was created ──────────────────────────
echo [3/4] Verifying build output...
if not exist "%DIST%\index.html" (
    echo ERROR: dist\index.html not found. Build may have failed.
    pause
    exit /b 1
)
if not exist "%DIST%\assets" (
    echo ERROR: dist\assets folder not found. Build may have failed.
    pause
    exit /b 1
)
echo       OK - dist folder created.
echo.

:: ── Step 4: Copy dist to Spring Boot static folder ───────────
echo [4/4] Copying build files to Spring Boot static folder...

:: Clear old static files (keep folder structure)
del /Q "%STATIC%\index.html" 2>nul
del /Q "%STATIC%\assets\*.*" 2>nul

:: Copy new build
xcopy /E /Y /I "%DIST%\*" "%STATIC%\" >nul
if %errorlevel% neq 0 (
    echo ERROR: Failed to copy files to static folder.
    echo        Try running this script as Administrator.
    pause
    exit /b 1
)

echo       OK - Files copied to static folder.
echo.

:: ── Done ─────────────────────────────────────────────────────
echo ============================================================
echo   DONE! Frontend successfully built and deployed.
echo ============================================================
echo.
echo   Next steps:
echo   1. Go to Eclipse
echo   2. Stop the running Spring Boot app (red square button)
echo   3. Start it again (Run As > Spring Boot App)
echo   4. Open browser and press Ctrl+Shift+R (hard refresh)
echo.
echo   Your changes will now be visible at:
echo   http://localhost:8080
echo.
pause
