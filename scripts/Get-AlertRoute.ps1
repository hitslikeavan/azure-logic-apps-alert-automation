#requires -Version 5.1
<#
.SYNOPSIS
Simulate a routing policy on normalized, trusted source labels.
.DESCRIPTION
Suppress repeats within this input batch. No mailbox access or mail sending.
The returned envelope deliberately omits message body and subject.
#>
[CmdletBinding()]
param([string]$Path="$PSScriptRoot/../examples/messages.json",
      [string]$Rules="$PSScriptRoot/../configurations/rules.json")
$ErrorActionPreference='Stop'
$config=Get-Content -LiteralPath $Rules -Raw | ConvertFrom-Json
if (!$config.Source -or !$config.Queue -or !$config.Subjects.Count -or $config.Subjects -contains '') { throw 'Incomplete routing policy.' }
$seen=[Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
foreach ($item in (Get-Content -LiteralPath $Path -Raw | ConvertFrom-Json)) {
    $id=[string]$item.Id
    $status=if ([string]::IsNullOrWhiteSpace($id)) {'Hold'}
        elseif ($item.Source -cne $config.Source) {'Ignore source'}
        elseif ($config.Subjects -cnotcontains $item.Subject) {'Ignore subject'}
        elseif (!$seen.Add($id)) {'Duplicate'}
        else {'Route'}
    $queue=if ($status -eq 'Route') { $config.Queue } else { '-' }
    [pscustomobject]@{Scenario=$item.Case;Decision=$status;Queue=$queue}
}
