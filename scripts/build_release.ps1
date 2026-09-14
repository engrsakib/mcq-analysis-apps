$ErrorActionPreference = "Stop"

if (-not $env:JAVA_HOME) {
  $env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
}

Set-Location $PSScriptRoot\..

flutter clean
Push-Location android
.\gradlew.bat clean
Pop-Location
flutter pub get
flutter build appbundle --release --no-tree-shake-icons --android-skip-build-dependency-validation

Write-Host ""
Write-Host "Release bundle: build\app\outputs\bundle\release\app-release.aab"
