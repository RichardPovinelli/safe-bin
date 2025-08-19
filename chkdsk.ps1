# Safe wrapper for chkdsk command - blocks dangerous file system repair operations
#
# This script blocks dangerous chkdsk operations that can:
# - Modify file system structures potentially causing data loss
# - Automatically fix errors that might make problems worse
# - Lock drives for extended periods during repair operations
# - Remove "corrupted" files that might actually be recoverable
# - Change file allocation tables and metadata
#
# Only safe, read-only disk checking without repair is allowed
# Repair operations should be done with full system backups

param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Arguments)

# Check if no arguments provided
if (-not $Arguments -or $Arguments.Count -eq 0) {
    Write-Host "Blocked: chkdsk requires drive specification" -ForegroundColor Red
    exit 99
}

# Join all arguments into a single string for analysis
$argsString = $Arguments -join " "

# Define dangerous flags that modify the file system
$dangerousFlags = @{
    '/[Ff]' = '/F (fixes errors)'
    '/[Rr]' = '/R (repairs bad sectors)'
    '/[Xx]' = '/X (forces dismount)'
}

# Check for dangerous flags
foreach ($pattern in $dangerousFlags.Keys) {
    if ($argsString -match $pattern) {
        Write-Host "Blocked: chkdsk $($dangerousFlags[$pattern]) not allowed - $argsString" -ForegroundColor Red
        exit 99
    }
}

# Allow read-only disk checking
& chkdsk @Arguments
exit $LASTEXITCODE
