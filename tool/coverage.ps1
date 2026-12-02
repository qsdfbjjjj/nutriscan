# Неделя 13: flutter test --coverage и подсчёт процента покрытия (без lcov/genhtml).
[Console]::OutputEncoding = [Text.Encoding]::UTF8
Set-Location (Split-Path $PSScriptRoot -Parent)
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
            [Environment]::GetEnvironmentVariable('Path', 'User') + ';C:\src\flutter\bin'

flutter test --coverage
$lines = Get-Content coverage\lcov.info
$total = ($lines | Where-Object { $_ -like 'LF:*' } | ForEach-Object { [int]$_.Substring(3) } | Measure-Object -Sum).Sum
$hit   = ($lines | Where-Object { $_ -like 'LH:*' } | ForEach-Object { [int]$_.Substring(3) } | Measure-Object -Sum).Sum
$pct = [math]::Round(100 * $hit / $total, 1)
Write-Host "`nПокрытие кода: $pct% ($hit из $total строк)" -ForegroundColor Green
"Покрытие кода: $pct% ($hit из $total строк), $(Get-Date)" | Set-Content tool\coverage_result.txt -Encoding UTF8
