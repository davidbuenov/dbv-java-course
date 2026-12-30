# =============================================================================
# dbv-java-course — Fase 0: crea el MSIX, lo instala y pasa la autoprueba dentro de él
# Copyright (c) 2026 David Bueno Vallejo
# Licensed under the MIT License. See LICENSE for details.
# Built with dbv-specs-ops · https://github.com/davidbuenov/dbv-specs-ops
# =============================================================================
# Solo para el equipo desechable de CI: instala un certificado de prueba en el sistema. @spec REQ-08, RNF-05
$ErrorActionPreference = 'Stop'
$PSNativeCommandUseErrorActionPreference = $true
if (-not $env:CI) { throw 'Este script instala un certificado de prueba: solo se ejecuta en CI.' }

$salida = New-Item -ItemType Directory -Force "$PWD\salida"
$paquete = New-Item -ItemType Directory -Force "$salida\paquete"
Copy-Item src-tauri\target\release\dbv-java-fase0.exe $paquete
Copy-Item -Recurse src-tauri\recursos\java "$paquete\java"
Copy-Item msix\AppxManifest.xml $paquete
Copy-Item src-tauri\icons\128x128.png "$paquete\logo.png"

$sdk = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\10.*\x64\makeappx.exe" | Sort-Object { [version]$_.Directory.Parent.Name } | Select-Object -Last 1
$msix = "$salida\fase0.msix"
& $sdk.FullName pack /d $paquete /p $msix /o | Select-Object -Last 2

$cert = New-SelfSignedCertificate -Type Custom -Subject 'CN=dbv-fase0-prueba' -KeyUsage DigitalSignature -CertStoreLocation Cert:\CurrentUser\My -TextExtension @('2.5.29.37={text}1.3.6.1.5.5.7.3.3', '2.5.29.19={text}')
Export-Certificate -Cert $cert -FilePath "$salida\prueba.cer" | Out-Null
Import-Certificate -FilePath "$salida\prueba.cer" -CertStoreLocation Cert:\LocalMachine\TrustedPeople | Out-Null
& "$($sdk.DirectoryName)\signtool.exe" sign /fd SHA256 /sha1 $cert.Thumbprint $msix
Add-AppxPackage $msix

$mb = (Get-Item $msix).Length / 1MB
"MSIX: {0:N1} MB" -f $mb
if ($mb -gt 100) { throw 'El MSIX supera 100 MB (RNF-05)' }

$informe = "$salida\msix.json"
$app = Start-Process "$env:LOCALAPPDATA\Microsoft\WindowsApps\dbv-java-fase0.exe" -ArgumentList '--autoprueba', "`"$informe`"" -PassThru
foreach ($i in 1..60) { if (Test-Path $informe) { break }; Start-Sleep 1 }
Start-Sleep 1
Get-Content $informe -Encoding utf8
$r = Get-Content $informe -Raw -Encoding utf8 | ConvertFrom-Json
if (-not $r.ok) { throw 'La autoprueba ha fallado dentro del MSIX' }
if ($r.java_usado -notlike '*WindowsApps*') { throw "Java no se ha ejecutado desde el paquete instalado: $($r.java_usado)" }
