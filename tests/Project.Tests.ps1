Describe 'Workflow replay' {
    It 'routes either subject' {
        $r=& "$PSScriptRoot/../scripts/Get-AlertRoute.ps1"
        if (($r.Decision -join ',') -ne 'Hold,Route,Duplicate,Ignore source,Ignore subject,Route') { throw 'Unexpected sequence' }
    }
    It 'never returns the raw subject or payload' {
        $r=& "$PSScriptRoot/../scripts/Get-AlertRoute.ps1"
        if ($r[0].PSObject.Properties.Name -contains 'Subject' -or $r[0].PSObject.Properties.Name -contains 'Body') { throw 'Content leak' }
    }
    It 'does not allocate a queue to a duplicate' {
        $r=& "$PSScriptRoot/../scripts/Get-AlertRoute.ps1"
        if ($r[2].Queue -ne '-' -or $r[1].Queue -eq '-') { throw 'Routing error' }
    }
    It 'keeps the sample condition aligned with the local rule names' {
        $d=Get-Content "$PSScriptRoot/../configurations/routing.definition.json" -Raw | ConvertFrom-Json
        $c=Get-Content "$PSScriptRoot/../configurations/rules.json" -Raw | ConvertFrom-Json
        foreach ($phrase in (@($c.Source)+$c.Subjects)) {
            if (!$d.actions.Match_alert.expression.Contains("'$phrase'")) { throw 'Rule drift' }
        }
    }
}
