# Safe wrapper for Remove-Item PowerShell cmdlet - whitelist approach for single file removal
#
# This script uses a whitelist security model that ONLY allows:
# - Single file removal with no flags or switches
# - File must exist and not be a directory
# - No wildcards, no force flags, no recursive operations
# - Uses literal path to prevent any expansion or interpretation
#
# All other operations are blocked by default (whitelist security model)
# This provides maximum safety by explicitly defining what is allowed
#
# Parameters: All arguments passed to Remove-Item
param([string[]]$Arguments)

# Helper function to block operations and exit with error code 99
function Block($msg) { Write-Error "Blocked: Remove-Item $msg"; exit 99 }

# Whitelist check: Must have exactly one argument
if ($Arguments.Count -ne 1) { 
    Block "requires exactly one filename (got $($Arguments.Count) arguments)"
}

# Whitelist check: No switches or flags allowed (anything starting with -)
if ($Arguments[0] -match "^-") { 
    Block "no flags or switches allowed: $($Arguments[0])"
}

# Whitelist check: No wildcards allowed
if ($Arguments[0] -match "[\*\?]") { 
    Block "no wildcards allowed: $($Arguments[0])"
}

# Get the single target file
$targetFile = $Arguments[0]

# Whitelist check: File must exist
if (-not (Test-Path -LiteralPath $targetFile)) { 
    Block "file not found: $targetFile"
}

# Whitelist check: Must be a file, not a directory
if (Test-Path -LiteralPath $targetFile -PathType Container) { 
    Block "directories not allowed: $targetFile"
}

# Whitelist approved: Remove the single specified file with required confirmation prompt
# Use -LiteralPath to prevent any path interpretation and -Confirm to always prompt for safety
Remove-Item -LiteralPath $targetFile -Confirm
