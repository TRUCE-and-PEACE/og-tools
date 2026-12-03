function Pkg-Install {
  $pythonCommand = $null
  $pythonArgs = @()
  foreach ($candidate in @('python', 'python3', 'py')) {
    if (-not (Get-Command $candidate -ErrorAction SilentlyContinue)) { continue }
    $candidateArgs = @()
    if ($candidate -eq 'py') { $candidateArgs = @('-3') }
    & $candidate @candidateArgs -c 'import sys; sys.exit(sys.version_info < (3, 11))' 2>$null
    if ($LASTEXITCODE -eq 0) {
      $pythonCommand = $candidate
      $pythonArgs = $candidateArgs
      break
    }
  }
  if ($null -eq $pythonCommand) {
    throw 'Python 3.11+ with venv and pip is required.'
  }

  Webi-Extract
  $srcRoot = $WEBI_EXTRACT_DIR
  if (-not (Test-Path -LiteralPath (Join-Path $srcRoot 'pyproject.toml'))) {
    $roots = @(Get-ChildItem -LiteralPath $WEBI_EXTRACT_DIR -Directory | Where-Object {
      Test-Path -LiteralPath (Join-Path $_.FullName 'pyproject.toml')
    })
    if ($roots.Count -ne 1) { throw 'Expected exactly one Butterfly source directory.' }
    $srcRoot = $roots[0].FullName
  }
  if (-not (Test-Path -LiteralPath (Join-Path $srcRoot 'butterfly/cli.py'))) {
    throw 'Butterfly source archive is missing package files.'
  }

  New-Item -ItemType Directory -Force -Path $WEBI_OPT_DIR, $WEBI_BIN_DIR | Out-Null
  $venvDir = Join-Path $WEBI_OPT_DIR '.venv'
  & $pythonCommand @pythonArgs -m venv $venvDir
  if ($LASTEXITCODE -ne 0) { throw 'Failed to create the Butterfly virtual environment.' }
  $venvPython = Join-Path $venvDir 'Scripts/python.exe'
  & $venvPython -m pip install --no-cache-dir --no-deps --upgrade $srcRoot
  if ($LASTEXITCODE -ne 0) { throw 'Failed to install Butterfly.' }
  $exePath = Join-Path $venvDir 'Scripts/butterfly.exe'
  & $exePath --version
  if ($LASTEXITCODE -ne 0) { throw 'Butterfly installation verification failed.' }

  # Escape percent signs because the launcher is interpreted by cmd.exe.
  $cmdExePath = $exePath.Replace('%', '%%')
  $launcher = "@echo off`r`n`"$cmdExePath`" %*`r`nexit /b %errorlevel%`r`n"
  Set-Content -LiteralPath (Join-Path $WEBI_BIN_DIR 'butterfly.cmd') -Value $launcher -Encoding Default
}

function Pkg-PostInstall {
  Webi-PathAdd
  Write-Host "Installed $WEBI_PKG $WEBI_TAG to $WEBI_BIN_DIR"
  Write-Host 'Run "butterfly --version" in a new terminal to verify.'
}
