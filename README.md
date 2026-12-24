# Caça Fantasma (`CaçadorDeFantasma`)

Aplicação web colaborativa desenvolvida por alunos da **Universidade Federal Rural do Rio de Janeiro (UFRRJ — Campus Seropédica)** para estimar e exibir em tempo real a localização dos ônibus circulares internos do campus, carinhosamente apelidados de **"Fantasminhas"**.

> **Aviso:** Este não é um site oficial da UFRRJ. É um projeto independente e colaborativo desenvolvido para facilitar o dia a dia de estudantes, professores e técnicos da Rural.

---

## O que é e como funciona

Como os ônibus internos do campus não possuem telemetria pública oficial, o **Caça Fantasma** utiliza localização colaborativa (crowdsourcing) de forma anônima:

1. **Compartilhamento voluntário:** Quem está dentro do Fantasminha clica em **"Ativar Localização - Estou no Fantasminha"**. O navegador gera um `deviceId` anônimo salvo em `localStorage` e lê o GPS via `navigator.geolocation.watchPosition`.
2. **Envio periódico:** A posição (`latitude`, `longitude`, `deviceId`) é enviada a cada **5 segundos** para `POST /api/update-location/`.
3. **Persistência temporária em memória:** O backend armazena as posições em um dicionário thread-safe (`threading.Lock` em `public/location_store.py`) e descarta automaticamente registros com mais de **3 minutos** sem atualização.
4. **Associação aos pontos do campus:** A cada consulta em `GET /api/fantasminha-locations/`, o serviço (`public/services.py`) calcula a distância de **Haversine** entre cada usuário ativo e os **29 pontos de ônibus cadastrados** no campus (`public/bus_stops_data.py`).
   - Usuários a até **300 metros** de um ponto são contabilizados naquele ponto.
   - Usuários fora desse raio são descartados com aviso exibido na interface.
   - Até os **3 pontos** com maior concentração de usuários são retornados e renderizados no mapa (atualizado a cada **5 segundos**).
5. **Funcionalidades extras:**
   - **Itinerário (`/itinerary/`):** Grade interativa de horários e rotas do ônibus circular com expansão das paradas.
   - **Projetos Futuros (`/projetos-futuros/`):** Proposta de rastreamento dedicado via hardware embarcado (ESP32 + GPS + LTE).

---

## Stack Tecnológica

| Camada | Tecnologias |
| :--- | :--- |
| **Backend** | Python 3.11+ (desenvolvido em 3.13), Django 5.2, `python-dotenv`, SQLite (local), Gunicorn (produção/container) |
| **Frontend** | Django Templates (HTML5), CSS3 responsivo, JavaScript Vanilla (Fetch API, Geolocation API, `localStorage`), Google Fonts (Montserrat) |
| **Mapas & Geolocalização** | Leaflet.js 1.9.4 + tiles OpenStreetMap + cálculo de distância via fórmula de Haversine |
| **Containerização** | Docker (`python:3.13-slim` + Gunicorn) |
| **Infraestrutura como Código (IaC)** | Terraform (`hashicorp/aws ~> 5.0`) e AWS CloudFormation (YAML) |

> **Nota sobre `requirements.txt`:** As bibliotecas `scikit-learn`, `numpy`, `scipy`, `joblib` e `threadpoolctl` permanecem no `requirements.txt` como legado de versões anteriores que utilizavam clusterização (K-Means). Na versão atual, a estimativa é feita diretamente por proximidade aos pontos cadastrados com Haversine.

---

## Estrutura do Projeto

```text
CacadorDeFantasma/
├── CaçadorDeFantasma/          # Configurações principais do projeto Django
│   ├── settings.py             # Settings (carrega SECRET_KEY via .env)
│   ├── urls.py                 # Roteamento raiz
│   ├── wsgi.py                 # Entrypoint WSGI (Gunicorn)
│   └── asgi.py                 # Entrypoint ASGI
├── public/                     # App principal
│   ├── bus_stops_data.py       # 29 pontos da UFRRJ + função haversine_distance()
│   ├── location_store.py       # Store em memória thread-safe (TTL de 3 min)
│   ├── services.py             # Lógica de associação (raio 300m, top 3 pontos)
│   ├── views.py                # Views HTML e endpoints JSON da API
│   ├── urls.py                 # Rotas do app public
│   ├── static/public/          # CSS e favicon
│   └── templates/public/       # Templates HTML (mapa, itinerário, sobre, contato, futuro)
├── infra/
│   ├── terraform/              # Templates Terraform (VPC, ALB, ECR, ECS Fargate, Secrets Manager)
│   └── cloudformation/         # Template AWS CloudFormation equivalente (YAML)
├── Dockerfile                  # Build da aplicação com Gunicorn
├── .dockerignore
├── .env.example                # Exemplo de variáveis de ambiente
├── manage.py
├── requirements.txt
└── README.md
```

---

## Rotas e Endpoints

| Método | Rota | Descrição |
| :--- | :--- | :--- |
| `GET` | `/` | Mapa interativo em tempo real dos Fantasminhas |
| `GET` | `/itinerary/` | Horários e rotas interativas do circular |
| `GET` | `/projetos-futuros/` | Proposta técnica de rastreamento dedicado com ESP32 |
| `GET` | `/about/` | Sobre o projeto |
| `GET` | `/contact/` | Canais de contato do desenvolvedor |
| `POST` | `/api/update-location/` | Recebe `{ "latitude", "longitude", "deviceId" }` do usuário |
| `GET` | `/api/fantasminha-locations/` | Retorna status, avisos e até 3 pontos ativos com contagem de usuários |

---

## Como rodar localmente

### Pré-requisitos

- **Python 3.11+** (recomendado 3.13)
- **Git**

### Passo a passo

1. **Clone o repositório:**
   ```bash
   git clone https://github.com/PedroPinMag/CacadorDeFantasma.git
   cd CacadorDeFantasma
   ```

2. **Crie e ative o ambiente virtual:**

   - **Windows (PowerShell):**
     ```powershell
     python -m venv .venv
     .\.venv\Scripts\Activate.ps1
     ```
   - **Linux / macOS:**
     ```bash
     python3 -m venv .venv
     source .venv/bin/activate
     ```

3. **Instale as dependências:**
   ```bash
   pip install --upgrade pip
   pip install -r requirements.txt
   ```

4. **Configure as variáveis de ambiente:**
   Copie o arquivo de exemplo e gere uma `SECRET_KEY` para o Django:

   - **Windows (PowerShell):**
     ```powershell
     Copy-Item .env.example .env
     python -c "from django.core.management.utils import get_random_secret_key; print('SECRET_KEY=' + get_random_secret_key())" | Set-Content .env
     ```
   - **Linux / macOS:**
     ```bash
     cp .env.example .env
     python3 -c "from django.core.management.utils import get_random_secret_key; print('SECRET_KEY=' + get_random_secret_key())" > .env
     ```

5. **Execute as migrações do Django:**
   ```bash
   python manage.py migrate
   ```

6. **Inicie o servidor de desenvolvimento:**
   ```bash
   python manage.py runserver
   ```

7. **Acesse no navegador:**
   `http://127.0.0.1:8000` (ou `http://localhost:8000`).

> **Importante sobre GPS no navegador:** A Geolocation API funciona normalmente em `http://localhost` e `http://127.0.0.1`. Para testes em dispositivos móveis na rede local ou em produção, navegadores exigem **HTTPS**.

---

## Como fazer o build

### 1. Verificação e build local (Python / WSGI)

Com o ambiente virtual ativado:

```bash
# Valida a configuração do projeto Django
python manage.py check

# Instala o Gunicorn (caso queira rodar localmente em modo WSGI)
pip install gunicorn

# Executa com 1 worker e 4 threads (mantém consistência do location_store em memória)
gunicorn CaçadorDeFantasma.wsgi:application --bind 0.0.0.0:8000 --workers 1 --threads 4
```

### 2. Build via Docker (recomendado para deploy)

O repositório inclui um [`Dockerfile`](Dockerfile) baseado em `python:3.13-slim` com suporte a UTF-8 configurado para o pacote `CaçadorDeFantasma` e servidor **Gunicorn**:

```bash
# Build da imagem
docker build -t cacador-de-fantasma:latest .

# Execução local do container usando o .env
docker run --rm -p 8000:8000 --env-file .env cacador-de-fantasma:latest
```

---

## Infraestrutura como Código (Terraform e CloudFormation)

O diretório `infra/` contém templates equivalentes em **Terraform** (`infra/terraform/`) e **AWS CloudFormation** (`infra/cloudformation/`) para provisionar a aplicação na **AWS**.

### Arquitetura provisionada

```mermaid
flowchart LR
    U["Passageiros (Browser / Geolocation API)"] -->|"POST /api/update-location/ (5s)"| ALB["Application Load Balancer (2 AZs)"]
    V["Usuários (Leaflet.js Map)"] -->|"GET /api/fantasminha-locations/"| ALB
    ALB -->|"HTTP :8000 (SG restrito)"| ECS["ECS Fargate (Django + Gunicorn)"]
    ECR["Amazon ECR (Docker + scan-on-push)"] --> ECS
    SM["AWS Secrets Manager (SECRET_KEY)"] --> ECS
    ECS --> CW["Amazon CloudWatch Logs (14 dias)"]
```

> **Detalhes dos recursos:** 1 task ECS (`0.25 vCPU / 512 MiB`), 2 subnets públicas em 2 AZs, Security Group do ECS restrito ao ALB e lifecycle policy de 5 imagens no ECR.

> **Considerações arquiteturais importantes:**
> - **Estado em memória (`desired_count = 1`):** Como `public/location_store.py` armazena localizações na memória do processo Python, os templates iniciam com `1` task ECS e o Gunicorn usa `--workers 1 --threads 4`. Para escalar horizontalmente (`desired_count > 1`), recomenda-se migrar o armazenamento de localizações para **Amazon ElastiCache (Redis)**.
> - **HTTPS em produção:** O listener padrão expõe HTTP (porta 80) para funcionar sem domínio prévio. Para habilitar a Geolocation API em navegadores em produção, associe um domínio próprio, um certificado **AWS ACM** e um listener HTTPS (porta 443) no ALB.
> - **Hardening Django:** Antes de ir para produção pública, ajuste `DEBUG = False`, `ALLOWED_HOSTS` e proteção CSRF/CORS em `CaçadorDeFantasma/settings.py`.

---

### Deploy com Terraform (`infra/terraform/`)

#### Pré-requisitos
- [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.6.0`
- [AWS CLI](https://aws.amazon.com/cli/) configurada (`aws configure`)
- Docker (para build e push da imagem no ECR)

#### Comandos

```bash
cd infra/terraform

# 1. Copie e ajuste as variáveis (opcional)
cp terraform.tfvars.example terraform.tfvars

# 2. Inicialize os providers e valide a sintaxe
terraform init
terraform validate

# 3. Revise o plano de criação
terraform plan -out=tfplan

# 4. Aplique a infraestrutura
terraform apply tfplan
```

Após o `apply`, faça o push da imagem Docker para o repositório ECR retornado no output `ecr_repository_url`:

```bash
# Substitua <REGION> e <ECR_REPO_URL> pelos valores do seu ambiente
aws ecr get-login-password --region <REGION> | docker login --username AWS --password-stdin <ECR_REPO_URL>
docker build -t cacador-de-fantasma:latest ../..
docker tag cacador-de-fantasma:latest <ECR_REPO_URL>:latest
docker push <ECR_REPO_URL>:latest

# Força o ECS a subir a task com a imagem recém-enviada
aws ecs update-service --cluster cacador-de-fantasma-prod-cluster --service cacador-de-fantasma-prod-service --force-new-deployment --region <REGION>
```

Para remover todos os recursos provisionados:

```bash
terraform destroy
```

---

### Deploy com AWS CloudFormation (`infra/cloudformation/`)

#### Pré-requisitos
- [AWS CLI](https://aws.amazon.com/cli/) v2 configurada (`aws configure`)
- Docker (para build e push da imagem no ECR)

#### Comandos

```bash
cd infra/cloudformation

# 1. Valide o template YAML
aws cloudformation validate-template \
  --template-body file://template.yaml

# 2. Crie ou atualize a stack (com arquivo de parâmetros ou defaults)
aws cloudformation deploy \
  --stack-name cacador-de-fantasma-prod \
  --template-file template.yaml \
  --capabilities CAPABILITY_NAMED_IAM \
  --parameter-overrides \
    ProjectName=cacador-de-fantasma \
    Environment=prod \
    ImageTag=latest \
    DesiredCount=1

# 3. Consulte os outputs (URL do ALB e URI do ECR)
aws cloudformation describe-stacks \
  --stack-name cacador-de-fantasma-prod \
  --query "Stacks[0].Outputs" \
  --output table
```

> Também é possível usar `parameters.example.json` como base com `aws cloudformation create-stack --parameters file://parameters.json --capabilities CAPABILITY_NAMED_IAM`.

Após o deploy da stack, faça o build e push da imagem Docker para a `ECRRepositoryUri` exibida nos outputs e force um novo deployment no ECS Service.

Para remover a stack:

```bash
aws cloudformation delete-stack --stack-name cacador-de-fantasma-prod
```

---

## Autor e Contato

Desenvolvido por **Pedro Pinheiro Magalhães** — Sistemas de Informação (ICE / UFRRJ).

- **GitHub:** [@pedropinmag](https://github.com/pedropinmag)
- **Email:** pedropinmag@ufrrj.br
