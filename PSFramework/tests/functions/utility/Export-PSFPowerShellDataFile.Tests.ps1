Describe "Export-PSFPowerShellDataFile Unit Tests" -Tag "UnitTests" {
	BeforeAll {
		$data = @{
			Name  = 'Fred'
			Age   = 66
			Child = @{ Level1 = @{ Level2 = @{ Level3 = 'deep' } } }
		}
	}
	BeforeEach {
		$path = Join-Path -Path $TestDrive -ChildPath "export-$(New-Guid).psd1"
	}

	Describe "Exports data to file" {
		It "Should write the file without error" {
			{ $data | Export-PSFPowerShellDataFile -Path $path -ErrorAction Stop } | Should -Not -Throw
			Test-Path -LiteralPath $path | Should -BeTrue
		}
		It "Should write data that Import-PSFPowerShellDataFile reads back" {
			$data | Export-PSFPowerShellDataFile -Path $path
			$imported = Import-PSFPowerShellDataFile -Path $path
			$imported.Name | Should -Be 'Fred'
			$imported.Age | Should -Be 66
		}
	}

	Describe "Honors the -Depth parameter" {
		It "Should stop nesting after two levels by default" {
			$data | Export-PSFPowerShellDataFile -Path $path
			$content = Get-Content -LiteralPath $path -Raw
			$content | Should -Match 'Level1'
			$content | Should -Not -Match 'Level2'
		}
		It "Should stop nesting after one level with -Depth 1" {
			$data | Export-PSFPowerShellDataFile -Path $path -Depth 1
			$content = Get-Content -LiteralPath $path -Raw
			$content | Should -Match 'Child'
			$content | Should -Not -Match 'Level1'
		}
		It "Should export the full structure with a sufficiently large -Depth" {
			$data | Export-PSFPowerShellDataFile -Path $path -Depth 10
			$content = Get-Content -LiteralPath $path -Raw
			$content | Should -Match 'Level3'
			$content | Should -Match 'deep'
		}
	}
}
