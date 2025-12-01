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

<h1 align="center">Local Dummy MLOps Development Setup</h1>

<!-- SHORT DESCRIPTION -->

<p align="center">
    Quick and dirty Docker Compose setup for local MLflow, DVC, and pgvector testing — no Kubernetes required.<br />
    <a href="https://github.com/opencloudhub/.github"><strong>Explore the organization »</strong></a>
  </p>

</div>

<!-- TABLE OF CONTENTS -->

<details>
  <summary>📑 Table of Contents</summary>
  <ol>
    <li><a href="#overview">Overview</a></li>
    <li><a href="#components">Components</a></li>
    <li><a href="#getting-started">Getting Started</a></li>
    <li><a href="#configuration">Configuration</a></li>
    <li><a href="#usage">Usage</a></li>
    <li><a href="#license">License</a></li>
    <li><a href="#contact">Contact</a></li>
  </ol>
</details>

<!-- OVERVIEW -->
<h2 id="overview">📖 Overview</h2>

> [!NOTE]
> This is **not production-ready infrastructure**. It's a lightweight development helper for quick iteration without spinning up Minikube or the full Kubernetes cluster.

This project started as a quick workaround to validate MLflow + DVC + pgvector integration before deploying to the actual Kubernetes cluster. Instead of waiting for Minikube to spin up or dealing with cluster complexity during early development, this Docker Compose stack lets you:

- **Test MLflow experiments** and artifact storage locally
- **Push/pull DVC data** to a local S3-compatible MinIO bucket
- **Experiment with pgvector** embeddings without a full CNPG setup
- **Iterate quickly** on model code before committing to the cluster

### Context in the Project

The main thesis work runs on a **Kubernetes cluster with CNPG, ArgoCD, and proper MLOps infrastructure**. This local setup mirrors the key components:

| Local (Docker Compose)        | Production (Kubernetes)      |
| ----------------------------- | ---------------------------- |
| `postgres-mlflow` container   | CNPG Cluster for MLflow      |
| `postgres-pgvector` container | CNPG Cluster for vector DB   |
| MinIO container               | S3-compatible object storage |
| MLflow container              | MLflow deployed via Helm     |

**Use this when:** You want to quickly test model tracking, artifact storage, or vector embeddings without the overhead of a full cluster.

**Use the cluster when:** You need the real deal — GitOps, proper persistence, scaling, and production-like environment.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- COMPONENTS -->
<h2 id="components">🧩 Components</h2>

| Service               | Image                          | Port       | Purpose                    |
| --------------------- | ------------------------------ | ---------- | -------------------------- |
| **postgres-mlflow**   | `postgres:17`                  | 5432       | MLflow backend database    |
| **postgres-pgvector** | `pgvector/pgvector:pg17`       | 5433       | Vector embeddings database |
| **minio**             | `minio/minio:latest`           | 9000, 9001 | S3-compatible storage      |
| **mlflow**            | `ghcr.io/mlflow/mlflow:v3.6.0` | 5000       | Experiment tracking UI     |
| **pgadmin**           | `dpage/pgadmin4:latest`        | 5050       | Database admin UI          |

### Data Persistence

All data persists in `./data/`:
```
data/
├── postgres-mlflow/    # MLflow tracking database
├── postgres-pgvector/  # Vector embeddings database  
├── minio/              # MinIO buckets (mlflow, dvcstore)
└── pgadmin/            # pgAdmin configuration
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- GETTING STARTED -->
<h2 id="getting-started">🚀 Getting Started</h2>

### Prerequisites

- Docker & Docker Compose

### Start the Stack

```bash
# Start all services
docker compose up -d

# Check everything is running
docker compose ps

# View logs
docker compose logs -f
```

### First-Time pgAdmin Setup

pgAdmin needs correct permissions on first run:

```bash
sudo mkdir -p ./data/pgadmin
sudo chown -R 5050:5050 ./data/pgadmin
docker compose restart pgadmin
```

### Stop the Stack

```bash
# Stop (data persists)
docker compose down

# Nuclear option: stop and wipe all data
docker compose down -v
rm -rf ./data/*
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONFIGURATION -->
<h2 id="configuration">⚙️ Configuration</h2>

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

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- USAGE -->
<h2 id="usage">🔧 Usage</h2>

### MLflow

```python
import mlflow
import os

# Set tracking URI
mlflow.set_tracking_uri("http://localhost:5000")

# S3 credentials for artifacts
os.environ["MLFLOW_S3_ENDPOINT_URL"] = "http://localhost:9000"
os.environ["AWS_ACCESS_KEY_ID"] = "admin"
os.environ["AWS_SECRET_ACCESS_KEY"] = "admin123"

# Now log experiments as usual
with mlflow.start_run():
    mlflow.log_param("learning_rate", 0.01)
    mlflow.log_metric("accuracy", 0.95)
```

### DVC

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

### pgvector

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
cur.execute("CREATE TABLE IF NOT EXISTS embeddings (id serial PRIMARY KEY, embedding vector(384));")
conn.commit()
```

### Upgrade a Service

```bash
# Example: upgrade MLflow
# 1. Edit docker-compose.yaml with new version
# 2. Pull and restart
docker compose pull mlflow
docker compose up -d mlflow
```

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- LICENSE -->

<h2 id="license">📄 License</h2>

Distributed under the Apache 2.0 License. See [LICENSE](/LICENSE) for more information.

<p align="right">(<a href="#readme-top">back to top</a>)</p>

<!-- CONTACT -->

<h2 id="contact">📬 Contact</h2>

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
