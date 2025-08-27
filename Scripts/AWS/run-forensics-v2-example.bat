@echo off
echo ========================================
echo EXEMPLO DE USO - AWS FORENSICS v2.0
echo ========================================
echo.
echo Este script demonstra como usar o aws-forensics-v2.bat
echo.

REM Verificar se AWS CLI v2 está instalado
where aws >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERRO] AWS CLI nao encontrado. Instale o AWS CLI v2 primeiro.
    echo Download: https://awscli.amazonaws.com/AWSCLIV2.msi
    pause
    exit /b 1
)

REM Verificar versão do AWS CLI
for /f "tokens=*" %%v in ('aws --version 2^>^&1') do set "aws_version=%%v"
echo [INFO] %aws_version%

REM Verificar se é AWS CLI v2
echo %aws_version% | findstr /i "aws-cli/2" >nul
if %errorlevel% neq 0 (
    echo [ERRO] AWS CLI v2 e obrigatorio. Versao atual: %aws_version%
    echo Instale AWS CLI v2: https://awscli.amazonaws.com/AWSCLIV2.msi
    pause
    exit /b 1
)

echo [OK] AWS CLI v2 detectado.
echo.

REM Configurações do exemplo
set "EXAMPLE_REGION=us-east-1"
set "EXAMPLE_PROFILE=default"
set "EXAMPLE_OUTPUT=C:\AWS_Forensics_Example_%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "EXAMPLE_BUCKET=my-forensics-bucket-example"

REM Limpar variáveis de tempo
set "EXAMPLE_OUTPUT=%EXAMPLE_OUTPUT: =0%"

echo ========================================
echo EXEMPLOS DE USO
echo ========================================
echo.

echo 1. COLETA BASICA (Apenas Metadados)
echo    aws-forensics-v2.bat %EXAMPLE_REGION%
echo.

echo 2. COLETA COMPLETA (Sem Exportacao)
echo    aws-forensics-v2.bat %EXAMPLE_REGION% "" "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE%
echo.

echo 3. COLETA COM INSTANCIA ESPECIFICA
echo    aws-forensics-v2.bat %EXAMPLE_REGION% i-1234567890abcdef0 "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE%
echo.

echo 4. COLETA COM EXPORTACAO DE IMAGENS
echo    aws-forensics-v2.bat %EXAMPLE_REGION% i-1234567890abcdef0 "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE% %EXAMPLE_BUCKET% true VMDK
echo.

echo 5. COLETA COMPLETA COM SNAPSHOTS
echo    aws-forensics-v2.bat %EXAMPLE_REGION% i-1234567890abcdef0 "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE% %EXAMPLE_BUCKET% true VMDK "" true
echo.

echo 6. COLETA COM PARALELISMO
echo    aws-forensics-v2.bat %EXAMPLE_REGION% i-1234567890abcdef0 "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE% %EXAMPLE_BUCKET% true VMDK "" true 5
echo.

echo ========================================
echo MONITORAMENTO DE EXPORTACOES
echo ========================================
echo.

echo 1. MONITORAR TODAS AS EXPORTACOES
echo    monitor-exports.bat %EXAMPLE_REGION% %EXAMPLE_PROFILE% 30
echo.

echo 2. MONITORAR EXPORTACAO ESPECIFICA
echo    monitor-exports.bat %EXAMPLE_REGION% %EXAMPLE_PROFILE% 60 export-task-12345678
echo.

echo ========================================
echo EXECUTAR EXEMPLO
echo ========================================
echo.

set /p choice="Deseja executar um exemplo? (1-6 ou N para sair): "

if /i "%choice%"=="1" (
    echo.
    echo Executando: Coleta Basica
    aws-forensics-v2.bat %EXAMPLE_REGION%
) else if /i "%choice%"=="2" (
    echo.
    echo Executando: Coleta Completa
    aws-forensics-v2.bat %EXAMPLE_REGION% "" "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE%
) else if /i "%choice%"=="3" (
    echo.
    set /p instance_id="Digite o ID da instancia (ex: i-1234567890abcdef0): "
    echo Executando: Coleta com Instancia Especifica
    aws-forensics-v2.bat %EXAMPLE_REGION% %instance_id% "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE%
) else if /i "%choice%"=="4" (
    echo.
    set /p instance_id="Digite o ID da instancia (ex: i-1234567890abcdef0): "
    set /p bucket_name="Digite o nome do bucket S3: "
    echo Executando: Coleta com Exportacao de Imagens
    aws-forensics-v2.bat %EXAMPLE_REGION% %instance_id% "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE% %bucket_name% true VMDK
) else if /i "%choice%"=="5" (
    echo.
    set /p instance_id="Digite o ID da instancia (ex: i-1234567890abcdef0): "
    set /p bucket_name="Digite o nome do bucket S3: "
    echo Executando: Coleta Completa com Snapshots
    aws-forensics-v2.bat %EXAMPLE_REGION% %instance_id% "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE% %bucket_name% true VMDK "" true
) else if /i "%choice%"=="6" (
    echo.
    set /p instance_id="Digite o ID da instancia (ex: i-1234567890abcdef0): "
    set /p bucket_name="Digite o nome do bucket S3: "
    set /p parallel="Digite o numero de exportacoes paralelas (1-10): "
    echo Executando: Coleta com Paralelismo
    aws-forensics-v2.bat %EXAMPLE_REGION% %instance_id% "%EXAMPLE_OUTPUT%" %EXAMPLE_PROFILE% %bucket_name% true VMDK "" true %parallel%
) else (
    echo.
    echo Nenhum exemplo executado.
    echo.
    echo Para usar manualmente:
    echo   1. Configure suas credenciais AWS: aws configure
    echo   2. Execute o script com os parametros desejados
    echo   3. Use monitor-exports.bat para acompanhar exportacoes
    echo.
)

echo.
echo ========================================
echo INFORMACOES ADICIONAIS
echo ========================================
echo.
echo - Evidencias serao salvas em: %EXAMPLE_OUTPUT%
echo - Use monitor-exports.bat para acompanhar exportacoes
echo - Consulte README.md para mais detalhes
echo - Verifique logs em 11_Evidence_Chain/custody_chain.txt
echo.

pause
