# Коммиты по неделям и push на GitHub.
$ErrorActionPreference = 'Continue'
[Console]::OutputEncoding = [Text.Encoding]::UTF8
Set-Location (Split-Path $PSScriptRoot -Parent)

$steps = @(
    @{ m = 'Week 8: Firebase Auth (email + Google), Firestore favorites sync, security rules, FCM push';
       p = @('lib/firebase_options.dart', 'lib/core/services/firebase_bootstrap.dart',
             'lib/core/services/push_notification_service.dart', 'lib/core/services/app_config.dart',
             'lib/domain/entities/app_user.dart', 'lib/domain/repositories/auth_repository.dart',
             'lib/domain/repositories/user_data_repository.dart',
             'lib/data/repositories/firebase_auth_repository.dart',
             'lib/data/repositories/local_auth_repository.dart',
             'lib/data/repositories/auth_repository_impl.dart',
             'lib/data/repositories/firestore_user_data_repository.dart',
             'lib/data/datasources/local/auth_local_data_source.dart',
             'lib/presentation/auth', 'lib/presentation/favorites/favorites_cubit.dart',
             'lib/core/error', 'lib/main.dart', 'lib/app.dart',
             'firestore.rules', 'firebase.json', 'pubspec.yaml', 'pubspec.lock') },
    @{ m = 'Week 9: Google Maps with nearby grocery stores (Overpass API), geolocation and permissions';
       p = @('lib/domain/entities/store.dart', 'lib/domain/repositories/stores_repository.dart',
             'lib/data/datasources/remote/overpass_api.dart',
             'lib/data/datasources/native/location_data_source.dart',
             'lib/data/repositories/stores_repository_impl.dart', 'lib/presentation/stores',
             'lib/presentation/home/home_shell.dart', 'lib/core/router', 'web/index.html',
             'ios/Runner/Info.plist', 'android/app/src/main/AndroidManifest.xml') },
    @{ m = 'Week 11: camera barcode scanner, custom Kotlin MethodChannel (device info, battery)';
       p = @('lib/presentation/scanner', 'lib/presentation/home/dashboard_screen.dart',
             'lib/domain/entities/device_info.dart', 'lib/data/datasources/native/device_info_channel.dart',
             'android/app/src/main/kotlin', 'lib/presentation/settings', 'lib/core/l10n',
             'lib/core/di') },
    @{ m = 'Week 12: GitHub Actions CI - format, analyze, tests with coverage, APK artifact';
       p = @('.github') },
    @{ m = 'Week 13: unit, widget and integration tests, coverage script';
       p = @('test', 'integration_test', 'tool/coverage.ps1', 'COVERAGE.bat', 'tool/check.ps1') },
    @{ m = 'Week 14: release signing, R8/obfuscation, Crashlytics, icon, splash, store materials';
       p = @('android', 'assets', 'lib/core/services/crash_reporter.dart', 'BUILD_RELEASE.bat',
             'docs/store', 'docs/app_store.md') },
    @{ m = 'Docs: README, setup guide, weekly status';
       p = @('.') }
)

# Если есть tool\commit_message.txt — один коммит с этим сообщением.
$msgFile = Join-Path $PSScriptRoot 'commit_message.txt'
if (Test-Path $msgFile) {
    $steps = @(@{ m = (Get-Content $msgFile -Raw -Encoding UTF8).Trim(); p = @('.') })
    Remove-Item $msgFile
}

foreach ($step in $steps) {
    git add -- $step.p 2>$null
    git diff --cached --quiet
    if ($LASTEXITCODE -ne 0) {
        git commit -q -m $step.m
        Write-Host "OK: $($step.m)" -ForegroundColor Green
    }
}

git push
if ($LASTEXITCODE -eq 0) {
    Write-Host "`nГотово: всё отправлено на GitHub." -ForegroundColor Green
} else {
    Write-Host "`nPush не прошёл — скинь скрин Claude." -ForegroundColor Yellow
}
git log --oneline -n 10
