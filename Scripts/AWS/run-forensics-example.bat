@echo off
echo ========================================
echo EXEMPLO DE USO - AWS FORENSICS SCRIPT
echo ========================================
echo.

echo Este script demonstra como usar o aws-forensics.bat
echo.

REM Verificar se o script principal existe
if not exist "aws-forensics.bat" (
    echo [ERRO] aws-forensics.bat nao encontrado no diretorio atual.
    echo Certifique-se de que o script esta no mesmo diretorio.
    pause
    exit /b 1
)

echo Exemplos de uso:
echo.

echo 1. Coleta basica (apenas metadados):
echo    aws-forensics.bat us-east-1
echo.

echo 2. Coleta com instancia especifica:
echo    aws-forensics.bat us-east-1 i-1234567890abcdef0
echo.

echo 3. Coleta completa com caminho personalizado:
echo    aws-forensics.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001
echo.

echo 4. Coleta com exportacao de imagens de disco:
echo    aws-forensics.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001 default my-forensics-bucket true
echo.

echo 5. Coleta com snapshots forenses:
echo    aws-forensics.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001 default my-forensics-bucket false VMDK "" true
echo.

echo.
echo Para executar um exemplo, descomente uma das linhas abaixo:
echo.

REM Exemplo 1: Coleta básica
REM call aws-forensics.bat us-east-1

REM Exemplo 2: Com instância específica (substitua pelo ID real)
REM call aws-forensics.bat us-east-1 i-1234567890abcdef0

REM Exemplo 3: Com caminho personalizado
REM call aws-forensics.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001

REM Exemplo 4: Com exportação de imagens (substitua pelo bucket real)
REM call aws-forensics.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001 default my-forensics-bucket true

echo.
echo Para executar, edite este arquivo e descomente a linha desejada.
echo.
echo Pressione qualquer tecla para sair...
pause >nul
