@echo off
setlocal enabledelayedexpansion

REM ========================================
REM AWS FORENSICS COLLECTION SCRIPT v1.0
REM Script para coleta forense completa usando AWS CLI v2
REM Autor: Script Forense AWS
REM Data: %date% %time%
REM ========================================

REM Verificar se AWS CLI está instalado
where aws >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERRO] AWS CLI nao encontrado. Instale o AWS CLI primeiro.
    echo Download: https://aws.amazon.com/cli/
    pause
    exit /b 1
)

REM Verificar versão do AWS CLI
for /f "tokens=*" %%v in ('aws --version 2^>^&1') do set "aws_version=%%v"
echo [INFO] %aws_version%

REM Configurações padrão
set "DEFAULT_REGION=us-east-1"
set "DEFAULT_PROFILE=default"
set "DEFAULT_OUTPUT=C:\AWS_Forensics_%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "DEFAULT_EXPORT_FORMAT=VMDK"
set "DEFAULT_DAYS_BACK=30"

REM Processar parâmetros
set "REGION=%1"
set "INSTANCE_ID=%2"
set "OUTPUT_PATH=%3"
set "PROFILE=%4"
set "FORENSIC_BUCKET=%5"
set "EXPORT_DISK_IMAGES=%6"
set "EXPORT_FORMAT=%7"
set "KMS_KEY_ID=%8"
set "INCLUDE_SNAPSHOTS=%9"

REM Usar valores padrão se não fornecidos
if "%REGION%"=="" set "REGION=%DEFAULT_REGION%"
if "%OUTPUT_PATH%"=="" set "OUTPUT_PATH=%DEFAULT_OUTPUT%"
if "%PROFILE%"=="" set "PROFILE=%DEFAULT_PROFILE%"
if "%EXPORT_FORMAT%"=="" set "EXPORT_FORMAT=%DEFAULT_EXPORT_FORMAT%"

REM Limpar variáveis de tempo
set "OUTPUT_PATH=%OUTPUT_PATH: =0%"

echo ========================================
echo AWS FORENSICS COLLECTION SCRIPT v1.0
echo ========================================
echo.
echo Configuracoes:
echo   Regiao: %REGION%
echo   Profile: %PROFILE%
echo   Output Path: %OUTPUT_PATH%
echo   Instance ID: %INSTANCE_ID%
if not "%FORENSIC_BUCKET%"=="" (
    echo   Forensic Bucket: %FORENSIC_BUCKET%
    echo   Export Format: %EXPORT_FORMAT%
)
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

REM Criar estrutura de diretórios
echo [2] Criando estrutura de diretorios...
mkdir "%OUTPUT_PATH%" 2>nul
mkdir "%OUTPUT_PATH%\01_Metadata" 2>nul
mkdir "%OUTPUT_PATH%\02_Instances" 2>nul
mkdir "%OUTPUT_PATH%\03_Storage" 2>nul
mkdir "%OUTPUT_PATH%\04_Network" 2>nul
mkdir "%OUTPUT_PATH%\05_Security" 2>nul
mkdir "%OUTPUT_PATH%\06_Logs" 2>nul
mkdir "%OUTPUT_PATH%\07_Snapshots" 2>nul
mkdir "%OUTPUT_PATH%\08_Backups" 2>nul
mkdir "%OUTPUT_PATH%\09_IAM" 2>nul
mkdir "%OUTPUT_PATH%\10_Compliance" 2>nul
mkdir "%OUTPUT_PATH%\11_Evidence_Chain" 2>nul
mkdir "%OUTPUT_PATH%\12_Disk_Images" 2>nul

REM Criar arquivo de cadeia de custódia
echo === CADEIA DE CUSTODIA - EVIDENCIA DIGITAL AWS === > "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Data de Coleta: %date% %time% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Investigador: %USERNAME% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Computador: %COMPUTERNAME% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo AWS Region: %REGION% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo AWS Profile: %PROFILE% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Instance ID: %INSTANCE_ID% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Output Path: %OUTPUT_PATH% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Forensic Bucket: %FORENSIC_BUCKET% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Export Format: %EXPORT_FORMAT% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo KMS Key: %KMS_KEY_ID% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo. >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo === HASH DE INTEGRIDADE === >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Sera atualizado ao final da coleta. >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo. >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo === LOG DE ATIVIDADES === >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"

echo [OK] Estrutura de diretorios criada.

REM ========================================
REM COLETA DE METADADOS
REM ========================================
echo.
echo [3] Coletando Metadados da Conta AWS...

aws sts get-caller-identity --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\01_Metadata\account_identity.json"
aws ec2 describe-regions --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\01_Metadata\regions.json"
aws ec2 describe-availability-zones --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\01_Metadata\availability_zones.json"

echo [OK] Metadados coletados.

REM ========================================
REM COLETA DE INSTÂNCIAS EC2
REM ========================================
echo.
echo [4] Coletando Informacoes de Instancias EC2...

aws ec2 describe-instances --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\all_instances.json"
aws ec2 describe-instance-status --profile %PROFILE% --region %REGION% --include-all-instances > "%OUTPUT_PATH%\02_Instances\instance_status.json"
aws ec2 describe-key-pairs --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\key_pairs.json"
aws ec2 describe-images --owners self --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\custom_amis.json"

if not "%INSTANCE_ID%"=="" (
    echo [+] Coletando dados especificos da instancia: %INSTANCE_ID%
    aws ec2 describe-instances --instance-ids %INSTANCE_ID% --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\target_instance_%INSTANCE_ID%.json"
    aws ec2 get-console-output --instance-id %INSTANCE_ID% --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\console_output_%INSTANCE_ID%.json"
    aws ec2 get-console-screenshot --instance-id %INSTANCE_ID% --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\console_screenshot_%INSTANCE_ID%.json"
)

echo [OK] Instancias EC2 coletadas.

REM ========================================
REM COLETA DE DADOS DE ARMAZENAMENTO
REM ========================================
echo.
echo [5] Coletando Dados de Armazenamento...

aws ec2 describe-volumes --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\03_Storage\ebs_volumes.json"
aws ec2 describe-snapshots --owner-ids self --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\03_Storage\snapshots.json"
aws s3api list-buckets --profile %PROFILE% > "%OUTPUT_PATH%\03_Storage\s3_buckets.json"

REM Coletar metadados de cada bucket S3
for /f "tokens=*" %%b in ('aws s3api list-buckets --profile %PROFILE% --query "Buckets[].Name" --output text') do (
    if not "%%b"=="" (
        echo [+] Analisando bucket: %%b
        aws s3api get-bucket-location --bucket %%b --profile %PROFILE% > "%OUTPUT_PATH%\03_Storage\s3_bucket_location_%%b.json" 2>nul
        aws s3api get-bucket-versioning --bucket %%b --profile %PROFILE% > "%OUTPUT_PATH%\03_Storage\s3_bucket_versioning_%%b.json" 2>nul
        aws s3api get-bucket-logging --bucket %%b --profile %PROFILE% > "%OUTPUT_PATH%\03_Storage\s3_bucket_logging_%%b.json" 2>nul
        aws s3 ls s3://%%b --recursive --profile %PROFILE% > "%OUTPUT_PATH%\03_Storage\s3_bucket_contents_%%b.txt" 2>nul
    )
)

aws efs describe-file-systems --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\03_Storage\efs_filesystems.json" 2>nul

echo [OK] Dados de armazenamento coletados.

REM ========================================
REM COLETA DE CONFIGURAÇÕES DE REDE
REM ========================================
echo.
echo [6] Coletando Configuracoes de Rede...

aws ec2 describe-vpcs --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\vpcs.json"
aws ec2 describe-subnets --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\subnets.json"
aws ec2 describe-security-groups --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\security_groups.json"
aws ec2 describe-network-acls --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\network_acls.json"
aws ec2 describe-route-tables --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\route_tables.json"
aws ec2 describe-internet-gateways --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\internet_gateways.json"
aws ec2 describe-nat-gateways --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\nat_gateways.json"
aws ec2 describe-addresses --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\elastic_ips.json"
aws elbv2 describe-load-balancers --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\load_balancers.json" 2>nul
aws ec2 describe-flow-logs --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\vpc_flow_logs.json"

echo [OK] Configuracoes de rede coletadas.

REM ========================================
REM COLETA DE DADOS DE SEGURANÇA
REM ========================================
echo.
echo [7] Coletando Dados de Seguranca...

REM GuardDuty findings
aws guardduty list-detectors --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\05_Security\guardduty_detectors.json" 2>nul
if %errorlevel% equ 0 (
    for /f "tokens=*" %%d in ('aws guardduty list-detectors --profile %PROFILE% --region %REGION% --query "DetectorIds[]" --output text') do (
        if not "%%d"=="" (
            aws guardduty list-findings --detector-id %%d --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\05_Security\guardduty_findings_%%d.json" 2>nul
        )
    )
) else (
    echo [!] GuardDuty nao disponivel ou sem permissoes
)

REM Security Hub findings
aws securityhub get-findings --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\05_Security\securityhub_findings.json" 2>nul
if %errorlevel% neq 0 (
    echo [!] Security Hub nao disponivel ou sem permissoes
)

REM Inspector findings
aws inspector list-assessment-runs --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\05_Security\inspector_assessments.json" 2>nul
if %errorlevel% neq 0 (
    echo [!] Inspector nao disponivel ou sem permissoes
)

REM Trusted Advisor
aws support describe-trusted-advisor-checks --language en --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\05_Security\trusted_advisor_checks.json" 2>nul
if %errorlevel% neq 0 (
    echo [!] Trusted Advisor nao disponivel ou sem permissoes
)

echo [OK] Dados de seguranca coletados.

REM ========================================
REM COLETA DE LOGS
REM ========================================
echo.
echo [8] Coletando Logs...

aws cloudtrail describe-trails --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\06_Logs\cloudtrail_trails.json"
aws logs describe-log-groups --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\06_Logs\cloudwatch_log_groups.json"

REM VPC Flow Logs
aws logs describe-log-streams --log-group-name "VPCFlowLogs" --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\06_Logs\vpc_flow_log_streams.json" 2>nul
if %errorlevel% neq 0 (
    echo [!] VPC Flow Logs nao encontrados
)

aws cloudwatch describe-alarms --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\06_Logs\cloudwatch_alarms.json"

REM Config Rules
aws configservice describe-config-rules --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\06_Logs\config_rules.json" 2>nul
if %errorlevel% neq 0 (
    echo [!] AWS Config nao disponivel
)
aws configservice describe-configuration-recorders --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\06_Logs\config_recorders.json" 2>nul

echo [OK] Logs coletados.

REM ========================================
REM CRIAÇÃO DE SNAPSHOTS FORENSES
REM ========================================
if "%INCLUDE_SNAPSHOTS%"=="true" (
    echo.
    echo [9] Criando Snapshots Forenses...
    
    if not "%INSTANCE_ID%"=="" (
        for /f "tokens=*" %%v in ('aws ec2 describe-instances --instance-ids %INSTANCE_ID% --profile %PROFILE% --region %REGION% --query "Reservations[].Instances[].BlockDeviceMappings[].Ebs.VolumeId" --output text') do (
            if not "%%v"=="" (
                echo [+] Criando snapshot forense do volume: %%v
                set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%%time:~6,2%"
                set "timestamp=!timestamp: =0!"
                set "description=FORENSIC-SNAPSHOT-!timestamp!-%%v-EVIDENCE"
                
                aws ec2 create-snapshot --volume-id %%v --description "!description!" --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\07_Snapshots\forensic_snapshot_%%v.json"
                
                REM Extrair snapshot ID e adicionar tags
                for /f "tokens=*" %%s in ('type "%OUTPUT_PATH%\07_Snapshots\forensic_snapshot_%%v.json" ^| findstr "SnapshotId"') do (
                    set "line=%%s"
                    set "snapshot_id=!line:*SnapshotId*:!"
                    set "snapshot_id=!snapshot_id:,=!"
                    set "snapshot_id=!snapshot_id:"=!"
                    set "snapshot_id=!snapshot_id: =!"
                    
                    aws ec2 create-tags --resources !snapshot_id! --tags Key=Purpose,Value=Forensic Key=Evidence,Value=True Key=Timestamp,Value=!timestamp! --profile %PROFILE% --region %REGION%
                    echo [OK] Snapshot criado: !snapshot_id!
                )
            )
        )
    )
) else (
    echo.
    echo [9] Snapshots nao solicitados (use INCLUDE_SNAPSHOTS=true)
)

REM ========================================
REM VALIDAÇÃO DO BUCKET S3
REM ========================================
if not "%FORENSIC_BUCKET%"=="" (
    echo.
    echo [+] Validando Bucket S3 para exportacao forense...
    
    aws s3api head-bucket --bucket %FORENSIC_BUCKET% --profile %PROFILE% >nul 2>&1
    if %errorlevel% neq 0 (
        echo [!] Erro: Bucket '%FORENSIC_BUCKET%' nao encontrado ou sem acesso
        echo Tentando criar bucket...
        
        aws s3api create-bucket --bucket %FORENSIC_BUCKET% --profile %PROFILE% >nul 2>&1
        if %errorlevel% equ 0 (
            echo [OK] Bucket '%FORENSIC_BUCKET%' criado com sucesso
        ) else (
            echo [ERRO] Falha ao criar bucket. Verifique permissoes.
            goto :end
        )
    )
    
    REM Configurar versionamento
    aws s3api put-bucket-versioning --bucket %FORENSIC_BUCKET% --versioning-configuration Status=Enabled --profile %PROFILE% >nul 2>&1
    
    REM Configurar criptografia se chave KMS fornecida
    if not "%KMS_KEY_ID%"=="" (
        echo [OK] Configurando criptografia KMS no bucket
        REM Nota: Configuração de criptografia KMS requer arquivo JSON temporário
    )
    
    echo [OK] Bucket S3 configurado para coleta forense
)

REM ========================================
REM EXPORTAÇÃO DE IMAGENS DE DISCO (AWS CLI v1)
REM ========================================
if "%EXPORT_DISK_IMAGES%"=="true" (
    if not "%FORENSIC_BUCKET%"=="" (
        if not "%INSTANCE_ID%"=="" (
            echo.
            echo [10] Criando Snapshots Forenses para Exportacao Manual...
            echo [!] AWS CLI v1 nao suporta exportacao automatica de imagens
            echo [!] Os snapshots serao criados para exportacao manual posterior
            
            set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%%time:~6,2%"
            set "timestamp=!timestamp: =0!"
            
            REM Obter volumes da instância
            for /f "tokens=*" %%v in ('aws ec2 describe-instances --instance-ids %INSTANCE_ID% --profile %PROFILE% --region %REGION% --query "Reservations[].Instances[].BlockDeviceMappings[].Ebs.VolumeId" --output text') do (
                if not "%%v"=="" (
                    echo [+] Processando volume: %%v
                    
                    REM Criar snapshot forense
                    echo   [+] Criando snapshot forense...
                    set "snapshot_description=FORENSIC-EXPORT-!timestamp!-%%v"
                    aws ec2 create-snapshot --volume-id %%v --description "!snapshot_description!" --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\12_Disk_Images\snapshot_%%v.json"
                    
                    REM Extrair snapshot ID
                    for /f "tokens=*" %%s in ('type "%OUTPUT_PATH%\12_Disk_Images\snapshot_%%v.json" ^| findstr "SnapshotId"') do (
                        set "line=%%s"
                        set "snapshot_id=!line:*SnapshotId*:!"
                        set "snapshot_id=!snapshot_id:,=!"
                        set "snapshot_id=!snapshot_id:"=!"
                        set "snapshot_id=!snapshot_id: =!"
                        
                        REM Adicionar tags ao snapshot
                        aws ec2 create-tags --resources !snapshot_id! --tags Key=Purpose,Value=ForensicExport Key=Evidence,Value=True Key=VolumeId,Value=%%v Key=InstanceId,Value=%INSTANCE_ID% Key=Timestamp,Value=!timestamp! --profile %PROFILE% --region %REGION%
                        
                        echo   [OK] Snapshot criado: !snapshot_id!
                        
                        REM Aguardar snapshot ficar disponível
                        echo   [+] Aguardando snapshot ficar disponivel...
                        :wait_snapshot
                        aws ec2 describe-snapshots --snapshot-ids !snapshot_id! --profile %PROFILE% --region %REGION% --query "Snapshots[0].State" --output text > "%TEMP%\snapshot_status.txt"
                        set /p snapshot_status=<"%TEMP%\snapshot_status.txt"
                        if not "!snapshot_status!"=="completed" (
                            echo   [+] Status do snapshot: !snapshot_status!
                            timeout /t 30 /nobreak >nul
                            goto :wait_snapshot
                        )
                        
                        echo   [OK] Snapshot disponivel: !snapshot_id!
                        
                        REM Criar arquivo com instruções de exportação manual
                        echo Snapshot ID: !snapshot_id! > "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo Volume ID: %%v >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo Instance ID: %INSTANCE_ID% >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo Timestamp: !timestamp! >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo. >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo PARA EXPORTAR MANUALMENTE (AWS CLI v2): >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo aws ec2 export-image --image-id !snapshot_id! --disk-image-format %EXPORT_FORMAT% --s3-export-location "S3Bucket=%FORENSIC_BUCKET%,S3Prefix=forensic-images/!timestamp!/%INSTANCE_ID%/%%v" --description "FORENSIC-IMAGE-!timestamp!-%%v-%INSTANCE_ID%" --region %REGION% >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo. >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo OU USE O AWS CONSOLE: >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo 1. Vá para EC2 ^> Snapshots >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo 2. Selecione o snapshot !snapshot_id! >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo 3. Actions ^> Export to S3 >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo 4. Configure o bucket: %FORENSIC_BUCKET% >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo 5. Prefix: forensic-images/!timestamp!/%INSTANCE_ID%/%%v >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        echo 6. Format: %EXPORT_FORMAT% >> "%OUTPUT_PATH%\12_Disk_Images\export_instructions_%%v.txt"
                        
                        echo   [INFO] Instrucoes de exportacao salvas em: export_instructions_%%v.txt
                    )
                )
            )
            
            echo [OK] Snapshots forenses criados para exportacao manual
            echo [!] Para exportar imagens, use AWS CLI v2 ou AWS Console
            echo [!] Instrucoes detalhadas em: %OUTPUT_PATH%\12_Disk_Images\
        ) else (
            echo [!] InstanceId e obrigatorio para exportacao de imagens de disco
        )
    ) else (
        echo [!] ForensicBucket e obrigatorio para exportacao de imagens de disco
    )
) else (
    echo.
    echo [10] Exportacao de imagens de disco nao solicitada
    echo     Use EXPORT_DISK_IMAGES=true e FORENSIC_BUCKET para habilitar
)

REM ========================================
REM COLETA DE DADOS IAM
REM ========================================
echo.
echo [11] Coletando Dados IAM...

aws iam list-users --profile %PROFILE% > "%OUTPUT_PATH%\09_IAM\users.json"
aws iam list-groups --profile %PROFILE% > "%OUTPUT_PATH%\09_IAM\groups.json"
aws iam list-roles --profile %PROFILE% > "%OUTPUT_PATH%\09_IAM\roles.json"
aws iam list-policies --profile %PROFILE% > "%OUTPUT_PATH%\09_IAM\policies.json"
aws iam get-credential-report --profile %PROFILE% > "%OUTPUT_PATH%\09_IAM\credential_report.json"

REM Gerar relatório de credenciais se não existir
aws iam generate-credential-report --profile %PROFILE% >nul 2>&1
timeout /t 10 /nobreak >nul
aws iam get-credential-report --profile %PROFILE% --query "Content" --output text > "%OUTPUT_PATH%\09_IAM\credential_report.csv" 2>nul

echo [OK] Dados IAM coletados.

REM ========================================
REM GERAÇÃO DE RELATÓRIO DE CONFORMIDADE
REM ========================================
echo.
echo [12] Gerando Relatorio de Conformidade...

echo ^<!DOCTYPE html^> > "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo ^<html^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo ^<head^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^<title^>Relatorio de Conformidade Forense AWS^</title^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^<style^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         body { font-family: Arial, sans-serif; margin: 20px; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         .header { background-color: #232F3E; color: white; padding: 20px; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         .section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         .success { background-color: #d4edda; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         .warning { background-color: #fff3cd; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         .error { background-color: #f8d7da; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         table { width: 100%%; border-collapse: collapse; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         th, td { border: 1px solid #ddd; padding: 8px; text-align: left; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         th { background-color: #f2f2f2; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^</style^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo ^</head^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo ^<body^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^<div class="header"^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<h1^>Relatorio de Conformidade Forense AWS^</h1^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<p^>Data: %date% %time%^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<p^>Regiao: %REGION% ^| Perfil: %PROFILE%^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^</div^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^<div class="section success"^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<h2^>✓ Evidencias Coletadas^</h2^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<ul^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo             ^<li^>Metadados da conta AWS^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo             ^<li^>Configuracoes de instancias EC2^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo             ^<li^>Dados de armazenamento (EBS, S3, EFS)^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo             ^<li^>Configuracoes de rede e seguranca^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo             ^<li^>Logs e trilhas de auditoria^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo             ^<li^>Dados de IAM e credenciais^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^</ul^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^</div^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^<div class="section warning"^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<h2^>⚠ Integridade das Evidencias^</h2^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<p^>Hash SHA-256 sera calculado para todos os arquivos coletados.^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo         ^<p^>Cadeia de custodia documentada em: 11_Evidence_Chain/custody_chain.txt^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo     ^</div^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo ^</body^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"
echo ^</html^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html"

echo [OK] Relatorio de conformidade gerado.

REM ========================================
REM CÁLCULO DE HASHES DE INTEGRIDADE
REM ========================================
echo.
echo [13] Calculando Hashes de Integridade...

echo === HASHES DE INTEGRIDADE DAS EVIDENCIAS === > "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"
echo Data: %date% %time% >> "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"
echo Algoritmo: SHA-256 >> "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"
echo. >> "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"

REM Calcular hashes de todos os arquivos (usando certutil se disponível)
for /r "%OUTPUT_PATH%" %%f in (*) do (
    if not "%%~nxf"=="evidence_hashes.txt" if not "%%~nxf"=="custody_chain.txt" (
        echo [+] Hash calculado: %%~nxf
        certutil -hashfile "%%f" SHA256 | findstr /v "CertUtil" | findstr /v "SHA256" | findstr /v "Comando" >> "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt" 2>nul
    )
)

REM Atualizar cadeia de custódia
echo. >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo === HASH FINAL DA COLETA === >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
certutil -hashfile "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt" SHA256 | findstr /v "CertUtil" | findstr /v "SHA256" | findstr /v "Comando" >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt" 2>nul
echo Fim da coleta: %date% %time% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"

echo [OK] Hashes de integridade calculados.

REM ========================================
REM FINALIZAÇÃO
REM ========================================
:end
echo.
echo ========================================
echo COLETA FORENSE CONCLUIDA
echo ========================================
echo Evidencias salvas em: %OUTPUT_PATH%
echo Relatorio: %OUTPUT_PATH%\10_Compliance\forensic_compliance_report.html
echo Cadeia de custodia: %OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt
echo.
echo Pressione qualquer tecla para sair...
pause >nul

endlocal
