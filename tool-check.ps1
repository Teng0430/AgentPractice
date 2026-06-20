param(
    [switch]$Install
)

$passed = 0
$failed = 0
$tools = @("node", "npm", "php", "python", "uv", "composer")

Write-Output "========================================"
Write-Output "  Tool Check Script"
Write-Output "========================================"

foreach ($tool in $tools) {
    Write-Output "----------------------------------------"
    Write-Output "Checking $tool..."

    $output = & cmd /c "$tool --version 2>&1"
    $exitCode = $LASTEXITCODE

    if ($tool -eq "npm" -and $exitCode -ne 0) {
        Write-Output "npm check failed. Attempting to set execution policy..."
        Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force -ErrorAction SilentlyContinue
        $output = & cmd /c "$tool --version 2>&1"
        $exitCode = $LASTEXITCODE
    }

    if ($exitCode -eq 0 -and $output) {
        $firstLine = ($output | Select-Object -First 1).Trim()
        Write-Output "[PASS] $tool is available. Version: $firstLine"
        $passed++
    } else {
        if ($output) {
            $output | ForEach-Object { Write-Output $_.Trim() }
        }

        if ($Install) {
            Write-Output "Installing $tool..."

            switch ($tool) {
                "node" { & cmd /c "winget install OpenJS.NodeJS" }
                "npm" { & cmd /c "npm install -g npm" }
                "php" { & cmd /c "winget install PHP.PHP" }
                "python" { & cmd /c "winget install Python.Python.3" }
                "uv" { powershell -c "irm https://astral.sh/uv/install.ps1 | iex" }
                "composer" { & cmd /c "winget install Composer.Composer" }
            }

            Write-Output "$tool installation completed."

            $output = & cmd /c "$tool --version 2>&1"
            $exitCode = $LASTEXITCODE
            if ($exitCode -eq 0 -and $output) {
                $firstLine = ($output | Select-Object -First 1).Trim()
                Write-Output "[PASS] $tool is available. Version: $firstLine"
                $passed++
            } else {
                if ($output) {
                    $output | ForEach-Object { Write-Output $_.Trim() }
                }
                $failed++
            }
        } else {
            $failed++
        }
    }
}

Write-Output "========================================"
Write-Output "  Check complete. Passed: $passed, Failed: $failed"
Write-Output "========================================"
