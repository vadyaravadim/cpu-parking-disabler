BeforeAll {
    $script:checksDir = Join-Path $PSScriptRoot '..\results\testbed-checks'
    $script:resultsReadme = Get-Content -Path (Join-Path $PSScriptRoot '..\results\README.md') -Raw -Encoding UTF8
    $script:mainReadme = Get-Content -Path (Join-Path $PSScriptRoot '..\..\README.md') -Raw -Encoding UTF8
    $script:sampleRun = Get-Content -Path (Join-Path $checksDir 'sample-run.txt') -Raw -Encoding UTF8
    $script:flatResultsReadme = $resultsReadme -replace '\s+', ' '
    $script:flatMainReadme = $mainReadme -replace '\s+', ' '
    $script:testbedChecks = [regex]::Match($resultsReadme, '(?ms)^## Testbed checks\r?\n(.*?)(?=^## |\z)').Groups[1].Value

    function Get-SampleRunBlock {
        $blocks = @([regex]::Matches($mainReadme, '(?s)```[a-z]*\r?\n(.*?)```') | ForEach-Object { $_.Groups[1].Value } | Where-Object { $_ -match 'Power scheme\s+:' })
        if ($blocks.Count -ne 1) { throw "README.md should hold one sample run block, found $($blocks.Count)" }
        $blocks[0]
    }

    function Get-QhAcValue([string]$File, [string]$Alias) {
        $capture = Get-Content -Path (Join-Path $checksDir $File) -Raw
        $m = [regex]::Match($capture, "(?s)GUID Alias: $Alias\r?\n.*?Current AC Power Setting Index: 0x([0-9a-f]+)")
        if (-not $m.Success) { throw "$File has no AC value for $Alias" }
        [Convert]::ToInt32($m.Groups[1].Value, 16)
    }

    function Get-PpmProfileRow {
        $capture = Get-Content -Path (Join-Path $checksDir 'ppm-profiles.txt') -Raw
        @([regex]::Matches($capture, '(?m)^\s*(\d+)\s+(\w+)\s+([0-9a-f-]{36})\r?$') | ForEach-Object {
                [pscustomobject]@{ id = [int]$_.Groups[1].Value; name = $_.Groups[2].Value; guid = $_.Groups[3].Value }
            })
    }

    function Get-LogicalCpuCount {
        $counts = @(Get-ChildItem -Path $checksDir -Filter 'status-*.txt' -File | ForEach-Object {
                $m = [regex]::Match((Get-Content -Path $_.FullName -Raw), 'Parked cores\s+:\s+\d+ of (\d+)')
                if (-not $m.Success) { throw "$($_.Name) has no parked-core line" }
                [int]$m.Groups[1].Value
            } | Sort-Object -Unique)
        if ($counts.Count -ne 1) { throw "the status captures disagree on the logical CPU count: $($counts -join ', ')" }
        $counts[0]
    }

    $script:balancedAc = [ordered]@{}
    foreach ($alias in @('CPMINCORES', 'CPMINCORES1', 'PERFEPP', 'PERFEPP1')) { $balancedAc[$alias] = Get-QhAcValue 'qh-balanced.txt' $alias }
}

Describe 'bench/results/README.md quotes the testbed checks' {
    It 'quotes the EPP and soft park latency values of both overlays from their /qh captures' {
        foreach ($file in @('qh-overlay-max.txt', 'qh-overlay-min.txt')) {
            Get-QhAcValue $file 'PERFEPP1' | Should -Be (Get-QhAcValue $file 'PERFEPP') -Because "the README says both EPP values match in $file"
        }
        $latency = Get-QhAcValue 'qh-overlay-max.txt' 'SOFTPARKLATENCY'
        Get-QhAcValue 'qh-overlay-min.txt' 'SOFTPARKLATENCY' | Should -Be $latency
        Get-QhAcValue 'qh-balanced.txt' 'SOFTPARKLATENCY' | Should -Be $latency -Because 'the README calls it Balanced''s value'
        $quote = 'the Max Performance overlay sets both EPP values to {0} on AC, the Better Battery-life overlay to {1}, and both keep `SOFTPARKLATENCY` at {2} microseconds, Balanced''s value' -f (Get-QhAcValue 'qh-overlay-max.txt' 'PERFEPP'), (Get-QhAcValue 'qh-overlay-min.txt' 'PERFEPP'), $latency
        $flatResultsReadme.Contains($quote) | Should -BeTrue -Because "bench/results/README.md should say '$quote'"
    }

    It 'quotes the parked counts of the idle checks from parked-samples.json, in both READMEs' {
        $samples = Get-Content -Path (Join-Path $checksDir 'parked-samples.json') -Raw | ConvertFrom-Json
        $cpus = Get-LogicalCpuCount
        $balanced = @($samples | Where-Object Plan -eq 'balanced' | ForEach-Object { [int]$_.Median } | Sort-Object)
        $high = @($samples | Where-Object Plan -eq 'high-performance' | ForEach-Object { [int]$_.Median } | Sort-Object -Unique)
        $high.Count | Should -Be 1 -Because 'the README gives one High performance count for every round'
        $quote = 'The median sample was {0} of {1} parked on High performance in every round and {2} to {3} of {1} on Balanced' -f $high[0], $cpus, $balanced[0], $balanced[-1]
        $flatResultsReadme.Contains($quote) | Should -BeTrue -Because "bench/results/README.md should say '$quote'"
        $mainQuotes = @([regex]::Matches($flatMainReadme, '\d+ to \d+ of \d+ threads parked at desktop idle') | ForEach-Object { $_.Value })
        $mainQuotes.Count | Should -BeGreaterThan 0
        foreach ($mainQuote in $mainQuotes) { $mainQuote | Should -Be ('{0} to {1} of {2} threads parked at desktop idle' -f $balanced[0], $balanced[-1], $cpus) }
    }

    It 'takes the High performance parking minimum in the main README from the captured Microsoft package' {
        $source = Get-Content -Path (Join-Path $checksDir 'high-performance-parking-source.txt') -Raw
        $m = [regex]::Match($source, '(?s)<Profile SchemeAlias="HighPerformance">.*?<CPMinCores>\s*<AcValue>(\d+)</AcValue>')
        $m.Success | Should -BeTrue
        $minimum = [int]$m.Groups[1].Value
        $minimum | Should -Be (Get-QhAcValue 'qh-high-performance.txt' 'CPMINCORES')
        $source | Should -Match "ProvAcSettingIndex : $minimum\b"
        $source | Should -Match 'ACSettingIndex\s+: 100\b'
        $source | Should -Match 'Family 6 Model 183 Stepping'
        $source | Should -Match 'Family 6 Model 183\.\*'
        $balanced = [regex]::Match($source, '(?s)<Profile SchemeAlias="Balanced">.*?<CPMinCores>\s*<AcValue>(\d+)</AcValue>')
        [int]$balanced.Groups[1].Value | Should -Be (Get-QhAcValue 'qh-balanced.txt' 'CPMINCORES')
        $flatMainReadme.Contains(('E-cores a core parking minimum of {0}% in that plan' -f $minimum)) | Should -BeTrue
    }

    It 'quotes the profile count and the Default and GameMode ids from ppm-profiles.txt' {
        $rows = @(Get-PpmProfileRow)
        $default = @($rows | Where-Object { $_.name -eq 'Default' })
        $gameMode = @($rows | Where-Object { $_.name -eq 'GameMode' })
        $default.Count | Should -Be 1
        $gameMode.Count | Should -Be 1
        $quote = '{0} of them, with the id, name and GUID of each' -f $rows.Count
        $resultsReadme.Contains($quote) | Should -BeTrue -Because "bench/results/README.md should hold '$quote'"
        $ids = 'id {0} is `Default` and' -f $default[0].id
        $resultsReadme.Contains($ids) | Should -BeTrue -Because "bench/results/README.md should hold '$ids'"
        [regex]::IsMatch($resultsReadme, ('and\s+id {0} is `GameMode`' -f $gameMode[0].id)) | Should -BeTrue
        Test-Path -LiteralPath (Join-Path $checksDir 'ppm-profiles.wprp') | Should -BeTrue
    }

    It 'names every setting the <_> overlay carries in its /qh capture' -ForEach @('max', 'min') {
        $capture = Get-Content -Path (Join-Path $checksDir "qh-overlay-$_.txt") -Raw
        $aliases = @([regex]::Matches($capture, '(?m)^\s*Power Setting GUID:[^\r\n]*\r?\n\s*GUID Alias: (\S+)') | ForEach-Object { $_.Groups[1].Value })
        $aliases.Count | Should -BeGreaterThan 0
        $testbedChecks.Contains("``qh-overlay-$_.txt``") | Should -BeTrue
        foreach ($alias in $aliases) {
            $testbedChecks.Contains("``$alias``") | Should -BeTrue -Because "qh-overlay-$_.txt carries $alias"
        }
        if ($testbedChecks -match 'never a parking minimum') {
            @($aliases -match '^CPM(IN|AX)CORES') | Should -BeNullOrEmpty
        }
    }
}

Describe 'README.md shows the sample run of testbed-checks' {
    It 'shows the sample run on the Balanced plan of the testbed checks' {
        Get-SampleRunBlock | Should -Match 'Power scheme\s+:\s+Balanced\s'
    }

    It 'shows the Balanced AC value of <_> from qh-balanced.txt in the sample run' -ForEach @('CPMINCORES', 'CPMINCORES1', 'PERFEPP', 'PERFEPP1') {
        $m = [regex]::Match((Get-SampleRunBlock), "(?m)^\s+$_\s+(\d+)\s+(\d+)\s+\d+")
        $m.Success | Should -BeTrue
        [int]$m.Groups[1].Value | Should -Be $balancedAc[$_]
    }

    It 'the README sample run is the published capture, verbatim' {
        ((Get-SampleRunBlock) -replace '\r\n', "`n").Trim() | Should -BeExactly (($sampleRun -replace '\r\n', "`n").Trim())
    }

    It 'lists the Balanced AC value of <_> from qh-balanced.txt in the Before column of Settings Changed' -ForEach @('CPMINCORES', 'CPMINCORES1', 'PERFEPP', 'PERFEPP1') {
        $m = [regex]::Match($mainReadme, "(?m)^\|\s*``$_``\s*\|[^|]*\|([^|]*)\|")
        $m.Success | Should -BeTrue
        $numbers = @([regex]::Matches($m.Groups[1].Value, '\d+') | ForEach-Object { [int]$_.Value })
        $numbers | Should -Be @($balancedAc[$_])
    }

    It 'gives one parking minimum only when both core classes share it' {
        if ($mainReadme -match 'park down to \d+% of cores') {
            $balancedAc.CPMINCORES1 | Should -Be $balancedAc.CPMINCORES -Because 'README.md quotes a single parking minimum'
        }
    }
}
