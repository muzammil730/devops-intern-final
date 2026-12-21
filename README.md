# DevOps Final Assessment

[![DevOps CI/CD](https://github.com/muzammil730/devops-intern-final/actions/workflows/ci.yml/badge.svg)](https://github.com/muzammil730/devops-intern-final/actions/workflows/ci.yml)

## Overview

This project demonstrates Linux automation, Git workflows,
Docker containerization, CI/CD, application orchestration,
service discovery, monitoring and centralized logging.

## Technology Stack

- Linux (Ubuntu on WSL2)
- Bash
- Git and GitHub
- Docker and Docker Compose
- NGINX
- GitHub Actions
- GitHub Container Registry (GHCR)
- HashiCorp Nomad
- HashiCorp Consul
- Prometheus
- Grafana
- Loki
- Promtail

## Architecture

GitHub Actions performs linting, image building, testing
and publishing to GHCR.

Nomad deploys the containerized NGINX application.
Consul provides service registration and health checks.
Prometheus collects Nomad metrics, while Grafana
visualizes them. Promtail collects NGINX container logs
and forwards them to Loki for centralized querying.

## Repository Structure

```text
.
â”œâ”€â”€ .github/workflows/ci.yml
â”œâ”€â”€ app/
â”‚   â”œâ”€â”€ Dockerfile
â”‚   â”œâ”€â”€ index.html
â”‚   â””â”€â”€ nginx.conf
â”œâ”€â”€ scripts/
â”‚   â”œâ”€â”€ healthcheck.sh
â”‚   â””â”€â”€ sysinfo.sh
â”œâ”€â”€ nomad/
â”‚   â””â”€â”€ nginx-app.nomad.hcl
â”œâ”€â”€ monitoring/
â”‚   â”œâ”€â”€ docker-compose.yaml
â”‚   â”œâ”€â”€ prometheus.yml
â”‚   â”œâ”€â”€ grafana-dashboard.json
â”‚   â”œâ”€â”€ loki-config.yaml
â”‚   â””â”€â”€ promtail-config.yaml
â”œâ”€â”€ docs/screenshots/
â”œâ”€â”€ monitoring/loki_setup.md
â””â”€â”€ README.md
```

## Prerequisites

Install Git, Docker, Docker Compose, Nomad, Consul
and Bash in a Linux or WSL2 environment.

## 1. Linux Automation

Display system information:

```bash
bash scripts/sysinfo.sh
```

Check application health:

```bash
bash scripts/healthcheck.sh http://localhost:8080/healthz
```

The healthcheck script returns exit code 0 for HTTP 200
and exit code 1 for failed health checks.

## 2. Docker

Build and run the application:

```bash
docker build -t devops-app:local ./app
docker run -d --name devops-app -p 8080:8080 devops-app:local
curl http://localhost:8080/healthz
```

The container runs as a non-root user on port 8080
and includes a Docker health check.

![NGINX Application](docs/screenshots/nginx-app.png)

![Docker Validation](docs/screenshots/docker-validation.png)

## 3. CI/CD Pipeline

The GitHub Actions pipeline contains four stages:

1. Lint: ShellCheck and Hadolint.
2. Build: Docker image creation and image size validation.
3. Test: HTTP health check and non-root user verification.
4. Publish: Push commit-SHA and latest tags to GHCR.

Container image:

```text
ghcr.io/muzammil730/devops-intern-final:latest
```

## 4. Nomad and Consul

Start Consul and Nomad agents in separate terminals
for local development.

Nomad must have Docker driver access, Consul connectivity
and Prometheus telemetry enabled.

Validate and deploy the job:

```bash
nomad job validate -var="image_tag=latest" nomad/nginx-app.nomad.hcl
nomad job run -var="image_tag=latest" nomad/nginx-app.nomad.hcl
nomad job status nginx-app
```

The job includes:

- Consul service registration
- HTTP health checks
- CPU and memory resource limits
- Restart and reschedule policies
- Rolling update configuration
- Automatic rollback configuration

Use the dynamically allocated HTTP port shown by Nomad
to access the application.

## 5. Monitoring

Start the monitoring stack:

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

Local interfaces:

- Prometheus: http://localhost:9090
- Grafana: http://localhost:3000
- Loki: http://localhost:3100

Configure the Prometheus data source in Grafana using:

```text
http://prometheus:9090
```

Import monitoring/grafana-dashboard.json and select
the configured Prometheus data source.

The dashboard displays running Nomad allocations,
NGINX CPU usage and mapped file memory.

![Monitoring Dashboard](docs/screenshots/grafana-monitoring-dashboard.png)

## 6. Centralized Logging

Promtail discovers the NGINX Docker container and
forwards its logs to Loki.

Grafana Explore supports querying application logs
and filtering HTTP 404 responses.

See [Loki Setup](monitoring/loki_setup.md) for configuration
and validation instructions.

![Application Logs](docs/screenshots/grafana-loki-explore.png)

![HTTP 404 Logs](docs/screenshots/grafana-loki-404.png)

## Validation Results

- Nomad job validation: Successful
- Docker Compose configuration validation: Successful
- Application health endpoint: HTTP 200
- Invalid path: HTTP 404
- Negative healthcheck test: Exit code 1
- Prometheus metrics: Visualized in Grafana
- Loki log ingestion: Verified
- HTTP 404 log filtering: Verified

## Environment Limitations

This implementation is intended for local assessment
and development purposes. Production deployment would
require additional authentication, TLS, access controls,
high availability and secret management.

## Author

Muzammil Ansari


**Submission Date:** 22 December 2026

## Troubleshooting

### 1. Git Dubious Ownership
Git reported a dubious ownership error when accessing
the Windows repository from WSL2.

Resolution: Added the repository to Git's safe directory
configuration.

### 2. Git Author Identity
Git commits failed because the author name and email
were not configured in WSL2.

Resolution: Configured the Git username and email
using global Git settings.

### 3. GitHub Authentication
Git push from WSL2 prompted for GitHub credentials.

Resolution: Used Windows PowerShell with the existing
GitHub authentication to successfully push the changes.
