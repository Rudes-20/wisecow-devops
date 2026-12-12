# Wisecow - DevOps Assessment

AccuKnox DevOps Trainee Assessment

## Tech Stack

Docker | Kubernetes | Minikube | GitHub Actions | GHCR | NGINX | Bash

## Problem 1 - Wisecow Deployment

### Docker

Build and run the application:

```bash
docker build -t wisecow .
docker run -d -p 4499:4499 wisecow
```

Access: http://localhost:4499

### Kubernetes

Deployed using Minikube with 2 replicas and a NodePort service.

```bash
minikube start --driver=docker
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
minikube service wisecow-service --url
```

### Application Output

![Wisecow Application](./wisecow.png)

### CI/CD Pipeline

GitHub Actions automatically builds, tests and pushes the Docker image to GHCR, deploys it to a temporary Kubernetes cluster and verifies HTTPS.

```bash
docker pull ghcr.io/rudes-20/wisecow:latest
```

![CI/CD Pipeline](./pipeline.png)

### TLS Verification

Configured NGINX Ingress with a self-signed TLS certificate for `wisecow.local`.

- TLS 1.3 connection
- Certificate verification successful
- HTTP/2 200 response

![TLS Verification](./tls.png)

## Problem 2 - Bash Scripts

### System Health Monitoring

Monitors CPU, memory, disk usage and running process count.
Generates alerts when CPU, memory or disk usage reaches 80%.

```bash
./scripts/system-health.sh
```

Log file: `~/system-health.log`

### Application Health Checker

Checks whether an application is UP or DOWN using HTTP status codes.

```bash
./scripts/app-health.sh https://github.com
./scripts/app-health.sh http://localhost:9999
```

Output:

```
UP: https://github.com (HTTP 200)
DOWN: http://localhost:9999 (HTTP 000)
```

Log file: `~/app-health.log`

## Repository Structure

```
.
├── .github/workflows/ci-cd.yaml
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── scripts/
│   ├── system-health.sh
│   └── app-health.sh
├── Dockerfile
├── wisecow.sh
└── README.md
```

## Notes

- Automated deployment uses a temporary Kubernetes cluster.
- TLS uses a self-signed certificate.
- No paid cloud services were used.

Original project: [nyrahul/wisecow](https://github.com/nyrahul/wisecow)

**Author:** Prasanth Varsan
