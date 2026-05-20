Write-Host "等待 Docker Desktop 完全启动..."
$maxWait = 90
$interval = 5
$elapsed = 0

while ($elapsed -lt $maxWait) {
    Start-Sleep -Seconds $interval
    $elapsed += $interval
    
    try {
        $result = & "C:\Program Files\Docker\Docker\resources\bin\docker.exe" ps 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "✓ Docker 已就绪！"
            Write-Host $result
            exit 0
        }
    } catch {
        Write-Host "第 ${elapsed}秒: Docker 守护进程仍在启动..."
    }
}

Write-Host "✗ Docker 启动超时"
exit 1
