# Force Windows Update scan, download, and install (user-initiated)
usoclient startscan
Start-Sleep -s 5
usoclient startdownload
Start-Sleep -s 5
usoclient startinstall
