BeforeDiscovery {
    . (Join-Path $PSScriptRoot '..\tools\Get-ParkingSeriesTable.ps1') -SeriesPath 'unit-test'
    $script:reportNames = @($seriesDesigns.Keys)
    $script:quotedTables = @(
        @{ Series = 'parking-retest-2'; Section = 'Pre-registered comparisons' }
        @{ Series = 'parking-retest-2'; Section = 'Pre-registered tests' }
        @{ Series = 'parking-retest-2'; Section = 'Burst' }
        @{ Series = 'parking-retest-2'; Section = 'Uncapped game' }
        @{ Series = 'parking-retest-2'; Section = 'Capped game' }
        @{ Series = 'parking-retest-2-ceiling'; Section = 'Pre-registered tests' }
        @{ Series = 'parking-retest-2-ceiling'; Section = 'Described comparisons' }
        @{ Series = 'parking-retest-2-ceiling'; Section = 'Burst' }
        @{ Series = 'parking-retest-2-ceiling'; Section = 'Uncapped game' }
    )
}

BeforeAll {
    . (Join-Path $PSScriptRoot '..\tools\Get-ParkingSeriesTable.ps1') -SeriesPath 'unit-test'
    $script:repoRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
    $script:results = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\results'))
    $script:checksName = 'testbed-checks'
    $script:rulesName = 'parking-retest-2.rules.md'
    $script:amendmentsHeading = "`n## Amendments`n"

    function Read-ResultText {
        param([Parameter(Mandatory)][string]$Name)
        [System.IO.File]::ReadAllText((Join-Path $script:results $Name)).Replace("`r`n", "`n")
    }

    function Get-SectionTable {
        param([Parameter(Mandatory)][string]$Markdown, [Parameter(Mandatory)][string]$Heading)
        $lines = $Markdown.Replace("`r`n", "`n") -split "`n"
        $at = [Array]::IndexOf($lines, "## $Heading")
        if ($at -lt 0) { throw "no section '$Heading'" }
        $start = $at + 1
        while ($start -lt $lines.Count -and -not $lines[$start].StartsWith('|')) {
            if ($lines[$start].StartsWith('## ')) { throw "no table in the section '$Heading'" }
            $start++
        }
        $end = $start
        while ($end + 1 -lt $lines.Count -and $lines[$end + 1].StartsWith('|')) { $end++ }
        $lines[$start..$end] -join "`n"
    }

    function ConvertTo-CanonicalText {
        param($Value)
        if ($null -eq $Value) { return 'null' }
        if ($Value -is [string]) { return '"' + $Value + '"' }
        if ($Value -is [bool]) { return [string]$Value }
        if ($Value -is [datetime]) { return $Value.ToString('o', [System.Globalization.CultureInfo]::InvariantCulture) }
        if ($Value -is [System.ValueType]) { return ([double]$Value).ToString('R', [System.Globalization.CultureInfo]::InvariantCulture) }
        if ($Value -is [System.Collections.IEnumerable]) { return '[' + ((@($Value) | ForEach-Object { ConvertTo-CanonicalText $_ }) -join ',') + ']' }
        '{' + ((@($Value.PSObject.Properties) | ForEach-Object { $_.Name + ':' + (ConvertTo-CanonicalText $_.Value) }) -join ',') + '}'
    }

    function Get-GitText {
        param([Parameter(Mandatory)][string]$Arguments)
        $info = New-Object System.Diagnostics.ProcessStartInfo
        $info.FileName = 'git'
        $info.Arguments = $Arguments
        $info.WorkingDirectory = $script:repoRoot
        $info.RedirectStandardOutput = $true
        $info.RedirectStandardError = $true
        $info.UseShellExecute = $false
        $process = [System.Diagnostics.Process]::Start($info)
        $stderr = $process.StandardError.ReadToEndAsync()
        $buffer = New-Object System.IO.MemoryStream
        $process.StandardOutput.BaseStream.CopyTo($buffer)
        $process.WaitForExit()
        [pscustomobject]@{ ExitCode = $process.ExitCode; Bytes = $buffer.ToArray(); Error = $stderr.Result }
    }

    function Format-About {
        param([Parameter(Mandatory)]$Value, [Parameter(Mandatory)][int]$Digits)
        [math]::Round([math]::Abs((ConvertTo-WrittenDecimal $Value)), $Digits).ToString($displayFormat, $invariant)
    }

    function Get-TestRow {
        param([Parameter(Mandatory)][string]$Series, [Parameter(Mandatory)][string]$State, [Parameter(Mandatory)][string]$Reference, [Parameter(Mandatory)][string]$Metric)
        $rows = @($script:summaries[$Series].analysis.tests | Where-Object { $_.state -ceq $State -and $_.reference -ceq $Reference -and $_.metric -ceq $Metric -and -not $_.PSObject.Properties['minusState'] })
        if ($rows.Count -ne 1) { throw "$Series holds $($rows.Count) tested rows $State vs $Reference on $Metric" }
        $rows[0]
    }

    $script:seriesFolders = @(Get-ChildItem -LiteralPath $script:results -Directory | Where-Object { $_.Name -cne $script:checksName })
    $script:ceilingName = @($seriesDesigns.Keys | Where-Object { $seriesDesigns[$_].block -ceq 'ceiling' })[0]
    $script:mainName = @($seriesDesigns.Keys | Where-Object { $seriesDesigns[$_].block -ceq 'main' })[0]
    $script:reports = @{}
    $script:summaries = @{}
    foreach ($name in $seriesDesigns.Keys) {
        $topUp = if ($name -ceq $script:ceilingName) { Join-Path $script:results $ceilingTopUpSeriesName } else { '' }
        $script:reports[$name] = New-SeriesReport -SeriesPath (Join-Path $script:results $name) -TopUpSeriesPath $topUp
        $script:summaries[$name] = ConvertFrom-Json -InputObject (Read-ResultText "$name.summary.json")
    }
    $script:readme = Read-ResultText 'README.md'
    $script:flatReadme = $script:readme -replace '\s+', ' '
    $script:mainReadme = [System.IO.File]::ReadAllText((Join-Path $script:repoRoot 'README.md')).Replace("`r`n", "`n")
    $script:flatMainReadme = $script:mainReadme -replace '\s+', ' '

    $script:benchResults = @(foreach ($folder in $script:seriesFolders) {
            foreach ($file in @(Get-ChildItem -LiteralPath $folder.FullName -Recurse -File -Filter 'parking-bench-*.json')) {
                [pscustomobject]@{ Series = $folder.Name; Path = $file.FullName; Result = (Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json) }
            }
        })

    $script:minWake = Get-TestRow -Series $mainName -State 'min' -Reference 'stock' -Metric 'lastWorkerWakeMs'
    $script:minFps = Get-TestRow -Series $mainName -State 'min' -Reference 'stock' -Metric 'avgFps'
    $script:minLow1 = Get-TestRow -Series $mainName -State 'min' -Reference 'stock' -Metric 'low1PctMs'
    $script:mixedFps = Get-TestRow -Series $mainName -State 'min-epp' -Reference 'stock' -Metric 'avgFps'
    $script:mixedLow1 = Get-TestRow -Series $mainName -State 'min-epp' -Reference 'stock' -Metric 'low1PctMs'
    $script:ceilingWake = Get-TestRow -Series $script:ceilingName -State 'maxcores25-min' -Reference 'maxcores25' -Metric 'lastWorkerWakeMs'
    $script:headline = [ordered]@{
        wake    = 'from about {0} ms to about {1} ms' -f (Format-About $minWake.referenceMedian 0), (Format-About $minWake.stateMedian 1)
        fps     = 'about {0} fps of {1} ({2}%)' -f (Format-About $minFps.shift 0), (Format-About $minFps.referenceMedian 0), (Format-About $minFps.shiftPctOfReference 2)
        low1    = 'about {0}% worse' -f (Format-About $minLow1.shiftPctOfReference 1)
        ceiling = '{0} ms against {1} ms' -f (Format-About $ceilingWake.referenceMedian 0), (Format-About $ceilingWake.stateMedian 1)
    }
}

Describe 'the published series' {
    It 'holds exactly the pre-registered series and the ceiling top-up as folders' {
        $expected = @(@($seriesDesigns.Keys) + $ceilingTopUpSeriesName | Sort-Object)
        @($seriesFolders | ForEach-Object { $_.Name } | Sort-Object) | Should -Be $expected
    }

    It 'the committed tables of <_> are what the table script writes from the committed files' -ForEach $reportNames {
        $reports[$_].Markdown.Replace("`r`n", "`n") | Should -BeExactly (Read-ResultText "$_.tables.md")
    }

    It 'the committed summary of <_> holds the numbers the table script computes from the committed files' -ForEach $reportNames {
        $computed = ConvertFrom-Json -InputObject (ConvertTo-Json -InputObject $reports[$_].Summary -Depth 12)
        ConvertTo-CanonicalText $computed | Should -BeExactly (ConvertTo-CanonicalText $summaries[$_])
    }

    It 'the README quotes the <Section> table of <Series> verbatim' -ForEach $quotedTables {
        $block = Get-SectionTable -Markdown $reports[$Series].Markdown -Heading $Section
        $readme.Contains("`n`n" + $block + "`n`n") | Should -BeTrue
    }

    It 'the README links the folder and the tables of <_>' -ForEach $reportNames {
        $readme.Contains("]($_.tables.md)") | Should -BeTrue
        $readme.Contains("]($_/)") | Should -BeTrue
    }

    It 'the README links the top-up folder, the rules file and the data release' {
        $readme.Contains("]($ceilingTopUpSeriesName/)") | Should -BeTrue
        $readme.Contains("]($rulesName)") | Should -BeTrue
        $readme | Should -Match 'releases/tag/bench-data-parking-retest-2\)'
    }

    It 'the stock state of the main series is the Balanced AC value of <_> in testbed-checks/qh-balanced.txt' -ForEach @('CPMINCORES', 'CPMINCORES1', 'PERFEPP', 'PERFEPP1') {
        $alias = $_
        $capture = Get-Content -Path (Join-Path $results "$checksName\qh-balanced.txt") -Raw
        $m = [regex]::Match($capture, "(?s)GUID Alias: $alias\r?\n.*?Current AC Power Setting Index: 0x([0-9a-f]+)")
        $m.Success | Should -BeTrue
        $balanced = [Convert]::ToInt32($m.Groups[1].Value, 16)
        $plan = Get-Content -Path (Join-Path $results "$mainName\plan.json") -Raw | ConvertFrom-Json
        $stock = @($plan.boots | ForEach-Object { $_.states } | Where-Object { $_.label -ceq 'stock' } | ForEach-Object { $_.settings.$alias } | Sort-Object -Unique)
        $stock | Should -Be @($balanced)
    }
}

Describe 'the pre-registered rules' {
    It 'the rules file above Amendments is its text at the commit the README links' {
        $commits = @([regex]::Matches($readme, "blob/([0-9a-f]{7,40})/bench/results/$([regex]::Escape($rulesName))") | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
        $commits.Count | Should -Be 1
        (Get-GitText "merge-base --is-ancestor $($commits[0]) HEAD").ExitCode | Should -Be 0 -Because 'the linked commit is in the history of this one'
        $shown = Get-GitText "show $($commits[0]):bench/results/$rulesName"
        $shown.ExitCode | Should -Be 0 -Because $shown.Error
        $then = [System.Text.Encoding]::UTF8.GetString($shown.Bytes).Replace("`r`n", "`n")
        $now = Read-ResultText $rulesName
        $thenAt = $then.IndexOf($amendmentsHeading)
        $nowAt = $now.IndexOf($amendmentsHeading)
        $thenAt | Should -BeGreaterThan 0
        $nowAt | Should -BeGreaterThan 0
        $now.Substring(0, $nowAt) | Should -BeExactly $then.Substring(0, $thenAt)
    }
}

Describe 'the bench script' {
    It 'every bench JSON of every series folder, failed attempts included, records one bench script SHA256, and the README quotes it' {
        $benchResults.Count | Should -BeGreaterThan 0
        @($benchResults | Where-Object { -not $_.Result.metadata.benchScript.sha256 }) | Should -BeNullOrEmpty
        @($benchResults | Where-Object { $_.Path -like '*\failed\*' }).Count | Should -BeGreaterThan 0
        $hashes = @($benchResults | ForEach-Object { $_.Result.metadata.benchScript.sha256 } | Sort-Object -Unique)
        $hashes.Count | Should -Be 1 -Because 'every result of the three series ran the same parking-bench.ps1'
        $readme.Contains($hashes[0]) | Should -BeTrue -Because 'bench/results/README.md should quote the script hash the results record'
        $readme.Contains('](../parking-bench.ps1)') | Should -BeFalse -Because 'a relative link shows HEAD, not the script that produced the results'
    }

    It 'links the commit whose parking-bench.ps1, checked out with CRLF line endings, hashes to the recorded SHA256' {
        $commits = @([regex]::Matches($readme, 'blob/([0-9a-f]{7,40})/bench/parking-bench\.ps1') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
        $commits.Count | Should -Be 1
        $shown = Get-GitText "show $($commits[0]):bench/parking-bench.ps1"
        $shown.ExitCode | Should -Be 0 -Because $shown.Error
        $text = [System.Text.Encoding]::ASCII.GetString($shown.Bytes).Replace("`r`n", "`n").Replace("`n", "`r`n")
        $sha = [System.Security.Cryptography.SHA256]::Create()
        $hash = ([System.BitConverter]::ToString($sha.ComputeHash([System.Text.Encoding]::ASCII.GetBytes($text)))).Replace('-', '').ToLowerInvariant()
        $hash | Should -Be (@($benchResults | ForEach-Object { $_.Result.metadata.benchScript.sha256 } | Sort-Object -Unique)[0])
    }
}

Describe 'bench/results/README.md matches the series' {
    It 'quotes the headline numbers and verdicts of the tested rows in the short answer' {
        $minWake.verdict | Should -Be 'helped'
        $minFps.verdict | Should -Be 'hurt'
        $minLow1.verdict | Should -Be 'hurt'
        $minLow1.shiftPctOfReference | Should -BeGreaterThan 0 -Because 'a longer 1% low is worse'
        $ceilingWake.verdict | Should -Be 'helped'
        foreach ($phrase in $headline.Values) {
            $flatReadme.Contains($phrase) | Should -BeTrue -Because "bench/results/README.md should say '$phrase'"
        }
        $flatReadme.Contains(('`helped`, in {0} of {1} boots' -f $minWake.lower, $minWake.boots.Count)) | Should -BeTrue
        $flatReadme.Contains(('(`helped`, {0} of {1} boots' -f $ceilingWake.lower, $ceilingWake.boots.Count)) | Should -BeTrue
    }

    It 'quotes the mixed effect of the script''s two changes from its rows' {
        $mixedFps.verdict | Should -Be 'hurt'
        $mixedLow1.verdict | Should -Be 'hurt'
        @($mixedFps.mixed, $mixedLow1.mixed) | Should -Be @($true, $true)
        $quote = 'average fps `hurt` by {0} fps ({1}%), 1% low `hurt` by {2}%' -f (Format-About $mixedFps.shift 2), (Format-About $mixedFps.shiftPctOfReference 2), (Format-About $mixedLow1.shiftPctOfReference 2)
        $flatReadme.Contains($quote) | Should -BeTrue -Because "bench/results/README.md should say '$quote'"
    }

    It 'names every cannot tell row of the main block, and every other row not helped or hurt reads no difference' {
        $rows = @($summaries[$mainName].analysis.tests)
        $wakeWord = @{ lastWorkerWakeMs = 'burst wake' }
        foreach ($row in @($rows | Where-Object { $_.verdict -eq 'cannot tell' })) {
            $wakeWord.ContainsKey($row.metric) | Should -BeTrue -Because 'the short answer names a cannot tell row by its metric'
            $quote = 'the {0} of `{1}` against `{2}`' -f $wakeWord[$row.metric], $row.state, $row.reference
            $flatReadme.Contains($quote) | Should -BeTrue -Because "bench/results/README.md should say '$quote'"
        }
        $flatReadme.Contains('Every other tested row reads `no difference`.') | Should -BeTrue
        @($rows | Where-Object { @('helped', 'hurt', 'cannot tell', 'no difference') -notcontains $_.verdict }) | Should -BeNullOrEmpty
    }

    It 'quotes the repeat boot of the ceiling test from the summary' {
        $topUp = $summaries[$ceilingName].analysis.topUp
        $topUp.series | Should -Be $ceilingTopUpSeriesName
        $original = @($ceilingWake.boots | Where-Object { $_ -ne $topUp.analysisBoot }).Count
        $ceilingWake.p | Should -Be (2 / [math]::Pow(2, $ceilingWake.boots.Count)) -Because 'the README calls it the smallest p the boots can give'
        $flatReadme.Contains(('With {0} pairs left' -f $original)) | Should -BeTrue
        $flatReadme.Contains(('as boot {0}' -f $topUp.analysisBoot)) | Should -BeTrue
        $flatReadme.Contains(('p = {0} is the smallest value {1} boots can give' -f (Format-PValue (ConvertTo-WrittenDecimal $ceilingWake.pHolm)), $ceilingWake.boots.Count)) | Should -BeTrue
    }

    It 'counts the power profile changes before the window from the summaries' {
        $gameModeId = [int]$summaries[$mainName].testbed.'Game Mode power profile'
        $excursion = '0->{0},{0}->3,3->{0}' -f $gameModeId
        $counts = @{}
        foreach ($name in $seriesDesigns.Keys) {
            $summary = $summaries[$name]
            $units = $summary.constants.units
            $games = @($summary.states | Where-Object { $_.step -eq 'game' })
            $on = @($games | Where-Object { $units.($_.label).gameMode -eq 1 } | ForEach-Object { $_.boots.Count } | Measure-Object -Sum).Sum
            $off = @($games | Where-Object { $units.($_.label).gameMode -eq 0 } | ForEach-Object { $_.boots.Count } | Measure-Object -Sum).Sum
            $listed = @($summary.analysis.profileChanges | Where-Object { $_.step -eq 'game' } | ForEach-Object {
                    [pscustomobject]@{ On = ($units.($_.state).gameMode -eq 1); Pattern = (@($_.changes | ForEach-Object { '{0}->{1}' -f $_.from, $_.to }) -join ',') }
                })
            @($listed | Where-Object { $_.On -and $_.Pattern -ne $excursion }) | Should -BeNullOrEmpty
            @($listed | Where-Object { -not $_.On -and $_.Pattern -ne '0->3,3->0' }) | Should -BeNullOrEmpty
            $counts[$name] = @{ On = [int]$on; Off = [int]$off; Excursions = @($listed | Where-Object On).Count; OffChanges = @($listed | Where-Object { -not $_.On }).Count }
        }
        $main = $counts[$mainName]
        $ceiling = $counts[$ceilingName]
        $ceiling.Excursions | Should -Be $ceiling.On
        $flatReadme.Contains(('In the main series {0} of the {1} Game Mode on game steps logged profile 0 -> {2} -> 3 -> {2} before the capture window and the other {3} logged 0 -> {2} only' -f $main.Excursions, $main.On, $gameModeId, ($main.On - $main.Excursions))) | Should -BeTrue
        $flatReadme.Contains(('in the ceiling series all {0} logged 0 -> {1} -> 3 -> {1}' -f $ceiling.On, $gameModeId)) | Should -BeTrue
        $flatReadme.Contains(('{0} of the {1} Game Mode off game steps logged 0 -> 3 -> 0 before the window' -f ($main.OffChanges + $ceiling.OffChanges), ($main.Off + $ceiling.Off))) | Should -BeTrue
    }

    It 'names the workshop map by the title in loads/cs2.json' {
        $cs2 = Get-Content -Path (Join-Path $PSScriptRoot '..\loads\cs2.json') -Raw | ConvertFrom-Json
        $cs2.workshop.title | Should -Not -BeNullOrEmpty
        $readme.Contains(('Workshop map {0} ({1})' -f $cs2.workshop.id, $cs2.workshop.title)) | Should -BeTrue
    }

    It 'names every result file a retried boot overwrote in What went wrong' {
        $wentWrong = [regex]::Match($readme, '(?ms)^## What went wrong\n(.*?)(?=^## |\z)').Groups[1].Value
        foreach ($folder in $seriesFolders) {
            $journal = @(Get-Content -LiteralPath (Join-Path $folder.FullName 'journal.jsonl') | ForEach-Object { $_ | ConvertFrom-Json })
            foreach ($boot in @($journal | Where-Object event -eq 'boot')) {
                foreach ($state in @($boot.states | Where-Object { $_.status -eq 'ok' -and $_.result })) {
                    $captured = [datetime](Get-Content -LiteralPath (Join-Path $folder.FullName $state.result) -Raw | ConvertFrom-Json).capturedAt
                    if ($captured -lt [datetime]$boot.startedAt -or $captured -gt [datetime]$boot.endedAt) {
                        $wentWrong | Should -Match ([regex]::Escape($state.result)) -Because "a retry overwrote $($state.result) in $($folder.Name)"
                    }
                }
            }
        }
    }

    It 'claims <Claim> only when a recorded file shows it' -ForEach @(
        @{ Claim = 'DirectX 11'; Pattern = 'DirectX 11'; Backed = { @($benchResults | Where-Object { @($_.Result.load.extraLaunchFlags) -contains '-dx11' }).Count -gt 0 } }
        @{ Claim = 'Steam offline mode'; Pattern = 'offline mode'; Backed = { @($benchResults | Where-Object { $_.Result.test -eq 'game' -and $_.Result.load.steamOffline }).Count -gt 0 } }
        @{ Claim = 'a 640x360 run'; Pattern = '640x360'; Backed = { @($benchResults | Where-Object { $_.Result.test -eq 'game' -and (Get-Content -LiteralPath $_.Path -Raw) -match '640x360' }).Count -gt 0 } }
        @{ Claim = 'a default-buffer run'; Pattern = 'default buffer drops frames'; Backed = { @($benchResults | Where-Object { $_.Result.test -eq 'game' -and $_.Result.presentMon.circularBufferSize -and $_.Result.presentMon.circularBufferSize -ne 16384 }).Count -gt 0 } }
    ) {
        if ($readme -match $Pattern) { (& $Backed) | Should -BeTrue -Because "bench/results/README.md states '$Pattern'" }
    }
}

Describe 'README.md quotes the verdict of parking-retest-2' {
    It 'quotes the <_> headline from the summaries' -ForEach @('wake', 'fps', 'low1', 'ceiling') {
        $flatMainReadme.Contains($headline[$_]) | Should -BeTrue -Because "README.md should say '$($headline[$_])'"
    }

    It 'links bench/results and never says every state ran in its own boots' {
        $mainReadme.Contains('](bench/results/)') | Should -BeTrue
        $mainReadme | Should -Not -Match 'Every state ran in its own boots'
    }
}

Describe 'the published series carries no PC inventory' {
    BeforeAll {
        $script:recordFields = @{
            '' = @('series', 'boot', 'stateIndex', 'state', 'load', 'capturedAt', 'bench', 'environment')
            'bench' = @('exitCode', 'resultFile', 'files', 'log')
            'state' = @('kind', 'label', 'scheme', 'settings', 'gameMode', 'fpsMax', 'step')
            'state.settings' = @('CPMAXCORES', 'CPMINCORES', 'CPMINCORES1', 'PERFEPP', 'PERFEPP1')
            'environment' = @('cpu', 'bios', 'microcodeRaw', 'hvciEnabled', 'clockFlags', 'powerExplicit', 'drivers', 'enabledNetworkAdapters')
            'environment.cpu' = @('name')
            'environment.bios' = @('board', 'version')
            'environment.clockFlags' = @('disabledynamictick', 'hypervisorlaunchtype', 'tscsyncpolicy', 'useplatformclock', 'useplatformtick')
            'environment.drivers' = @('gpu', 'audio', 'chipset')
            'environment.drivers.gpu' = @('device', 'version')
            'environment.drivers.audio' = @('device', 'version', 'enumerator')
            'environment.drivers.chipset' = @('device', 'version')
        }
        $script:hdAudioDrivers = @{
            audio = @('AMD High Definition Audio Device 10.0.1.41', 'Realtek High Definition Audio 6.0.10007.1')
            chipset = @('High Definition Audio Bus 25.30.0.1', 'High Definition Audio Controller 10.0.26100.9818')
        }
        $script:journalFields = @{
            'start' = @('at', 'event', 'boots', 'services', 'tasks', 'startup', 'network', 'noReboot')
            'boot' = @('at', 'event', 'index', 'startedAt', 'endedAt', 'outcome', 'states', 'failedDir')
            'boot.states' = @('index', 'kind', 'step', 'status', 'result')
            'restored' = @('at', 'event', 'reason')
            'restore-failed' = @('at', 'event', 'reason')
            'cpu-observe' = @('at', 'event', 'boot', 'state', 'process', 'processCpuSeconds', 'unattributedCpuSeconds')
            '*' = @('at', 'event')
        }

        function Get-UnlistedField($Node, [string]$At, [hashtable]$Spec, [string]$Key = $At) {
            foreach ($name in $Node.PSObject.Properties.Name) {
                $path = if ($At) { "$At.$name" } else { $name }
                $specKey = if ($Key) { "$Key.$name" } else { $name }
                if ($Spec[$Key] -notcontains $name) { $path; continue }
                if ($Spec.ContainsKey($specKey)) {
                    foreach ($item in @($Node.$name)) { if ($null -ne $item) { Get-UnlistedField $item $path $Spec $specKey } }
                }
            }
        }

        $script:records = @(foreach ($folder in $seriesFolders) {
                foreach ($file in @(Get-ChildItem -LiteralPath $folder.FullName -Recurse -File -Filter 'boot*-state*-*.json')) {
                    [pscustomobject]@{ File = $file.FullName.Substring($results.Length); Record = (Get-Content -LiteralPath $file.FullName -Raw | ConvertFrom-Json) }
                }
            })
    }

    It 'reads the runner records of every series folder, failed attempts included' {
        @($records | ForEach-Object { ($_.File -split '\\')[1] } | Sort-Object -Unique) | Should -Be @($seriesFolders | ForEach-Object { $_.Name } | Sort-Object)
        @($records | Where-Object { $_.File -like '*\failed\*' }).Count | Should -BeGreaterThan 0
    }

    It 'keeps only the fields the tables need in every runner record' {
        $extra = @(foreach ($item in $records) { Get-UnlistedField $item.Record '' $recordFields | ForEach-Object { "$($item.File): $_" } })
        $extra | Should -BeNullOrEmpty
    }

    It 'keeps exactly the two HD Audio device drivers and the two HD Audio controller drivers in every runner record' {
        foreach ($item in $records) {
            foreach ($kind in $hdAudioDrivers.Keys) {
                $rows = @($item.Record.environment.drivers.$kind | ForEach-Object { "$($_.device) $($_.version)" } | Sort-Object)
                ($rows -join ' | ') | Should -BeExactly ($hdAudioDrivers[$kind] -join ' | ') -Because "$($item.File) drivers.$kind"
            }
        }
    }

    It 'keeps only outcomes and counts in the journal.jsonl of every series folder, no error text' {
        $extra = @(foreach ($folder in $seriesFolders) {
                foreach ($row in @(Get-Content -LiteralPath (Join-Path $folder.FullName 'journal.jsonl') | ForEach-Object { $_ | ConvertFrom-Json })) {
                    $kind = if ($journalFields.ContainsKey([string]$row.event)) { [string]$row.event } else { '*' }
                    Get-UnlistedField $row $kind $journalFields | ForEach-Object { "$($folder.Name) $($row.event): $_" }
                }
            })
        $extra | Should -BeNullOrEmpty
    }
}
