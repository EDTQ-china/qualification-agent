$env:Path = "C:\Program Files\Docker\Docker\resources\bin;" + $env:Path
docker --version
docker info 2>&1 | Select-Object -First 5
