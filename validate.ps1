# Simple Validation Script - PowerShell
# Validates project configuration

Write-Host ""
Write-Host "AWS Project Validation Check" -ForegroundColor Cyan
Write-Host "=============================" -ForegroundColor Cyan
Write-Host ""

$checks = @()
$passed = 0
$failed = 0

# Check files
Write-Host "Checking Files:" -ForegroundColor Yellow
$files = @(
    "pom.xml",
    "Dockerfile",
    "Jenkinsfile",
    "server\pom.xml",
    "webapp\pom.xml",
    "README.md"
)

foreach ($file in $files) {
    if (Test-Path $file) {
        Write-Host "  [OK] $file" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "  [FAIL] $file" -ForegroundColor Red
        $failed++
    }
}

Write-Host ""
Write-Host "Checking Configuration:" -ForegroundColor Yellow

# Check pom.xml for Java 21
if ((Get-Content pom.xml) -match "java.version.*21") {
    Write-Host "  [OK] Java 21 configured" -ForegroundColor Green
    $passed++
} else {
    Write-Host "  [FAIL] Java 21 not configured" -ForegroundColor Red
    $failed++
}

# Check Dockerfile
if ((Get-Content Dockerfile) -match "JAVA_VERSION") {
    Write-Host "  [OK] Dockerfile has version args" -ForegroundColor Green
    $passed++
} else {
    Write-Host "  [FAIL] Dockerfile missing version args" -ForegroundColor Red
    $failed++
}

# Check Jenkinsfile
if ((Get-Content Jenkinsfile) -match "pipeline") {
    Write-Host "  [OK] Jenkinsfile is valid pipeline" -ForegroundColor Green
    $passed++
} else {
    Write-Host "  [FAIL] Jenkinsfile invalid" -ForegroundColor Red
    $failed++
}

Write-Host ""
Write-Host "Checking System Tools:" -ForegroundColor Yellow

$tools = @("java", "mvn", "docker", "git")
foreach ($tool in $tools) {
    $result = Get-Command $tool -ErrorAction SilentlyContinue
    if ($result) {
        Write-Host "  [OK] $tool installed" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "  [WARN] $tool not found (optional)" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "=============================" -ForegroundColor Cyan
Write-Host "Results: $passed passed, $failed failed" -ForegroundColor Cyan
Write-Host ""

if ($failed -eq 0) {
    Write-Host "✓ Project is ready to build!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Next steps:" -ForegroundColor Green
    Write-Host "  1. mvn clean package           # Build locally"
    Write-Host "  2. docker build -t aws-project:latest .  # Build Docker image"
    Write-Host "  3. Create Jenkins job with this Jenkinsfile"
    Write-Host ""
} else {
    Write-Host "✗ Fix $failed issue(s) before building" -ForegroundColor Red
    Write-Host ""
}
