# AWS Forensics Collection Script v2.0

Script batch para Windows que realiza coleta forense completa na AWS usando AWS CLI v2.

## 📋 Pré-requisitos

- Windows 10/11 ou Windows Server 2016+
- **AWS CLI v2 obrigatório** (não compatível com v1)
- Credenciais AWS configuradas (via `aws configure` ou variáveis de ambiente)
- Permissões adequadas na conta AWS

## 🚀 Instalação

1. **Instalar AWS CLI v2:**
   ```
   Download: https://awscli.amazonaws.com/AWSCLIV2.msi
   ```

2. **Configurar credenciais AWS:**
   ```cmd
   aws configure
   ```

3. **Baixar os scripts:**
   - `aws-forensics-v2.bat` - Script principal para AWS CLI v2
   - `monitor-exports.bat` - Script auxiliar para monitorar exportações
   - `aws-forensics.bat` - Script original (compatível com v1 e v2)

## 📖 Como Usar

### Script Principal (AWS CLI v2)

```cmd
aws-forensics-v2.bat [REGION] [INSTANCE_ID] [OUTPUT_PATH] [PROFILE] [FORENSIC_BUCKET] [EXPORT_DISK_IMAGES] [EXPORT_FORMAT] [KMS_KEY_ID] [INCLUDE_SNAPSHOTS] [PARALLEL_EXPORTS]
```

### Parâmetros

| Parâmetro | Descrição | Obrigatório | Padrão |
|-----------|-----------|-------------|---------|
| `REGION` | Região AWS (ex: us-east-1) | Não | us-east-1 |
| `INSTANCE_ID` | ID da instância para análise | Não | - |
| `OUTPUT_PATH` | Caminho para salvar evidências | Não | C:\AWS_Forensics_v2_[timestamp] |
| `PROFILE` | Perfil AWS CLI | Não | default |
| `FORENSIC_BUCKET` | Bucket S3 para exportar imagens | Não | - |
| `EXPORT_DISK_IMAGES` | true/false para exportar imagens | Não | false |
| `EXPORT_FORMAT` | Formato da imagem (VMDK/RAW/VHD) | Não | VMDK |
| `KMS_KEY_ID` | Chave KMS para criptografia | Não | - |
| `INCLUDE_SNAPSHOTS` | true/false para criar snapshots | Não | false |
| `PARALLEL_EXPORTS` | Número de exportações paralelas | Não | 3 |

### Script de Monitoramento

```cmd
monitor-exports.bat [REGION] [PROFILE] [INTERVAL] [EXPORT_TASK_ID]
```

| Parâmetro | Descrição | Obrigatório | Padrão |
|-----------|-----------|-------------|---------|
| `REGION` | Região AWS | Não | us-east-1 |
| `PROFILE` | Perfil AWS CLI | Não | default |
| `INTERVAL` | Intervalo de verificação (segundos) | Não | 60 |
| `EXPORT_TASK_ID` | ID específico da tarefa | Não | Monitora todas |

### Exemplos de Uso

#### 1. Coleta Básica (Apenas Metadados)
```cmd
aws-forensics-v2.bat us-east-1
```

#### 2. Coleta Completa com Instância Específica
```cmd
aws-forensics-v2.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001 default
```

#### 3. Coleta com Exportação de Imagens de Disco
```cmd
aws-forensics-v2.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001 default my-forensics-bucket true VMDK
```

#### 4. Coleta com Snapshots e Paralelismo
```cmd
aws-forensics-v2.bat us-east-1 i-1234567890abcdef0 C:\Forensics\Case001 default my-forensics-bucket true VMDK arn:aws:kms:us-east-1:123456789012:key/12345678-1234-1234-1234-123456789012 true 5
```

#### 5. Monitorar Exportações
```cmd
REM Monitorar todas as exportações
monitor-exports.bat us-east-1 default 30

REM Monitorar exportação específica
monitor-exports.bat us-east-1 default 60 export-task-12345678
```

## 📁 Estrutura de Saída

O script v2 cria a seguinte estrutura de diretórios:

```
OUTPUT_PATH/
├── 01_Metadata/           # Metadados da conta AWS
├── 02_Instances/          # Informações de instâncias EC2
├── 03_Storage/            # Dados de armazenamento (EBS, S3, EFS, FSx)
├── 04_Network/            # Configurações de rede
├── 05_Security/           # Dados de segurança (GuardDuty, Security Hub, etc.)
├── 06_Logs/               # Logs e trilhas de auditoria
├── 07_Snapshots/          # Snapshots forenses criados
├── 08_Backups/            # Backups e dados de recuperação
├── 09_IAM/                # Dados de IAM e credenciais
├── 10_Compliance/         # Relatórios de conformidade
├── 11_Evidence_Chain/     # Cadeia de custódia e hashes
├── 12_Disk_Images/        # Snapshots para exportação
└── 13_Export_Tasks/       # Controle de tarefas de exportação
```

## 🔍 Funcionalidades v2.0

### ✅ Verificação de Versão
- **Obrigatório AWS CLI v2**
- Verificação automática da versão
- Bloqueio de execução com versões incompatíveis

### ✅ Coleta de Metadados Avançada
- Informações da conta AWS
- Regiões e zonas de disponibilidade
- **Limites de serviço (Service Quotas)**
- **Launch templates**

### ✅ Análise de Instâncias EC2
- Todas as instâncias na região
- Estados e configurações
- Console output e screenshots
- Key pairs e AMIs customizadas
- **Atributos de instância**

### ✅ Dados de Armazenamento Expandidos
- Volumes EBS
- Snapshots
- Buckets S3 (com metadados completos)
- Sistemas de arquivo EFS
- **Sistemas de arquivo FSx**

### ✅ Configurações de Rede
- VPCs, subnets, security groups
- NACLs, route tables
- Internet/NAT gateways
- Load balancers
- VPC Flow Logs
- **VPC Endpoints**

### ✅ Dados de Segurança
- GuardDuty findings
- Security Hub findings
- Inspector assessments
- Trusted Advisor checks
- **AWS Config rules**

### ✅ Logs e Auditoria
- CloudTrail trails
- CloudWatch logs
- VPC Flow Logs
- AWS Config rules

### ✅ Snapshots Forenses
- Criação automática de snapshots
- Tags de evidência
- Integridade preservada

### ✅ Exportação de Imagens de Disco (AWS CLI v2)
- **Exportação automática para S3**
- **Monitoramento de tarefas**
- **Controle de paralelismo**
- Múltiplos formatos (VMDK, RAW, VHD)
- Criptografia KMS
- **Arquivos de controle detalhados**

### ✅ Dados IAM Expandidos
- Usuários, grupos, roles
- Políticas
- Relatório de credenciais
- **Dispositivos MFA**

### ✅ Cadeia de Custódia
- Documentação completa
- Hashes SHA-256
- Log de atividades
- Integridade verificada
- **Versão do AWS CLI documentada**

## 🔄 Diferenças entre v1 e v2

### AWS CLI v1 (Script Original)
- ✅ Coleta de metadados
- ✅ Snapshots forenses
- ❌ Exportação automática de imagens
- ✅ Instruções de exportação manual
- ✅ Cadeia de custódia

### AWS CLI v2 (Script v2.0)
- ✅ **Verificação obrigatória de versão**
- ✅ **Coleta expandida de metadados**
- ✅ **Exportação automática de imagens**
- ✅ **Monitoramento de tarefas**
- ✅ **Controle de paralelismo**
- ✅ **Suporte a FSx**
- ✅ **VPC Endpoints**
- ✅ **Service Quotas**
- ✅ **Dispositivos MFA**
- ✅ **Arquivos de controle detalhados**

## 🔐 Permissões AWS Necessárias

O script v2 requer as seguintes permissões AWS:

```json
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Effect": "Allow",
            "Action": [
                "sts:GetCallerIdentity",
                "ec2:*",
                "s3:*",
                "iam:*",
                "cloudtrail:*",
                "logs:*",
                "cloudwatch:*",
                "config:*",
                "guardduty:*",
                "securityhub:*",
                "inspector:*",
                "support:*",
                "efs:*",
                "fsx:*",
                "elasticloadbalancing:*",
                "service-quotas:*"
            ],
            "Resource": "*"
        }
    ]
}
```

## ⚠️ Considerações Importantes

### Segurança
- Use credenciais temporárias quando possível
- Configure MFA para contas de investigação
- Monitore logs de acesso

### Custos
- Snapshots EBS geram custos
- Exportação de imagens para S3 tem custos
- Monitore uso de recursos

### Performance
- Exportação de imagens pode levar horas
- **Controle de paralelismo evita sobrecarga**
- Script pode ser interrompido e retomado
- Use regiões próximas para melhor performance

### Conformidade
- Mantenha cadeia de custódia
- Documente todas as ações
- Preserve integridade das evidências

## 🛠️ Solução de Problemas

### Erro de Versão AWS CLI
```cmd
[ERRO] AWS CLI v2 e obrigatorio. Versao atual: aws-cli/1.32.0
```
**Solução:** Instale AWS CLI v2: https://awscli.amazonaws.com/AWSCLIV2.msi

### Erro de Conexão AWS
```cmd
[ERRO] Falha na conexao AWS. Verifique suas credenciais.
```
**Solução:** Configure credenciais com `aws configure`

### Bucket S3 Não Encontrado
```cmd
[!] Erro: Bucket 'bucket-name' nao encontrado ou sem acesso
```
**Solução:** Verifique permissões e nome do bucket

### Permissões Insuficientes
```cmd
[!] Service Quotas nao disponivel ou sem permissoes
```
**Solução:** Adicione permissões `service-quotas:*` ao usuário/role

### Timeout na Exportação
- Exportações grandes podem levar horas
- Use `monitor-exports.bat` para acompanhar progresso
- Monitore logs em `13_Export_Tasks/`

## 📞 Suporte

Para problemas ou dúvidas:
1. Verifique logs em `11_Evidence_Chain/custody_chain.txt`
2. Use `monitor-exports.bat` para acompanhar exportações
3. Consulte documentação AWS CLI v2
4. Verifique permissões e configurações

## 📄 Licença

Este script é fornecido "como está" para fins educacionais e de investigação forense. Use com responsabilidade e em conformidade com as leis aplicáveis.

## 🔄 Versões

- **v1.0** - Versão inicial com funcionalidades básicas
- **v2.0** - Versão otimizada para AWS CLI v2
  - Verificação obrigatória de versão
  - Exportação automática de imagens
  - Monitoramento de tarefas
  - Controle de paralelismo
  - Coleta expandida de metadados
  - Suporte a novos serviços AWS
