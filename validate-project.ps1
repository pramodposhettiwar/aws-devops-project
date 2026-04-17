# Project Validation Script (PowerShell)
# Validates all build configuration files and project structure

$ErrorActionPreference = "Continue"

Write-Host "╔════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  AWS Project Validation Script (PowerShell)            ║" -ForegroundColor Cyan
Write-Host "║  Java 21 / Multi-Version Support                       ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$global:ERRORS = 0
$global:WARNINGS = 0
$global:CHECKS_PASSED = 0

# Helper function to check files
function Check-File {
    param(
        [string]$FilePath,
        [string]$Name
    )
    
    if (Test-Path $FilePath) {
        Write-Host "✓ $Name exists" -ForegroundColor Green
        $global:CHECKS_PASSED++
    }
    else {
        Write-Host "✗ $Name MISSING" -ForegroundColor Red
        $global:ERRORS++
    }
}

# Helper function to check commands
function Check-Command {
    param(
        [string]$Command,
        [string]$Name
    )
    
    $cmd = Get-Command $Command -ErrorAction SilentlyContinue
    if ($cmd) {
        Write-Host "✓ $Name installed" -ForegroundColor Green
        $global:CHECKS_PASSED++
    }
    else {
        Write-Host "⚠ $Name not found (optional)" -ForegroundColor Yellow
        $global:WARNINGS++
    }
}

# Helper function to check file content
function Check-Content {
    param(
        [string]$FilePath,
        [string]$Pattern,
        [string]$Description
    )
    
    if (Test-Path $FilePath) {
        $content = Get-Content $FilePath -Raw
        if ($content -match $Pattern) {
            Write-Host "✓ $Description" -ForegroundColor Green
            $global:CHECKS_PASSED++
        }
        else {
            Write-Host "✗ $Description" -ForegroundColor Red
            $global:ERRORS++
        }
    }
}

# [1] Check project structure
Write-Host "[1/5] Checking project structure..." -ForegroundColor Cyan
Write-Host ""

Check-File "pom.xml" "Parent pom.xml"
Check-File "Dockerfile" "Dockerfile"
Check-File "Jenkinsfile" "Jenkinsfile"
Check-File "server/pom.xml" "Server module pom.xml"
Check-File "webapp/pom.xml" "Webapp module pom.xml"
Check-File "regapp-deploy.yml" "Kubernetes deployment manifest"
Check-File "regapp-service.yml" "Kubernetes service manifest"
Check-File "README.md" "README documentation"

Write-Host ""
Write-Host "[2/5] Checking Java and Maven configuration..." -ForegroundColor Cyan
Write-Host ""

Check-Content "pom.xml" "<java.version>21</java.version>" "Java 21 configured"
Check-Content "pom.xml" "maven-compiler-plugin.*3.11" "Maven Compiler 3.11+ configured"
Check-Content "pom.xml" "<maven.compiler.release>" "Maven release property configured"

Write-Host ""
Write-Host "[3/5] Checking Docker configuration..." -ForegroundColor Cyan
Write-Host ""

Check-Content "Dockerfile" "ARG JAVA_VERSION" "Dockerfile accepts Java version argument"
Check-Content "Dockerfile" "ARG TOMCAT_VERSION" "Dockerfile accepts Tomcat version argument"
Check-Content "Dockerfile" "maven:3.9.6" "Maven 3.9.6 base image"
Check-Content "Dockerfile" "eclipse-temurin" "Temurin JDK image"

Write-Host ""
Write-Host "[4/5] Checking Jenkins pipeline..." -ForegroundColor Cyan
Write-Host ""

Check-Content "Jenkinsfile" "pipeline \{" "Jenkinsfile is declarative pipeline"
Check-Content "Jenkinsfile" "parameters \{" "Jenkins pipeline parameters defined"
Check-Content "Jenkinsfile" "JAVA_VERSION" "Java version parameter"
Check-Content "Jenkinsfile" "RUN_TESTS" "Test execution parameter"
Check-Content "Jenkinsfile" "BUILD_DOCKER" "Docker build parameter"
Check-Content "Jenkinsfile" "stage\(" "Build stages defined"
Check-Content "Jenkinsfile" "docker build" "Docker build command"

Write-Host ""
Write-Host "[5/5] Checking system requirements..." -ForegroundColor Cyan
Write-Host ""

Check-Command "java" "Java"
Check-Command "mvn" "Maven"
Check-Command "docker" "Docker"
Check-Command "git" "Git"
Check-Command "kubectl" "kubectl"

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  Validation Summary                                    ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

$total = $global:CHECKS_PASSED + $global:ERRORS + $global:WARNINGS

Write-Host ""
Write-Host "Passed:   $($global:CHECKS_PASSED)/$total" -ForegroundColor Green
Write-Host "Errors:   $($global:ERRORS)/$total" -ForegroundColor Red
Write-Host "Warnings: $($global:WARNINGS)/$total" -ForegroundColor Yellow
Write-Host ""

if ($global:ERRORS -eq 0) {
    Write-Host "✓ All critical checks passed!" -ForegroundColor Green
    Write-Host ""
    Write-Host "Project is ready to build and deploy:" -ForegroundColor Green
    Write-Host ""
    Write-Host "  Local Build:"
    Write-Host "    > mvn clean package"
    Write-Host ""
    Write-Host "  Docker Build:"
    Write-Host "    > docker build --build-arg JAVA_VERSION=21 -t aws-project:latest ."
    Write-Host ""
    Write-Host "  Jenkins Build:"
    Write-Host "    1. Create pipeline job with this repository"
    Write-Host "    2. Set Jenkinsfile as script path"
    Write-Host "    3. Click 'Build with Parameters'"
    Write-Host "    4. Select desired Java and Tomcat versions"
    Write-Host ""
    exit 0
}
else {
    Write-Host "✗ Validation failed with $($global:ERRORS) error(s)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Please fix the errors above before proceeding."
    Write-Host ""
    exit 1
}
