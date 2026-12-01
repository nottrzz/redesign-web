$ErrorActionPreference = "Stop"

$projectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$envFile = Join-Path $projectRoot ".env.local"

if (-not (Test-Path -LiteralPath $envFile -PathType Leaf)) {
    throw "Missing .env.local. Copy .env.local.example to .env.local and add your API keys."
}

$requiredKeys = @("GEMINI_API_KEY", "GROQ_API_KEY")
$pendingKey = $null
$lineNumber = 0
foreach ($line in Get-Content -LiteralPath $envFile) {
    $lineNumber++
    $trimmedLine = $line.Trim()
    if (-not $trimmedLine -or $trimmedLine.StartsWith("#")) {
        continue
    }

    if ($trimmedLine -match '^([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$') {
        if ($pendingKey) {
            throw "Missing a value for $pendingKey before line $lineNumber in .env.local."
        }

        $key = $Matches[1]
        if ($requiredKeys -notcontains $key) {
            throw "Unsupported key name at line $lineNumber in .env.local."
        }

        $value = $Matches[2].Trim()
        if (-not $value) {
            $pendingKey = $key
            continue
        }
    } elseif ($pendingKey) {
        $key = $pendingKey
        $value = $trimmedLine
        $pendingKey = $null
    } else {
        throw "Invalid .env.local entry at line $lineNumber. Use GEMINI_API_KEY=value or GROQ_API_KEY=value."
    }

    if ($value.Length -ge 2 -and (
        ($value.StartsWith('"') -and $value.EndsWith('"')) -or
        ($value.StartsWith("'") -and $value.EndsWith("'"))
    )) {
        $value = $value.Substring(1, $value.Length - 2)
    }

    [Environment]::SetEnvironmentVariable($key, $value, "Process")
}

if ($pendingKey) {
    throw "Missing a value for $pendingKey in .env.local."
}

foreach ($key in $requiredKeys) {
    $value = [Environment]::GetEnvironmentVariable($key, "Process")
    if (-not $value) {
        throw "Missing $key in .env.local."
    }
    if ($value -match '^replace_with_') {
        throw "Replace the $key placeholder in .env.local with your rotated API key."
    }
}

$php = Get-Command php -ErrorAction SilentlyContinue
if (-not $php) {
    throw "PHP is not installed or is not available on PATH."
}

$curlExtension = php -m | Select-String -SimpleMatch "curl"
if (-not $curlExtension) {
    throw "PHP cURL extension is required. Enable extension=curl in php.ini."
}

Set-Location -LiteralPath $projectRoot
Write-Host "Lombok Devlab local site: http://127.0.0.1:8123/"
php -S 127.0.0.1:8123 -t $projectRoot
