# Profile .bak fixer (use with caution). Run as Admin.
$regPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\ProfileList"
Get-ChildItem $regPath | ForEach-Object {
    $bak = Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue
    if ($_.PSChildName -like "*.bak") {
        Write-Host "Found .bak SID: $($_.PSChildName)"
    }
}
Write-Host "Open regedit and follow manual .bak procedure outlined in the docs."
