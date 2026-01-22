# Python Docker Project

Aplicação web de alta performance com arquitetura distribuída, utilizando FastAPI, PostgreSQL, Redis e Nginx em modo `network_mode: host`.

## 🏗 Arquitetura

Devido ao uso de `network_mode: host` para otimização de performance em VPS de recursos limitados (2 Core / 2GB RAM), todos os serviços compartilham a pilha de rede do host.

*   **API 1 & 2**: FastAPI (Portas 8080, 8081)
*   **Load Balancer**: Nginx (Porta 80)
*   **Cache**: Redis (Porta 6379)
*   **Database**: PostgreSQL 17 (Porta 5432)

---

## 🚀 Como Rodar

### Pré-requisitos
*   Docker & Docker Compose
*   Python 3.12+ (para desenvolvimento local)

### Iniciar Aplicação
```bash
# Iniciar todos os serviços em background
docker-compose up -d --build

# Verificar logs
docker-compose logs -f
```

---

## 🔒 Segurança e Firewall (UFW)

⚠️ **CRÍTICO:** Como estamos usando `network_mode: host`, as portas do banco de dados e APIs estão expostas diretamente na interface pública do servidor. **É obrigatório configurar um firewall.**

### Script de Configuração do UFW (Ubuntu/Debian)

Execute os comandos abaixo no seu VPS para bloquear acessos externos indevidos e liberar apenas o tráfego Web e SSH.

```bash
# 1. Instalar UFW (se não estiver instalado)
sudo apt update && sudo apt install ufw -y

# 2. Definir políticas padrão
# Bloqueia tudo que entra (fecha 5432, 6379, 8080, 8081 para fora)
sudo ufw default deny incoming
# Libera tudo que sai (permite que o servidor baixe atualizações, etc)
sudo ufw default allow outgoing

# 3. Liberar SSH (IMPORTANTE: Faça isso antes de habilitar!)
# Se usar porta padrão 22:
sudo ufw allow ssh
# Se usar porta customizada (ex: 2222):
# sudo ufw allow 2222/tcp

# 4. Liberar Tráfego Web (Nginx)
sudo ufw allow 80/tcp   # HTTP
sudo ufw allow 443/tcp  # HTTPS

# 5. Ativar o Firewall
sudo ufw enable

# 6. Verificar Status
sudo ufw status verbose
```

---

## 💾 Memória Swap (Recomendado)

Para servidores com **2GB de RAM ou menos**, ativar o Swap é crucial para evitar que o banco de dados seja encerrado por falta de memória (OOM Kill) durante picos de uso.

### Script para criar 1GB de Swap

```bash
# 1. Criar arquivo de swap
sudo fallocate -l 1G /swapfile

# 2. Ajustar permissões (segurança)
sudo chmod 600 /swapfile

# 3. Formatar como swap
sudo mkswap /swapfile

# 4. Ativar
sudo swapon /swapfile

# 5. Tornar permanente (adicionar ao fstab)
echo '/swapfile none swap sw 0 0' | sudo tee -a /etc/fstab

# 6. Ajustar Swappiness (usar RAM preferencialmente)
# Edite o arquivo sysctl.conf e adicione: vm.swappiness=10
sudo sysctl vm.swappiness=10
```

---

## ⚙️ Configuração

### Banco de Dados (PostgreSQL)
A configuração otimizada para 2GB de RAM está em `config/postgresql.conf`.
*   `shared_buffers`: 128MB
*   `max_connections`: 50

### Nginx (Load Balancer)
Configurado em `config/nginx.conf`.
Atualmente escutando na porta **80**. Para ativar HTTPS (443), adicione seus certificados em `config/` e atualize o arquivo de configuração.

## � Profiling e Análise de Desempenho

A aplicação possui suporte nativo para *profiling* de CPU e Memória, útil para investigar gargalos de performance.

### Como Ativar
Edite o arquivo `docker-compose.yml` ou suas variáveis de ambiente:
*   `ENABLE_PROFILING=1` (Padrão: 0 - Desativado)

### Onde ver os dados
Os arquivos de profile são gerados automaticamente dentro da pasta `./prof/` na raiz do projeto:
*   `cpu-1.prof`, `cpu-2.prof`: Perfil de uso da CPU (onde o código gasta mais tempo).
*   `mem-1.prof`, `mem-2.prof`: Perfil de alocação de memória.

### Ferramentas recomendadas
Você pode visualizar esses arquivos usando ferramentas como:
*   **SnakeViz**: `pip install snakeviz && snakeviz prof/cpu-1.prof`
*   **Tuna**: `pip install tuna && tuna prof/cpu-1.prof`

## �📊 Monitoramento e Healthchecks
Todos os serviços possuem *Healthchecks* configurados.
*   **API**: `http://localhost:8080/health`
*   **Nginx**: `http://localhost:80/health`
