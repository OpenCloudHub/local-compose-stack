<a id="readme-top"></a>

<!-- PROJECT LOGO & TITLE -->

<div align="center">
  <a href="https://github.com/opencloudhub">
  <picture>
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/opencloudhub/.github/main/assets/brand/assets/logos/primary-logo-light.svg">
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/opencloudhub/.github/main/assets/brand/assets/logos/primary-logo-dark.svg">
    <!-- Fallback -->
    <img alt="OpenCloudHub Logo" src="https://raw.githubusercontent.com/opencloudhub/.github/main/assets/brand/assets/logos/primary-logo-dark.svg" style="max-width:700px; max-height:175px;">
  </picture>
  </a>

<h1 align="center">Local Compose Stack</h1>

<!-- SHORT DESCRIPTION -->

<p align="center">
    Lightweight Docker Compose stack for local MLflow, DVC, and pgvector development — no Kubernetes required.<br />
    <a href="https://github.com/opencloudhub/.github"><strong>Explore the organization »</strong></a>
  </p>

</div>

<!-- TABLE OF CONTENTS -->

<details>
  <summary>📑 Table of Contents</summary>
  <ol>
    <li><a href="#-about">About</a></li>
    <li><a href="#-features">Features</a></li>
    <li><a href="#-architecture">Architecture</a></li>
    <li><a href="#-getting-started">Getting Started</a></li>
    <li><a href="#-configuration">Configuration</a></li>
    <li><a href="#-project-structure">Project Structure</a></li>
    <li><a href="#-contributing">Contributing</a></li>
    <li><a href="#-license">License</a></li>
    <li><a href="#-contact">Contact</a></li>
  </ol>
</details>

<!-- ABOUT -->

## 🎯 About

> [!NOTE]
> This is **not production-ready infrastructure**. It's a development helper for rapid iteration.

A lightweight Docker Compose stack that mirrors the production Kubernetes MLOps infrastructure, enabling local testing of MLflow experiments, DVC pipelines, and pgvector embeddings without cluster overhead.

### 📚 Thesis Context

| Local (Docker Compose)        | Production (Kubernetes)      |
| ----------------------------- | ---------------------------- |
| `postgres-mlflow` container   | CNPG Cluster for MLflow      |
| `postgres-pgvector` container | CNPG Cluster for vector DB   |
| MinIO container               | S3-compatible object storage |
| MLflow container              | MLflow deployed via Helm     |

**Use this for:** Rapid prototyping, model tracking tests, embedding experiments.  
**Use the cluster for:** GitOps workflows, production validation, scaling tests.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- FEATURES -->

## ✨ Features

- **MLflow Experiment Tracking** — Log parameters, metrics, and artifacts locally
- **S3-Compatible Storage** — MinIO buckets for MLflow artifacts and DVC data
- **Vector Database** — pgvector-enabled PostgreSQL for embedding experiments
- **Pre-configured pgAdmin** — Database management UI with auto-registered servers
- **Zero Config Startup** — Buckets and extensions created automatically
- **Persistent Data** — All data survives container restarts

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- ARCHITECTURE -->

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Docker Compose Stack                      │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌─────────────┐    ┌─────────────┐    ┌─────────────────────┐  │
│  │   MLflow    │───▶│   MinIO     │    │      pgAdmin        │  │
│  │   :5000     │    │ :9000/:9001 │    │       :5050         │  │
│  └──────┬──────┘    └─────────────┘    └──────────┬──────────┘  │
│         │                                          │             │
│         │ Backend Store                   Manages  │             │
│         ▼                                          ▼             │
│  ┌─────────────┐                          ┌─────────────────┐   │
│  │  PostgreSQL │                          │    PostgreSQL   │   │
│  │   (MLflow)  │                          │   (pgvector)    │   │
│  │    :5432    │                          │     :5433       │   │
│  └─────────────┘                          └─────────────────┘   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
```

| Service               | Image                          | Port       | Purpose                    |
| --------------------- | ------------------------------ | ---------- | -------------------------- |
| **postgres-mlflow**   | `postgres:17`                  | 5432       | MLflow backend database    |
| **postgres-pgvector** | `pgvector/pgvector:pg17`       | 5433       | Vector embeddings database |
| **minio**             | `minio/minio:latest`           | 9000, 9001 | S3-compatible storage      |
| **mlflow**            | `ghcr.io/mlflow/mlflow:v3.6.0` | 5000       | Experiment tracking UI     |
| **pgadmin**           | `dpage/pgadmin4:latest`        | 5050       | Database admin UI          |

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- GETTING STARTED -->

## 🚀 Getting Started

### Prerequisites

- Docker & Docker Compose v2+

### Quick Start

```bash
# 1. Clone the repository
git clone https://github.com/OpenCloudHub/local-compose-stack.git
cd local-compose-stack

# 2. Start all services
docker compose up -d

# 3. Verify everything is running
docker compose ps
```

### First-Time pgAdmin Setup

pgAdmin requires correct directory permissions:

```bash
sudo mkdir -p ./data/pgadmin
sudo chown -R 5050:5050 ./data/pgadmin
docker compose restart pgadmin
```

### Stopping the Stack

```bash
# Stop services (data persists)
docker compose down

# Full reset: stop and wipe all data
docker compose down -v
sudo rm -rf ./data/*
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONFIGURATION -->

## ⚙️ Configuration

### Access URLs

| Service                   | URL                   | Credentials                       |
| ------------------------- | --------------------- | --------------------------------- |
| **MLflow UI**             | http://localhost:5000 | —                                 |
| **MinIO Console**         | http://localhost:9001 | `admin` / `admin123`              |
| **MinIO API**             | http://localhost:9000 | `admin` / `admin123`              |
| **pgAdmin**               | http://localhost:5050 | `admin@local.dev` / `admin`       |
| **PostgreSQL (MLflow)**   | localhost:5432        | `admin` / `admin` / db: `mlflow`  |
| **PostgreSQL (pgvector)** | localhost:5433        | `admin` / `admin` / db: `vectors` |

### MinIO Buckets

Created automatically on startup:
- `mlflow` — MLflow artifacts
- `dvcstore` — DVC data registry

### Usage Examples

<details>
<summary><strong>MLflow</strong></summary>

```python
import mlflow
import os

# Configure tracking
mlflow.set_tracking_uri("http://localhost:5000")
os.environ["MLFLOW_S3_ENDPOINT_URL"] = "http://localhost:9000"
os.environ["AWS_ACCESS_KEY_ID"] = "admin"
os.environ["AWS_SECRET_ACCESS_KEY"] = "admin123"

# Log an experiment
with mlflow.start_run():
    mlflow.log_param("learning_rate", 0.01)
    mlflow.log_metric("accuracy", 0.95)
```
</details>

<details>
<summary><strong>DVC</strong></summary>

```bash
# Configure DVC remote
dvc remote add -d local-minio s3://dvcstore
dvc remote modify local-minio endpointurl http://localhost:9000
dvc remote modify local-minio access_key_id admin
dvc remote modify local-minio secret_access_key admin123

# Push/pull data
dvc push
dvc pull
```
</details>

<details>
<summary><strong>pgvector</strong></summary>

```python
import psycopg2

conn = psycopg2.connect(
    host="localhost",
    port=5433,
    database="vectors",
    user="admin",
    password="admin"
)

# pgvector extension is pre-enabled
cur = conn.cursor()
cur.execute("CREATE TABLE embeddings (id serial PRIMARY KEY, embedding vector(384));")
conn.commit()
```
</details>

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- PROJECT STRUCTURE -->

## 📁 Project Structure

```
local-compose-stack/
├── docker-compose.yaml     # Service definitions
├── init-pgvector.sql       # PostgreSQL init script (enables pgvector)
├── pgadmin-servers.json    # Pre-configured pgAdmin server connections
├── pgpassfile              # PostgreSQL password file for pgAdmin
├── README.md
└── data/                   # Persistent data (gitignored)
    ├── postgres-mlflow/    # MLflow tracking database
    ├── postgres-pgvector/  # Vector embeddings database
    ├── minio/              # MinIO buckets (mlflow, dvcstore)
    └── pgadmin/            # pgAdmin configuration
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTRIBUTING -->

## 👥 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- LICENSE -->

## 📄 License

Distributed under the Apache 2.0 License. See [LICENSE](/LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTACT -->

## 📬 Contact

Organization Link: [https://github.com/OpenCloudHub](https://github.com/OpenCloudHub)

<p align="right">(<a href="#readme-top">back to top</a>)</p>

______________________________________________________________________

<div align="center">
  <h3>🌟 Follow the Journey</h3>
  <p><em>Building in public • Learning together • Sharing knowledge</em></p>

<div>
    <a href="https://opencloudhub.github.io/docs">
      <img src="https://img.shields.io/badge/Read%20the%20Docs-2596BE?style=for-the-badge&logo=read-the-docs&logoColor=white" alt="Documentation">
    </a>
    <a href="https://github.com/orgs/opencloudhub/discussions">
      <img src="https://img.shields.io/badge/Join%20Discussion-181717?style=for-the-badge&logo=github&logoColor=white" alt="Discussions">
    </a>
    <a href="https://github.com/orgs/opencloudhub/projects/4">
      <img src="https://img.shields.io/badge/View%20Roadmap-0052CC?style=for-the-badge&logo=jira&logoColor=white" alt="Roadmap">
    </a>
  </div>
</div>
