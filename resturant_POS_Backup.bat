@echo off
:: ----------------------------
:: POS Backup - Local + Optional USB with user prompt
:: ----------------------------

:: Safe date format (YYYY-MM-DD)
for /f "tokens=2-4 delims=/ " %%a in ('date /t') do set today=%%c-%%a-%%b

:: Database info
set db_user=root
set db_name=restaurant_pos

:: Local backup folder
set local_backup=C:\backup

:: USB backup folder (change drive letter if needed)
set usb_backup=E:\POS_Backups

:: Create local backup folder if it does not exist
if not exist "%local_backup%" mkdir "%local_backup%"

:: Run mysqldump to create local backup
"C:\xampp\mysql\bin\mysqldump.exe" -u %db_user% %db_name% > "%local_backup%\pos_backup_%today%.sql"

echo Local backup completed at %local_backup%\pos_backup_%today%.sql
echo.

:: Prompt user to insert USB
echo Please insert USB stick if you want to backup to USB.
pause

:: Copy to USB if drive exists
if exist "%usb_backup%" (
    if not exist "%usb_backup%" mkdir "%usb_backup%"
    copy "%local_backup%\pos_backup_%today%.sql" "%usb_backup%"
    echo Backup copied to USB at %usb_backup%\pos_backup_%today%.sql
) else (
    echo USB drive not found. USB backup skipped.
)

:: Delete local backups older than 7 days
forfiles /p "%local_backup%" /s /m *.sql /d -7 /c "cmd /c del @path"

:: Delete USB backups older than 7 days (if USB exists)
if exist "%usb_backup%" (
    forfiles /p "%usb_backup%" /s /m *.sql /d -7 /c "cmd /c del @path"
)

echo.
echo All backup tasks completed for %today%
pause
