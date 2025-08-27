@echo off
setlocal enabledelayedexpansion

REM ========================================
REM MONITOR DE EXPORTAÇÕES FORENSES AWS v2
REM Script para monitorar progresso de exportações
REM ========================================

REM Configurações padrão
set "DEFAULT_REGION=us-east-1"
set "DEFAULT_PROFILE=default"
set "DEFAULT_INTERVAL=60"

REM Processar parâmetros
set "REGION=%1"
set "PROFILE=%2"
set "INTERVAL=%3"
set "EXPORT_TASK_ID=%4"

REM Usar valores padrão se não fornecidos
if "%REGION%"=="" set "REGION=%DEFAULT_REGION%"
if "%PROFILE%"=="" set "PROFILE=%DEFAULT_PROFILE%"
if "%INTERVAL%"=="" set "INTERVAL=%DEFAULT_INTERVAL%"

echo ========================================
echo MONITOR DE EXPORTACOES FORENSES AWS v2
echo ========================================
echo.
echo Configuracoes:
echo   Regiao: %REGION%
echo   Profile: %PROFILE%
echo   Intervalo: %INTERVAL% segundos
echo   Task ID: %EXPORT_TASK_ID%
echo.

REM Verificar conexão AWS
echo [1] Verificando conexao AWS...
aws sts get-caller-identity --profile %PROFILE% --region %REGION% >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERRO] Falha na conexao AWS. Verifique suas credenciais.
    pause
    exit /b 1
)
echo [OK] Conexao AWS estabelecida.
echo.

REM Função para monitorar todas as exportações
if "%EXPORT_TASK_ID%"=="" (
    echo [2] Monitorando todas as exportacoes ativas...
    echo.
    
    :monitor_all
    echo ========================================
    echo Status das Exportacoes - %date% %time%
    echo ========================================
    
    aws ec2 describe-export-image-tasks --profile %PROFILE% --region %REGION% --query "ExportImageTasks[?State!='completed' && State!='cancelled']" --output table
    
    echo.
    echo Exportacoes completadas:
    aws ec2 describe-export-image-tasks --profile %PROFILE% --region %REGION% --query "ExportImageTasks[?State=='completed']" --output table
    
    echo.
    echo Aguardando %INTERVAL% segundos...
    timeout /t %INTERVAL% /nobreak >nul
    
    REM Verificar se ainda há exportações ativas
    aws ec2 describe-export-image-tasks --profile %PROFILE% --region %REGION% --query "ExportImageTasks[?State!='completed' && State!='cancelled']" --output text > "%TEMP%\active_exports.txt"
    set /p active_count=<"%TEMP%\active_exports.txt"
    
    if not "!active_count!"=="" (
        echo [!] Ainda ha exportacoes ativas. Continuando monitoramento...
        echo.
        goto :monitor_all
    ) else (
        echo [OK] Todas as exportacoes foram concluidas!
    )
) else (
    echo [2] Monitorando exportacao especifica: %EXPORT_TASK_ID%
    echo.
    
    :monitor_specific
    echo ========================================
    echo Status da Exportacao %EXPORT_TASK_ID% - %date% %time%
    echo ========================================
    
    aws ec2 describe-export-image-tasks --export-task-ids %EXPORT_TASK_ID% --profile %PROFILE% --region %REGION% --output table
    
    echo.
    
    REM Verificar status específico
    aws ec2 describe-export-image-tasks --export-task-ids %EXPORT_TASK_ID% --profile %PROFILE% --region %REGION% --query "ExportImageTasks[0].State" --output text > "%TEMP%\export_status.txt"
    set /p export_status=<"%TEMP%\export_status.txt"
    
    if "!export_status!"=="completed" (
        echo [OK] Exportacao %EXPORT_TASK_ID% concluida com sucesso!
        
        REM Mostrar detalhes da exportação concluída
        echo.
        echo Detalhes da exportacao:
        aws ec2 describe-export-image-tasks --export-task-ids %EXPORT_TASK_ID% --profile %PROFILE% --region %REGION% --query "ExportImageTasks[0]" --output json
    ) else if "!export_status!"=="cancelled" (
        echo [!] Exportacao %EXPORT_TASK_ID% foi cancelada.
    ) else (
        echo [!] Status atual: !export_status!
        echo Aguardando %INTERVAL% segundos...
        timeout /t %INTERVAL% /nobreak >nul
        echo.
        goto :monitor_specific
    )
)

echo.
echo ========================================
echo MONITORAMENTO CONCLUIDO
echo ========================================
echo.
echo Para verificar todas as exportacoes:
echo   aws ec2 describe-export-image-tasks --region %REGION% --profile %PROFILE%
echo.
echo Para verificar uma exportacao especifica:
echo   aws ec2 describe-export-image-tasks --export-task-ids [TASK_ID] --region %REGION% --profile %PROFILE%
echo.

pause
endlocal
