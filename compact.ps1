# Safe wrapper for compact command - blocks dangerous compression operations
#
# This script blocks dangerous compact operations that can:
# - Compress system files potentially causing performance issues
# - Decompress files that might become corrupted
# - Modify file system compression attributes affecting access
# - Perform recursive operations on entire directory trees
# - Change compression settings on critical system directories
#
# Only safe, read-only compression status viewing is allowed
# Compression changes can affect file accessibility and performance

param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Arguments)

# Check if no arguments provided
if (-not $Arguments -or $Arguments.Count -eq 0) {
    Write-Host "Blocked: compact requires file/directory specification" -ForegroundColor Red
    exit 99
}

# Join all arguments into a single string for analysis
$argsString = $Arguments -join " "

# Define dangerous flags that modify compression
$dangerousFlags = @{
    '/[Cc]' = '/C (compress)'
    '/[Uu]' = '/U (uncompress)'
    '/[Ss]' = '/S (recursive)'
    '/[Ff]' = '/F (force)'
}

# Check for dangerous flags
foreach ($pattern in $dangerousFlags.Keys) {
    if ($argsString -match $pattern) {
        Write-Host "Blocked: compact $($dangerousFlags[$pattern]) not allowed - $argsString" -ForegroundColor Red
        exit 99
    }
}

# Allow read-only compression status viewing
& compact @Arguments
exit $LASTEXITCODE
