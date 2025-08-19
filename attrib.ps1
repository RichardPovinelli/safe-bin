# Safe wrapper for attrib command - blocks dangerous file attribute changes
#
# This script blocks dangerous attrib operations that can:
# - Hide critical system files making them inaccessible
# - Remove system attributes from important files
# - Make files read-only preventing legitimate modifications
# - Change archive bits affecting backup operations
# - Modify attributes on system directories
#
# Only allows viewing file attributes without modification
# Attribute changes can affect file accessibility and system behavior

param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Arguments)

# Check if no arguments provided
if (-not $Arguments -or $Arguments.Count -eq 0) {
    Write-Host "Blocked: attrib requires file specification" -ForegroundColor Red
    exit 99
}

# Join all arguments into a single string for analysis
$argsString = $Arguments -join " "

# Check for attribute modification flags (+, -, or specific attributes)
if ($argsString -match '[-+][RHSA]') {
    Write-Host "Blocked: attrib attribute modification not allowed - $argsString" -ForegroundColor Red
    Write-Host "Use attrib filename to view attributes only" -ForegroundColor Yellow
    exit 99
}

# Check for recursive flag
if ($argsString -match '/[Ss]') {
    Write-Host "Blocked: attrib /S (recursive) not allowed - $argsString" -ForegroundColor Red
    exit 99
}

# Allow read-only attribute viewing
& attrib @Arguments
exit $LASTEXITCODE
