Describe 'ConvertFrom-Yaml sequence pipeline output' {
    BeforeAll {
        Import-Module (Join-Path $PSScriptRoot '../powershell-yaml.psd1')
    }

    It 'emits items from a top-level sequence when requested' {
        $last = '[1, 2, 3]' | ConvertFrom-Yaml -EnumerateSequence | Select-Object -Last 1
        $last | Should -Be 3
        @('[]' | ConvertFrom-Yaml -EnumerateSequence).Count | Should -Be 0
    }

    It 'keeps the top-level sequence as one object by default' {
        $single = '[1]' | ConvertFrom-Yaml | Select-Object -Last 1
        ($single -is [System.Collections.IList]) | Should -BeTrue
        $single.Count | Should -Be 1
    }

    It 'keeps a nested singleton sequence intact' {
        $first = '[[1], [2, 3]]' | ConvertFrom-Yaml -EnumerateSequence | Select-Object -First 1
        ($first -is [System.Collections.IList]) | Should -BeTrue
        $first.Count | Should -Be 1
        $first[0] | Should -Be 1
    }

    It 'respects the document boundary and preserves ordered mappings' {
        $yaml = "[1, 2]`n---`n{b: 2, a: 1}"
        @(ConvertFrom-Yaml $yaml -EnumerateSequence).Count | Should -Be 2
        $items = @(ConvertFrom-Yaml $yaml -AllDocuments -EnumerateSequence -Ordered)
        $items.Count | Should -Be 3
        ($items[2] -is [System.Collections.Specialized.OrderedDictionary]) | Should -BeTrue
        ($items[2].Keys -join ',') | Should -Be 'b,a'
    }
}
