@echo off
net stop spooler
del /q /f %WINDIR%\System32\spool\PRINTERS\*.*
net start spooler
echo Print spooler cleared.
