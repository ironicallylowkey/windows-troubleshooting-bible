# WinDbg Crash Analysis (Minidumps)
1. Install **WinDbg (Preview)** from Microsoft Store.
2. Open `C:\Windows\Minidump\*.dmp` or `C:\Windows\MEMORY.DMP`.
3. Run `!analyze -v`.
4. Note `MODULE_NAME` and `Probably caused by` → driver/app to remediate.
5. Use `lmvm <driver.sys>` for version info; roll back or update the driver.
