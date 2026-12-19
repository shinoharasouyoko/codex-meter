# Test the shipped resolver with synthetic Store manifests, without starting the app.
$ErrorActionPreference = 'Stop'
$resolver = Join-Path $PSScriptRoot '..\src-tauri\resources\resolve-codex-install.ps1'
function Get-AppxPackage {
  param($Name)
  if ($Name -eq 'OpenAI.Codex') {
    [pscustomobject]@{ Name=$Name; InstallLocation=$PSScriptRoot; PackageFullName='test'; PackageFamilyName='test'; SignatureKind='Store' }
  }
}
function Get-AppxPackageManifest {
  param($Package)
  @{Package=@{Applications=@{Application=$apps}}}
}
function Test-Path { param($LiteralPath, $PathType) return $true }
$main = @{Id='App'; Executable='app/ChatGPT.exe'}
$secondary = @{Id='Skydive'; Executable='app/ChatGPT.exe'; Parameters='--open-skydive'}
foreach ($apps in @(@($main), @($secondary,$main), @($main,$secondary))) {
  $result = & $resolver | ConvertFrom-Json
  if ($result.appUserModelId -cne 'test!App') { throw 'Expected the main App entry' }
}
foreach ($apps in @(@($main,$main), @($secondary,$secondary), @($secondary,@{Id='App';Executable='app/ChatGPT.exe';Parameters='--other'}))) {
  try { & $resolver; throw 'Accepted an ambiguous manifest' }
  catch { if ($_.Exception.Message -notmatch 'invalid or ambiguous') { throw } }
}
Write-Host 'All six manifest checks passed.'
