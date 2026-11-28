@echo off
rem Stop and remove the Windows service "Reflux API Server" (RefluxAPIServer). Files in this folder are left as they are.
rem At the end, asks whether to stop starting the tray tool RefluxAPIManager.exe at logon too.
rem Run as administrator (right click, Run as administrator).
setlocal
set SVC=RefluxAPIServer
set RUNKEY=HKCU\Software\Microsoft\Windows\CurrentVersion\Run
set RUNVAL=RefluxAPIManager

net session >nul 2>&1
if errorlevel 1 (
  echo Please run this file as administrator.
  pause
  exit /b 1
)
sc query %SVC% >nul 2>&1
if errorlevel 1 (
  echo The service %SVC% is not registered.
  call :autostart
  pause
  exit /b 0
)
sc stop %SVC% >nul 2>&1
for /l %%i in (1,1,15) do (
  sc query %SVC% | find "STOPPED" >nul && goto :stopped
  timeout /t 1 /nobreak >nul
)
:stopped
sc delete %SVC%
echo.
echo Removed. Start Reflux.exe directly (or from a Startup shortcut) from now on.
call :autostart
pause
exit /b 0

rem Ask whether to remove the logon start of the tray tool (only when it is registered)
:autostart
reg query "%RUNKEY%" /v %RUNVAL% >nul 2>&1
if errorlevel 1 exit /b 0
echo.
echo The tray tool RefluxAPIManager.exe starts at logon.
choice /c YN /m "Stop starting it at logon"
if errorlevel 2 (
  echo Left as it is. You can turn it off later: right click the tray icon and uncheck the logon item near the bottom of the menu.
  exit /b 0
)
reg delete "%RUNKEY%" /v %RUNVAL% /f >nul
if errorlevel 1 (
  echo Could not remove it. Turn it off from the tray icon menu instead.
  exit /b 0
)
echo It no longer starts at logon. If it is running now, exit it from the tray icon menu.
exit /b 0
