param([switch]$Prepare, [switch]$Verify, [switch]$Public, [switch]$Direct,
      [switch]$Menu, [switch]$Status, [switch]$Stop, [switch]$LocalOnly, [switch]$Preflight)
$ErrorActionPreference = 'Stop'
$env:PYTHONIOENCODING = 'utf-8'
[Console]::OutputEncoding = New-Object System.Text.UTF8Encoding($false)
$packageRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $packageRoot
$configPath = Join-Path $packageRoot 'config\local.json'

function Find-Python($configuredPath) {
    if ($configuredPath -and (Test-Path -LiteralPath $configuredPath -PathType Leaf)) { return $configuredPath }
    $command = Get-Command python.exe -ErrorAction SilentlyContinue
    if ($command -and $command.Source -notmatch '\\Microsoft\\WindowsApps\\') { return $command.Source }
    $launcher = Get-Command py.exe -ErrorAction SilentlyContinue
    if ($launcher) {
        $found = & $launcher.Source -3 -c 'import sys; print(sys.executable)' 2>$null
        if ($LASTEXITCODE -eq 0) { return $found }
    }
}

function Get-ManagedProcesses {
    $proxyFile = Join-Path $packageRoot 'src\mcp_proxy.py'
    $tokenFile = Join-Path $packageRoot 'config\tunnel-token.txt'
    foreach ($candidate in (Get-CimInstance Win32_Process -Filter "Name='python.exe' OR Name='pythonw.exe' OR Name='cloudflared.exe'")) {
        $ownedPath = if ($candidate.Name -eq 'cloudflared.exe') { $tokenFile } else { $proxyFile }
        $argument = '(?i)(?:^|\s)(?:' + [regex]::Escape('"' + $ownedPath + '"') + '|' + [regex]::Escape($ownedPath) + ')(?=\s|$)'
        if ($candidate.CommandLine -and $candidate.CommandLine -match $argument) {
            [pscustomobject]@{ Role=$(if ($candidate.Name -eq 'cloudflared.exe') {'Tunnel'} else {'Proxy'}); ProcessId=$candidate.ProcessId; CreationDate=$candidate.CreationDate }
        }
    }
}

if ($Menu) {
    do {
        Write-Host "`nGemini Local Bridge - Manager" -ForegroundColor Cyan
        Write-Host '1 Start   2 Status   3 Local check   4 Public check'
        Write-Host '5 Stop this folder   6 Prepare   7 Direct public check   8 First deployment check   0 Exit'
        $choice = Read-Host 'Choose a number'
        try {
            switch ($choice) {
                '1' { & $PSCommandPath }
                '2' { & $PSCommandPath -Status }
                '3' { & $PSCommandPath -Verify }
                '4' { & $PSCommandPath -Verify -Public }
                '5' { & $PSCommandPath -Stop }
                '6' { & $PSCommandPath -Prepare }
                '7' { & $PSCommandPath -Verify -Public -Direct }
                '8' { & $PSCommandPath -Preflight }
                '0' { }
                default { Write-Host 'Choose 0 through 8.' }
            }
        } catch {
            Write-Host $_.Exception.Message -ForegroundColor Red
            Write-Host 'Operation failed. See README.md and logs; never share credentials.'
        }
    } while ($choice -ne '0')
    return
}
if ($Preflight) {
    $checks = [System.Collections.Generic.List[object]]::new()
    function Add-Check($Name, $State, $Advice) {
        $checks.Add([pscustomobject]@{ Name=$Name; State=$State; Advice=$Advice })
        Write-Host ("[{0}] {1}: {2}" -f $State, $Name, $Advice)
    }
    Write-Host 'First deployment check (read-only; no installs, service starts or public requests)' -ForegroundColor Cyan
    if ([Environment]::Is64BitOperatingSystem -and $env:PROCESSOR_ARCHITECTURE -ne 'ARM64' -and $env:PROCESSOR_ARCHITEW6432 -ne 'ARM64') {
        Add-Check 'Windows architecture' 'OK' 'Windows x64 target; other computers still require their own connection acceptance.'
    } else { Add-Check 'Windows architecture' 'FAIL' 'Use Windows x64; bundled executables are not a native ARM or 32-bit distribution.' }
    $config = $null
    if (-not (Test-Path -LiteralPath $configPath -PathType Leaf)) {
        Add-Check 'Local configuration' 'FAIL' 'Missing. Choose menu 6 to prepare, then edit config/local.json.'
    } else {
        $parsedConfig = $false
        try { $config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json; $parsedConfig = $true }
        catch { Add-Check 'Local configuration' 'FAIL' 'Cannot parse JSON. Fix config/local.json privately; values omitted.' }
        if ($parsedConfig -and $config -isnot [pscustomobject]) {
            Add-Check 'Local configuration' 'FAIL' 'Must be a JSON object.'
            $config = $null
        }
    }
    $python = $null
    if ($config -and $config.python_exe) {
        if ($config.python_exe -is [string] -and (Test-Path -LiteralPath $config.python_exe -PathType Leaf)) { $python = $config.python_exe }
    } else { $python = Find-Python '' }
    $pythonReady = $false
    if ($python) {
        try {
            $versionLines = & $python -I -S -B -c 'import json,sys; print(json.dumps(dict(ok=sys.version_info >= (3,10), version=list(sys.version_info[:3]))))' 2>$null
            if ($LASTEXITCODE -eq 0) {
                $version = ($versionLines -join "`n") | ConvertFrom-Json
                $pythonReady = $version.ok
            }
        } catch { $pythonReady = $false } # External interpreter failed; report below, without exception data.
    }
    if ($pythonReady) { Add-Check 'Python' 'OK' ('Python ' + ($version.version -join '.') + '; system/user site packages disabled for this check.') }
    else { Add-Check 'Python' 'FAIL' 'Install Python 3.10+ or set python_exe to a valid interpreter. A configured invalid path is not silently replaced.' }
    $snapshot = $null
    if ($pythonReady) {
        try {
            $statusLines = & $python -I -S -B (Join-Path $packageRoot 'src\settings.py') --status 2>$null
            if ($LASTEXITCODE -eq 0) { $snapshot = ($statusLines -join "`n") | ConvertFrom-Json }
        } catch { $snapshot = $null } # Keep collecting prerequisite failures.

        if ($snapshot -and $snapshot.config -eq 'valid') { Add-Check 'Local configuration' 'OK' 'Configuration fields are valid.' }
        elseif (-not @($checks | Where-Object { $_.Name -eq 'Local configuration' -and $_.State -eq 'FAIL' }).Count) { Add-Check 'Local configuration' 'FAIL' 'Invalid configuration fields. Check port integers, distinct ports, path strings and tunnel_mode.' }
    } elseif ($config) { Add-Check 'Local configuration' 'WARN' 'JSON parsed; field validation requires Python 3.10+.' }
    $dependencies = Join-Path $packageRoot 'src\vendor'
    if (-not (Test-Path -LiteralPath (Join-Path $dependencies 'urllib3\__init__.py') -PathType Leaf)) {
        Add-Check 'Private dependency' 'FAIL' 'Missing urllib3. Choose menu 6 or extract the complete runtime ZIP.'
    } elseif (-not $pythonReady) { Add-Check 'Private dependency' 'WARN' 'Files exist; version/import requires a working Python interpreter.' }
    else {
        $dependencyVersion = $null
        try {
            $dependencyVersion = & $python -I -S -B -c 'import pathlib,sys; root=pathlib.Path(sys.argv[1]).resolve(); sys.path.insert(0,str(root)); import urllib3; assert pathlib.Path(urllib3.__file__).resolve().is_relative_to(root); print(urllib3.__version__)' $dependencies 2>$null
        } catch { $dependencyVersion = $null } # Report a failed private import below.
        if ($LASTEXITCODE -eq 0 -and $dependencyVersion -eq '2.8.0') { Add-Check 'Private dependency' 'OK' 'urllib3 2.8.0 imports from this package without global packages.' }
        else { Add-Check 'Private dependency' 'FAIL' 'Private urllib3 import/version failed. Replace with the matching runtime or repair this private dependency directory.' }
    }
    $listeners = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue)
    if ($snapshot -and $snapshot.config -eq 'valid') {
        $bridgeListeners = @($listeners | Where-Object { $_.LocalPort -eq $config.bridge_port -and $_.LocalAddress -in @('127.0.0.1','0.0.0.0') })
        $bridge = if ($config.bridge_exe) { $config.bridge_exe } else { '' }
        if ($bridge -and -not [System.IO.Path]::IsPathRooted($bridge)) { $bridge = Join-Path $packageRoot $bridge }
        if ($bridge -and (Test-Path -LiteralPath $bridge -PathType Leaf)) {
            Add-Check 'Bridge executable' 'OK' 'Configured executable exists; retain the complete upstream distribution. DLL/resource completeness is not checked.'
        } elseif ($bridgeListeners.Count) {
            Add-Check 'Bridge executable' 'WARN' 'Configured executable is missing. A service is already listening; set bridge_exe for startup after reboot.'
        } else { Add-Check 'Bridge executable' 'FAIL' 'Not found. Start your complete Bridge installation or set bridge_exe to its actual path.' }
        if ($bridgeListeners.Count) { Add-Check 'Bridge port' 'OK' ('Port ' + $config.bridge_port + ' is listening; run local diagnostics to verify MCP identity.') }
        else { Add-Check 'Bridge port' 'WARN' ('Port ' + $config.bridge_port + ' is not listening. Start Bridge; this check does not start services.') }
        $proxyListeners = @($listeners | Where-Object LocalPort -eq $config.proxy_port)
        if (-not $proxyListeners.Count) { Add-Check 'Proxy port' 'OK' ('Port ' + $config.proxy_port + ' is available at the time of this check.') }
        else {
            $owned = @(Get-ManagedProcesses | Where-Object Role -eq 'Proxy' | Select-Object -ExpandProperty ProcessId)
            if (@($proxyListeners | Where-Object { $_.OwningProcess -notin $owned }).Count) {
                Add-Check 'Proxy port' 'FAIL' ('Port ' + $config.proxy_port + ' belongs to another process. Resolve the conflict or update proxy_port and ingress together.')
            } else { Add-Check 'Proxy port' 'OK' ('Port ' + $config.proxy_port + ' is already used by this package proxy.') }
        }
        if ($snapshot.tunnel_mode -eq 'external') {
            Add-Check 'Public ingress' 'WARN' 'External mode: keep your own HTTPS tunnel/reverse proxy running. Cloudflare token/client not required.'
        } else {
            $cloudflared = Join-Path $packageRoot 'src\cloudflared\cloudflared.exe'
            if ($config.cloudflared_exe) {
                $cloudflared = $config.cloudflared_exe
                if (-not [System.IO.Path]::IsPathRooted($cloudflared)) { $cloudflared = Join-Path $packageRoot $cloudflared }
            } elseif (-not (Test-Path -LiteralPath $cloudflared -PathType Leaf)) {
                $tunnelCommand = Get-Command cloudflared.exe -ErrorAction SilentlyContinue
                if ($tunnelCommand) { $cloudflared = $tunnelCommand.Source }
            }
            if (Test-Path -LiteralPath $cloudflared -PathType Leaf) { Add-Check 'Tunnel client' 'OK' 'cloudflared file found; connector registration is not checked.' }
            else { Add-Check 'Tunnel client' 'FAIL' 'Missing cloudflared. Extract the runtime ZIP or configure cloudflared_exe/PATH.' }
            if ($snapshot.token -eq 'present') { Add-Check 'Tunnel token' 'OK' 'Token file is nonempty; provider authentication not checked.' }
            else { Add-Check 'Tunnel token' 'FAIL' 'Token file is missing, empty, unreadable or contains whitespace. Save only your connector token privately.' }
        }
    } else { Add-Check 'Bridge / ports / ingress' 'WARN' 'Not checked until configuration fields and Python are valid. Set bridge_exe and ports for this computer.' }
    if ($snapshot -and $snapshot.url -eq 'valid') { Add-Check 'Gemini URL' 'OK' 'Complete URL format valid; no credential values shown and authentication not checked.' }
    else { Add-Check 'Gemini URL' 'FAIL' 'Missing, invalid or unchecked. Save the complete HTTPS Gemini-specific URL copied from Bridge in config/gemini-url.txt.' }
    $failed = @($checks | Where-Object State -eq 'FAIL').Count
    $warnings = @($checks | Where-Object State -eq 'WARN').Count
    Write-Host ("Summary: {0} blocking issue(s), {1} warning(s)." -f $failed, $warnings)
    Write-Host 'After fixes: local diagnostics, public diagnostics, then actual Gemini tool/file acceptance. This check does not verify account availability or public connectivity.'
    if ($failed) { throw 'First deployment check found blocking issues. See the complete list above; nothing was changed.' }
    return
}

if ($Status) {
    $managed = @(Get-ManagedProcesses)
    $listeners = @(Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue)
    $hint = $null
    try {
        if (Test-Path -LiteralPath $configPath -PathType Leaf) {
            $hint = (Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json).python_exe
            if ($hint -isnot [string]) { $hint = $null }
        }
    } catch { $hint = $null } # Diagnostic only; never print malformed JSON values.
    $statusPython = Find-Python $hint
    $snapshot = $null
    if ($statusPython) {
        $statusLines = & $statusPython -B (Join-Path $packageRoot 'src\settings.py') --status 2>$null
            if ($LASTEXITCODE -eq 0) { $snapshot = ($statusLines -join "`n") | ConvertFrom-Json }
    }
    if ($snapshot) {
        $states = @{ missing='MISSING'; empty='EMPTY'; invalid='INVALID FORMAT'; valid='FORMAT VALID';
                     unreadable='UNREADABLE'; present='NONEMPTY (issuer authentication not checked)'; not_needed='NOT NEEDED' }
        Write-Host ('Configuration: ' + $states[$snapshot.config])
        Write-Host ('Gemini URL: ' + $states[$snapshot.url])
        Write-Host ('Tunnel token: ' + $states[$snapshot.token])
        if ($snapshot.config -eq 'valid') {
            $bridgeReady = @($listeners | Where-Object { $_.LocalPort -eq $snapshot.bridge_port -and $_.LocalAddress -in @('127.0.0.1','0.0.0.0') }).Count -gt 0
            Write-Host ('Bridge port ' + $snapshot.bridge_port + ': ' + $(if ($bridgeReady) {'LISTENING (RPC unchecked)'} else {'NOT LISTENING'}))
        } else { Write-Host 'Bridge port: UNKNOWN (fix configuration; Stop remains available)' }
    } else {
        Write-Host 'Configuration / credentials: NOT CHECKED (Python 3.10+ unavailable or checker failed). Stop remains available.'
    }
    $ownProxy = @($managed | Where-Object Role -eq 'Proxy' | Select-Object -ExpandProperty ProcessId)
    $ownedListeners = @($listeners | Where-Object { $_.OwningProcess -in $ownProxy })
    if ($snapshot -and $snapshot.config -eq 'valid') {
        $proxyListener = @($listeners | Where-Object LocalPort -eq $snapshot.proxy_port)
        Write-Host ('Proxy for this folder: ' + $(if (@($proxyListener | Where-Object { $_.OwningProcess -in $ownProxy }).Count) {'LISTENING'} elseif ($proxyListener.Count) {'PORT USED BY ANOTHER PROCESS'} elseif ($ownProxy.Count) {'RUNNING WITHOUT LISTENER'} else {'STOPPED'}))
    } else {
        Write-Host ('Proxy for this folder: ' + $(if ($ownedListeners.Count) {'LISTENING (configured port unchecked)'} elseif ($ownProxy.Count) {'RUNNING WITHOUT LISTENER'} else {'STOPPED'}))
    }
    Write-Host ('Tunnel for this folder: ' + $(if ($snapshot -and $snapshot.tunnel_mode -eq 'external') {'EXTERNAL (check independently)'} elseif (@($managed | Where-Object Role -eq 'Tunnel').Count) {'RUNNING (public HTTPS unchecked)'} else {'STOPPED'}))
    Write-Host 'Local RPC: NOT CHECKED; choose local check. Public HTTPS: NOT CHECKED; choose public check.'
    Write-Host 'Status is read-only, prints no credential values, and does not prove Gemini authorization or file writes.'
    return
}
if ($Stop) {
    $managed = @(Get-ManagedProcesses)
    foreach ($entry in ($managed | Sort-Object Role -Descending)) {
        $current = Get-CimInstance Win32_Process -Filter "ProcessId=$($entry.ProcessId)" -ErrorAction SilentlyContinue
        if ($current -and $current.CreationDate -eq $entry.CreationDate) {
            Stop-Process -Id $entry.ProcessId -ErrorAction Stop
            Write-Host ('Stopped this folder: ' + $entry.Role + ', PID ' + $entry.ProcessId)
        }
    }
    if (-not $managed.Count) { Write-Host 'No managed proxy or tunnel is running for this folder.' }
    Write-Host 'Shared Bridge, system proxy and other folders are left running.'
    return
}
if ($Prepare -and $Verify) { throw 'Choose preparation or verification, not both.' }
if (-not (Test-Path -LiteralPath $configPath)) {
    Copy-Item -LiteralPath (Join-Path $packageRoot 'config\local.example.json') -Destination $configPath
    Write-Host 'Created local configuration; adjust paths if needed. Never commit this file.'
}
try {
    $config = Get-Content -LiteralPath $configPath -Raw -Encoding UTF8 | ConvertFrom-Json
} catch {
    throw 'Configuration cannot be read as JSON. Fix config/local.json; values omitted. Menu, Status and Stop remain available.'
}
foreach ($key in @('bridge_port', 'proxy_port')) {
    $port = $config.$key
    if (($port -isnot [int] -and $port -isnot [long]) -or $port -lt 1 -or $port -gt 65535) {
        throw "$key must be an integer from 1 to 65535."
    }
}
if ($config.bridge_port -eq $config.proxy_port) { throw 'Bridge and proxy must use different ports.' }
$tunnelMode = if ($config.tunnel_mode) { $config.tunnel_mode } else { 'cloudflare' }
if ($tunnelMode -notin @('cloudflare', 'external')) { throw 'tunnel_mode must be cloudflare or external.' }
$python = $config.python_exe
if (-not $python) {
    $pythonCommand = Get-Command python.exe -ErrorAction SilentlyContinue
    if ($pythonCommand -and $pythonCommand.Source -notmatch '\\Microsoft\\WindowsApps\\') {
        $python = $pythonCommand.Source
    } else {
        $pyCommand = Get-Command py.exe -ErrorAction SilentlyContinue
        if ($pyCommand) {
            $python = & $pyCommand.Source -3 -c 'import sys; print(sys.executable)'
            if ($LASTEXITCODE -ne 0) { throw 'Python launcher failed. Set python_exe in config/local.json.' }
        }
    }
}
if (-not $python -or -not (Test-Path -LiteralPath $python -PathType Leaf)) {
    throw 'Install Python 3.10+ and set python_exe in config/local.json to its full executable path.'
}
& $python -B -c 'import sys; assert sys.version_info >= (3, 10), "Python 3.10+ required"'
if ($LASTEXITCODE -ne 0) { throw 'Python version check failed.' }
if ($Prepare) {
    $dependencies = Join-Path $packageRoot 'src\vendor'
    $installed = Join-Path $dependencies 'urllib3\__init__.py'
    if (-not (Test-Path -LiteralPath $installed)) {
        & $python -m pip install --disable-pip-version-check --no-compile --no-deps --target $dependencies -r (Join-Path $packageRoot 'requirements.txt')
        if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed. Check pip, network and proxy settings; see docs/getting-started.md.' }
    }
    $dependencyVersion = & $python -I -S -B -c 'import pathlib,sys; root=pathlib.Path(sys.argv[1]).resolve(); sys.path.insert(0,str(root)); import urllib3; assert pathlib.Path(urllib3.__file__).resolve().is_relative_to(root); print(urllib3.__version__)' $dependencies
    if ($LASTEXITCODE -ne 0 -or $dependencyVersion -ne '2.8.0') { throw 'Local dependency version does not match requirements.txt. Check src/vendor; do not mix versions.' }
    Write-Host "urllib3 $dependencyVersion"
    Write-Host 'Dependencies ready. Choose cloudflare or external mode, configure Bridge and save the complete Gemini URL.'
    return
}
if ($Verify) {
    $checkArguments = @('-B', (Join-Path $packageRoot 'src\verify_connection.py'))
    if ($Public) { $checkArguments += '--public' }
    if ($Direct) { $checkArguments += '--direct' }
    & $python @checkArguments
    if ($LASTEXITCODE -ne 0) { throw 'MCP verification failed. See the error above.' }
    return
}

$bridge = if ($config.bridge_exe) { $config.bridge_exe } else { '' }
if (-not [System.IO.Path]::IsPathRooted($bridge)) { $bridge = Join-Path $packageRoot $bridge }
$runtime = Join-Path $packageRoot 'src'
$cloudflared = Join-Path $runtime 'cloudflared\cloudflared.exe'
if ($config.cloudflared_exe) {
    $cloudflared = $config.cloudflared_exe
    if (-not [System.IO.Path]::IsPathRooted($cloudflared)) { $cloudflared = Join-Path $packageRoot $cloudflared }
} elseif (-not (Test-Path -LiteralPath $cloudflared)) {
    $tunnelCommand = Get-Command cloudflared.exe -ErrorAction SilentlyContinue
    if ($tunnelCommand) { $cloudflared = $tunnelCommand.Source }
}
$proxy = Join-Path $runtime 'mcp_proxy.py'
$token = Join-Path $packageRoot 'config\tunnel-token.txt'
$requiredFiles = @($proxy, (Join-Path $runtime 'vendor\urllib3\__init__.py'))
if ($tunnelMode -eq 'cloudflare' -and -not $LocalOnly) { $requiredFiles += @($cloudflared, $token) }
foreach ($required in $requiredFiles) {
    if (-not (Test-Path -LiteralPath $required -PathType Leaf)) { throw "Missing required file: $required" }
}
& $python -B (Join-Path $runtime 'settings.py')
if ($LASTEXITCODE -ne 0) { throw 'Fix local configuration / Gemini URL before starting.' }
if ($tunnelMode -eq 'cloudflare' -and -not $LocalOnly -and -not (Get-Content -LiteralPath $token -Raw -Encoding UTF8).Trim()) { throw 'config/tunnel-token.txt is empty.' }
$logs = Join-Path $packageRoot 'logs'
New-Item -ItemType Directory -Force -Path $logs | Out-Null

function Wait-Listener($port) {
    $deadline = (Get-Date).AddSeconds(30)
    do {
        if (Get-NetTCPConnection -State Listen | Where-Object LocalPort -eq $port) { return }
        Start-Sleep -Milliseconds 500
    } while ((Get-Date) -lt $deadline)
    throw "Port $port did not start within 30 seconds. Check logs and the Bridge desktop app."
}

$bridgeListener = Get-NetTCPConnection -State Listen | Where-Object LocalPort -eq $config.bridge_port | Select-Object -First 1
if (-not $bridgeListener) {
    if (-not (Test-Path -LiteralPath $bridge -PathType Leaf)) { throw 'Bridge is not listening. Start your complete Bridge installation, or set bridge_exe to its actual path.' }
    Start-Process -FilePath $bridge -ArgumentList '--ensure-service' -WindowStyle Hidden
    Wait-Listener $config.bridge_port
}
Write-Host "Bridge listening: $($config.bridge_port)."
$proxyListener = Get-NetTCPConnection -State Listen | Where-Object LocalPort -eq $config.proxy_port | Select-Object -First 1
if ($proxyListener) {
    $owner = Get-CimInstance Win32_Process -Filter "ProcessId=$($proxyListener.OwningProcess)"
    if (-not $owner.CommandLine -or -not $owner.CommandLine.Contains($proxy)) {
        throw "Proxy port $($config.proxy_port) is used by another process. Resolve that conflict or change config/local.json and Cloudflare ingress together."
    }
} else {
    Start-Process -FilePath $python -ArgumentList "-S -B `"$proxy`"" -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $logs 'proxy.stdout.log') `
        -RedirectStandardError (Join-Path $logs 'proxy.stderr.log')
    Wait-Listener $config.proxy_port
}
Write-Host "Compatibility proxy listening: $($config.proxy_port)."
if ($LocalOnly) {
    Write-Host 'Local-only startup complete; no tunnel was started.'
    return
}
if ($tunnelMode -eq 'external') {
    Write-Host "External tunnel mode: point your HTTPS service to http://127.0.0.1:$($config.proxy_port)."
    Write-Host 'No cloudflared or Cloudflare token needed. Run scripts/check-local.cmd and scripts/check-public.cmd.'
    return
}
$existingTunnel = Get-CimInstance Win32_Process -Filter "Name='cloudflared.exe'" | Where-Object { $_.ExecutablePath -eq $cloudflared -and $_.CommandLine -and $_.CommandLine.Contains($token) }
if (-not $existingTunnel) {
    $tunnelArguments = "tunnel --no-autoupdate --logfile `"$(Join-Path $logs 'tunnel.log')`" run --token-file `"$token`""
    $startedTunnel = Start-Process -FilePath $cloudflared -ArgumentList $tunnelArguments -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $logs 'tunnel.stdout.log') `
        -RedirectStandardError (Join-Path $logs 'tunnel.stderr.log') -PassThru
    Start-Sleep -Seconds 2
    $startedTunnel.Refresh()
    if ($startedTunnel.HasExited) { throw "Cloudflare exited: $($startedTunnel.ExitCode). Read logs\tunnel.stderr.log." }
}
Write-Host 'Cloudflare process running. Wait a few seconds, then test in Gemini.'
Write-Host 'A running process is not proof of public connectivity. Use scripts/check-public.cmd and the Gemini tool test.'
