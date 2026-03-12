@echo off
color 0a
:: Check for admin rights
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrative privileges...
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

cls
color 0A

echo(
echo  1. User Account Control
echo  2. Pointer Changer
echo  3. Drive Letter Changer
echo  4. Create Local User
echo  5. StartUp Apps
echo  6. Restart To Bios
echo  7. Zminimizer
echo  8. Sceduled Shutdown
echo  9. Cancel
echo(

choice /c 123456789 /n >nul
set "opt=%errorlevel%"

if "%opt%"=="1" goto user_account_control
if "%opt%"=="2" goto pointer_changer
if "%opt%"=="3" goto drive_letter_changer
if "%opt%"=="4" goto create__user
if "%opt%"=="5" goto StartUp_Apps
if "%opt%"=="6" goto Restart_to_Firmware/Bios
if "%opt%"=="7" goto Zminimizer
if "%opt%"=="8" goto Sceduled_Shutdown
if "%opt%"=="9" goto end


:user_account_control
cls
color 0C
echo Opening User Account Control settings...
timeout /t 1 /nobreak >nul
start "" "C:\Windows\System32\UserAccountControlSettings.exe"
goto end

:pointer_changer
cls
color 0A
echo Opening Accessibility > Mouse Pointer and Touch...
timeout /t 1 /nobreak >nul
start "" "ms-settings:easeofaccess-mousepointer"
goto end

:drive_letter_changer
cls
color 0A
echo Drive Letter Changer:
echo.
echo Detecting volumes...

for /f "usebackq delims=" %%A in (`powershell -NoProfile -Command "Get-Volume | Where-Object DriveLetter -NE $null | ForEach-Object { '{0}: - {1}' -f $_.DriveLetter, $_.FileSystemLabel }"`) do (
    echo %%A
)

echo.
set /p drv="Enter current drive letter to change (without colon): "
set /p newdrv="Enter new drive letter to assign (without colon): "

echo.
echo Changing drive letter %drv% to %newdrv%...

powershell -NoProfile -Command ^
    "$drv='%drv%'; $newdrv='%newdrv%';" ^
    "try {Get-Partition -DriveLetter $drv | Set-Partition -NewDriveLetter $newdrv -ErrorAction Stop; Write-Output 'Success'} catch {Write-Output 'Failed'}" > "%temp%\dl_result.txt"

set /p result=<"%temp%\dl_result.txt"

if /i "%result%"=="Success" (
    echo Drive letter changed successfully.
) else (
    echo Failed to change drive letter. Make sure you run this script as Administrator.
)

del "%temp%\dl_result.txt" >nul 2>&1
pause
goto end

:Restart_to_Firmware/Bios
cls
color 0A
shutdown /r /fw /t 0
exit
:create__user
cls
color 0A

:: Check for administrative privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo This script requires administrative privileges. Relaunching as administrator...
    echo.
    powershell -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

title Create and Configure New User
echo ============================================
echo          Create a Local User Account
echo ============================================

:: Prompt for the username
set /p "username=Enter the new user's username: "
if "%username%"=="" (
    echo Username cannot be empty. Exiting...
    pause
    goto end
)

:: Prompt for the password
set /p "password=Enter the new user's password (leave blank for no password): "

:: Check if the user already exists
net user "%username%" >nul 2>&1
if %errorlevel%==0 (
    echo.
    echo The account "%username%" already exists.
    set /p "overwrite=Do you want to continue configuring this existing user? (Y/N): "
    if /i not "%overwrite%"=="Y" (
        echo Exiting...
        pause
        goto end
    )
) else (
    :: Create the new user
    if "%password%"=="" (
        net user "%username%" /add
    ) else (
        net user "%username%" "%password%" /add
    )
)

:: Ask if the user should be an administrator
set /p "isAdmin=Should this user be an Administrator? (Y/N): "
set "isAdmin=%isAdmin:~0,1%"
setlocal enabledelayedexpansion
set "isAdmin=!isAdmin:A=a!"
set "isAdmin=!isAdmin:Y=y!"
endlocal & set "isAdmin=%isAdmin%"

if /i "%isAdmin%"=="y" (
    net localgroup Administrators "%username%" /add
    set "userType=Administrator"
) else (
    set "userType=Standard User"
)

:: Check if everything succeeded
if errorlevel 1 (
    echo Failed to create the user or modify group membership.
    pause
    goto end
)

echo.
echo User "%username%" has been successfully configured as a %userType%.

:: Completion
pause

:end
exit /b

:Zminimizer
powershell -command "(New-Object -ComObject Shell.Application).MinimizeAll()"
exit



:StartUp_Apps
color 0A
start taskmgr /0 /startup
exit

:Sceduled_Shutdown
color 0A
title Shutdown Timer
echo Enter Shutdown Timer(Seconds)
set /p time= 
%windir%\System32\shutdown.exe /s /t %time%
exit


:end
exit
