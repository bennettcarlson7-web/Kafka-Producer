# Start Kafka broker (native Windows, no Docker required)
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
$script:KAFKA_HOME = Join-Path $ProjectRoot "kafka\kafka_2.13-3.9.2"
$LogDir = Join-Path $ProjectRoot "kafka\data"
$ConfigFile = Join-Path $ProjectRoot "kafka\server.properties"
$ClusterIdFile = Join-Path $ProjectRoot "kafka\cluster.id"

New-Item -ItemType Directory -Force -Path $LogDir | Out-Null

if (-not (Test-Path $ConfigFile)) {
    $props = Get-Content (Join-Path $script:KAFKA_HOME "config\kraft\server.properties")
    $logDirForConfig = ($LogDir -replace '\\','/')
    $props = $props -replace 'log.dirs=/tmp/kraft-combined-logs', "log.dirs=$logDirForConfig"
    $props | Set-Content $ConfigFile
}

if (-not (Test-Path $ClusterIdFile)) {
    $clusterId = & (Join-Path $script:KAFKA_HOME "bin\windows\kafka-storage.bat") random-uuid
    $clusterId = ($clusterId | Select-Object -Last 1).Trim()
    $clusterId | Set-Content $ClusterIdFile
    & (Join-Path $script:KAFKA_HOME "bin\windows\kafka-storage.bat") format -t $clusterId -c $ConfigFile
    Write-Host "Kafka storage formatted with cluster ID: $clusterId"
} else {
    Write-Host "Using existing Kafka storage."
}

$kafkaRunning = $false
try {
    $tcp = New-Object System.Net.Sockets.TcpClient
    $tcp.Connect("localhost", 9092)
    $kafkaRunning = $tcp.Connected
    $tcp.Close()
} catch {}

if ($kafkaRunning) {
    Write-Host "Kafka is already running on port 9092."
    exit 0
}

Write-Host "Starting Kafka broker..."
$serverStart = Join-Path $script:KAFKA_HOME "bin\windows\kafka-server-start.bat"
$logFile = Join-Path $ProjectRoot "kafka\kafka-server.log"
$proc = Start-Process -FilePath "cmd.exe" -ArgumentList "/c `"$serverStart`" `"$ConfigFile`" > `"$logFile`" 2>&1" -PassThru -WindowStyle Hidden -Environment @{
    JAVA_HOME = $env:JAVA_HOME
    KAFKA_HEAP_OPTS = $env:KAFKA_HEAP_OPTS
    PATH = $env:PATH
}

$deadline = (Get-Date).AddMinutes(2)
while ((Get-Date) -lt $deadline) {
    Start-Sleep -Seconds 2
    try {
        $tcp = New-Object System.Net.Sockets.TcpClient
        $tcp.Connect("localhost", 9092)
        if ($tcp.Connected) {
            $tcp.Close()
            Write-Host "Kafka is ready on localhost:9092"
            exit 0
        }
    } catch {}
}
Write-Error "Kafka failed to start within 2 minutes."
exit 1
