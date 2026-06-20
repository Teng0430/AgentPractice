function Write-Header {
    Write-Host "========================================"
    Write-Host "  Tool Check Script"
    Write-Host "========================================"
}

function Write-Divider {
    Write-Host "----------------------------------------"
}

function Write-Result {
    param([string]$Tool, [string]$Version)
    Write-Host "[PASS] $Tool is available. Version: $Version"
}

function Write-Fail {
    param([string]$Tool, [string]$Message)
    Write-Host "[FAIL] $Tool - $Message" -ForegroundColor Red
}

function Write-InstallNote {
    param([string]$Message)
    Write-Host "[INFO] $Message" -ForegroundColor Yellow
}

function Write-Footer {
    param([int]$Passed, [int]$Failed)
    Write-Host "========================================"
    Write-Host "  Check complete. Passed: $Passed, Failed: $Failed"
    Write-Host "========================================"
}

function Test-CommandAvailable {
    param([string]$Command)
    $null = Get-Command $Command -ErrorAction SilentlyContinue
    return $?
}

function Ensure-ExecutionPolicy {
    $currentPolicy = Get-ExecutionPolicy -Scope CurrentUser
    if ($currentPolicy -eq 'Restricted' -or $currentPolicy -eq 'AllSigned') {
        Write-InstallNote "Execution policy is '$currentPolicy'. Setting to RemoteSigned..."
        try {
            Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
            Write-InstallNote "Execution policy updated to RemoteSigned."
        } catch {
            Write-Fail -Tool "ExecutionPolicy" -Message "Failed to set. Run: Set-ExecutionPolicy RemoteSigned -Scope CurrentUser"
        }
    }
}

function Get-VersionString {
    param([string]$Command)
    $v = & $Command --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        if ($v -is [string]) { return $v.Trim() }
        return ($v | Out-String).Trim()
    }
    return $null
}

function Install-Tool {
    param([string]$Tool)
    switch ($Tool) {
        'node' {
            winget install -e --id OpenJS.NodeJS --accept-package-agreements --accept-source-agreements
        }
        'npm' {
            winget install -e --id OpenJS.NodeJS --accept-package-agreements --accept-source-agreements
        }
        'php' {
            winget install -e --id PHP.PHP --accept-package-agreements --accept-source-agreements
        }
        'python' {
            winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
        }
        'uv' {
            python -m pip install uv
        }
        'composer' {
            $setup = Join-Path $env:TEMP 'composer-setup.php'
            php -r "copy('https://getcomposer.org/installer', '$setup');"
            $phpDir = (Get-Command php).Source | Split-Path -Parent
            php $setup --quiet --install-dir=$phpDir
            Remove-Item $setup -ErrorAction SilentlyContinue
        }
    }
}

$passed = 0
$failed = 0

Write-Header

# ---- Check Node.js ----
Write-Divider
Write-Host "Checking node..."
if (Test-CommandAvailable 'node') {
    $ver = Get-VersionString 'node'
    Write-Result -Tool 'node' -Version $ver
    $passed++
} else {
    Write-Fail -Tool 'node' -Message "Not found"
    Write-InstallNote "Attempting to install node..."
    Install-Tool 'node'
    if (Test-CommandAvailable 'node') {
        $ver = Get-VersionString 'node'
        Write-Result -Tool 'node' -Version $ver
        $passed++
    } else {
        $failed++
    }
}

# ---- Check npm ----
Write-Divider
Write-Host "Checking npm..."
if (Test-CommandAvailable 'npm') {
    $npmTest = & npm --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Write-Result -Tool 'npm' -Version $npmTest.Trim()
        $passed++
    } elseif ($npmTest -match 'cannot be loaded|execution policy') {
        Write-InstallNote "npm script execution blocked. Adjusting execution policy..."
        Ensure-ExecutionPolicy
        $npmRetry = & npm --version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Result -Tool 'npm' -Version $npmRetry.Trim()
            $passed++
        } else {
            Write-Fail -Tool 'npm' -Message $npmRetry.Trim()
            $failed++
        }
    } else {
        Write-Fail -Tool 'npm' -Message $npmTest.Trim()
        $failed++
    }
} else {
    Write-Fail -Tool 'npm' -Message "Not found"
    if (Test-CommandAvailable 'node') {
        Write-InstallNote "Node.js present but npm missing. Re-installing Node.js..."
        Install-Tool 'npm'
        if (Test-CommandAvailable 'npm') {
            $ver = Get-VersionString 'npm'
            Write-Result -Tool 'npm' -Version $ver
            $passed++
        } else {
            $failed++
        }
    } else {
        Write-InstallNote "Node.js also missing. Install Node.js first (npm comes bundled)."
        $failed++
    }
}

# ---- Check PHP ----
Write-Divider
Write-Host "Checking php..."
if (Test-CommandAvailable 'php') {
    $ver = Get-VersionString 'php'
    Write-Result -Tool 'php' -Version $ver
    $passed++
} else {
    Write-Fail -Tool 'php' -Message "Not found"
    Write-InstallNote "Attempting to install php..."
    Install-Tool 'php'
    if (Test-CommandAvailable 'php') {
        $ver = Get-VersionString 'php'
        Write-Result -Tool 'php' -Version $ver
        $passed++
    } else {
        $failed++
    }
}

# ---- Check Python ----
Write-Divider
Write-Host "Checking python..."
if (Test-CommandAvailable 'python') {
    $ver = Get-VersionString 'python'
    Write-Result -Tool 'python' -Version $ver
    $passed++
} else {
    Write-Fail -Tool 'python' -Message "Not found"
    Write-InstallNote "Attempting to install python..."
    Install-Tool 'python'
    if (Test-CommandAvailable 'python') {
        $ver = Get-VersionString 'python'
        Write-Result -Tool 'python' -Version $ver
        $passed++
    } else {
        $failed++
    }
}

# ---- Check uv ----
Write-Divider
Write-Host "Checking uv..."
if (Test-CommandAvailable 'uv') {
    $ver = Get-VersionString 'uv'
    Write-Result -Tool 'uv' -Version $ver
    $passed++
} else {
    Write-Fail -Tool 'uv' -Message "Not found"
    if (Test-CommandAvailable 'python') {
        Write-InstallNote "Attempting to install uv via pip..."
        Install-Tool 'uv'
        if (Test-CommandAvailable 'uv') {
            $ver = Get-VersionString 'uv'
            Write-Result -Tool 'uv' -Version $ver
            $passed++
        } else {
            $failed++
        }
    } else {
        Write-InstallNote "Python required for uv installation."
        $failed++
    }
}

# ---- Check Composer ----
Write-Divider
Write-Host "Checking composer..."
if (Test-CommandAvailable 'composer') {
    $ver = Get-VersionString 'composer'
    Write-Result -Tool 'composer' -Version $ver
    $passed++
} else {
    Write-Fail -Tool 'composer' -Message "Not found"
    if (Test-CommandAvailable 'php') {
        Write-InstallNote "Attempting to install composer..."
        Install-Tool 'composer'
        if (Test-CommandAvailable 'composer') {
            $ver = Get-VersionString 'composer'
            Write-Result -Tool 'composer' -Version $ver
            $passed++
        } else {
            $failed++
        }
    } else {
        Write-InstallNote "PHP required for Composer installation."
        $failed++
    }
}

Write-Divider
Write-Footer -Passed $passed -Failed $failed
