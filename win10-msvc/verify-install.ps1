# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements.  See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership.  The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License.  You may obtain a copy of the License at
#
#   http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path -LiteralPath $_ -PathType Container })]
    [string] $InstallRoot,

    [string] $ReportPath = (Join-Path $PWD 'banaoffice-smoke-report.txt'),

    [ValidateRange(5, 180)]
    [int] $StartupTimeoutSeconds = 30
)

$ErrorActionPreference = 'Stop'
$InstallRoot = (Resolve-Path -LiteralPath $InstallRoot).Path
$ProgramDir = Join-Path $InstallRoot 'program'
$ProfileRoot = Join-Path $env:TEMP ('BanaOffice-Smoke-' + [guid]::NewGuid().ToString('N'))
$Results = [System.Collections.Generic.List[string]]::new()
$Failures = 0

function Add-Result([string] $Message) {
    $Results.Add(('{0:u} {1}' -f (Get-Date), $Message))
    Write-Host $Message
}

function Test-RequiredFile([string] $RelativePath) {
    $Path = Join-Path $InstallRoot $RelativePath
    if (Test-Path -LiteralPath $Path -PathType Leaf) {
        Add-Result "PASS file: $RelativePath"
    } else {
        Add-Result "FAIL missing file: $RelativePath"
        $script:Failures++
    }
}

try {
    Add-Result "BanaOffice installed-runtime smoke test"
    Add-Result "Install root: $InstallRoot"
    Add-Result "OS: $([System.Environment]::OSVersion.VersionString)"
    Add-Result "PowerShell: $($PSVersionTable.PSVersion)"

    foreach ($RelativePath in @(
        'program/soffice.exe',
        'program/swriter.exe',
        'program/scalc.exe',
        'program/simpress.exe'
    )) {
        Test-RequiredFile $RelativePath
    }

    $Soffice = Join-Path $ProgramDir 'soffice.exe'
    if (Test-Path -LiteralPath $Soffice -PathType Leaf) {
        New-Item -ItemType Directory -Path $ProfileRoot -Force | Out-Null

        foreach ($App in @(
            @{ Name = 'BanaWriter'; Argument = '--writer' },
            @{ Name = 'BanaSheets'; Argument = '--calc' },
            @{ Name = 'BanaSlides'; Argument = '--impress' }
        )) {
            $Profile = Join-Path $ProfileRoot $App.Name
            New-Item -ItemType Directory -Path $Profile -Force | Out-Null
            $ProfileUri = ([System.Uri]$Profile).AbsoluteUri
            $Arguments = @(
                $App.Argument,
                '--nologo',
                '--nodefault',
                "--env:UserInstallation=$ProfileUri"
            )

            Add-Result "START $($App.Name)"
            $Process = Start-Process -FilePath $Soffice -ArgumentList $Arguments -PassThru
            $Deadline = (Get-Date).AddSeconds($StartupTimeoutSeconds)
            $ObservedRunning = $false

            do {
                Start-Sleep -Milliseconds 500
                $Process.Refresh()
                if (-not $Process.HasExited) {
                    $ObservedRunning = $true
                    break
                }
            } while ((Get-Date) -lt $Deadline)

            if ($ObservedRunning) {
                Add-Result "PASS $($App.Name) process started (PID $($Process.Id))"
                Stop-Process -Id $Process.Id -Force -ErrorAction SilentlyContinue
            } elseif ($Process.ExitCode -eq 0) {
                Add-Result "PASS $($App.Name) launcher exited successfully"
            } else {
                Add-Result "FAIL $($App.Name) launcher exited with code $($Process.ExitCode)"
                $Failures++
            }
        }
    } else {
        Add-Result 'FAIL cannot run application checks: program/soffice.exe is missing'
        $Failures++
    }
}
catch {
    Add-Result "FAIL unexpected smoke-test error: $($_.Exception.Message)"
    $Failures++
}
finally {
    if (Test-Path -LiteralPath $ProfileRoot) {
        Remove-Item -LiteralPath $ProfileRoot -Recurse -Force -ErrorAction SilentlyContinue
    }

    $Results.Add("Failures: $Failures")
    $Results | Set-Content -LiteralPath $ReportPath -Encoding UTF8
    Write-Host "Report: $ReportPath"
}

if ($Failures -gt 0) {
    exit 1
}
exit 0
