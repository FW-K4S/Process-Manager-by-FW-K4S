
param (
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

# Firewall rule name prefix
$RulePrefix = "PGM_NETWORKBLOCK"

Write-Host "Searching for PGM_NETWORKBLOCK firewall rules..."
Write-Host ""

# Find all firewall rules starting with the specified prefix
$Rules = @(
    Get-NetFirewallRule -ErrorAction Stop |
        Where-Object {
            $_.DisplayName -like "$RulePrefix*"
        }
)

if ($Rules.Count -eq 0) {
    Write-Host "No matching firewall rules found."
    exit 0
}

# Extract executable names without the prefix
$Files = @(
    $Rules |
        ForEach-Object {
            $_.DisplayName -replace "^$([regex]::Escape($RulePrefix))\s*", ""
        } |
        Sort-Object -Unique
)

# Display files that will be unblocked
Write-Host "The following files will be unblocked:"
Write-Host ""

foreach ($File in $Files) {
    Write-Host " - $File"
}

if ($ListOnly) {
    exit 0
}

Write-Host ""
Write-Host "Are you sure you want to unblock the following files?"
Write-Host ""

# Request confirmation
$Confirmation = if ($Confirm) { "Y" } else { Read-Host "Type Y to confirm" }

if ($Confirmation -ne "Y" -and $Confirmation -ne "y") {
    Write-Host ""
    Write-Host "Operation cancelled. No firewall rules were removed."
    exit 0
}

# Remove matching firewall rules
foreach ($Rule in $Rules) {

    Remove-NetFirewallRule -InputObject $Rule -ErrorAction Stop

    Write-Host "[REMOVED] $($Rule.DisplayName) - $($Rule.Direction)"
}

Write-Host ""
Write-Host "Successfully removed $($Rules.Count) firewall rule(s)."
Write-Host "Network blocking has been removed."
