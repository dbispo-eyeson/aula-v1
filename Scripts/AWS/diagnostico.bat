@echo off
echo ========================================
echo TESTE DE CONEXAO AWS
echo ========================================
echo.

echo 1. Verificando AWS CLI...
aws --version
if %errorlevel% neq 0 (
    echo [ERRO] AWS CLI nao encontrado
    pause
    exit /b 1
)

echo.
echo 2. Verificando configuracoes...
aws configure list

echo.
echo 3. Testando conexao...
aws sts get-caller-identity --region us-east-1
if %errorlevel% neq 0 (
    echo [ERRO] Falha na conexao AWS
    echo Configure suas credenciais com: aws configure
) else (
    echo [OK] Conexao AWS funcionando
)

echo.
pause