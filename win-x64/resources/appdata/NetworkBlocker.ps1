param (
    [Parameter(Mandatory = $true)]
    [string]$RootPath,
    [switch]$Confirm,
    [switch]$ListOnly
)

$ErrorActionPreference = "Stop"

# Check administrator privileges
$identity = [Security.Principal.WindowsIdentity]::GetCurrent()
$principal = New-Object Security.Principal.WindowsPrincipal($identity)

if (-not $principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)) {
    throw "This script must be executed as Administrator."
}

# Validate directory
if (-not (Test-Path -LiteralPath $RootPath -PathType Container)) {
    throw "Directory does not exist: $RootPath"
}

$RootPath = (Resolve-Path -LiteralPath $RootPath).Path

# Firewall rule group
$RuleGroup = "PGM_NETWORKBLOCK"

Write-Host "Scanning directory: $RootPath"

# Find all executable files recursively
$Executables = @(
    Get-ChildItem `
        -LiteralPath $RootPath `
        -Filter "*.exe" `
        -File `
        -Recurse `
        -ErrorAction Stop
)

if ($Executables.Count -eq 0) {
    Write-Host "No executable files found."
    exit 0
}

Write-Host "Found $($Executables.Count) executable(s)."

Write-Host ""
Write-Host "The following files will be blocked:"
Write-Host ""
foreach ($Exe in $Executables) {
    Write-Host " - $($Exe.FullName)"
}

if ($ListOnly) {
    exit 0
}

if (-not $Confirm) {
    $Confirmation = Read-Host "Are you sure you want to block these files? Type Y to confirm"
    if ($Confirmation -ne "Y" -and $Confirmation -ne "y") {
        Write-Host "Operation cancelled. No firewall rules were created."
        exit 0
    }
}

# Get existing rules in our group
$ExistingRules = @(
    Get-NetFirewallRule -Group $RuleGroup -ErrorAction SilentlyContinue
)

foreach ($Exe in $Executables) {

    $ExePath = $Exe.FullName
    $RuleName = "PGM_NETWORKBLOCK $($Exe.Name)"

    $InboundExists = $false
    $OutboundExists = $false

    # Check existing rules for this executable path
    foreach ($Rule in $ExistingRules) {

        $ApplicationFilter = $Rule | Get-NetFirewallApplicationFilter

        if ($ApplicationFilter.Program -ieq $ExePath) {

            if ($Rule.Direction -eq "Inbound") {
                $InboundExists = $true
            }

            if ($Rule.Direction -eq "Outbound") {
                $OutboundExists = $true
            }
        }
    }

    # Create inbound blocking rule if missing
    if (-not $InboundExists) {

        New-NetFirewallRule `
            -DisplayName $RuleName `
            -Group $RuleGroup `
            -Description "Blocks inbound traffic for $ExePath" `
            -Program $ExePath `
            -Direction Inbound `
            -Action Block `
            -Profile Any `
            -Enabled True `
            -ErrorAction Stop | Out-Null
    }

    # Create outbound blocking rule if missing
    if (-not $OutboundExists) {

        New-NetFirewallRule `
            -DisplayName $RuleName `
            -Group $RuleGroup `
            -Description "Blocks outbound traffic for $ExePath" `
            -Program $ExePath `
            -Direction Outbound `
            -Action Block `
            -Profile Any `
            -Enabled True `
            -ErrorAction Stop | Out-Null
    }

    Write-Host "[BLOCKED] $ExePath"
}

Write-Host ""
Write-Host "Completed successfully."
Write-Host "Executables processed: $($Executables.Count)"
