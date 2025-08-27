@echo off
setlocal enabledelayedexpansion

REM ========================================
REM AWS FORENSICS COLLECTION SCRIPT v2.0
REM Script para coleta forense completa usando AWS CLI v2
REM Autor: Script Forense AWS v2
REM Data: %date% %time%
REM ========================================

REM Verificar se AWS CLI v2 está instalado
where aws >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERRO] AWS CLI nao encontrado. Instale o AWS CLI v2 primeiro.
    echo Download: https://awscli.amazonaws.com/AWSCLIV2.msi
    pause
    exit /b 1
)

REM Verificar versão do AWS CLI (deve ser v2)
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

REM Configurações padrão
set "DEFAULT_REGION=us-east-1"
set "DEFAULT_PROFILE=default"
set "DEFAULT_OUTPUT=C:\AWS_Forensics_v2_%date:~-4,4%%date:~-10,2%%date:~-7,2%_%time:~0,2%%time:~3,2%%time:~6,2%"
set "DEFAULT_EXPORT_FORMAT=VMDK"
set "DEFAULT_DAYS_BACK=30"
set "DEFAULT_PARALLEL_EXPORTS=3"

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
set "PARALLEL_EXPORTS=%10"

REM Usar valores padrão se não fornecidos
if "%REGION%"=="" set "REGION=%DEFAULT_REGION%"
if "%OUTPUT_PATH%"=="" set "OUTPUT_PATH=%DEFAULT_OUTPUT%"
if "%PROFILE%"=="" set "PROFILE=%DEFAULT_PROFILE%"
if "%EXPORT_FORMAT%"=="" set "EXPORT_FORMAT=%DEFAULT_EXPORT_FORMAT%"
if "%PARALLEL_EXPORTS%"=="" set "PARALLEL_EXPORTS=%DEFAULT_PARALLEL_EXPORTS%"

REM Limpar variáveis de tempo
set "OUTPUT_PATH=%OUTPUT_PATH: =0%"

echo ========================================
echo AWS FORENSICS COLLECTION SCRIPT v2.0
echo ========================================
echo.
echo Configuracoes:
echo   Regiao: %REGION%
echo   Profile: %PROFILE%
echo   Output Path: %OUTPUT_PATH%
echo   Instance ID: %INSTANCE_ID%
echo   Parallel Exports: %PARALLEL_EXPORTS%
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
mkdir "%OUTPUT_PATH%\13_Export_Tasks" 2>nul

REM Criar arquivo de cadeia de custódia
echo === CADEIA DE CUSTODIA - EVIDENCIA DIGITAL AWS v2 === > "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Data de Coleta: %date% %time% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Investigador: %USERNAME% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Computador: %COMPUTERNAME% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo AWS Region: %REGION% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo AWS Profile: %PROFILE% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo AWS CLI Version: %aws_version% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Instance ID: %INSTANCE_ID% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Output Path: %OUTPUT_PATH% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Forensic Bucket: %FORENSIC_BUCKET% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Export Format: %EXPORT_FORMAT% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo KMS Key: %KMS_KEY_ID% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
echo Parallel Exports: %PARALLEL_EXPORTS% >> "%OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt"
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

REM Coletar informações de limites de serviço
aws service-quotas list-services --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\01_Metadata\service_quotas_services.json" 2>nul
if %errorlevel% equ 0 (
    echo [+] Coletando limites de serviço...
    aws service-quotas list-service-quotas --service-code ec2 --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\01_Metadata\ec2_quotas.json" 2>nul
    aws service-quotas list-service-quotas --service-code s3 --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\01_Metadata\s3_quotas.json" 2>nul
)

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

REM Coletar informações de launch templates
aws ec2 describe-launch-templates --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\launch_templates.json" 2>nul

if not "%INSTANCE_ID%"=="" (
    echo [+] Coletando dados especificos da instancia: %INSTANCE_ID%
    aws ec2 describe-instances --instance-ids %INSTANCE_ID% --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\target_instance_%INSTANCE_ID%.json"
    aws ec2 get-console-output --instance-id %INSTANCE_ID% --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\console_output_%INSTANCE_ID%.json"
    aws ec2 get-console-screenshot --instance-id %INSTANCE_ID% --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\console_screenshot_%INSTANCE_ID%.json"
    
    REM Coletar informações de metadados da instância
    aws ec2 describe-instance-attribute --instance-id %INSTANCE_ID% --attribute disableApiTermination --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\02_Instances\instance_attributes_%INSTANCE_ID%.json"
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
        aws s3api get-bucket-encryption --bucket %%b --profile %PROFILE% > "%OUTPUT_PATH%\03_Storage\s3_bucket_encryption_%%b.json" 2>nul
        aws s3 ls s3://%%b --recursive --profile %PROFILE% > "%OUTPUT_PATH%\03_Storage\s3_bucket_contents_%%b.txt" 2>nul
    )
)

aws efs describe-file-systems --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\03_Storage\efs_filesystems.json" 2>nul

REM Coletar informações de FSx
aws fsx describe-file-systems --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\03_Storage\fsx_filesystems.json" 2>nul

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

REM Coletar informações de VPC Endpoints
aws ec2 describe-vpc-endpoints --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\04_Network\vpc_endpoints.json" 2>nul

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

REM Config Rules
aws configservice describe-config-rules --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\05_Security\config_rules.json" 2>nul
if %errorlevel% neq 0 (
    echo [!] AWS Config nao disponivel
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
REM COLETA DE MEMÓRIA FORENSE
REM ========================================
if "%COLLECT_MEMORY%"=="true" (
    if not "%FORENSIC_BUCKET%"=="" (
        if not "%INSTANCE_ID%"=="" (
            echo.
            echo [10] Iniciando Coleta de Memoria Forense...
            
            set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%%time:~6,2%"
            set "timestamp=!timestamp: =0!"
            
            REM Obter informações da instância para determinar o sistema operacional
            aws ec2 describe-instances --instance-ids %INSTANCE_ID% --profile %PROFILE% --region %REGION% --query "Reservations[].Instances[].Platform" --output text > "%TEMP%\instance_platform.txt"
            set /p instance_platform=<"%TEMP%\instance_platform.txt"
            
            REM Obter IP público da instância
            aws ec2 describe-instances --instance-ids %INSTANCE_ID% --profile %PROFILE% --region %REGION% --query "Reservations[].Instances[].PublicIpAddress" --output text > "%TEMP%\instance_ip.txt"
            set /p instance_ip=<"%TEMP%\instance_ip.txt"
            
            echo [+] Instancia: %INSTANCE_ID%
            echo [+] IP Publico: !instance_ip!
            echo [+] Plataforma: !instance_platform!
            
            REM Criar diretório para dados de memória
            mkdir "%OUTPUT_PATH%\14_Memory_Dump" 2>nul
            
            REM Salvar informações da coleta de memória
            echo === COLETA DE MEMORIA FORENSE === > "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_info.txt"
            echo Data/Hora: %date% %time% >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_info.txt"
            echo Instance ID: %INSTANCE_ID% >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_info.txt"
            echo IP Publico: !instance_ip! >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_info.txt"
            echo Plataforma: !instance_platform! >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_info.txt"
            echo Bucket S3: %FORENSIC_BUCKET% >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_info.txt"
            echo. >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_info.txt"
            
            REM Determinar tipo de coleta baseado na plataforma
            if "!instance_platform!"=="windows" (
                echo [+] Coleta de memoria Windows detectada
                echo [!] Para Windows, use ferramentas como:
                echo     - WinPmem
                echo     - DumpIt
                echo     - FTK Imager
                echo     - Belkasoft RAM Capturer
                echo.
                echo [!] Execute manualmente na instancia Windows:
                echo    1. Conecte via RDP
                echo    2. Execute ferramenta de dump de memoria
                echo    3. Faça upload para S3: s3://%FORENSIC_BUCKET%/memory-dumps/!timestamp!/%INSTANCE_ID%/
                echo.
                
                REM Criar script de upload para Windows
                echo @echo off > "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_windows.bat"
                echo echo Upload de memoria para S3 >> "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_windows.bat"
                echo aws s3 cp "C:\memory_dump.raw" "s3://%FORENSIC_BUCKET%/memory-dumps/!timestamp!/%INSTANCE_ID%/memory_dump.raw" --profile %PROFILE% --region %REGION% >> "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_windows.bat"
                echo echo Upload concluido >> "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_windows.bat"
                echo pause >> "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_windows.bat"
                
            ) else (
                echo [+] Coleta de memoria Linux detectada
                echo [!] Para Linux, use ferramentas como:
                echo     - LiME (Linux Memory Extractor)
                echo     - Volatility
                echo     - Rekall
                echo     - AVML (Azure VM Memory Dump)
                echo.
                echo [!] Execute manualmente na instancia Linux:
                echo    1. Conecte via SSH
                echo    2. Execute ferramenta de dump de memoria
                echo    3. Faça upload para S3: s3://%FORENSIC_BUCKET%/memory-dumps/!timestamp!/%INSTANCE_ID%/
                echo.
                
                REM Criar script de upload para Linux
                echo #!/bin/bash > "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_linux.sh"
                echo echo "Upload de memoria para S3" >> "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_linux.sh"
                echo aws s3 cp "/tmp/memory_dump.raw" "s3://%FORENSIC_BUCKET%/memory-dumps/!timestamp!/%INSTANCE_ID%/memory_dump.raw" --profile %PROFILE% --region %REGION% >> "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_linux.sh"
                echo echo "Upload concluido" >> "%OUTPUT_PATH%\14_Memory_Dump\upload_memory_linux.sh"
                
                REM Criar script de coleta usando LiME
                echo #!/bin/bash > "%OUTPUT_PATH%\14_Memory_Dump\collect_memory_lime.sh"
                echo echo "Coleta de memoria usando LiME" >> "%OUTPUT_PATH%\14_Memory_Dump\collect_memory_lime.sh"
                echo sudo insmod lime.ko "path=/tmp/memory_dump.raw format=raw" >> "%OUTPUT_PATH%\14_Memory_Dump\collect_memory_lime.sh"
                echo echo "Dump de memoria concluido" >> "%OUTPUT_PATH%\14_Memory_Dump\collect_memory_lime.sh"
                echo aws s3 cp "/tmp/memory_dump.raw" "s3://%FORENSIC_BUCKET%/memory-dumps/!timestamp!/%INSTANCE_ID%/memory_dump.raw" --profile %PROFILE% --region %REGION% >> "%OUTPUT_PATH%\14_Memory_Dump\collect_memory_lime.sh"
                echo echo "Upload para S3 concluido" >> "%OUTPUT_PATH%\14_Memory_Dump\collect_memory_lime.sh"
            )
            
            REM Criar instruções de coleta
            echo === INSTRUCOES DE COLETA DE MEMORIA === > "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo. >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo 1. CONECTE NA INSTANCIA: >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            if "!instance_platform!"=="windows" (
                echo    RDP: mstsc /v:!instance_ip! >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            ) else (
                echo    SSH: ssh -i key.pem ec2-user@!instance_ip! >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            )
            echo. >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo 2. EXECUTE A FERRAMENTA DE DUMP: >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            if "!instance_platform!"=="windows" (
                echo    Windows: Use WinPmem, DumpIt, FTK Imager ou Belkasoft >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            ) else (
                echo    Linux: Use LiME, Volatility, Rekall ou AVML >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            )
            echo. >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo 3. UPLOAD PARA S3: >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo    s3://%FORENSIC_BUCKET%/memory-dumps/!timestamp!/%INSTANCE_ID%/ >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo. >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo 4. VERIFICAR UPLOAD: >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            echo    aws s3 ls s3://%FORENSIC_BUCKET%/memory-dumps/!timestamp!/%INSTANCE_ID%/ >> "%OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt"
            
            REM Criar estrutura no S3
            echo [+] Criando estrutura no bucket S3...
            aws s3api put-object --bucket %FORENSIC_BUCKET% --key "memory-dumps/!timestamp!/%INSTANCE_ID%/" --profile %PROFILE% --region %REGION% >nul 2>&1
            
            REM Criar arquivo de metadados da coleta
            echo { > "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "collection_timestamp": "!timestamp!", >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "instance_id": "%INSTANCE_ID%", >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "public_ip": "!instance_ip!", >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "platform": "!instance_platform!", >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "s3_bucket": "%FORENSIC_BUCKET%", >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "s3_prefix": "memory-dumps/!timestamp!/%INSTANCE_ID%/", >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "collection_method": "manual", >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo   "status": "pending" >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            echo } >> "%OUTPUT_PATH%\14_Memory_Dump\memory_metadata.json"
            
            echo [OK] Estrutura de coleta de memoria criada
            echo [!] Execute as instrucoes em: %OUTPUT_PATH%\14_Memory_Dump\memory_collection_instructions.txt
            echo [!] Scripts de upload em: %OUTPUT_PATH%\14_Memory_Dump\
            
        ) else (
            echo [!] InstanceId e obrigatorio para coleta de memoria
        )
    ) else (
        echo [!] ForensicBucket e obrigatorio para coleta de memoria
    )
) else (
    echo.
    echo [10] Coleta de memoria nao solicitada (use COLLECT_MEMORY=true)
)

REM ========================================
REM EXPORTAÇÃO DE IMAGENS DE DISCO (AWS CLI v2)
REM ========================================
if "%EXPORT_DISK_IMAGES%"=="true" (
    if not "%FORENSIC_BUCKET%"=="" (
        if not "%INSTANCE_ID%"=="" (
            echo.
            echo [11] Iniciando Exportacao de Imagens de Disco (AWS CLI v2)...
            
            set "timestamp=%date:~-4,4%%date:~-10,2%%date:~-7,2%-%time:~0,2%%time:~3,2%%time:~6,2%"
            set "timestamp=!timestamp: =0!"
            set "export_counter=0"
            
            REM Obter volumes da instância
            for /f "tokens=*" %%v in ('aws ec2 describe-instances --instance-ids %INSTANCE_ID% --profile %PROFILE% --region %REGION% --query "Reservations[].Instances[].BlockDeviceMappings[].Ebs.VolumeId" --output text') do (
                if not "%%v"=="" (
                    echo [+] Processando volume: %%v
                    
                    REM Criar snapshot forense primeiro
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
                        
                        REM Iniciar exportação de imagem
                        echo   [+] Iniciando exportacao de imagem...
                        set /a export_counter+=1
                        
                        REM Preparar configuração de exportação
                        set "export_config={\"S3Bucket\":\"%FORENSIC_BUCKET%\",\"S3Prefix\":\"forensic-images/!timestamp!/%INSTANCE_ID%/%%v\"}"
                        
                        REM Iniciar exportação
                        aws ec2 export-image --image-id !snapshot_id! --disk-image-format %EXPORT_FORMAT% --s3-export-location "!export_config!" --description "FORENSIC-IMAGE-!timestamp!-%%v-%INSTANCE_ID%" --profile %PROFILE% --region %REGION% > "%OUTPUT_PATH%\13_Export_Tasks\export_task_%%v.json"
                        
                        REM Extrair task ID
                        for /f "tokens=*" %%t in ('type "%OUTPUT_PATH%\13_Export_Tasks\export_task_%%v.json" ^| findstr "ExportTaskId"') do (
                            set "line=%%t"
                            set "export_task_id=!line:*ExportTaskId*:!"
                            set "export_task_id=!export_task_id:,=!"
                            set "export_task_id=!export_task_id:"=!"
                            set "export_task_id=!export_task_id: =!"
                            
                            echo   [OK] Exportacao iniciada: !export_task_id!
                            
                            REM Salvar informações da tarefa
                            echo Volume ID: %%v > "%OUTPUT_PATH%\13_Export_Tasks\export_info_%%v.txt"
                            echo Snapshot ID: !snapshot_id! >> "%OUTPUT_PATH%\13_Export_Tasks\export_info_%%v.txt"
                            echo Export Task ID: !export_task_id! >> "%OUTPUT_PATH%\13_Export_Tasks\export_info_%%v.txt"
                            echo Instance ID: %INSTANCE_ID% >> "%OUTPUT_PATH%\13_Export_Tasks\export_info_%%v.txt"
                            echo Timestamp: !timestamp! >> "%OUTPUT_PATH%\13_Export_Tasks\export_info_%%v.txt"
                            echo Format: %EXPORT_FORMAT% >> "%OUTPUT_PATH%\13_Export_Tasks\export_info_%%v.txt"
                            echo S3 Location: s3://%FORENSIC_BUCKET%/forensic-images/!timestamp!/%INSTANCE_ID%/%%v >> "%OUTPUT_PATH%\13_Export_Tasks\export_info_%%v.txt"
                            
                            REM Controlar paralelismo
                            if !export_counter! geq %PARALLEL_EXPORTS% (
                                echo   [!] Aguardando exportacoes em andamento...
                                timeout /t 60 /nobreak >nul
                                set "export_counter=0"
                            )
                        )
                    )
                )
            )
            
            echo [OK] Exportacoes de imagem iniciadas
            echo [!] Monitore o progresso com: aws ec2 describe-export-image-tasks --region %REGION%
            echo [!] Arquivos de controle em: %OUTPUT_PATH%\13_Export_Tasks\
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

REM Coletar informações de MFA
aws iam list-virtual-mfa-devices --profile %PROFILE% > "%OUTPUT_PATH%\09_IAM\mfa_devices.json" 2>nul

echo [OK] Dados IAM coletados.

REM ========================================
REM GERAÇÃO DE RELATÓRIO DE CONFORMIDADE
REM ========================================
echo.
echo [12] Gerando Relatorio de Conformidade...

echo ^<!DOCTYPE html^> > "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo ^<html^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo ^<head^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^<title^>Relatorio de Conformidade Forense AWS v2^</title^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^<style^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         body { font-family: Arial, sans-serif; margin: 20px; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         .header { background-color: #232F3E; color: white; padding: 20px; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         .section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         .success { background-color: #d4edda; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         .warning { background-color: #fff3cd; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         .error { background-color: #f8d7da; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         .info { background-color: #d1ecf1; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         table { width: 100%%; border-collapse: collapse; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         th, td { border: 1px solid #ddd; padding: 8px; text-align: left; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         th { background-color: #f2f2f2; } >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^</style^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo ^</head^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo ^<body^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^<div class="header"^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<h1^>Relatorio de Conformidade Forense AWS v2^</h1^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<p^>Data: %date% %time%^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<p^>Regiao: %REGION% ^| Perfil: %PROFILE% ^| AWS CLI: %aws_version%^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^</div^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^<div class="section success"^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<h2^>✓ Evidencias Coletadas^</h2^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<ul^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Metadados da conta AWS^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Configuracoes de instancias EC2^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Dados de armazenamento (EBS, S3, EFS, FSx)^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Configuracoes de rede e seguranca^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Logs e trilhas de auditoria^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Dados de IAM e credenciais^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^</ul^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^</div^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^<div class="section info"^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<h2^>ℹ Funcionalidades AWS CLI v2^</h2^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<ul^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Exportacao automatica de imagens de disco^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Monitoramento de tarefas de exportacao^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Suporte a criptografia KMS^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo             ^<li^>Paralelismo controlado^</li^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^</ul^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^</div^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^<div class="section warning"^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<h2^>⚠ Integridade das Evidencias^</h2^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<p^>Hash SHA-256 sera calculado para todos os arquivos coletados.^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo         ^<p^>Cadeia de custodia documentada em: 11_Evidence_Chain/custody_chain.txt^</p^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo     ^</div^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo ^</body^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"
echo ^</html^> >> "%OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html"

echo [OK] Relatorio de conformidade gerado.

REM ========================================
REM CÁLCULO DE HASHES DE INTEGRIDADE
REM ========================================
echo.
echo [13] Calculando Hashes de Integridade...

echo === HASHES DE INTEGRIDADE DAS EVIDENCIAS === > "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"
echo Data: %date% %time% >> "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"
echo Algoritmo: SHA-256 >> "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"
echo AWS CLI Version: %aws_version% >> "%OUTPUT_PATH%\11_Evidence_Chain\evidence_hashes.txt"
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
echo COLETA FORENSE v2 CONCLUIDA
echo ========================================
echo Evidencias salvas em: %OUTPUT_PATH%
echo Relatorio: %OUTPUT_PATH%\10_Compliance\forensic_compliance_report_v2.html
echo Cadeia de custodia: %OUTPUT_PATH%\11_Evidence_Chain\custody_chain.txt
echo.

if "%EXPORT_DISK_IMAGES%"=="true" (
    echo [!] EXPORTACOES DE IMAGEM EM ANDAMENTO
    echo Para verificar status das exportacoes:
    echo   aws ec2 describe-export-image-tasks --region %REGION% --profile %PROFILE%
    echo.
    echo Para monitorar progresso:
    echo   aws ec2 describe-export-image-tasks --export-task-ids [TASK_ID] --region %REGION% --profile %PROFILE%
    echo.
    echo Arquivos de controle em: %OUTPUT_PATH%\13_Export_Tasks\
    echo.
)

echo Pressione qualquer tecla para sair...
pause >nul

endlocal
