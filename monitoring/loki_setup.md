# Centralized Logging with Loki and Promtail

## Architecture

NGINX Container -> Promtail -> Loki -> Grafana

## Configuration

- Loki version: 3.5.0
- Promtail version: 3.5.0
- Loki storage: Local filesystem
- Index schema: TSDB v13
- Log collection: Docker service discovery
- Persistent storage: Docker named volumes

## Start the Logging Stack

```bash
docker compose -f monitoring/docker-compose.yaml up -d
```

## Verify Loki

```bash
curl http://localhost:3100/ready
curl http://localhost:3100/loki/api/v1/labels
docker logs --tail 15 devops-promtail
```

## Configure Grafana

1. Open http://localhost:3000.
2. Navigate to Connections > Data sources.
3. Add a Loki data source.
4. Set the URL to http://loki:3100.
5. Select Save & test.
6. Open Explore and select Loki.

## LogQL Queries

View NGINX application logs:

```logql
{job="docker", service="nginx"}
```

Filter HTTP 404 responses:

```logql
{job="docker", service="nginx"} |= " 404 "
```

## Generate Test Logs

Replace the port with the current Nomad allocation port.

```bash
curl -I http://localhost:26024/
curl -I http://localhost:26024/missing-path
curl -I http://localhost:26024/test-error
```

Expected results: HTTP 200 for the root endpoint
and HTTP 404 for invalid paths.

## Validation Evidence

![NGINX Logs](../docs/screenshots/grafana-loki-explore.png)

![Filtered HTTP 404 Logs](../docs/screenshots/grafana-loki-404.png)

## Security and Limitations

Loki is bound to localhost and authentication is disabled
for this local assessment environment.

Promtail uses Docker socket access for container discovery.
Docker socket access is privileged and requires additional
security controls in production.

Promtail is a legacy log collector. Grafana Alloy is
recommended for new production deployments.

