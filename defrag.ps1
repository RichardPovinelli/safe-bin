# Safe wrapper for defrag command - blocks dangerous defragmentation operations
#
# This script blocks dangerous defrag operations that can:
# - Defragment system drives potentially causing boot issues
# - Perform aggressive optimization that might cause data loss
# - Lock drives for extended periods during defragmentation
# - Modify file allocation in ways that might affect recovery
# - Free space consolidation that could impact performance
#
# Only safe, read-only analysis without actual defragmentation is allowed
# Defragmentation can affect system stability and file recovery

param([Parameter(ValueFromRemainingArguments=$true)][string[]]$Arguments)

# Check if no arguments provided
if (-not $Arguments -or $Arguments.Count -eq 0) {
    Write-Host "Blocked: defrag requires drive specification" -ForegroundColor Red
    exit 99
}

# Join all arguments into a single string for analysis
$argsString = $Arguments -join " "

# Define dangerous flags that perform actual defragmentation
$dangerousFlags = @{
    '/[Oo]' = '/O (optimize)'
    '/[Dd]' = '/D (defragment)'
    '/[Kk]' = '/K (slab consolidation)'
    '/[Ll]' = '/L (retrim)'
    '/[Gg]' = '/G (optimize tiers)'
}

# Check for dangerous flags
foreach ($pattern in $dangerousFlags.Keys) {
    if ($argsString -match $pattern) {
        Write-Host "Blocked: defrag $($dangerousFlags[$pattern]) not allowed - $argsString" -ForegroundColor Red
        exit 99
    }
}

# Require analysis flag for safety
if ($argsString -notmatch '/[Aa]') {
    Write-Host "Blocked: defrag requires /A (analysis only) flag - $argsString" -ForegroundColor Red
    Write-Host "Use: defrag C: /A to analyze drive without changes" -ForegroundColor Yellow
    exit 99
}

# Allow only analysis mode
& defrag @Arguments
exit $LASTEXITCODE
