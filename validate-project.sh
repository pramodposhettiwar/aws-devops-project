#!/bin/bash
# Project Validation Script
# Validates all build configuration files and project structure

set -e

echo "╔════════════════════════════════════════════════════════╗"
echo "║  AWS Project Validation Script                         ║"
echo "║  Java 21 / Multi-Version Support                       ║"
echo "╚════════════════════════════════════════════════════════╝"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

ERRORS=0
WARNINGS=0
CHECKS_PASSED=0

# Helper functions
check_file() {
    local file=$1
    local name=$2
    if [ -f "$file" ]; then
        echo -e "${GREEN}✓${NC} $name exists"
        ((CHECKS_PASSED++))
    else
        echo -e "${RED}✗${NC} $name MISSING"
        ((ERRORS++))
    fi
}

check_command() {
    local cmd=$1
    local name=$2
    if command -v $cmd &> /dev/null; then
        echo -e "${GREEN}✓${NC} $name installed"
        ((CHECKS_PASSED++))
    else
        echo -e "${YELLOW}⚠${NC} $name not found (optional)"
        ((WARNINGS++))
    fi
}

check_content() {
    local file=$1
    local pattern=$2
    local desc=$3
    if grep -q "$pattern" "$file" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} $desc"
        ((CHECKS_PASSED++))
    else
        echo -e "${RED}✗${NC} $desc"
        ((ERRORS++))
    fi
}

echo -e "${BLUE}[1/5] Checking project structure...${NC}"
echo ""

# Check core files
check_file "pom.xml" "Parent pom.xml"
check_file "Dockerfile" "Dockerfile"
check_file "Jenkinsfile" "Jenkinsfile"
check_file "server/pom.xml" "Server module pom.xml"
check_file "webapp/pom.xml" "Webapp module pom.xml"
check_file "regapp-deploy.yml" "Kubernetes deployment manifest"
check_file "regapp-service.yml" "Kubernetes service manifest"
check_file "README.md" "README documentation"

echo ""
echo -e "${BLUE}[2/5] Checking Java and Maven configuration...${NC}"
echo ""

# Check Java version configuration
check_content "pom.xml" "<java.version>21</java.version>" "Java 21 configured"
check_content "pom.xml" "maven-compiler-plugin.*3.11" "Maven Compiler 3.11+ configured"
check_content "pom.xml" "<maven.compiler.release>" "Maven release property configured"

echo ""
echo -e "${BLUE}[3/5] Checking Docker configuration...${NC}"
echo ""

# Check Dockerfile
check_content "Dockerfile" "ARG JAVA_VERSION" "Dockerfile accepts Java version argument"
check_content "Dockerfile" "ARG TOMCAT_VERSION" "Dockerfile accepts Tomcat version argument"
check_content "Dockerfile" "maven:3.9.6" "Maven 3.9.6 base image"
check_content "Dockerfile" "multi-stage build" "Multi-stage Docker build OR eclipse-temurin" || check_content "Dockerfile" "eclipse-temurin" "Temurin JDK image"

echo ""
echo -e "${BLUE}[4/5] Checking Jenkins pipeline...${NC}"
echo ""

# Check Jenkinsfile
check_content "Jenkinsfile" "pipeline {" "Jenkinsfile is declarative pipeline"
check_content "Jenkinsfile" "parameters {" "Jenkins pipeline parameters defined"
check_content "Jenkinsfile" "JAVA_VERSION" "Java version parameter"
check_content "Jenkinsfile" "RUN_TESTS" "Test execution parameter"
check_content "Jenkinsfile" "BUILD_DOCKER" "Docker build parameter"
check_content "Jenkinsfile" "stage.*Build" "Build stage"
check_content "Jenkinsfile" "stage.*Test" "Test stage"
check_content "Jenkinsfile" "stage.*Package" "Package stage"
check_content "Jenkinsfile" "docker build" "Docker build command"

echo ""
echo -e "${BLUE}[5/5] Checking system requirements...${NC}"
echo ""

# Check installed tools
check_command "java" "Java"
check_command "mvn" "Maven"
check_command "docker" "Docker"
check_command "git" "Git"
check_command "kubectl" "kubectl"

echo ""
echo "╔════════════════════════════════════════════════════════╗"
echo "║  Validation Summary                                    ║"
echo "╚════════════════════════════════════════════════════════╝"

total=$((CHECKS_PASSED + ERRORS + WARNINGS))
echo ""
echo -e "${GREEN}Passed:${NC}   $CHECKS_PASSED/$total"
echo -e "${RED}Errors:${NC}   $ERRORS/$total"
echo -e "${YELLOW}Warnings:${NC} $WARNINGS/$total"
echo ""

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✓ All critical checks passed!${NC}"
    echo ""
    echo "Project is ready to build and deploy:"
    echo ""
    echo "  Local Build:"
    echo "    $ mvn clean package"
    echo ""
    echo "  Docker Build:"
    echo "    $ docker build --build-arg JAVA_VERSION=21 -t aws-project:latest ."
    echo ""
    echo "  Jenkins Build:"
    echo "    1. Create pipeline job with this repository"
    echo "    2. Set Jenkinsfile as script path"
    echo "    3. Click 'Build with Parameters'"
    echo "    4. Select desired Java and Tomcat versions"
    echo ""
    exit 0
else
    echo -e "${RED}✗ Validation failed with $ERRORS error(s)${NC}"
    echo ""
    echo "Please fix the errors above before proceeding."
    echo ""
    exit 1
fi
