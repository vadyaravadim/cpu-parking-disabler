param([Parameter(Mandatory)][string]$Script, [Parameter(Mandatory)][string]$Root, [Parameter(Mandatory)][string]$Ps, [switch]$CheckOnly)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$max = 'ded574b5-45a0-4f42-8737-46345c09c238'; $sub = '54533251-82be-4824-96c1-47b60b740d00'
$target = [ordered]@{ CPMINCORES = '0x00000064'; CPMINCORES1 = '0x00000064'; PERFEPP = '0x00000000'; PERFEPP1 = '0x00000000' }
$ids = @{ CPMINCORES = '0cc5b647-c1df-4637-891a-dec35c318583'; CPMINCORES1 = '0cc5b647-c1df-4637-891a-dec35c318584'; PERFEPP = '36687f9e-e3a5-4dbf-b1dc-15eb381c6863'; PERFEPP1 = '36687f9e-e3a5-4dbf-b1dc-15eb381c6864' }
$power = 'HKLM\SYSTEM\CurrentControlSet\Control\Power'
$exports = [ordered]@{ user = "$power\User\PowerSchemes"; settings = "$power\PowerSettings\$sub" }
$Script = (Resolve-Path -LiteralPath $Script).Path
$folder = Split-Path -Parent $Script
$problems = New-Object 'Collections.Generic.List[string]'
$notes = New-Object 'Collections.Generic.List[string]'
$label = 'start'

function Say([string[]]$Lines) { foreach ($l in $Lines) { Write-Host $l } }
function Add-Problem([string]$Text) { $problems.Add("$label - $Text"); Say "PROBLEM: $Text" }
function Add-Note([string]$Text) { $notes.Add("$label - $Text"); Say "NOTE: $Text" }
function Pc([string[]]$a) { $ErrorActionPreference = 'Continue'; $o = & powercfg @a 2>&1; [pscustomobject]@{ Code = $LASTEXITCODE; Text = (@($o | ForEach-Object { "$_" }) -join [Environment]::NewLine) } }
function Set-Power([string[]]$a) { $r = Pc $a; Say "> powercfg $($a -join ' ') [exit $($r.Code)] $("$($r.Text)".Trim())"; $r.Code -eq 0 }
function Get-Shown([string]$Scheme) {
  foreach ($k in $target.Keys) {
    $r = Pc @('/qh', $Scheme, 'SUB_PROCESSOR', $k)
    $v = @([regex]::Matches($r.Text, 'Current (AC|DC) Power Setting Index: *(\S+)') | ForEach-Object { $_.Groups[2].Value })
    "$k $(if ($v.Count -eq 2) { $v -join '/' } else { "none (exit $($r.Code))" })"
  }
}
function Get-RegLine([string]$Tag) {
  foreach ($e in $exports.GetEnumerator()) {
    $file = Join-Path $Root "$Tag-$($e.Key).reg"
    & reg.exe export $e.Value $file /y | Out-Null
    if ($LASTEXITCODE) { throw "reg export $($e.Value) failed" }
    $key = ''
    foreach ($line in [IO.File]::ReadAllLines($file)) {
      if ($line -match '^\[(.+)\]$') { $key = $Matches[1] -replace '^HKEY_LOCAL_MACHINE\\SYSTEM\\CurrentControlSet\\Control\\Power\\', ''; $key }
      elseif ($key -and $line) { "$key :: $($line.Trim())" }
    }
  }
}
function Compare-RegLine([string[]]$Before, [string[]]$After) {
  $a = New-Object 'Collections.Generic.HashSet[string]'; foreach ($x in $Before) { [void]$a.Add($x) }
  $b = New-Object 'Collections.Generic.HashSet[string]'; foreach ($x in $After) { [void]$b.Add($x) }
  foreach ($x in $Before) { if (-not $b.Contains($x)) { "  - $x" } }
  foreach ($x in $After) { if (-not $a.Contains($x)) { "  + $x" } }
}
function Invoke-Script([string[]]$Switches) {
  $ErrorActionPreference = 'Continue'
  Say "> cpu-parking-disabler.ps1 $($Switches -join ' ')"
  & $Ps -NoProfile -ExecutionPolicy Bypass -File $Script @Switches 2>&1 | ForEach-Object { Say "  $_" }
  if ($LASTEXITCODE) { Add-Problem "exit $LASTEXITCODE from the script $($Switches -join ' ')" }
}
function Get-UndoFile { @(Get-ChildItem -LiteralPath $folder -Filter 'parking_undo_*.json') }
function Test-Target([string]$Scheme, [string]$Name) {
  $shown = @(Get-Shown $Scheme); Say "$Name after the run: $($shown -join '; ')"
  foreach ($line in $shown) {
    $k, $v = $line -split ' ', 2
    if ($v -like 'none*' -and $v -ne 'none (exit 0)') { Add-Note "powercfg knows no $k for $Name" }
    elseif ($v -ne "$($target[$k])/$($target[$k])") { Add-Problem "$Name reads $line" }
  }
}
function Get-KnownSetting { foreach ($k in $target.Keys) { if ((Pc @('/qh', 'SCHEME_CURRENT', 'SUB_PROCESSOR', $k)).Code -eq 0) { $k } } }
function Get-StoredLine([string[]]$Names) { foreach ($k in $Names) { foreach ($side in 'AC', 'DC') { 'PowerSettings\{0}\{1}\DefaultPowerSchemeValues\{2} :: "Override{3}SettingIndex"=dword:{4}' -f $sub, $ids[$k], $max, $side, $target[$k].Substring(2) } } }
function Get-ModeKnownSetting { foreach ($k in $target.Keys) { if ((Pc @('/qh', $max, 'SUB_PROCESSOR', $k)).Code -eq 0) { $k } } }
function Test-Stored([string[]]$Lines) {
  if (-not @(Get-ModeKnownSetting).Count) { Add-Note 'this Windows knows no value of the Best performance mode, so the run could store none'; return }
  $known = @(Get-KnownSetting)
  if (-not $known.Count) { Add-Problem 'NOT PROVEN, powercfg knows none of the four settings here' }
  foreach ($want in @(Get-StoredLine $known)) { if ($Lines -notcontains $want) { Add-Problem "NOT PROVEN, the run did not write a value where the undo looks for it: $want" } }
}

$nt = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion'
$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1
Say "$($nt.ProductName) $($nt.DisplayVersion), build $($nt.CurrentBuild).$($nt.UBR), $($cpu.Name.Trim()), $env:PROCESSOR_ARCHITECTURE"
Say "Elevated: $(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))"
Say (Pc @('/list')).Text
Say "Mode before anything: $((Get-Shown $max) -join '; ')"
foreach ($p in "$($power -replace '^HKLM\\', '')\User\PowerSchemes", "$($power -replace '^HKLM\\', '')\User\PowerSchemes\381b4222-f694-41f0-9685-ff5bb260df2e\$sub") {
  $k = [Microsoft.Win32.Registry]::LocalMachine.OpenSubKey($p)
  if ($k) { Say "ACL $p : $($k.GetAccessControl().Sddl)"; $k.Close() } else { Say "ACL $p : absent" }
}
Say "Administrators in this token: $(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator))"
if ($CheckOnly) {
  Say "Plan: $((Get-Shown 'SCHEME_CURRENT') -join '; ')"
  $one = @(Get-RegLine one); $two = @(Get-RegLine two)
  Say "registry lines: $($one.Count); changed between two exports: $(@(Compare-RegLine $one $two).Count)"
  $fake = @($one | Where-Object { $_ -notlike '*"Attributes"=*' }) + 'x :: "y"=dword:1'
  Test-Stored ($one + @(Get-StoredLine @($target.Keys))); $full = $problems.Count
  Test-Stored $one
  Say "stored values missing: $full with all of them present, $($problems.Count - $full) as this PC is now"
  Say "changed against an edited copy: $(@(Compare-RegLine $one $fake).Count), attributes: $(@($one | Where-Object { $_ -like '*"Attributes"=*' }).Count)"
  exit 0
}

if (-not (Set-Power @('/setactive', 'SCHEME_BALANCED'))) { exit 1 }
foreach ($s in @(
    @{ Name = 'no mode picked'; Mode = 'OVERLAY_SCHEME_NONE' }
    @{ Name = 'Best performance in use'; Mode = 'OVERLAY_SCHEME_MAX' }
    @{ Name = 'Best performance in use with a value of its own'; Mode = 'OVERLAY_SCHEME_MAX'; Own = $true })) {
  $label = $s.Name
  Say '', "===== $label"
  [void](Set-Power @('/overlaysetactive', $s.Mode))
  if ($s.Own -and -not (Set-Power @('/setacvalueindex', 'OVERLAY_SCHEME_MAX', 'SUB_PROCESSOR', 'CPMINCORES', '50'))) { Add-Note 'this Windows takes no values for the mode' }
  [void](Set-Power @('/setactive', 'SCHEME_CURRENT'))
  $inUse = (Pc @('/qh', 'OVERLAY_SCHEME_CURRENT', 'SUB_PROCESSOR', 'PERFEPP')).Text -match $max
  if ($inUse -ne ($s.Mode -eq 'OVERLAY_SCHEME_MAX')) { Add-Note "Best performance in use: $inUse" }
  $start = @(Get-RegLine start); $plan0 = (Get-Shown 'SCHEME_CURRENT') -join '; '; $mode0 = (Get-Shown $max) -join '; '
  Say "plan before: $plan0", "mode before: $mode0"

  Invoke-Script @()
  Say 'Registry changes of the run:'
  $changes = @(Compare-RegLine $start @(Get-RegLine applied))
  Say $changes
  Test-Stored @($changes -like '  + *' -replace '^  \+ ', '')
  Test-Target 'SCHEME_CURRENT' 'the plan'
  Test-Target $max 'the mode'
  if ((Get-UndoFile).Count -ne 1) { Add-Problem "$((Get-UndoFile).Count) undo files after the first run" }
  Invoke-Script @()
  if ((Get-UndoFile).Count -ne 1) { Add-Problem "$((Get-UndoFile).Count) undo files after a run with nothing to do" }
  Invoke-Script @('-Status')
  & $Script -Status | Out-Null
  if ($LASTEXITCODE) { Add-Problem "-Status leaves exit code $LASTEXITCODE in the session" }

  Invoke-Script @('-Undo')
  $left = @(Compare-RegLine $start @(Get-RegLine end))
  Say 'Registry changes left after the undo:'
  Say $(if ($left) { $left } else { '  none' })
  if (@($left | Where-Object { $_ -like '* :: *' -and $_ -notlike '*"Attributes"=*' })) { Add-Problem 'the undo left values behind' }
  $plan1 = (Get-Shown 'SCHEME_CURRENT') -join '; '; $mode1 = (Get-Shown $max) -join '; '
  if ($plan1 -ne $plan0) { Add-Problem "the plan reads $plan1 after the undo" }
  if ($mode1 -ne $mode0) { Add-Problem "the mode reads $mode1 after the undo" }
  Get-UndoFile | Remove-Item
}
Say (@('', "Notes: $($notes.Count)") + $notes + "Problems: $($problems.Count)" + $problems)
exit [int]($problems.Count -gt 0)
