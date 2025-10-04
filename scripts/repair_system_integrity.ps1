# Requires: Run as Administrator
sfc /scannow
DISM /Online /Cleanup-Image /RestoreHealth
