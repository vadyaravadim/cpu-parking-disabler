BeforeDiscovery {
    $script:noteCases = @(
        @{ Name = 'AMD Ryzen 9 7900X3D 12-Core Processor'; Cores = 12; Expect = 'nonVCacheCcd' }
        @{ Name = 'AMD Ryzen 9 7950X3D 16-Core Processor'; Cores = 16; Expect = 'nonVCacheCcd' }
        @{ Name = 'AMD Ryzen 9 9900X3D 12-Core Processor'; Cores = 12; Expect = 'nonVCacheCcd' }
        @{ Name = 'AMD Ryzen 9 9950X3D 16-Core Processor'; Cores = 16; Expect = 'nonVCacheCcd' }
        @{ Name = 'AMD Ryzen 9 7945HX3D with Radeon Graphics'; Cores = 16; Expect = 'nonVCacheCcd' }
        @{ Name = 'AMD Ryzen 9 9955HX3D 16-Core Processor'; Cores = 16; Expect = 'nonVCacheCcd' }
        @{ Name = 'AMD Ryzen 9 9950X3D2 16-Core Processor'; Cores = 16; Expect = 'vCacheOnBothCcds' }
        @{ Name = 'AMD Ryzen 9 9900X 12-Core Processor'; Cores = 12; Expect = 'twoCcds' }
        @{ Name = 'AMD Ryzen 9 9950X 16-Core Processor'; Cores = 16; Expect = 'twoCcds' }
        @{ Name = 'AMD Ryzen 9 PRO 9945 12-Core Processor'; Cores = 12; Expect = 'twoCcds' }
        @{ Name = 'AMD Ryzen 9 9955HX 16-Core Processor'; Cores = 16; Expect = 'twoCcds' }
        @{ Name = 'AMD Ryzen 9 7845HX with Radeon Graphics'; Cores = 12; Expect = 'twoCcds' }
        @{ Name = 'AMD Ryzen 9 8940HX with Radeon Graphics'; Cores = 16; Expect = 'twoCcds' }
        @{ Name = 'AMD Ryzen 9 9950X 16-Core Processor'; Cores = 8; Expect = 'none' }
        @{ Name = 'AMD Ryzen 9 7950X 16-Core Processor'; Cores = 16; Expect = 'none' }
        @{ Name = 'AMD Ryzen 9 PRO 7945 12-Core Processor'; Cores = 12; Expect = 'none' }
        @{ Name = 'AMD Ryzen 9 5950X 16-Core Processor'; Cores = 16; Expect = 'none' }
        @{ Name = 'AMD Ryzen 7 8840HX with Radeon Graphics'; Cores = 12; Expect = 'none' }
        @{ Name = 'AMD Ryzen AI 9 HX 370 w/ Radeon 890M'; Cores = 12; Expect = 'none' }
        @{ Name = 'AMD Ryzen Threadripper 9970X 32-Cores'; Cores = 32; Expect = 'none' }
        @{ Name = 'AMD Ryzen 7 7800X3D 8-Core Processor'; Cores = 8; Expect = 'none' }
        @{ Name = 'AMD Ryzen 7 9800X3D 8-Core Processor'; Cores = 8; Expect = 'none' }
        @{ Name = 'Intel(R) Core(TM) i9-14900F'; Cores = 24; Expect = 'none' }
    )
    $script:isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}

BeforeAll {
    $script:scriptPath = Join-Path $PSScriptRoot '..\cpu-parking-disabler.ps1'
    $script:scriptAst = [System.Management.Automation.Language.Parser]::ParseFile($scriptPath, [ref]$null, [ref]$null)

    function Find-ScriptNode([scriptblock]$Predicate) {
        $scriptAst.Find($Predicate, $true)
    }

    function Get-ShippedNote {
        param([string]$Name, [int]$Cores)
        $fn = Find-ScriptNode { param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Get-GameModeParkingNote' }
        if (-not $fn) { throw 'cpu-parking-disabler.ps1 defines no Get-GameModeParkingNote' }
        . ([scriptblock]::Create($fn.Extent.Text))
        Get-GameModeParkingNote -Name $Name -Cores $Cores
    }

    # A whole-script run (& $copy) may reach only this powercfg stub and Pester's
    # mocks: each check throws before the run can touch this machine.
    function Install-PowercfgStub([string[]]$Lines) {
        $stub = Join-Path $TestDrive 'powercfg.cmd'
        Set-Content -LiteralPath $stub -Value ($Lines -join "`r`n") -Encoding Ascii
        $env:PATH = "$TestDrive;$env:PATH"
        if ((Get-Command powercfg).Source -ne $stub) {
            throw 'the powercfg stub is not first on PATH: the whole-script test would change this machine''s power settings'
        }
        Mock Get-CimInstance { 'mock reached' } -ParameterFilter { $ClassName -eq 'Win32_PesterMockProbe' }
        $probe = Join-Path $TestDrive 'mock-probe.ps1'
        Set-Content -LiteralPath $probe -Value 'Get-CimInstance Win32_PesterMockProbe -ErrorAction SilentlyContinue' -Encoding Ascii
        $probeResult = $null
        try { $probeResult = & $probe } catch { $probeResult = $null }
        if ($probeResult -ne 'mock reached') {
            throw 'Pester mocks do not reach a script run with &: the whole-script tests would touch this machine'
        }
    }
}

Describe 'Game Mode parking note' {
    It '<Name> (<Cores> cores) gets the <Expect> note' -ForEach $noteCases {
        $note = Get-ShippedNote -Name $Name -Cores $Cores
        switch ($Expect) {
            'nonVCacheCcd' {
                $note.Text | Should -Match 'V-Cache on one of its two CCDs'
                $note.Prompt | Should -BeTrue -Because 'a game that leaves the V-Cache CCD can run slower'
                $note.Text | Should -Match 'We have not tested this script on these CPUs' -Because 'nobody measured whether it keeps that CCD awake in Game Mode'
            }
            'vCacheOnBothCcds' {
                $note.Text | Should -Match 'V-Cache on both CCDs' -Because 'the 9950X3D2 carries 3D V-Cache on both CCDs'
                $note.Text | Should -Not -Match 'one of its two CCDs|non-V-Cache'
                $note.Prompt | Should -BeFalse -Because 'the 9950X3D2 gets a note only, no prompt'
            }
            'twoCcds' {
                $note.Text | Should -Match 'has two CCDs\. .*AMD''s chipset driver can park one of them'
                $note.Text | Should -Not -Match 'V-Cache'
                $note.Text | Should -Match 'We have not tested this script on these CPUs' -Because 'nobody measured whether it keeps both CCDs awake in Game Mode'
                $note.Prompt | Should -BeFalse -Because 'both CCDs have the same cache, so a run cannot cost a game its V-Cache'
            }
            'none' { $note | Should -BeNullOrEmpty }
        }
    }
}

Describe '-Undo keeps Windows defaults that had no user value' {
    BeforeAll {
        $guard = $scriptAst.Find({ param($n) $n -is [System.Management.Automation.Language.IfStatementAst] -and $n.Clauses[0].Item1.Extent.Text -match "InvocationName\s+-ne\s+'\.'" }, $false)
        if (-not $guard) {
            throw "cpu-parking-disabler.ps1 has no dot-source seam: wrap the run in if (`$MyInvocation.InvocationName -ne '.') { ... } after the function definitions, as bench\parking-bench.ps1 does, so the tests can load New-UndoSnapshot, Restore-UndoSnapshot and Get-UserPowerSettingIndex without running the script"
        }
        Mock powercfg { }
        Mock powershell { }
        Mock Start-Process { }
        Mock Read-Host { }
        Mock Invoke-RestMethod { }
        Mock Set-ItemProperty { }
        Mock New-ItemProperty { }
        Mock Set-Content { }
        Mock Rename-Item { }
        Mock Start-Sleep { }
        Mock Write-Host { }
        . $scriptPath
        Mock Remove-UserPowerSettingValue { }
        $script:balanced = '381b4222-f694-41f0-9685-ff5bb260df2e'
        $script:subgroup = '54533251-82be-4824-96c1-47b60b740d00'
        $script:minCoresGuid = '0cc5b647-c1df-4637-891a-dec35c318583'
        $script:userKey = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\$balanced\$subgroup\$minCoresGuid"
        $script:bestPerformance = 'ded574b5-45a0-4f42-8737-46345c09c238'
        $script:modeKey = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\$subgroup\$minCoresGuid\DefaultPowerSchemeValues\$bestPerformance"
    }

    BeforeEach {
        Mock Invoke-Powercfg { [pscustomobject]@{ Ok = $true; Text = '' } }
        Mock Show-PowerSetting { }
        Mock Test-Path { $true } -ParameterFilter { $LiteralPath -like 'HKLM:\*' }
    }

    It 'reads the explicit AC and DC user values of a setting from the user power scheme key' {
        Mock Get-ItemProperty { [pscustomobject]@{ ACSettingIndex = 100 } } -ParameterFilter { "$Path" -eq $userKey -or "$LiteralPath" -eq $userKey }
        $index = Get-UserPowerSettingIndex -Scheme $balanced -Guid $minCoresGuid
        $index.AC | Should -Be 100
        $index.DC | Should -BeNullOrEmpty
    }

    It 'reads the user values of the Best performance power mode from the Override values, not from what Windows provisioned' {
        Mock Get-ItemProperty { [pscustomobject]@{ ProvAcSettingIndex = 50; ProvDcSettingIndex = 50; OverrideACSettingIndex = 25 } } -ParameterFilter { "$Path$LiteralPath" -eq $modeKey }
        $index = Get-UserPowerSettingIndex -Scheme $bestPerformance -Guid $minCoresGuid
        $index.AC | Should -Be 25
        $index.DC | Should -BeNullOrEmpty
    }

    It 'records in the snapshot which values had an explicit user value' {
        Mock Get-UserPowerSettingIndex { [pscustomobject]@{ AC = $null; DC = 10 } }
        $settings = @([pscustomobject]@{ Name = 'CPMINCORES'; Guid = $minCoresGuid; AC = 4; DC = 10 })
        $snap = New-UndoSnapshot -Scheme ([pscustomobject]@{ Guid = $balanced; Name = 'Balanced' }) -Settings $settings
        $entry = @($snap.Values)[0]
        $entry.Setting | Should -Be 'CPMINCORES'
        $entry.UserAC | Should -BeFalse
        $entry.UserDC | Should -BeTrue
    }

    It 'deletes the user value it created instead of writing the old effective value back' {
        $snap = [pscustomobject]@{ Scheme = $balanced; SchemeName = 'Balanced'; Values = @([pscustomobject]@{ Setting = 'CPMINCORES'; AC = 4; DC = 10; UserAC = $false; UserDC = $false }) }
        Restore-UndoSnapshot -Snapshot $snap
        Should -Invoke Invoke-Powercfg -Times 0 -Exactly -ParameterFilter { $ArgumentList[0] -match '^/set(ac|dc)valueindex$' -and $ArgumentList -contains 'CPMINCORES' }
        Should -Invoke Remove-UserPowerSettingValue -Times 1 -Exactly -ParameterFilter { $Path -eq $userKey -and $Name -eq 'ACSettingIndex' }
        Should -Invoke Remove-UserPowerSettingValue -Times 1 -Exactly -ParameterFilter { $Path -eq $userKey -and $Name -eq 'DCSettingIndex' }
    }

    It 'deletes the Override values it created in the Best performance power mode' {
        $snap = [pscustomobject]@{ Scheme = $bestPerformance; SchemeName = 'Best performance'; Values = @([pscustomobject]@{ Setting = 'CPMINCORES'; AC = 50; DC = $null; UserAC = $false; UserDC = $false }) }
        Restore-UndoSnapshot -Snapshot $snap
        Should -Invoke Invoke-Powercfg -Times 0 -Exactly -ParameterFilter { $ArgumentList[0] -match '^/set(ac|dc)valueindex$' }
        Should -Invoke Remove-UserPowerSettingValue -Times 2 -Exactly
        Should -Invoke Remove-UserPowerSettingValue -Times 1 -Exactly -ParameterFilter { $Path -eq $modeKey -and $Name -eq 'OverrideACSettingIndex' }
        Should -Invoke Remove-UserPowerSettingValue -Times 1 -Exactly -ParameterFilter { $Path -eq $modeKey -and $Name -eq 'OverrideDCSettingIndex' }
    }

    It 'writes back a value that had an explicit user value and deletes only the one that had none' {
        $snap = [pscustomobject]@{ Scheme = $balanced; SchemeName = 'Balanced'; Values = @([pscustomobject]@{ Setting = 'CPMINCORES'; AC = 25; DC = 10; UserAC = $true; UserDC = $false }) }
        Restore-UndoSnapshot -Snapshot $snap
        Should -Invoke Invoke-Powercfg -Times 1 -Exactly -ParameterFilter { $ArgumentList[0] -eq '/setacvalueindex' -and $ArgumentList[1] -eq $balanced -and $ArgumentList -contains 'CPMINCORES' -and "$($ArgumentList[-1])" -eq '25' }
        Should -Invoke Invoke-Powercfg -Times 0 -Exactly -ParameterFilter { $ArgumentList[0] -eq '/setdcvalueindex' -and $ArgumentList -contains 'CPMINCORES' }
        Should -Invoke Remove-UserPowerSettingValue -Times 1 -Exactly -ParameterFilter { $Path -eq $userKey -and $Name -eq 'DCSettingIndex' }
        Should -Invoke Remove-UserPowerSettingValue -Times 0 -Exactly -ParameterFilter { $Name -eq 'ACSettingIndex' }
    }

    It 'unhides the setting before it writes or deletes a value and reapplies the scheme after the restore' {
        $script:calls = [System.Collections.Generic.List[string]]::new()
        Mock Show-PowerSetting { $script:calls.Add('show') }
        Mock Invoke-Powercfg { $script:calls.Add($ArgumentList[0]); [pscustomobject]@{ Ok = $true; Text = '' } }
        Mock Remove-UserPowerSettingValue { $script:calls.Add('remove') }
        $snap = [pscustomobject]@{ Scheme = $balanced; SchemeName = 'Balanced'; Values = @([pscustomobject]@{ Setting = 'CPMINCORES'; AC = 25; DC = 10; UserAC = $true; UserDC = $false }) }
        Restore-UndoSnapshot -Snapshot $snap
        Should -Invoke Show-PowerSetting -Times 1 -Exactly
        Should -Invoke Invoke-Powercfg -Times 1 -Exactly -ParameterFilter { $ArgumentList[0] -eq '/setactive' -and $ArgumentList[1] -eq 'SCHEME_CURRENT' }
        $script:calls[0] | Should -Be 'show'
        $script:calls | Should -Contain '/setacvalueindex'
        $script:calls | Should -Contain 'remove'
        $script:calls[-1] | Should -Be '/setactive'
    }

    It 'still writes the recorded values back from an undo file of 1.3.0 that has no user-value flags' {
        $snap = [pscustomobject]@{ Scheme = $balanced; SchemeName = 'Balanced'; Values = @([pscustomobject]@{ Setting = 'CPMINCORES'; AC = 4; DC = 10 }) }
        Restore-UndoSnapshot -Snapshot $snap
        Should -Invoke Invoke-Powercfg -Times 1 -Exactly -ParameterFilter { $ArgumentList[0] -eq '/setacvalueindex' -and $ArgumentList -contains 'CPMINCORES' -and "$($ArgumentList[-1])" -eq '4' }
        Should -Invoke Invoke-Powercfg -Times 1 -Exactly -ParameterFilter { $ArgumentList[0] -eq '/setdcvalueindex' -and $ArgumentList -contains 'CPMINCORES' -and "$($ArgumentList[-1])" -eq '10' }
        Should -Invoke Remove-UserPowerSettingValue -Times 0 -Exactly
    }

    It 'stops with the Windows error when a value cannot be deleted, instead of reporting it as restored' {
        Mock Remove-UserPowerSettingValue { throw 'Deleting ACSettingIndex under the scheme failed (Windows error 5).' }
        $snap = [pscustomobject]@{ Scheme = $balanced; SchemeName = 'Balanced'; Values = @([pscustomobject]@{ Setting = 'CPMINCORES'; AC = 4; DC = 10; UserAC = $false; UserDC = $false }) }
        { Restore-UndoSnapshot -Snapshot $snap } | Should -Throw -ExpectedMessage '*Windows error 5*'
    }
}

Describe 'Remove-UserPowerSettingValue' {
    BeforeAll {
        . $scriptPath
    }

    It 'deletes a value of a registry key itself, and a value that is already gone is no error' {
        $path = "HKCU:\Software\cpu-parking-disabler-tests-$PID"
        $subPath = $path -replace '^HKCU:\\?', ''
        $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($subPath)
        $key.SetValue('ACSettingIndex', 100, [Microsoft.Win32.RegistryValueKind]::DWord)
        $key.Close()
        Remove-UserPowerSettingValue ([Microsoft.Win32.Registry]::CurrentUser) $path 'ACSettingIndex'
        $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($subPath)
        $key.GetValueNames() | Should -BeNullOrEmpty
        $key.Close()
        { Remove-UserPowerSettingValue ([Microsoft.Win32.Registry]::CurrentUser) $path 'ACSettingIndex' } | Should -Not -Throw
        [Microsoft.Win32.Registry]::CurrentUser.DeleteSubKey($subPath)
    }

    It 'deletes a value of a key that grants Administrators read access only, as the runner images do' -Skip:(-not $isAdmin) {
        $path = "HKCU:\Software\cpu-parking-disabler-tests-$PID"
        $subPath = $path -replace '^HKCU:\\?', ''
        $key = [Microsoft.Win32.Registry]::CurrentUser.CreateSubKey($subPath)
        $key.SetValue('ACSettingIndex', 100, [Microsoft.Win32.RegistryValueKind]::DWord)
        $key.Close()
        $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($subPath, [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree, [System.Security.AccessControl.RegistryRights]::ChangePermissions)
        $acl = New-Object Security.AccessControl.RegistrySecurity
        $acl.SetSecurityDescriptorSddlForm('O:BAG:SYD:P(A;;KA;;;SY)(A;;KR;;;BA)(A;;KR;;;BU)')
        $key.SetAccessControl($acl)
        $key.Close()
        { Remove-ItemProperty -LiteralPath $path -Name ACSettingIndex -ErrorAction Stop } | Should -Throw -Because 'without the restore privilege Windows refuses this key, as it did on the runner images'
        Remove-UserPowerSettingValue ([Microsoft.Win32.Registry]::CurrentUser) $path 'ACSettingIndex'
        $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($subPath)
        $key.GetValueNames() | Should -BeNullOrEmpty
        $key.Close()
        $key = [Microsoft.Win32.Registry]::CurrentUser.OpenSubKey($subPath, [Microsoft.Win32.RegistryKeyPermissionCheck]::ReadWriteSubTree, [System.Security.AccessControl.RegistryRights]::ChangePermissions)
        $acl = $key.GetAccessControl()
        $acl.AddAccessRule((New-Object Security.AccessControl.RegistryAccessRule([Security.Principal.SecurityIdentifier]'S-1-5-32-545', 'FullControl', 'Allow')))
        $key.SetAccessControl($acl)
        $key.Close()
        [Microsoft.Win32.Registry]::CurrentUser.DeleteSubKey($subPath)
    }

    It 'leaves no key behind when the path is wrong' {
        $path = "HKCU:\Software\cpu-parking-disabler-tests-$PID\absent"
        { Remove-UserPowerSettingValue ([Microsoft.Win32.Registry]::CurrentUser) $path 'ACSettingIndex' } | Should -Not -Throw
        Test-Path -LiteralPath $path | Should -BeFalse
    }
}

Describe 'PSScriptInfo version placeholder' {
    It 'is exactly .VERSION 0.0.0, the line release.yml stamps' {
        $lines = @(Select-String -LiteralPath $scriptPath -Pattern '^\.VERSION\b' | ForEach-Object Line)
        $lines.Count | Should -Be 1
        $lines[0] | Should -BeExactly '.VERSION 0.0.0'
    }
}

Describe 'Invoke-Powercfg under ErrorActionPreference Stop' {
    BeforeAll {
        $fn = Find-ScriptNode { param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Invoke-Powercfg' }
        . ([scriptblock]::Create($fn.Extent.Text))
        $script:stubError = 'stub powercfg failed'
        Set-Content -LiteralPath (Join-Path $TestDrive 'powercfg.cmd') -Value "@echo $stubError 1>&2`r`n@exit /b 1" -Encoding Ascii
        $script:savedPath = $env:PATH
        $env:PATH = "$TestDrive;$env:PATH"
    }

    AfterAll {
        $env:PATH = $savedPath
    }

    It 'returns a failed call with its stderr text instead of throwing' {
        $ErrorActionPreference = 'Stop'
        $result = Invoke-Powercfg @('/stub')
        $result.Ok | Should -BeFalse
        $result.Text | Should -Match $stubError
    }
}

Describe 'the irm | iex rerun forwards a single mode switch to powershell.exe -File' {
    It 'binds -Status in the rerun when it is the only forwarded switch' {
        $forwarder = Find-ScriptNode { param($n) $n -is [System.Management.Automation.Language.FunctionDefinitionAst] -and $n.Name -eq 'Get-ForwardedSwitchList' }
        $bootstrap = Find-ScriptNode { param($n) $n -is [System.Management.Automation.Language.IfStatementAst] -and $n.Clauses[0].Item1.Extent.Text -eq '-not $PSCommandPath' }
        $rerun = @($bootstrap.Clauses[0].Item2.Statements | Where-Object { $_.Extent.Text -match '^(\$fwd\s*=|powershell\s)' })
        $rerun.Count | Should -Be 2
        $stub = Join-Path $TestDrive 'rerun-stub.ps1'
        Set-Content -LiteralPath $stub -Value 'param([switch]$Status, [switch]$Undo) "Status=$Status Undo=$Undo"' -Encoding Ascii
        $code = @('param($Status, $Undo, $saved)', $forwarder.Extent.Text) + @($rerun | ForEach-Object { $_.Extent.Text })
        & ([scriptblock]::Create($code -join "`n")) $true $false $stub | Should -Be 'Status=True Undo=False'
    }
}

Describe '-Status only reads' {
    BeforeAll {
        $script:copy = Join-Path $TestDrive 'cpu-parking-disabler.ps1'
        Copy-Item -LiteralPath $scriptPath -Destination $copy
        $script:savedPath = $env:PATH
        # Every value off target, so a run that went on past -Status would write
        # all four; the stub logs every call it gets.
        $script:callLog = Join-Path $TestDrive 'powercfg.log'
        Install-PowercfgStub @(
            '@echo off'
            '>>"%~dp0powercfg.log" echo %*'
            'if /i "%~1"=="/getactivescheme" goto scheme'
            'echo     0x00000032'
            'echo     0x00000032'
            'exit /b 0'
            ':scheme'
            'echo Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced)'
            'exit /b 0'
        )
    }

    AfterAll {
        $env:PATH = $savedPath
    }

    It 'shows the current state, writes nothing and leaves the undo branch alone when -Undo is given too' {
        Mock Get-CimInstance { [pscustomobject]@{ Name = 'Intel(R) Core(TM) i9-14900F'; NumberOfCores = 24; NumberOfLogicalProcessors = 32 } } -ParameterFilter { $ClassName -eq 'Win32_Processor' }
        Mock Get-CimInstance { }
        Mock Read-Host { 'n' }
        Mock Write-Host { if ("$Object" -like 'ERROR:*') { "$Object" } }
        Mock Start-Process { }
        Mock Set-ItemProperty { }
        Mock Start-Sleep { }
        $output = & $copy -Status -Undo
        ($output | Where-Object { "$_" -like 'ERROR:*' }) -join "`n" | Should -BeNullOrEmpty -Because 'the run must not end in the trap'
        Should -Invoke Write-Host -Times 1 -Exactly -ParameterFilter { "$Object" -like 'CPU *:*' }
        Should -Invoke Write-Host -Times 0 -Exactly -ParameterFilter { "$Object" -like '*nothing to undo*' } -Because '-Status skips elevation, so it must never reach a branch that writes'
        $calls = @(Get-Content -LiteralPath $callLog)
        $calls | Should -Contain '/getactivescheme' -Because 'the run reads through the stub'
        $calls -match '^/set' | Should -BeNullOrEmpty -Because '-Status skips elevation, so it must never reach a branch that writes'
        Should -Invoke Set-ItemProperty -Times 0 -Exactly
        Should -Invoke Start-Process -Times 0 -Exactly
    }
}

Describe 'a whole run on a Ryzen 9 with two CCDs' {
    BeforeAll {
        $script:copy = Join-Path $TestDrive 'cpu-parking-disabler.ps1'
        Copy-Item -LiteralPath $scriptPath -Destination $copy
        $script:savedPath = $env:PATH
        Install-PowercfgStub @(
            '@echo off'
            'if /i "%~1"=="/getactivescheme" goto scheme'
            'if /i "%~4"=="PERFEPP" goto zero'
            'if /i "%~4"=="PERFEPP1" goto zero'
            'echo     %STUB_MIN_CORES%'
            'echo     %STUB_MIN_CORES%'
            'exit /b 0'
            ':scheme'
            'echo Power Scheme GUID: 381b4222-f694-41f0-9685-ff5bb260df2e  (Balanced)'
            'exit /b 0'
            ':zero'
            'echo     0x00000000'
            'echo     0x00000000'
            'exit /b 0'
        )
    }

    BeforeEach {
        Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.json' | Remove-Item
        $script:shownLines = [System.Collections.Generic.List[string]]::new()
        Mock Get-CimInstance { }
        Mock Get-ItemProperty { }
        Mock Read-Host { 'n' }
        Mock Write-Host { $shownLines.Add("$Object") }
        Mock Set-ItemProperty { }
        Mock Start-Sleep { }
    }

    AfterAll {
        $env:PATH = $savedPath
        Remove-Item -Path 'Env:STUB_MIN_CORES'
    }

    It 'says there is nothing to do without asking' -Skip:(-not $isAdmin) {
        $env:STUB_MIN_CORES = '0x00000064'
        Mock Get-CimInstance { [pscustomobject]@{ Name = 'AMD Ryzen 9 7950X3D 16-Core Processor'; NumberOfCores = 16; NumberOfLogicalProcessors = 32 } } -ParameterFilter { $ClassName -eq 'Win32_Processor' }
        & $copy
        Should -Invoke Read-Host -Times 0 -Exactly -Because 'a run that will change nothing has nothing to confirm'
        @($shownLines -like 'All values already at target*').Count | Should -Be 1
    }

    It '<Does> on an <Cpu>' -Skip:(-not $isAdmin) -ForEach @(
        @{ Cpu = 'AMD Ryzen 9 7950X3D 16-Core Processor'; Does = 'prints the note, asks and takes no for an answer'; Asks = 1; UndoFiles = 0 }
        @{ Cpu = 'AMD Ryzen 9 9950X 16-Core Processor'; Does = 'prints the note and goes on without asking'; Asks = 0; UndoFiles = 1 }
    ) {
        $env:STUB_MIN_CORES = '0x00000032'
        Mock Get-CimInstance { [pscustomobject]@{ Name = $Cpu; NumberOfCores = 16; NumberOfLogicalProcessors = 32 } } -ParameterFilter { $ClassName -eq 'Win32_Processor' }
        & $copy
        $shownLines -match '^ERROR' | Should -BeNullOrEmpty
        @($shownLines -like "NOTE: $Cpu has *").Count | Should -Be 1
        Should -Invoke Read-Host -Times $Asks -Exactly
        @($shownLines -eq 'Nothing changed.').Count | Should -Be $Asks
        @(Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.json').Count | Should -Be $UndoFiles
    }
}

Describe 'the Best performance power mode of a Balanced plan' {
    BeforeAll {
        $script:copy = Join-Path $TestDrive 'cpu-parking-disabler.ps1'
        Copy-Item -LiteralPath $scriptPath -Destination $copy
        $script:savedPath = $env:PATH
        $script:callLog = Join-Path $TestDrive 'powercfg.log'
        $script:plan = '5f0d9a3c-1b7e-4c52-9a64-2e8b7c1d0f36'
        $script:highPerformance = '8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c'
        $script:bestPerformance = 'ded574b5-45a0-4f42-8737-46345c09c238'
        $script:bestEfficiency = '961cc777-2547-4f9d-8174-7d86181b8a7a'
        $script:modeKeyFormat = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\PowerSettings\54533251-82be-4824-96c1-47b60b740d00\{0}\DefaultPowerSchemeValues\$bestPerformance"
        $script:targets = [ordered]@{ CPMINCORES = 100; CPMINCORES1 = 100; PERFEPP = 0; PERFEPP1 = 0 }
        $script:settingIds = @{
            CPMINCORES = '0cc5b647-c1df-4637-891a-dec35c318583'; CPMINCORES1 = '0cc5b647-c1df-4637-891a-dec35c318584'
            PERFEPP = '36687f9e-e3a5-4dbf-b1dc-15eb381c6863'; PERFEPP1 = '36687f9e-e3a5-4dbf-b1dc-15eb381c6864'
        }
        Install-PowercfgStub @(
            '@echo off'
            '>>"%~dp0powercfg.log" echo %*'
            'if /i "%~1"=="/getactivescheme" goto scheme'
            'if /i "%~1 %~2"=="/setacvalueindex ded574b5-45a0-4f42-8737-46345c09c238" exit /b %STUB_MODE_WRITE_EXIT%'
            'if /i not "%~1"=="/qh" exit /b 0'
            'if /i "%~2 %~3 %~4"=="SCHEME_CURRENT SUB_NONE PERSONALITY" goto plantype'
            'if /i not "%~3"=="SUB_PROCESSOR" exit /b 1'
            'if /i "%~2"=="OVERLAY_SCHEME_CURRENT" goto current'
            'set target=0x00000064'
            'if /i "%~4"=="PERFEPP" set target=0x00000000'
            'if /i "%~4"=="PERFEPP1" set target=0x00000000'
            'if /i "%~2"=="ded574b5-45a0-4f42-8737-46345c09c238" goto %STUB_MODE_VALUES%'
            'goto %STUB_PLAN_VALUES%'
            ':scheme'
            'echo Power Scheme GUID: %STUB_ACTIVE_PLAN%  (Test plan)'
            'exit /b 0'
            ':plantype'
            'echo     Current AC Power Setting Index: 0x0000000%STUB_PLAN_TYPE%'
            'echo     Current DC Power Setting Index: 0x0000000%STUB_PLAN_TYPE%'
            'exit /b 0'
            ':current'
            'if "%STUB_MODE_IN_USE%"=="" exit /b 1'
            'echo Power Scheme GUID: %STUB_MODE_IN_USE%  (Test overlay)'
            'exit /b 0'
            ':target'
            'echo     Current AC Power Setting Index: %target%'
            'echo     Current DC Power Setting Index: %target%'
            'echo.'
            'exit /b 0'
            ':acOnly'
            'echo     Current AC Power Setting Index: %target%'
            'echo     Current DC Power Setting Index: None'
            'exit /b 0'
            ':dcOnly'
            'echo     Current AC Power Setting Index: None'
            'echo     Current DC Power Setting Index: %target%'
            'exit /b 0'
            ':parked'
            'echo     Current AC Power Setting Index: 0x00000021'
            'echo     Current DC Power Setting Index: 0x00000021'
            'exit /b 0'
            ':empty'
            'exit /b 1'
            ':shipped'
            'echo Power Scheme GUID: ded574b5-45a0-4f42-8737-46345c09c238  (Max Performance Overlay)'
            'echo   GUID Alias: OVERLAY_SCHEME_MAX'
            'if /i "%~4"=="CPMINCORES1" exit /b 0'
            'set own=0x00000021'
            'if /i "%~4"=="CPMINCORES" set own=0x00000032'
            'echo       Possible Settings increment: 0x00000001'
            'echo     Current AC Power Setting Index: %own%'
            'echo     Current DC Power Setting Index: None'
            'echo.'
            'exit /b 0'
        )
    }

    BeforeEach {
        Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.json' | Remove-Item
        Set-Content -LiteralPath $callLog -Value $null
        $env:STUB_ACTIVE_PLAN = $plan
        $env:STUB_PLAN_TYPE = '2'
        $env:STUB_PLAN_VALUES = 'target'
        $env:STUB_MODE_VALUES = 'shipped'
        $env:STUB_MODE_IN_USE = $bestPerformance
        $env:STUB_MODE_WRITE_EXIT = '0'
        $script:shownLines = [System.Collections.Generic.List[string]]::new()
        Mock Get-CimInstance { [pscustomobject]@{ Name = 'Intel(R) Core(TM) Ultra 9 285K'; NumberOfCores = 24; NumberOfLogicalProcessors = 24 } } -ParameterFilter { $ClassName -eq 'Win32_Processor' }
        Mock Get-CimInstance { }
        Mock Read-Host { 'n' }
        Mock Write-Host { $shownLines.Add("$Object") }
        Mock Start-Process { }
        Mock Start-Sleep { }
        Mock Set-ItemProperty { }
        Mock Set-ItemProperty { Add-Content -LiteralPath $callLog -Value "unhide $(Split-Path -Leaf $Path)" -Encoding Ascii } -ParameterFilter { $Name -eq 'Attributes' -and $Value -eq 0 }
        $script:goneLines = [System.Collections.Generic.List[string]]::new()
        Mock Test-Path { $false } -ParameterFilter { $LiteralPath -like 'HKLM:\*' }
        Mock Write-Verbose { $goneLines.Add("$Message") }
        Mock Get-ItemProperty { }
        Mock Get-ItemProperty { [pscustomobject]@{ OverrideACSettingIndex = 50 } } -ParameterFilter { "$Path$LiteralPath" -eq ($modeKeyFormat -f $settingIds.CPMINCORES) }
    }

    AfterAll {
        $env:PATH = $savedPath
        Remove-Item -Path 'Env:STUB_*'
    }

    It '-Status names the mode in use and shows which values it sets on its own' {
        & $copy -Status
        @($shownLines -match '^Power mode\s+: Best performance$').Count | Should -Be 1
        $shownLines -match 'Best power efficiency' | Should -BeNullOrEmpty
        @($shownLines -match '^\s+CPMINCORES\s+50\s+-\s+100\s+->').Count | Should -Be 1 -Because 'the mode sets AC only, and a word instead of a number is no value'
        @($shownLines -match '^\s+CPMINCORES1\s+-\s+-\s+100\s+->').Count | Should -Be 1 -Because 'the mode does not carry this setting'
        @($shownLines -match '^\s+PERFEPP\s+33\s+-\s+0\s+->').Count | Should -Be 1
        @(Get-Content -LiteralPath $callLog) -match '^/set' | Should -BeNullOrEmpty
    }

    It '-Status calls the mode Balanced when none is picked' {
        $env:STUB_MODE_IN_USE = ''
        & $copy -Status
        $LASTEXITCODE | Should -Be 0 -Because 'powercfg answers exit 1 when no mode is picked, and that is no failure of -Status'
        $shownLines -match '^ERROR' | Should -BeNullOrEmpty
        @($shownLines -match '^Power mode\s+: Balanced$').Count | Should -Be 1
        $shownLines -match 'Best power efficiency' | Should -BeNullOrEmpty
    }

    It 'stops when a setting of the plan has no <Missing> value, which only a mode may leave out' -ForEach @(
        @{ Missing = 'AC or DC'; PlanValues = 'scheme' }
        @{ Missing = 'DC'; PlanValues = 'acOnly' }
        @{ Missing = 'AC'; PlanValues = 'dcOnly' }
    ) {
        $env:STUB_PLAN_VALUES = $PlanValues
        & $copy -Status
        @($shownLines -match '^ERROR: unexpected powercfg output for CPMINCORES').Count | Should -Be 1
    }

    It '-Status says the script leaves the Best power efficiency mode alone while that mode is on' {
        $env:STUB_MODE_IN_USE = $bestEfficiency
        & $copy -Status
        @($shownLines -match '^Power mode\s+: Best power efficiency$').Count | Should -Be 1
        @($shownLines -match 'Best power efficiency mode is on.*any parking or EPP value it sets wins').Count | Should -Be 1
    }

    It 'writes the four values to the plan and to the mode <When>, and the undo file records both' -Skip:(-not $isAdmin) -ForEach @(
        @{ When = 'while it is on'; InUse = $true }
        @{ When = 'before anyone picks it'; InUse = $false }
    ) {
        if (-not $InUse) { $env:STUB_MODE_IN_USE = '' }
        & $copy
        $shownLines -match '^ERROR' | Should -BeNullOrEmpty
        [string[]]$calls = Get-Content -LiteralPath $callLog
        foreach ($setting in $targets.Keys) {
            $unhidden = [array]::IndexOf($calls, "unhide $($settingIds[$setting])")
            $unhidden | Should -BeGreaterOrEqual 0 -Because "$setting is hidden by default"
            foreach ($scheme in 'SCHEME_CURRENT', $bestPerformance) {
                foreach ($side in 'ac', 'dc') {
                    [array]::IndexOf($calls, "/set${side}valueindex $scheme SUB_PROCESSOR $setting $($targets[$setting])") | Should -BeGreaterThan $unhidden -Because "Windows can ignore a value of a hidden setting ($scheme $setting $side)"
                }
            }
        }
        $calls[-1] | Should -Be '/setactive SCHEME_CURRENT' -Because 'Windows applies the values of a mode only when the plan is set again'
        $shownLines | Should -Contain "Applied to power scheme 'Test plan' and the Best performance power mode:"
        $undo = Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.json' | Get-Content -Raw | ConvertFrom-Json
        $undo.Scheme | Should -Be $plan
        @($undo.Values).Count | Should -Be 4
        $undo.PowerMode.Scheme | Should -Be $bestPerformance
        $undo.PowerMode.SchemeName | Should -Be 'Best performance'
        @($undo.PowerMode.Values).Count | Should -Be 4
        $minCores = $undo.PowerMode.Values | Where-Object Setting -eq 'CPMINCORES'
        $minCores.AC | Should -Be 50
        $minCores.DC | Should -BeNullOrEmpty
        $minCores.UserAC | Should -BeTrue
        $minCores.UserDC | Should -BeFalse
        ($undo.PowerMode.Values | Where-Object Setting -eq 'PERFEPP').UserAC | Should -BeFalse
    }

    It '-Undo puts the plan and the mode back while <Active> is active' -Skip:(-not $isAdmin) -ForEach @(
        @{ Active = 'that plan'; Switched = 0 }
        @{ Active = 'High performance'; Switched = 1 }
    ) {
        & $copy
        Set-Content -LiteralPath $callLog -Value $null
        if ($Switched) {
            $env:STUB_ACTIVE_PLAN = $highPerformance
            $env:STUB_PLAN_TYPE = '1'
        }
        & $copy -Undo
        $shownLines -match '^ERROR' | Should -BeNullOrEmpty
        @($shownLines -match '^That scheme is not the active one').Count | Should -Be $Switched
        $calls = @(Get-Content -LiteralPath $callLog)
        @($calls -match '^/set(ac|dc)valueindex') | Should -Be @("/setacvalueindex $bestPerformance SUB_PROCESSOR CPMINCORES 50") -Because 'that is the only value the user had set'
        $planGone = @($goneLines | Where-Object { $_ -match '^(AC|DC)SettingIndex under .+\\User\\PowerSchemes\\' + $plan + '\\.+ was already gone$' })
        $planGone.Count | Should -Be 8 -Because 'no side of the plan held a value the user had set'
        $modeGone = @($goneLines | Where-Object { $_ -match '^Override(AC|DC)SettingIndex under .+\\DefaultPowerSchemeValues\\' + $bestPerformance + ' was already gone$' })
        $modeGone.Count | Should -Be 7 -Because 'CPMINCORES AC in the mode was a value the user had set, so it is written back instead'
        $goneLines | Where-Object { $_ -like 'OverrideACSettingIndex under *\0cc5b647-c1df-4637-891a-dec35c318583\DefaultPowerSchemeValues*' } | Should -BeNullOrEmpty
        @(Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.applied.json').Count | Should -Be 1
    }

    It '-Undo keeps the undo file when the mode cannot be put back' -Skip:(-not $isAdmin) {
        & $copy
        $env:STUB_MODE_WRITE_EXIT = '1'
        & $copy -Undo
        @($shownLines -match '^ERROR: powercfg /setacvalueindex CPMINCORES failed').Count | Should -Be 1
        @(Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.applied.json').Count | Should -Be 0 -Because 'a file marked as applied is never undone again'
    }

    It '-Undo of a file from before the script knew the mode touches only the plan' -Skip:(-not $isAdmin) {
        $old = @{ Scheme = $plan; SchemeName = 'Test plan'; Values = @(@{ Setting = 'CPMINCORES'; AC = 4; DC = 4; UserAC = $true; UserDC = $true }) }
        ConvertTo-Json $old -Depth 4 | Set-Content -LiteralPath (Join-Path $TestDrive 'parking_undo_20260101_000000.json') -Encoding UTF8
        & $copy -Undo
        $shownLines -match '^ERROR' | Should -BeNullOrEmpty
        $calls = @(Get-Content -LiteralPath $callLog)
        @($calls -match '^/set(ac|dc)valueindex').Count | Should -Be 2
        $calls -match $bestPerformance | Should -BeNullOrEmpty
        $goneLines | Should -BeNullOrEmpty -Because 'a file from before the script knew the mode carries user values only'
    }

    It 'changes only the plan when <Case>, and names the mode in use only where a mode counts' -Skip:(-not $isAdmin) -ForEach @(
        @{ Case = 'the plan is of the High performance type'; PlanType = '1'; ModeValues = 'shipped'; ModeCounts = 0 }
        @{ Case = 'the plan is of the Power saver type'; PlanType = '0'; ModeValues = 'shipped'; ModeCounts = 0 }
        @{ Case = 'Windows has nothing in the Best performance mode'; PlanType = '2'; ModeValues = 'empty'; ModeCounts = 1 }
    ) {
        $env:STUB_PLAN_TYPE = $PlanType
        $env:STUB_MODE_VALUES = $ModeValues
        $env:STUB_PLAN_VALUES = 'parked'
        $env:STUB_MODE_IN_USE = $bestEfficiency
        & $copy
        $shownLines -match '^ERROR' | Should -BeNullOrEmpty
        @($shownLines -match '^Power mode\s+: Best power efficiency$').Count | Should -Be $ModeCounts
        @($shownLines -match 'Best power efficiency mode is on').Count | Should -Be (2 * $ModeCounts) -Because 'a run says it with the current values and again with the result'
        @($shownLines -match 'CPU parking: DISABLED|EPP: 0 \(max performance\)').Count | Should -Be (2 - 2 * $ModeCounts) -Because 'the values of the mode in use win over the written ones'
        $shownLines | Should -Contain "Applied to power scheme 'Test plan':"
        $writes = @(@(Get-Content -LiteralPath $callLog) -match '^/set(ac|dc)valueindex')
        $writes.Count | Should -Be 8
        $writes -notmatch ' SCHEME_CURRENT ' | Should -BeNullOrEmpty
        $undo = Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.json' | Get-Content -Raw | ConvertFrom-Json
        $undo.PSObject.Properties.Name | Should -Not -Contain 'PowerMode'
    }

    It '<Says> that no core is parked when Windows <Counts>' -Skip:(-not $isAdmin) -ForEach @(
        @{ Says = 'says'; Counts = 'counts none'; ParkingStatus = 0; Lines = 1 }
        @{ Says = 'does not say'; Counts = 'counts one'; ParkingStatus = 1; Lines = 0 }
        @{ Says = 'does not say'; Counts = 'has no counters'; ParkingStatus = $null; Lines = 0 }
    ) {
        Mock Get-CimInstance { if ($null -ne $ParkingStatus) { [pscustomobject]@{ Name = '0,0'; ParkingStatus = $ParkingStatus } } } -ParameterFilter { $ClassName -eq 'Win32_PerfFormattedData_Counters_ProcessorInformation' }
        & $copy
        $shownLines -match '^ERROR' | Should -BeNullOrEmpty
        @($shownLines -match 'CPU parking: DISABLED').Count | Should -Be 1
        @($shownLines -match 'no core is parked').Count | Should -Be $Lines
    }

    It 'has nothing to do when the plan and the mode are both at target' -Skip:(-not $isAdmin) {
        $env:STUB_MODE_VALUES = 'target'
        & $copy
        @($shownLines -match '^All values already at target').Count | Should -Be 1
        @($shownLines -match '^Power mode\s+: Best performance$').Count | Should -Be 1
        @(Get-Content -LiteralPath $callLog) -match '^/set' | Should -BeNullOrEmpty
        @(Get-ChildItem -LiteralPath $TestDrive -Filter 'parking_undo_*.json').Count | Should -Be 0
    }
}

Describe 'PSScriptInfo metadata for the PowerShell Gallery' {
    BeforeAll {
        $script:infoValue = {
            param([string]$Key)
            $line = @(Select-String -LiteralPath $scriptPath -Pattern "^\.$Key\b" | ForEach-Object Line)
            $line.Count | Should -Be 1 -Because "PSScriptInfo has exactly one .$Key line"
            ($line[0] -replace "^\.$Key\s*", '').Trim()
        }
    }

    It 'PSScriptInfo copyright is the LICENSE copyright line' {
        $license = Join-Path $PSScriptRoot '..\LICENSE'
        & $infoValue 'COPYRIGHT' | Should -BeExactly (Get-Content -LiteralPath $license)[2]
    }

    It 'PSScriptInfo tags list PSEdition_Desktop and PSEdition_Core' {
        $tags = (& $infoValue 'TAGS') -split '\s+'
        $tags | Should -Contain 'PSEdition_Desktop'
        $tags | Should -Contain 'PSEdition_Core'
    }

    It 'PSScriptInfo release notes are the /releases page of .PROJECTURI' {
        & $infoValue 'RELEASENOTES' | Should -BeExactly ((& $infoValue 'PROJECTURI') + '/releases')
    }
}
