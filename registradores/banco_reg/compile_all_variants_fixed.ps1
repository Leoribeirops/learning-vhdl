param(
    [string]$SourceDir = "",
    [string]$OutDir = "",
    [string]$QuartusBin = "C:\altera\13.0sp1\quartus\bin64",  # D:\altera_lite\25.1std\quartus\bin64
    [string]$Family = "Cyclone II", # V
    [string]$Device = "EP2C35F672C6",
    [string]$Filter = "*.vhd",
    [ValidateSet("Analysis", "Full")]
    [string]$Mode = "Analysis",
    [switch]$DryRun
)

# ============================================================
# Batch compiler for VHDL variants using Quartus Prime
# Corrected version for Windows/PowerShell + Quartus TBB issue
# ============================================================

$ErrorActionPreference = "Stop"

# Fix for Quartus/oneTBB message on Windows:
# TBBmalloc: skip allocation functions replacement in ucrtbase.dll
# This applies to the current PowerShell process and child processes.
$env:TBB_MALLOC_DISABLE_REPLACEMENT = "1"

$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { (Get-Location).Path }

if ([string]::IsNullOrWhiteSpace($SourceDir)) {
    $defaultVariantsDir = Join-Path $ScriptDir "M_AxPPA_variants"

    if (Test-Path -LiteralPath $defaultVariantsDir) {
        $SourceDir = $defaultVariantsDir
    } else {
        $SourceDir = $ScriptDir
    }
}

if ([string]::IsNullOrWhiteSpace($OutDir)) {
    $OutDir = Join-Path $ScriptDir "quartus_batch_runs"
}

$quartusMap = Join-Path $QuartusBin "quartus_map.exe"
$quartusSh  = Join-Path $QuartusBin "quartus_sh.exe"

if (-not (Test-Path -LiteralPath $SourceDir)) {
    throw "SourceDir not found: $SourceDir"
}

if ($Mode -eq "Analysis" -and -not (Test-Path -LiteralPath $quartusMap)) {
    throw "quartus_map.exe not found: $quartusMap"
}

if ($Mode -eq "Full" -and -not (Test-Path -LiteralPath $quartusSh)) {
    throw "quartus_sh.exe not found: $quartusSh"
}

New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$results = New-Object System.Collections.Generic.List[object]
$files = Get-ChildItem -LiteralPath $SourceDir -Filter $Filter -File | Sort-Object Name

if ($files.Count -eq 0) {
    Write-Warning "No files found in SourceDir using filter '$Filter': $SourceDir"
    Write-Host "Nothing to compile."
    exit 0
}

Write-Host ""
Write-Host "==============================================="
Write-Host "Quartus batch run"
Write-Host "==============================================="
Write-Host "SourceDir : $SourceDir"
Write-Host "OutDir    : $OutDir"
Write-Host "QuartusBin: $QuartusBin"
Write-Host "Family    : $Family"
Write-Host "Device    : $Device"
Write-Host "Filter    : $Filter"
Write-Host "Mode      : $Mode"
Write-Host "DryRun    : $DryRun"
Write-Host "TBB Fix   : TBB_MALLOC_DISABLE_REPLACEMENT=$env:TBB_MALLOC_DISABLE_REPLACEMENT"
Write-Host "Files     : $($files.Count)"
Write-Host "==============================================="
Write-Host ""

foreach ($file in $files) {
    $entity  = [System.IO.Path]::GetFileNameWithoutExtension($file.Name)
    $projDir = Join-Path $OutDir $entity
    $qpf     = Join-Path $projDir "$entity.qpf"
    $qsf     = Join-Path $projDir "$entity.qsf"
    $log     = Join-Path $projDir "$entity.$($Mode.ToLower()).log"

    New-Item -ItemType Directory -Force -Path $projDir | Out-Null

    @(
        "PROJECT_REVISION = `"$entity`""
    ) | Set-Content -LiteralPath $qpf -Encoding ASCII

    @(
        "set_global_assignment -name FAMILY `"$Family`"",
        "set_global_assignment -name DEVICE $Device",
        "set_global_assignment -name TOP_LEVEL_ENTITY $entity",
        "set_global_assignment -name VHDL_FILE `"$($file.FullName.Replace('\', '/'))`"",
        "set_global_assignment -name PROJECT_OUTPUT_DIRECTORY output_files"
    ) | Set-Content -LiteralPath $qsf -Encoding ASCII

    Write-Host "[$Mode] $entity"

    if ($DryRun) {
        $results.Add([pscustomobject]@{
            Entity     = $entity
            File       = $file.FullName
            Status     = "DRY_RUN"
            ExitCode   = ""
            FirstError = ""
            Log        = $log
        })
        continue
    }

    $exitCode = $null

    Push-Location $projDir
    try {
        if ($Mode -eq "Analysis") {
            # Use cmd.exe to avoid PowerShell stopping on native stderr messages.
            $cmd = "`"$quartusMap`" `"$entity`" --read_settings_files=on --write_settings_files=off > `"$log`" 2>&1"
            cmd.exe /s /c $cmd
        } else {
            # Full Quartus compilation flow.
            $cmd = "`"$quartusSh`" --flow compile `"$entity`" > `"$log`" 2>&1"
            cmd.exe /s /c $cmd
        }

        $exitCode = $LASTEXITCODE
    } catch {
        $exitCode = -1

        $exceptionLog = @()
        $exceptionLog += ""
        $exceptionLog += "============================================================"
        $exceptionLog += "PowerShell exception while running Quartus"
        $exceptionLog += "============================================================"
        $exceptionLog += $_.Exception.Message

        Add-Content -LiteralPath $log -Value $exceptionLog -Encoding UTF8
    } finally {
        Pop-Location
    }

    $firstError = ""

    if (Test-Path -LiteralPath $log) {
        $match = Select-String -LiteralPath $log -Pattern "^Error|Error \(" -ErrorAction SilentlyContinue |
            Select-Object -First 1

        if ($match) {
            $firstError = $match.Line
        }
    }

    $status = if ($exitCode -eq 0) { "PASS" } else { "FAIL" }

    $results.Add([pscustomobject]@{
        Entity     = $entity
        File       = $file.FullName
        Status     = $status
        ExitCode   = $exitCode
        FirstError = $firstError
        Log        = $log
    })
}

$csv = Join-Path $OutDir "summary_$($Mode.ToLower()).csv"
$results | Export-Csv -LiteralPath $csv -NoTypeInformation -Encoding UTF8

Write-Host ""
$results | Format-Table Entity, Status, ExitCode, FirstError -AutoSize

Write-Host ""
Write-Host "Summary saved to: $csv"
Write-Host ""
