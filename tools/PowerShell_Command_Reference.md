# PowerShell Command Reference
- `Get-EventLog -LogName System -Newest 200 | ? {$_.EntryType -eq 'Error'}`
- `Get-Process | Sort -desc CPU | Select -First 10 Name, CPU`
- `Test-Connection -TargetName 8.8.8.8 -Count 4`
- `Resolve-DnsName microsoft.com`
- `Get-NetAdapter | ft Name, Status, LinkSpeed`
