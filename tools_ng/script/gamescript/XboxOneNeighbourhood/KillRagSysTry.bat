@echo off
tasklist | find /I "rag.exe" > NUL
IF %ERRORLEVEL% EQU 0 (
                taskkill /F /IM rag.exe /T 
)
tasklist | find /I "ragApp.exe" > NUL
IF %ERRORLEVEL% EQU 0 (
                taskkill /F /IM ragApp.exe /T 
)
tasklist | find /I "SysTrayRfs.exe" > NUL
IF %ERRORLEVEL% EQU 0 (
                taskkill /F /IM SysTrayRfs.exe /T 
)

