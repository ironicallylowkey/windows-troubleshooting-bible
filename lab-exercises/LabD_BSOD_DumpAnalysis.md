# Lab D – BSOD Dump Analysis
1. Enable Driver Verifier on non-production device (`verifier /standard /all`).
2. Reproduce; open minidump in WinDbg; run `!analyze -v`.
3. Identify the faulty driver; roll back/update; disable verifier (`verifier /reset`).
