# senior-sec-squad — instalador para Windows (PowerShell)
# Uso: .\install.ps1 [-Global] [-Agent claude,codex] [-Project] [-Link] [-Uninstall]
param(
  [switch]$Global,
  [switch]$Project,
  [string]$Agent = "",
  [switch]$All,
  [switch]$Link,
  [switch]$Uninstall,
  [string]$Path = "",
  [string]$Repo = "Fast4gc/senior-sec-squad",
  [string]$Branch = "main",
  [switch]$DryRun,
  [switch]$Yes,
  [switch]$Help
)

$ErrorActionPreference = "Stop"
$SkillName = "senior-sec-squad"
$Mode = if ($Global) { "global" } else { "local" }
$SrcRoot = ""
$TmpDir = ""

function Write-Log($msg) { Write-Host "[install] $msg" }

if ($Help) {
  @"
senior-sec-squad — instalador (PowerShell)

  .\install.ps1                          # agentes detectados, no projeto
  .\install.ps1 -Global                  # global, agentes detectados
  .\install.ps1 -Global -Agent claude,codex
  .\install.ps1 -Project -Agent opencode
  .\install.ps1 -Link                    # symlink: git pull atualiza
  .\install.ps1 -Uninstall -All -Yes
  .\install.ps1 -DryRun                  # so mostra o que faria

Parametros: -Global -Project -Agent -All -Link -Uninstall -Path -Repo -Branch -DryRun -Yes
"@
  exit 0
}

function Find-Source {
  $here = $PSScriptRoot
  $candidate = Join-Path $here "skills\$SkillName\SKILL.md"
  if (Test-Path $candidate) {
    $script:SrcRoot = $here
    return (Join-Path $here "skills\$SkillName")
  }
  if ((Test-Path (Join-Path $here "SKILL.md")) -and (Test-Path (Join-Path $here "agents"))) {
    $script:SrcRoot = $here
    return $here
  }
  $cwd = (Get-Location).Path
  $candidate = Join-Path $cwd "skills\$SkillName\SKILL.md"
  if (Test-Path $candidate) {
    $script:SrcRoot = $cwd
    return (Join-Path $cwd "skills\$SkillName")
  }

  Write-Log "fonte local nao encontrada; baixando $Repo@$Branch"
  $script:TmpDir = Join-Path ([System.IO.Path]::GetTempPath()) ("sss-" + [guid]::NewGuid().ToString("N"))
  New-Item -ItemType Directory -Path $script:TmpDir -Force | Out-Null
  $url = "https://github.com/$Repo/archive/refs/heads/$Branch.zip"
  $zip = Join-Path $script:TmpDir "repo.zip"
  Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
  Expand-Archive -Path $zip -DestinationPath $script:TmpDir -Force
  $script:SrcRoot = $script:TmpDir
  return (Join-Path $script:TmpDir "skills\$SkillName")
}

function Get-Target($agent) {
  $root = if ($Mode -eq "global") { $HOME } else { (Get-Location).Path }
  switch ($agent) {
    "claude"   { return Join-Path $root ".claude\skills\$SkillName" }
    "codex"    {
      if ($Mode -eq "global") { return Join-Path $HOME ".codex\skills\$SkillName" }
      return Join-Path (Get-Location).Path ".agents\skills\$SkillName"
    }
    "cursor"   { return Join-Path $root ".cursor\skills\$SkillName" }
    "opencode" {
      if ($Mode -eq "global") { return Join-Path $HOME ".config\opencode\skills\$SkillName" }
      return Join-Path (Get-Location).Path ".opencode\skills\$SkillName"
    }
    "universal" { return Join-Path $root ".agents\skills\$SkillName" }
    default { throw "agente desconhecido: $agent" }
  }
}

function Get-DetectedAgents {
  $found = @()
  $root = if ($Mode -eq "global") { $HOME } else { (Get-Location).Path }
  $checks = @(
    @{ name = "claude";   path = (Join-Path $root ".claude") },
    @{ name = "codex";    path = (Join-Path $root $(if ($Mode -eq "global") { ".codex" } else { ".agents" })) },
    @{ name = "cursor";   path = (Join-Path $root ".cursor") },
    @{ name = "opencode"; path = (Join-Path $root $(if ($Mode -eq "global") { ".config\opencode" } else { ".opencode" })) }
  )
  foreach ($c in $checks) { if (Test-Path $c.path) { $found += $c.name } }
  if ($found.Count -eq 0) { $found = @("claude", "codex", "cursor", "opencode") }
  return $found
}

try {
  $agents = @()
  if ($All) { $agents = @("claude", "codex", "cursor", "opencode", "universal") }
  elseif ($Agent -ne "") { $agents = $Agent -split "," | ForEach-Object { $_.Trim() } }
  else { $agents = Get-DetectedAgents }

  if ($Path -ne "" -and $agents.Count -gt 1) {
    Write-Log "aviso: -Path com varios agentes instala todos no mesmo destino"
  }

  if ($Uninstall -and -not $DryRun -and -not $Yes) {
    $answer = Read-Host "[install] remover a skill de $($agents.Count) destino(s)? [y/N]"
    if ($answer -notmatch '^(y|yes|sim)$') { Write-Log "cancelado"; exit 0 }
  }

  $src = if ($Uninstall) { "" } else { Find-Source }

  foreach ($agent in $agents) {
    $target = if ($Path -ne "") { $Path } else { Get-Target $agent }

    if ($Uninstall) {
      Write-Log "$agent: remover $target"
      if (-not $DryRun -and (Test-Path $target)) { Remove-Item -Recurse -Force $target }
      continue
    }

    if ($Link) {
      Write-Log "$agent: linkar $target -> $src"
      if (-not $DryRun) {
        $parent = Split-Path -Parent $target
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
        try {
          New-Item -ItemType SymbolicLink -Path $target -Target $src -Force | Out-Null
        } catch {
          Write-Log "symlink negado; usando junction"
          New-Item -ItemType Junction -Path $target -Target $src -Force | Out-Null
        }
      }
    } else {
      Write-Log "$agent: copiar $src -> $target"
      if (-not $DryRun) {
        New-Item -ItemType Directory -Path $target -Force | Out-Null
        Copy-Item -Path (Join-Path $src "*") -Destination $target -Recurse -Force
      }
    }
  }

  if (-not $Uninstall -and -not $DryRun) {
    $agentRoot = if ($Mode -eq "global") { $HOME } else { (Get-Location).Path }
    $canonical = Join-Path $agentRoot ".agents\senior-sec-squad"
    New-Item -ItemType Directory -Path (Join-Path $canonical "artifacts") -Force | Out-Null
    Copy-Item -Path (Join-Path $src "agents\*.md") -Destination $canonical -Force

    $rootAgents = Join-Path $SrcRoot "AGENTS.md"
    $localAgents = Join-Path (Get-Location).Path "AGENTS.md"
    if ($Mode -eq "local" -and (Test-Path $rootAgents) -and -not (Test-Path $localAgents)) {
      Copy-Item -Path $rootAgents -Destination $localAgents
      Write-Log "AGENTS.md criado na raiz do projeto"
    }
  }

  Write-Log "concluido. Reinicie o agente ou abra uma nova sessao."
} finally {
  if ($TmpDir -ne "" -and (Test-Path $TmpDir)) { Remove-Item -Recurse -Force $TmpDir -ErrorAction SilentlyContinue }
}
