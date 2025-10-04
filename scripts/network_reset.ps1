# Requires: Run as Administrator
Write-Host "Resetting TCP/IP and Winsock..."
ipconfig /flushdns
netsh int ip reset
netsh winsock reset
Write-Host "Rebooting in 5 seconds..."
Start-Sleep -Seconds 5
shutdown /r /t 0
