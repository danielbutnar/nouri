<#
.SYNOPSIS
  Creates Nouri's Android release signing key on this PC (Windows 10/11,
  built-in PowerShell; no Java or Android Studio needed).

.DESCRIPTION
  Android installs a new Nouri APK over the old one, keeping its data, only
  when both are signed with the same key. This script makes that key once:
  an RSA 4096 key with a self-signed certificate (CN=Nouri, valid 100 years),
  exported as a password-protected PKCS#12 file. It then walks you through
  saving it in your password manager and in GitHub, one value at a time on
  the clipboard:

    1. The key (a long text): your password manager, and the GitHub secret
       ANDROID_KEYSTORE_BASE64 in the android-release environment.
    2. Its password: the same two places, secret ANDROID_KEYSTORE_PASSWORD.
    3. The certificate fingerprint (not secret): the variable
       ANDROID_CERT_SHA256 in the same environment. CI refuses any APK
       signed with a different key.

  The key never leaves this PC except through what you paste. The script
  refuses to run if a key file already exists, so Nouri's key is never
  replaced by accident. The temporary copy in the Windows certificate store
  is deleted as soon as the file is written.

  Run it in PowerShell:
    powershell -ExecutionPolicy Bypass -File .\new-android-key.ps1

.PARAMETER OutDir
  Where to write nouri-release.pfx (default: a "Nouri Android key" folder on
  the Desktop).

.PARAMETER Test
  For CI only: no questions, no clipboard. Takes the password from the
  NOURI_TEST_KEY_PASSWORD environment variable and writes the key text and
  the fingerprint to files next to the key.
#>
param(
  [string]$OutDir = (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Nouri Android key'),
  [switch]$Test
)

$ErrorActionPreference = 'Stop'

function Step([string]$text) { Write-Host ''; Write-Host $text -ForegroundColor Cyan }

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$pfxPath = Join-Path $OutDir 'nouri-release.pfx'
if (Test-Path $pfxPath) {
  throw "A Nouri key already exists at $pfxPath. Nouri must keep using that key, so this script will not make another."
}

# A random 32-character password (letters and digits only, so it survives
# any copy and paste).
if ($Test) {
  $password = $env:NOURI_TEST_KEY_PASSWORD
  if (-not $password) { throw 'Set NOURI_TEST_KEY_PASSWORD for -Test.' }
} else {
  $alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnopqrstuvwxyz23456789'
  $rng = [Security.Cryptography.RandomNumberGenerator]::Create()
  $bytes = New-Object byte[] 32
  $rng.GetBytes($bytes)
  $password = -join ($bytes | ForEach-Object { $alphabet[$_ % $alphabet.Length] })
}

# The key and its self-signed certificate, made in the current user's store
# so Windows can export them, then removed from the store again.
$cert = New-SelfSignedCertificate -Type Custom -Subject 'CN=Nouri' -FriendlyName 'nouri' `
  -KeyAlgorithm RSA -KeyLength 4096 -HashAlgorithm SHA256 `
  -KeyUsage DigitalSignature -KeyExportPolicy Exportable `
  -NotAfter (Get-Date).AddYears(100) -CertStoreLocation 'Cert:\CurrentUser\My'
try {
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
  Set-Content -Path (Join-Path $OutDir 'key-base64.txt') -Value $keyText -NoNewline
  Set-Content -Path (Join-Path $OutDir 'fingerprint.txt') -Value $fingerprint -NoNewline
  Write-Host "Test key written to $pfxPath (fingerprint $fingerprint)"
  return
}

Write-Host ''
Write-Host "Nouri's Android key is made: $pfxPath" -ForegroundColor Green
Write-Host 'Next: three values, one at a time on the clipboard. Keep your password manager and GitHub open.'

Step '1 of 3: the KEY (a long text) is now on the clipboard.'
Set-Clipboard -Value $keyText
Write-Host '  a. Password manager: make a new secure note called "Nouri Android key" and paste it there.'
Write-Host '  b. GitHub, environment android-release: Add environment secret, name ANDROID_KEYSTORE_BASE64, paste.'
Read-Host '  Press Enter when both are saved'

Step '2 of 3: the PASSWORD is now on the clipboard.'
Set-Clipboard -Value $password
Write-Host '  a. Password manager: paste it into the same "Nouri Android key" note.'
Write-Host '  b. GitHub, same environment: Add environment secret, name ANDROID_KEYSTORE_PASSWORD, paste.'
Read-Host '  Press Enter when both are saved'

Step '3 of 3: the FINGERPRINT (not secret) is now on the clipboard.'
Set-Clipboard -Value $fingerprint
Write-Host "  $fingerprint"
Write-Host '  a. Password manager: paste it into the same note too.'
Write-Host '  b. GitHub, same environment: Add environment variable, name ANDROID_CERT_SHA256, paste.'
Read-Host '  Press Enter when both are saved'

Set-Clipboard -Value ' '
Step 'Done. The clipboard is cleared.'
Write-Host "Your password manager note is the backup. Once you have checked it holds all three values,"
Write-Host "you can delete the folder $OutDir."
