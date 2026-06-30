# Topic 3: Create Your First Kafka Topic
# From project root:
#   .\scripts\start-kafka.ps1
#   .\scripts\topic-3-lab.ps1

$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $PSScriptRoot
if ($ProjectRoot -match '\s') {
    $substDrive = 'K:'
    subst $substDrive $ProjectRoot 2>$null | Out-Null
    $ProjectRoot = "${substDrive}\"
}
$env:JAVA_HOME = Join-Path $ProjectRoot "jdk\jdk-17.0.19+10"
$env:PATH = "$env:JAVA_HOME\bin;$env:PATH"
$env:KAFKA_HEAP_OPTS = "-Xmx512M -Xms512M"
Remove-Item Env:JAVA_TOOL_OPTIONS -ErrorAction SilentlyContinue
$KafkaHome = Join-Path $ProjectRoot "kafka\kafka_2.13-3.9.2"
$TopicsBat = Join-Path $KafkaHome "bin\windows\kafka-topics.bat"

function Invoke-KafkaCmd {
    param([Parameter(ValueFromRemainingArguments = $true)][string[]]$Args)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $output = & $TopicsBat --bootstrap-server localhost:9092 @Args 2>&1 |
        Where-Object { $_ -notmatch '^Picked up JAVA_TOOL_OPTIONS:' }
    $ErrorActionPreference = $prev
    $output | ForEach-Object { Write-Host $_ }
    if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) {
        throw "kafka-topics command failed: $($Args -join ' ')"
    }
}

Write-Host "`n=== Topic 3 Lab: Kafka Topic Management ===" -ForegroundColor Cyan

Write-Host "`n[1] Listing existing topics (before creation)..." -ForegroundColor Yellow
Invoke-KafkaCmd --list

Write-Host "`n[2] Creating topic: user-events (3 partitions, replication factor 1)..." -ForegroundColor Yellow
Invoke-KafkaCmd --create --topic user-events --partitions 3 --replication-factor 1

Write-Host "`n[3] Creating topic: order-events (3 partitions, replication factor 1)..." -ForegroundColor Yellow
Invoke-KafkaCmd --create --topic order-events --partitions 3 --replication-factor 1

Write-Host "`n[4] Listing all topics..." -ForegroundColor Yellow
Invoke-KafkaCmd --list

Write-Host "`n[5] Describing user-events topic..." -ForegroundColor Yellow
Invoke-KafkaCmd --describe --topic user-events

Write-Host "`n[6] Describing order-events topic..." -ForegroundColor Yellow
Invoke-KafkaCmd --describe --topic order-events

Write-Host "`n[7] Creating test topic: test-topic..." -ForegroundColor Yellow
Invoke-KafkaCmd --create --topic test-topic --partitions 1 --replication-factor 1

Write-Host "`n[8] Deleting test topic: test-topic..." -ForegroundColor Yellow
Invoke-KafkaCmd --delete --topic test-topic

Write-Host "`n[9] Recreating test topic: test-topic..." -ForegroundColor Yellow
Invoke-KafkaCmd --create --topic test-topic --partitions 1 --replication-factor 1

Write-Host "`n[10] Final topic list (take screenshot here)..." -ForegroundColor Green
Invoke-KafkaCmd --list

Write-Host "`n=== Lab complete. Capture a screenshot of the final topic list above. ===" -ForegroundColor Green
