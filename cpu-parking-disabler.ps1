<#PSScriptInfo

.VERSION 0.0.0

.GUID 3c68d1e3-ff2b-4cc2-b7c1-6c384c72cd0d

.AUTHOR vadyaravadim

.COMPANYNAME

.COPYRIGHT Copyright (c) 2025 vadyaravadim

.TAGS Windows Windows10 Windows11 Gaming CPU CoreParking PowerPlan Performance Latency Stutter Tweak PSEdition_Desktop PSEdition_Core

.LICENSEURI https://github.com/vadyaravadim/cpu-parking-disabler/blob/main/LICENSE

.PROJECTURI https://github.com/vadyaravadim/cpu-parking-disabler

.ICONURI

.EXTERNALMODULEDEPENDENCIES

.REQUIREDSCRIPTS

.EXTERNALSCRIPTDEPENDENCIES

.RELEASENOTES https://github.com/vadyaravadim/cpu-parking-disabler/releases

.PRIVATEDATA

#>

<#
.SYNOPSIS
    Disables CPU core parking and sets Energy Performance Preference to maximum performance.

.DESCRIPTION
    Shows how many cores Windows has parked right now and the four power
    settings behind it, then sets Core Parking Min Cores (CPMINCORES /
    CPMINCORES1) to 100 and Energy Performance Preference (PERFEPP / PERFEPP1)
    to 0 on the active power scheme, for AC and DC, and shows the parked-core
    count again so the effect is visible on screen. On Balanced and the plans
    based on it, the same four values also go into the Best performance power
    mode: while a mode is on, Windows puts its own values on top of the plan's.

    Supports hybrid Intel CPUs with E-cores, 12th gen and newer (separate
    P-core/E-core settings), and non-hybrid CPUs (AMD Ryzen, older Intel), where
    Windows ignores the Class 1 (P-core) settings. X3D Ryzens with 3D V-Cache on
    one of their two CCDs (7900X3D, 7950X3D, 9900X3D, 9950X3D, and the laptop
    7945HX3D and 9955HX3D) get a warning and a prompt first: in
    Windows Game Mode, which the Xbox Game Bar turns on when it detects a game,
    AMD's chipset driver parks the other CCD so the game stays on the cache.
    This script has not been tested on these CPUs: if it keeps that CCD awake,
    games can run slower. The 9950X3D2, with 3D V-Cache on both CCDs, gets a
    note only. So do the Ryzen 9 CPUs without V-Cache on which AMD's driver can
    park a CCD in Game Mode too, such as the 9950X and the laptop 7945HX and
    9955HX.

    The previous values are written to parking_undo_<stamp>.json next to the
    script before anything changes; -Undo puts back the values you had set
    yourself and returns the rest to Windows' default. The script relaunches
    itself as Administrator when needed.

.PARAMETER Status
    Show the parked-core count, the power mode and the current settings,
    change nothing. Does not need Administrator rights.

.PARAMETER Undo
    Put back what the newest parking_undo_*.json next to the script recorded:
    a value you had set yourself is written back, and a setting that was
    following Windows' default goes back to that default. Files are per-run
    snapshots: after several runs, -Undo once per run, newest to oldest - only
    the oldest holds the original state.

.EXAMPLE
    .\cpu-parking-disabler.ps1

    Double-click Run.bat, or right-click this file > Run with PowerShell.
    No parameters needed - it elevates itself.

.EXAMPLE
    .\cpu-parking-disabler.ps1 -Status

.EXAMPLE
    .\cpu-parking-disabler.ps1 -Undo

.LINK
    https://github.com/vadyaravadim/cpu-parking-disabler
#>
[CmdletBinding()]
param(
    [switch]$Status,
    [switch]$Undo,
    [switch]$Elevated   # internal: set by the self-elevation relaunch
)

# Keep the self-elevated window open so the user can read the output.
function Wait-IfElevatedWindow {
    if ($Elevated) { Read-Host "Press Enter to close" | Out-Null }
}

# Without this, an unhandled error closes the self-elevated window before
# the user can read the message.
trap {
    Write-Host "ERROR: $_" -ForegroundColor Red
    Wait-IfElevatedWindow
    # Under `irm | iex` this runs inside the user's own session, where `exit`
    # would close their console - rethrow so only the piped script stops.
    if ($PSCommandPath) { exit 1 }
    break
}

# Mode switches forwarded on every relaunch (the irm|iex bootstrap rerun below
# and the self-elevation later) - one list so neither path can silently drop one.
function Get-ForwardedSwitchList {
    $a = @()
    if ($Status) { $a += '-Status' }
    if ($Undo)   { $a += '-Undo' }
    $a
}

# Launched via `irm <url> | iex` - no file on disk. The undo file is written
# next to the script, so a stable path is required: save the script to the
# user profile (not TEMP - the undo file must survive automatic temp cleanup)
# and rerun it from there (the rerun handles elevation).
if (-not $PSCommandPath) {
    # The piped text is not recoverable from inside iex ($MyInvocation there
    # holds the caller's command line, not the script body) - download the
    # script.
    try {
        $body = Invoke-RestMethod 'https://github.com/vadyaravadim/cpu-parking-disabler/releases/latest/download/cpu-parking-disabler.ps1' -TimeoutSec 30 -ErrorAction Stop
    } catch {
        Write-Host "ERROR: could not download the script ($($_.Exception.Message)). Check your internet connection, or save the script to a file and run it from there." -ForegroundColor Red
        return
    }
    $saved = Join-Path $env:USERPROFILE 'cpu-parking-disabler.ps1'
    if ((Test-Path $saved) -and ([IO.File]::ReadAllText($saved) -cne $body)) {
        Copy-Item $saved "$saved.bak" -Force -ErrorAction Stop
        Write-Host "Existing $saved differs - previous copy kept as $saved.bak" -ForegroundColor Yellow
    }
    # UTF8Encoding($false) = no BOM: a BOM would break a later `irm | iex` of
    # the saved copy and violates the ASCII/no-BOM invariant the repo enforces.
    [IO.File]::WriteAllText($saved, $body, [Text.UTF8Encoding]::new($false))
    Write-Host "Script saved to: $saved (the undo file will be written next to it)" -ForegroundColor Cyan
    # @(): a single forwarded switch unrolls to a scalar, and splatting a
    # scalar string breaks powershell.exe -File switch binding.
    $fwd = @(Get-ForwardedSwitchList)
    powershell -NoProfile -ExecutionPolicy Bypass -File $saved @fwd
    # The rerun's exit code stays in $LASTEXITCODE for scripted callers.
    return
}

# ---- Helpers ----

# powercfg reports failure by exit code and writes the reason to stderr. Under
# Windows PowerShell 5.1 a stderr line captured with 2>&1 becomes a terminating
# error while $ErrorActionPreference is Stop, so the call runs with Continue
# and the caller decides what a failure means (absent setting vs. real error)
# from Ok alone: $LASTEXITCODE is reset, or a good run would leave a failed query's 1.
function Invoke-Powercfg([string[]]$ArgumentList) {
    $ErrorActionPreference = 'Continue'
    $out = & powercfg @ArgumentList 2>&1
    $ok = $LASTEXITCODE -eq 0
    $global:LASTEXITCODE = 0
    [pscustomobject]@{ Ok = $ok; Text = (@($out | ForEach-Object { "$_" }) -join "`n") }
}

# $null when powercfg does not know the setting.
# /qh includes hidden settings, so this works before the registry unhide too.
# Labels are localized on non-English Windows, so they are not matched: the
# last two lines of the block are AC then DC on every locale. A power mode can
# leave a value unset: powercfg then prints a word instead of the number, or no
# block at all, and that side comes back as $null.
function Get-PowerSettingValue([string]$Setting, [string]$Scheme = 'SCHEME_CURRENT', [string]$Subgroup = 'SUB_PROCESSOR') {
    $r = Invoke-Powercfg @('/qh', $Scheme, $Subgroup, $Setting)
    if (-not $r.Ok) { return $null }
    $index = @($r.Text -split "`n" | Where-Object { $_.Trim() } | Select-Object -Last 2 | ForEach-Object {
        if ($_ -match '0x([0-9a-fA-F]{8})\s*$') { [Convert]::ToInt32($Matches[1], 16) } else { $null }
    })
    [pscustomobject]@{ AC = $index[0]; DC = $index[1]; Text = $r.Text }
}

function Set-PowerSettingValue([string]$Setting, [Nullable[int]]$AC, [Nullable[int]]$DC, [string]$Scheme = 'SCHEME_CURRENT') {
    foreach ($call in @(@('/setacvalueindex', $AC), @('/setdcvalueindex', $DC))) {
        if ($null -eq $call[1]) { continue }
        $r = Invoke-Powercfg @($call[0], $Scheme, 'SUB_PROCESSOR', $Setting, $call[1])
        if (-not $r.Ok) { throw "powercfg $($call[0]) $Setting failed: $($r.Text)" }
    }
}

$ProcessorSubgroup = '54533251-82be-4824-96c1-47b60b740d00'
$UserPowerSchemesKey = 'HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes'
$BalancedPlanType = 2
$BestPerformanceMode = 'ded574b5-45a0-4f42-8737-46345c09c238'
$BestEfficiencyMode = '961cc777-2547-4f9d-8174-7d86181b8a7a'
$PowerModeName = @{ $BestPerformanceMode = 'Best performance'; $BestEfficiencyMode = 'Best power efficiency' }

# A hidden processor setting can be ignored by the OS even after powercfg
# writes it, so Attributes = 0 comes BEFORE any write. Idempotent; the
# settings stay visible in Power Options afterwards, which is harmless.
$PowerSettingsKey = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\$ProcessorSubgroup"
function Show-PowerSetting([string]$Guid) {
    Set-ItemProperty -Path (Join-Path $PowerSettingsKey $Guid) -Name Attributes -Value 0 -Type DWord
}

function Get-UserPowerSettingKey([string]$Scheme, [string]$Guid) {
    if ($Scheme -eq $BestPerformanceMode) { return "$PowerSettingsKey\$Guid\DefaultPowerSchemeValues\$Scheme" }
    "$UserPowerSchemesKey\$Scheme\$ProcessorSubgroup\$Guid"
}

function Get-UserPowerSettingName([string]$Scheme, [string]$Side) {
    if ($Scheme -eq $BestPerformanceMode) { "Override${Side}SettingIndex" } else { "${Side}SettingIndex" }
}

function Get-UserPowerSettingIndex([string]$Scheme, [string]$Guid) {
    $item = Get-ItemProperty -LiteralPath (Get-UserPowerSettingKey $Scheme $Guid) -ErrorAction SilentlyContinue
    [pscustomobject]@{ AC = $item.(Get-UserPowerSettingName $Scheme 'AC'); DC = $item.(Get-UserPowerSettingName $Scheme 'DC') }
}

function Remove-UserPowerSettingValue([Microsoft.Win32.RegistryKey]$Hive, [string]$Path, [string]$Name) {
    if (-not (Test-Path -LiteralPath $Path)) {
        Write-Verbose "$Name under $Path was already gone"
        return
    }
    if (-not ('CpuParkingDisabler.UserPowerSettingIndex' -as [type])) {
        Add-Type -Namespace CpuParkingDisabler -Name UserPowerSettingIndex -MemberDefinition @'
[StructLayout(LayoutKind.Sequential, Pack = 4)]
struct TokenPrivilege { public int Count; public long Luid; public int Attributes; }
[DllImport("kernel32.dll")] static extern IntPtr GetCurrentProcess();
[DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
[DllImport("advapi32.dll")] static extern bool OpenProcessToken(IntPtr process, int access, out IntPtr token);
[DllImport("advapi32.dll", CharSet = CharSet.Unicode)] static extern bool LookupPrivilegeValue(string host, string name, out long luid);
[DllImport("advapi32.dll")] static extern bool AdjustTokenPrivileges(IntPtr token, bool disableAll, ref TokenPrivilege state, int length, IntPtr previous, IntPtr needed);
[DllImport("advapi32.dll", CharSet = CharSet.Unicode)] static extern int RegCreateKeyEx(Microsoft.Win32.SafeHandles.SafeRegistryHandle root, string path, int reserved, string type, int options, int access, IntPtr security, out Microsoft.Win32.SafeHandles.SafeRegistryHandle key, out int disposition);
[DllImport("advapi32.dll", CharSet = CharSet.Unicode)] static extern int RegDeleteValue(Microsoft.Win32.SafeHandles.SafeRegistryHandle key, string name);
public static int Delete(Microsoft.Win32.SafeHandles.SafeRegistryHandle root, string path, string name) {
    IntPtr token;
    Microsoft.Win32.SafeHandles.SafeRegistryHandle key;
    int disposition;
    var state = new TokenPrivilege { Count = 1, Attributes = 2 };
    OpenProcessToken(GetCurrentProcess(), 0x20, out token);
    LookupPrivilegeValue(null, "SeRestorePrivilege", out state.Luid);
    AdjustTokenPrivileges(token, false, ref state, 0, IntPtr.Zero, IntPtr.Zero);
    int error = RegCreateKeyEx(root, path, 0, null, 4, 0, IntPtr.Zero, out key, out disposition);
    if (error == 0) { error = RegDeleteValue(key, name); key.Dispose(); }
    state.Attributes = 0;
    AdjustTokenPrivileges(token, false, ref state, 0, IntPtr.Zero, IntPtr.Zero);
    CloseHandle(token);
    return error;
}
'@
    }
    $code = [CpuParkingDisabler.UserPowerSettingIndex]::Delete($Hive.Handle, ($Path -replace '^HK[A-Z]{2}:\\?', ''), $Name)
    if ($code -eq 2) {
        Write-Verbose "$Name under $Path was already gone"
    } elseif ($code -ne 0) {
        throw "Deleting $Name under $Path failed (Windows error $code)."
    }
}

function Remove-UserPowerSettingIndex([string]$Scheme, [string]$Guid, [string]$Side) {
    Remove-UserPowerSettingValue ([Microsoft.Win32.Registry]::LocalMachine) (Get-UserPowerSettingKey $Scheme $Guid) (Get-UserPowerSettingName $Scheme $Side)
}

# Language-independent, unlike the '\Processor Information(*)\Parking Status'
# counter path, which is localized on non-English Windows. Instance names are
# "group,index"; the _Total rows are skipped. $null when the performance
# counters are disabled or corrupt on this system.
function Get-ParkedCoreCount {
    $rows = @(Get-CimInstance Win32_PerfFormattedData_Counters_ProcessorInformation -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '^\d+,\d+$' })
    if (-not $rows.Count) { return $null }
    [pscustomobject]@{ Parked = @($rows | Where-Object { $_.ParkingStatus -eq 1 }).Count; Total = $rows.Count }
}

function Format-ParkedCount($Count) {
    if ($null -eq $Count) { return 'unavailable (performance counters are disabled on this system)' }
    '{0} of {1}' -f $Count.Parked, $Count.Total
}

function Get-ActiveScheme {
    $r = Invoke-Powercfg @('/getactivescheme')
    if (-not $r.Ok) { throw "powercfg /getactivescheme failed: $($r.Text)" }
    [pscustomobject]@{
        Guid = [regex]::Match($r.Text, '[0-9a-fA-F-]{36}').Value
        Name = [regex]::Match($r.Text, '\(([^)]+)\)\s*$').Groups[1].Value
    }
}

function Get-PowerMode {
    $r = Invoke-Powercfg @('/qh', 'OVERLAY_SCHEME_CURRENT', 'SUB_PROCESSOR', 'PERFEPP')
    $guid = if ($r.Ok) { [regex]::Match($r.Text, '[0-9a-fA-F-]{36}').Value }
    [pscustomobject]@{
        Guid = $guid
        Name = if (-not $guid) { 'Balanced' } elseif ($PowerModeName[$guid]) { $PowerModeName[$guid] } else { $guid }
    }
}

function Get-GameModeParkingNote([string]$Name, [int]$Cores) {
    if ($Name -notmatch 'X3D|Ryzen 9 (PRO )?9\d{3}|Ryzen 9 [78]\d{3}HX' -or $Cores -lt 12) { return $null }
    $cpuName = $Name.Trim()
    if ($Name -match 'X3D2') {
        return [pscustomobject]@{
            Prompt = $false
            Text   = "NOTE: $cpuName has 3D V-Cache on both CCDs, so keeping every core awake cannot move a game off the cache."
        }
    }
    if ($Name -notmatch 'X3D') {
        return [pscustomobject]@{
            Prompt = $false
            Text   = "NOTE: $cpuName has two CCDs. In Windows Game Mode, which the Xbox Game Bar turns on when it detects a game, AMD's chipset driver can park one of them so the game stays on the other. We have not tested this script on these CPUs: if it keeps both CCDs awake, games can run slower."
        }
    }
    [pscustomobject]@{
        Prompt = $true
        Text   = "NOTE: $cpuName has 3D V-Cache on one of its two CCDs. In Windows Game Mode, which the Xbox Game Bar turns on when it detects a game, AMD's chipset driver parks the other CCD so the game stays on the cache. We have not tested this script on these CPUs: if it keeps that CCD awake, games can run slower."
    }
}

# Rows are skipped when powercfg does not know the setting. Class 1 being
# there says nothing about the CPU: Windows ships the efficiency-class
# settings on every CPU and ignores them where there is no such class.
$settingDefs = @(
    [pscustomobject]@{ Name = 'CPMINCORES';  Guid = '0cc5b647-c1df-4637-891a-dec35c318583'; Target = 100; Label = 'core parking min cores, E-cores / all cores' }
    [pscustomobject]@{ Name = 'CPMINCORES1'; Guid = '0cc5b647-c1df-4637-891a-dec35c318584'; Target = 100; Label = 'core parking min cores, P-cores on hybrid CPUs' }
    [pscustomobject]@{ Name = 'PERFEPP';     Guid = '36687f9e-e3a5-4dbf-b1dc-15eb381c6863'; Target = 0;   Label = 'energy performance preference, E-cores / all cores' }
    [pscustomobject]@{ Name = 'PERFEPP1';    Guid = '36687f9e-e3a5-4dbf-b1dc-15eb381c6864'; Target = 0;   Label = 'energy performance preference, P-cores on hybrid CPUs' }
)

function Get-SettingState([string]$Scheme) {
    foreach ($d in $settingDefs) {
        $v = Get-PowerSettingValue $d.Name $Scheme
        if ($null -eq $v) { continue }
        if ($Scheme -ne $BestPerformanceMode -and ($null -eq $v.AC -or $null -eq $v.DC)) { throw "unexpected powercfg output for $($d.Name)`n$($v.Text)" }
        [pscustomobject]@{
            Scheme = $Scheme; Name = $d.Name; Guid = $d.Guid; Target = $d.Target; Label = $d.Label
            AC = $v.AC; DC = $v.DC; Ok = ($v.AC -eq $d.Target) -and ($v.DC -eq $d.Target)
        }
    }
}

function Format-SettingValue($Value) {
    if ($null -eq $Value) { '-' } else { $Value }
}

function Write-SettingState($Settings) {
    foreach ($s in $Settings) {
        $mark = if ($s.Ok) { 'ok' } else { '->' }
        Write-Host ("  {0,-12} {1,4} {2,4} {3,6}  {4} ({5})" -f $s.Name, (Format-SettingValue $s.AC), (Format-SettingValue $s.DC), $s.Target, $mark, $s.Label) -ForegroundColor $(if ($s.Ok) { 'DarkGray' } else { 'Yellow' })
    }
}

function Set-SettingTarget($Settings) {
    foreach ($s in $Settings) {
        Show-PowerSetting $s.Guid
        Set-PowerSettingValue $s.Name $s.Target $s.Target $s.Scheme
        Write-Host ("  [OK ] {0,-12} AC {1,3} -> {2,-3}  DC {3,3} -> {4}" -f $s.Name, (Format-SettingValue $s.AC), $s.Target, (Format-SettingValue $s.DC), $s.Target) -ForegroundColor Green
    }
}

function New-UndoSnapshot($Scheme, $Settings) {
    [ordered]@{
        Scheme     = $Scheme.Guid
        SchemeName = $Scheme.Name
        Values     = @(foreach ($s in $Settings) {
            $user = Get-UserPowerSettingIndex $Scheme.Guid $s.Guid
            [ordered]@{ Setting = $s.Name; AC = $s.AC; DC = $s.DC; UserAC = ($null -ne $user.AC); UserDC = ($null -ne $user.DC) }
        })
    }
}

function Restore-UndoSnapshot($Snapshot) {
    foreach ($v in $Snapshot.Values) {
        $guid = ($settingDefs | Where-Object Name -eq $v.Setting).Guid
        $flagged = $null -ne $v.PSObject.Properties['UserAC']
        $write = @{}
        $shown = @{}
        foreach ($side in 'AC', 'DC') {
            if (-not $flagged -or $v."User$side") {
                $write[$side] = $v.$side
                $shown[$side] = '{0,3}' -f $v.$side
            } else {
                $shown[$side] = 'Windows default'
            }
        }
        Show-PowerSetting $guid
        Set-PowerSettingValue $v.Setting $write.AC $write.DC $Snapshot.Scheme
        foreach ($side in 'AC', 'DC') {
            if (-not $write.ContainsKey($side)) { Remove-UserPowerSettingIndex $Snapshot.Scheme $guid $side }
        }
        Write-Host ("  [OK ] {0,-12} AC {1}  DC {2}" -f $v.Setting, $shown.AC, $shown.DC) -ForegroundColor Green
    }
    # Re-reads the active scheme so the restored values take effect right away.
    $r = Invoke-Powercfg @('/setactive', 'SCHEME_CURRENT')
    if (-not $r.Ok) { throw "powercfg /setactive failed: $($r.Text)" }
}

if ($MyInvocation.InvocationName -ne '.') {
    # Only now: under `irm | iex` the block above runs in the caller's own session,
    # where Stop would stay behind in their console after the script is done.
    $ErrorActionPreference = 'Stop'

    # ---- Everything below -Status writes power settings: Administrator required ----
    $principal = New-Object Security.Principal.WindowsPrincipal(
        [Security.Principal.WindowsIdentity]::GetCurrent())
    if (-not $Status -and -not $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "Not running as Administrator. Requesting elevation..." -ForegroundColor Yellow
        try {
            $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass',
                         '-File', "`"$PSCommandPath`"", '-Elevated') + (Get-ForwardedSwitchList)
            Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -Verb RunAs
        } catch {
            # Not always a refusal (UAC service disabled, ...) - show the real cause.
            Write-Host "ERROR: elevation failed ($($_.Exception.Message)). Run this script as Administrator." -ForegroundColor Red
            Read-Host "Press Enter to close" | Out-Null
        }
        return
    }

    # Read from this file's own PSScriptInfo block - the one place the version
    # lives. 0.0.0 is the committed placeholder: a clone or ZIP of main, not a
    # release.
    $version = [regex]::Match((Get-Content -LiteralPath $PSCommandPath -Raw), '(?m)^\.VERSION\s+(\S+)').Groups[1].Value
    $version = if ($version -eq '0.0.0') { 'dev build' } else { "v$version" }

    Write-Host ""
    Write-Host "===================================" -ForegroundColor Cyan
    Write-Host "  CPU PARKING DISABLER $version" -ForegroundColor Cyan
    Write-Host "===================================" -ForegroundColor Cyan
    Write-Host ""

    # ---- Undo mode ----
    if ($Undo -and -not $Status) {
        # Sort by the name stamp - LastWriteTime survives renames and can mislead.
        $undoFile = Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'parking_undo_*.json' -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notmatch '\.applied\.json$' } |
            Sort-Object Name | Select-Object -Last 1
        if (-not $undoFile) {
            Write-Host "No parking_undo_*.json found next to the script - nothing to undo." -ForegroundColor Yellow
            Wait-IfElevatedWindow; return
        }
        $snap = Get-Content -LiteralPath $undoFile.FullName -Raw | ConvertFrom-Json
        Write-Host "Reverting: $($undoFile.Name)" -ForegroundColor Cyan
        Write-Host "Power scheme  : $($snap.SchemeName) ($($snap.Scheme))"
        # Written to the scheme that was changed, not whatever is active now - the
        # user may have switched schemes since. Unhide first, as on apply: a major
        # Windows update can hide the settings again.
        Restore-UndoSnapshot $snap
        if ($snap.PowerMode) {
            Write-Host "Power mode    : $($snap.PowerMode.SchemeName) ($($snap.PowerMode.Scheme))"
            Restore-UndoSnapshot $snap.PowerMode
        }
        Rename-Item -LiteralPath $undoFile.FullName ($undoFile.FullName -replace '\.json$', '.applied.json')
        if ((Get-ActiveScheme).Guid -ne $snap.Scheme) {
            Write-Host "That scheme is not the active one - its restored values take effect when you switch back to it." -ForegroundColor Yellow
        }
        $remaining = @(Get-ChildItem -LiteralPath $PSScriptRoot -Filter 'parking_undo_*.json' -ErrorAction SilentlyContinue |
            Where-Object { $_.Name -notmatch '\.applied\.json$' })
        if ($remaining.Count) {
            Write-Host "$($remaining.Count) older undo file(s) remain - run -Undo again to revert earlier runs." -ForegroundColor Yellow
        }
        # The kernel re-evaluates parking within a few hundred ms of the scheme change.
        Start-Sleep -Milliseconds 1000
        Write-Host ""
        Write-Host "Parked cores  : $(Format-ParkedCount (Get-ParkedCoreCount))"
        Write-Host "Done." -ForegroundColor Green
        Wait-IfElevatedWindow; return
    }

    # ---- Current state ----
    $cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
    $scheme = Get-ActiveScheme
    $parkedBefore = Get-ParkedCoreCount
    $settings = @(Get-SettingState 'SCHEME_CURRENT')
    $isBalancedPlan = (Get-PowerSettingValue 'PERSONALITY' 'SCHEME_CURRENT' 'SUB_NONE').AC -eq $BalancedPlanType
    $modeSettings = @(if ($isBalancedPlan) { Get-SettingState $BestPerformanceMode })
    $mode = if ($isBalancedPlan) { Get-PowerMode }
    $modeNote = if ($mode.Guid -eq $BestEfficiencyMode) { 'The Best power efficiency mode is on. This script does not change it, and any parking or EPP value it sets wins over the ones above.' }
    $gameModeNote = Get-GameModeParkingNote $cpu.Name $cpu.NumberOfCores

    $parkedColor = if ($null -eq $parkedBefore) { 'Yellow' } elseif ($parkedBefore.Parked) { 'Red' } else { 'Green' }
    Write-Host ("CPU           : {0}  ({1} cores / {2} threads)" -f $cpu.Name.Trim(), $cpu.NumberOfCores, $cpu.NumberOfLogicalProcessors)
    Write-Host "Power scheme  : $($scheme.Name)"
    if ($mode) { Write-Host "Power mode    : $($mode.Name)" }
    Write-Host "Parked cores  : " -NoNewline
    Write-Host (Format-ParkedCount $parkedBefore) -ForegroundColor $parkedColor
    Write-Host ""
    Write-Host ("  {0,-12} {1,4} {2,4} {3,6}" -f 'Setting', 'AC', 'DC', 'Target') -ForegroundColor DarkGray
    Write-SettingState $settings
    if ($modeSettings) {
        Write-Host ""
        Write-Host "  In the Best performance power mode ('-': not set there, so the scheme's value counts)" -ForegroundColor DarkGray
        Write-SettingState $modeSettings
    }
    Write-Host ""
    if ($modeNote) {
        Write-Host "NOTE: $modeNote" -ForegroundColor Yellow
        Write-Host ""
    }
    if ($gameModeNote) {
        Write-Host $gameModeNote.Text -ForegroundColor Yellow
        Write-Host ""
    }

    if ($Status) { Wait-IfElevatedWindow; return }

    # Nothing to change -> no undo file: a repeat-run snapshot would record the
    # already-tweaked state, and the next -Undo would "revert" to it instead of
    # the original.
    if (-not ($settings + $modeSettings | Where-Object { -not $_.Ok })) {
        Write-Host "All values already at target - nothing to do, no undo file written." -ForegroundColor Green
        Wait-IfElevatedWindow
        return
    }

    if ($gameModeNote.Prompt) {
        $answer = Read-Host "Continue anyway? [y/N]"
        if ($answer -notmatch '^y') {
            Write-Host "Nothing changed." -ForegroundColor Green
            Wait-IfElevatedWindow; return
        }
        Write-Host ""
    }

    # ---- Undo file: the CURRENT values of every setting, BEFORE changing anything ----
    # The suffix loop keeps two runs within the same second from clobbering
    # each other's undo file.
    $base = Get-Date -Format 'yyyyMMdd_HHmmss'
    $stamp = $base
    $n = 1
    while (Test-Path -LiteralPath (Join-Path $PSScriptRoot "parking_undo_$stamp.json")) { $stamp = '{0}_{1}' -f $base, $n++ }
    $undoPath = Join-Path $PSScriptRoot "parking_undo_$stamp.json"
    $snap = New-UndoSnapshot $scheme $settings
    if ($modeSettings) { $snap.PowerMode = New-UndoSnapshot ([pscustomobject]@{ Guid = $BestPerformanceMode; Name = $PowerModeName[$BestPerformanceMode] }) $modeSettings }
    ConvertTo-Json $snap -Depth 4 | Set-Content -LiteralPath $undoPath -Encoding UTF8
    Write-Host "Undo file saved: $undoPath (revert with -Undo)" -ForegroundColor Cyan
    Write-Host ""

    # ---- Apply ----
    Write-Host "Applying..."
    Set-SettingTarget $settings
    if ($modeSettings) {
        Write-Host "  In the Best performance power mode:"
        Set-SettingTarget $modeSettings
    }
    $r = Invoke-Powercfg @('/setactive', 'SCHEME_CURRENT')
    if (-not $r.Ok) { throw "powercfg /setactive failed: $($r.Text)" }

    # The kernel re-evaluates parking within a few hundred ms of the scheme change.
    Start-Sleep -Milliseconds 1000
    $parkedAfter = Get-ParkedCoreCount

    Write-Host ""
    Write-Host "===================================" -ForegroundColor Cyan
    Write-Host "  DONE" -ForegroundColor Cyan
    Write-Host "===================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Parked cores  : " -NoNewline
    Write-Host (Format-ParkedCount $parkedBefore) -ForegroundColor $parkedColor -NoNewline
    Write-Host " -> " -NoNewline
    Write-Host (Format-ParkedCount $parkedAfter) -ForegroundColor $(if ($null -eq $parkedAfter) { 'Yellow' } elseif ($parkedAfter.Parked) { 'Red' } else { 'Green' })
    Write-Host ""
    Write-Host "Applied to power scheme '$($scheme.Name)'$(if ($modeSettings) { ' and the Best performance power mode' }):"
    if ($modeNote) {
        Write-Host "  - Core parking minimum 100, EPP 0"
        Write-Host "  - $modeNote" -ForegroundColor Yellow
    } else {
        Write-Host "  - CPU parking: DISABLED$(if ($parkedAfter.Parked -eq 0) { ' (no core is parked)' })"
        Write-Host "  - EPP: 0 (max performance)"
    }
    # DC is set too, so on a laptop the battery profile changes. A note, not a
    # prompt or a skip: an always-plugged-in gaming laptop may want exactly this.
    if (Get-CimInstance Win32_Battery) {
        Write-Host "  - Battery profile too: this laptop will drain faster and run warmer unplugged" -ForegroundColor Yellow
    }
    Write-Host ""
    # Full path and -ExecutionPolicy Bypass: this window usually sits in System32
    # (elevated relaunch), and a bare .\script.ps1 is blocked by the default policy.
    Write-Host "Revert any time with: powershell -ExecutionPolicy Bypass -File `"$PSCommandPath`" -Undo" -ForegroundColor DarkGray
    Write-Host ""
    Write-Host "Useful? A star on GitHub helps others find it: https://github.com/vadyaravadim/cpu-parking-disabler"
    Wait-IfElevatedWindow
}
