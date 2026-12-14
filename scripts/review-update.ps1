[CmdletBinding(SupportsShouldProcess)]
param([ValidateSet('flectar','zapfast','rustcord')][string]$App,
      [ValidatePattern('^\d+\.\d+\.\d+(?:-beta\.\d+)?$')][string]$Version,
      [switch]$Apply)
$ErrorActionPreference = 'Stop'
if ($Apply -and (!$App -or !$Version)) { throw '-Apply requires -App and -Version' }
$repos = @{flectar='flectar/mail';zapfast='crmne/zapfast';rustcord='VRonGitHub/RustCord'}
$names = if ($App) {@($App)} else {@('flectar','zapfast','rustcord')}
foreach ($name in $names) {
    $repo = $repos[$name]
    $path = Join-Path "$PSScriptRoot/../bucket" "$name.json"
    $m = Get-Content $path -Raw | ConvertFrom-Json
    $uri = if ($Version) {"https://api.github.com/repos/$repo/releases/tags/v$Version"} else {"https://api.github.com/repos/$repo/releases?per_page=20"}
    $r = Invoke-RestMethod -Uri $uri -Headers @{'User-Agent'='desktop-apps-review';Accept='application/vnd.github+json'}
    $release = @($r | Where-Object { !$_.draft -and ($_.tag_name -match '^v\d+\.\d+\.\d+$' -or ($name -eq 'flectar' -and $_.tag_name -match '^v\d+\.\d+\.\d+-beta\.\d+$')) -and (!$_.prerelease -or $name -eq 'flectar') }) | Select-Object -First 1
    if (!$release) {throw "No allowed release for $name"}
    $next = $release.tag_name.Substring(1)
    Write-Host "$name : $($m.version) -> $next : $($release.html_url)"
    if (!$Apply -or $next -eq $m.version) {continue}
    foreach ($arch in $m.architecture.PSObject.Properties) {
        $candidate = $arch.Value.url.Replace($m.version,$next)
        $download = ($candidate -split '#',2)[0]
        $asset = @($release.assets | Where-Object {$_.browser_download_url -ceq $download})
        if ($asset.Count -ne 1 -or $asset[0].digest -notmatch '^sha256:[a-fA-F0-9]{64}$') {throw "Missing asset digest: $download"}
        $digest = $asset[0].digest.Substring(7).ToLowerInvariant()
        $temp = [IO.Path]::GetTempFileName()
        try {
            Invoke-WebRequest -Uri $download -OutFile $temp -UseBasicParsing
            if ((Get-FileHash $temp -Algorithm SHA256).Hash.ToLowerInvariant() -ne $digest) {throw "Hash mismatch: $download"}
        } finally {Remove-Item $temp -Force -ErrorAction SilentlyContinue}
        $arch.Value.url = $candidate
        $arch.Value.hash = $digest
    }
    $m.version = $next
    if ($PSCmdlet.ShouldProcess($path,"Write candidate $next")) {
        [IO.File]::WriteAllText((Resolve-Path $path).Path,(($m | ConvertTo-Json -Depth 20)+[Environment]::NewLine),(New-Object System.Text.UTF8Encoding($false)))
        Write-Host 'Local candidate only. Inspect git diff and release signatures before committing.'
    }
}
