<#
.SYNOPSIS
  Creates Nouri's Android release signing key on this PC (Windows 10/11,
  built-in Windows PowerShell; no Java or Android Studio needed).

.DESCRIPTION
  Android installs a new Nouri APK over the old one, keeping its data, only
  when both are signed with the same key. This script makes that key once:
  an RSA 4096 key with a self-signed certificate (CN=Nouri, valid 100 years),
  exported as a password-protected PKCS#12 file. It then walks you through
  saving it in your password manager and in GitHub, one value at a time on
  the clipboard:

    1. The key (a long text): your password manager, and the secret
       ANDROID_KEYSTORE_BASE64 of the android-release environment.
    2. Its password: the same two places, secret ANDROID_KEYSTORE_PASSWORD.
    3. The certificate fingerprint (not secret): the variable
       ANDROID_CERT_SHA256 of the same environment. CI refuses any APK
       signed with a different key.

  The key and the password are put on the clipboard marked "not for
  clipboard history, not for the cloud clipboard", so Windows does not keep
  or sync them, and the clipboard is cleared at the end (also if you stop
  the script). The key file is written to a folder under %LOCALAPPDATA%,
  which OneDrive does not sync. The temporary copy in the Windows
  certificate store is deleted as soon as the file is written.

  If you stop before all three values are saved, delete the folder the
  script names and run it again. Once GitHub has built Nouri with a key,
  never make another one.

  Run it in PowerShell:
    powershell -ExecutionPolicy Bypass -File .\new-android-key.ps1

.PARAMETER OutDir
  Where to write nouri-release.pfx (default: %LOCALAPPDATA%\Nouri Android key).

.PARAMETER Test
  For CI only: no questions, no clipboard. Takes the password from the
  NOURI_TEST_KEY_PASSWORD environment variable and writes the key text, the
  fingerprint and the private key's file name next to the key.
#>
param(
  [string]$OutDir = (Join-Path $env:LOCALAPPDATA 'Nouri Android key'),
  [switch]$Test
)

$ErrorActionPreference = 'Stop'

if ($ExecutionContext.SessionState.LanguageMode -ne 'FullLanguage') {
  throw "Windows is running this script in restricted mode ($($ExecutionContext.SessionState.LanguageMode)). Run 'Unblock-File .\new-android-key.ps1' in the script's folder, then run it again."
}

function Step([string]$text) { Write-Host ''; Write-Host $text -ForegroundColor Cyan }

# Puts a secret on the clipboard with the formats Windows documents for
# "keep out of clipboard history and the cloud clipboard".
function Set-SecretClipboard([string]$text) {
  Add-Type -AssemblyName System.Windows.Forms
  $data = New-Object System.Windows.Forms.DataObject
  $data.SetData([System.Windows.Forms.DataFormats]::UnicodeText, $text)
  foreach ($format in 'CanIncludeInClipboardHistory', 'CanUploadToCloudClipboard') {
    $data.SetData($format, (New-Object IO.MemoryStream (, [byte[]](0, 0, 0, 0))))
  }
  $data.SetData('ExcludeClipboardContentFromMonitorProcessing', (New-Object IO.MemoryStream (, [byte[]](0))))
  [System.Windows.Forms.Clipboard]::SetDataObject($data, $true)
}

function Clear-SecretClipboard {
  try { Add-Type -AssemblyName System.Windows.Forms; [System.Windows.Forms.Clipboard]::Clear() } catch { }
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$pfxPath = Join-Path $OutDir 'nouri-release.pfx'
if (Test-Path -LiteralPath $pfxPath) {
  throw @"
A Nouri key already exists at $pfxPath.
- If you stopped before saving all three values in your password manager and GitHub, delete the folder
  $OutDir
  and run this script again.
- If GitHub has already built Nouri with this key, keep it: Nouri must always use the same key.
"@
}

# A random 32-character password: letters and digits only (no look-alikes),
# so it survives any copy and paste. Rejection sampling keeps every
# character equally likely.
if ($Test) {
  $password = $env:NOURI_TEST_KEY_PASSWORD
  if (-not $password) { throw 'Set NOURI_TEST_KEY_PASSWORD for -Test.' }
} else {
  $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'
  $limit = 256 - (256 % $alphabet.Length)
  $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
  $one = New-Object byte[] 1
  $chars = New-Object System.Collections.Generic.List[char]
  while ($chars.Count -lt 32) {
    $rng.GetBytes($one)
    if ($one[0] -lt $limit) { $chars.Add($alphabet[$one[0] % $alphabet.Length]) }
  }
  $password = -join $chars
}

# The key and its self-signed certificate, made in the current user's store
# so Windows can export them, then removed from the store again (with the
# private key file).
$cert = New-SelfSignedCertificate -Type Custom -Subject 'CN=Nouri' -FriendlyName 'nouri' `
  -KeyAlgorithm RSA -KeyLength 4096 -HashAlgorithm SHA256 `
  -KeyUsage DigitalSignature -KeyExportPolicy Exportable `
  -NotAfter (Get-Date).AddYears(100) -CertStoreLocation 'Cert:\CurrentUser\My'
$keyName = $null
try {
  try { $keyName = [Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert).Key.UniqueName } catch { }
  $secure = ConvertTo-SecureString $password -AsPlainText -Force
  Export-PfxCertificate -Cert $cert -FilePath $pfxPath -Password $secure -CryptoAlgorithmOption AES256_SHA256 | Out-Null
} finally {
  Remove-Item -Path "Cert:\CurrentUser\My\$($cert.Thumbprint)" -DeleteKey
}

# The certificate's SHA-256 fingerprint, as apksigner prints it.
$sha = [Security.Cryptography.SHA256]::Create()
$fingerprint = -join ($sha.ComputeHash($cert.RawData) | ForEach-Object { $_.ToString('x2') })
$keyText = [Convert]::ToBase64String([IO.File]::ReadAllBytes($pfxPath))

if ($Test) {
  Set-Content -LiteralPath (Join-Path $OutDir 'key-base64.txt') -Value $keyText -NoNewline
  Set-Content -LiteralPath (Join-Path $OutDir 'fingerprint.txt') -Value $fingerprint -NoNewline
  Set-Content -LiteralPath (Join-Path $OutDir 'private-key-name.txt') -Value "$keyName" -NoNewline
  Write-Host "Test key written to $pfxPath (fingerprint $fingerprint)"
  return
}

try {
  Write-Host ''
  Write-Host "Nouri's Android key is made: $pfxPath" -ForegroundColor Green
  Write-Host 'Next: three values, one at a time on the clipboard. Keep your password manager and the GitHub environment page open.'

  Step '1 of 3: the KEY (a long text) is now on the clipboard.'
  Set-SecretClipboard $keyText
  Write-Host '  a. Password manager: make a new secure note called "Nouri Android key" and paste it there.'
  Write-Host "     (If the note is too short for it, attach the file $pfxPath to the note instead.)"
  Write-Host '  b. GitHub, environment android-release > Environment secrets > Add environment secret:'
  Write-Host '     name ANDROID_KEYSTORE_BASE64, paste.'
  Read-Host '  Press Enter when both are saved'

  Step '2 of 3: the PASSWORD is now on the clipboard.'
  Set-SecretClipboard $password
  Write-Host '  a. Password manager: paste it into the same "Nouri Android key" note.'
  Write-Host '  b. GitHub, same page > Add environment secret: name ANDROID_KEYSTORE_PASSWORD, paste.'
  Read-Host '  Press Enter when both are saved'

  Step '3 of 3: the FINGERPRINT (not secret) is now on the clipboard.'
  Set-Clipboard -Value $fingerprint
  Write-Host "  $fingerprint"
  Write-Host '  a. Password manager: paste it into the same note too.'
  Write-Host '  b. GitHub, same page > Environment variables > Add environment variable:'
  Write-Host '     name ANDROID_CERT_SHA256, paste.'
  Read-Host '  Press Enter when both are saved'

  Step 'Done.'
  Write-Host 'The password manager note is your backup. Once you have checked that it holds all three values,'
  Write-Host "you can delete the folder $OutDir."
} finally {
  Clear-SecretClipboard
}
