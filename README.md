# Wisecow - DevOps Assessment

AccuKnox DevOps Trainee Assessment

Author: Prasanth Varsan

## Problem 1 - Wisecow Deployment

- Containerized the Wisecow application using Docker.
- Deployed on Kubernetes using Minikube with 2 replicas.
- Exposed the application using a NodePort service.
- Automated image build, testing and publishing using GitHub Actions.
- Configured NGINX Ingress with TLS.

## Run using Docker

```bash
docker build -t wisecow .
docker run -d -p 4499:4499 wisecow
```

Open http://localhost:4499

## Kubernetes Deployment

```bash
minikube start --driver=docker
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
minikube service wisecow-service --url
```

### Application Output

![Wisecow](wisecow.png)

## CI/CD Pipeline

The workflow runs automatically on every push to the main branch.

It builds and tests the Docker image, pushes it to GitHub Container Registry and deploys it to a temporary Minikube cluster for testing.

Docker image:

```bash
docker pull ghcr.io/rudes-20/wisecow:latest
```

![CI/CD Pipeline](pipeline.png)

## TLS Configuration

Enable Ingress:

```bash
minikube addons enable ingress
```

Generate a self-signed certificate:

```bash
mkdir -p ~/wisecow-tls
cd ~/wisecow-tls

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout tls.key -out tls.crt \
  -subj "/CN=wisecow.local" \
  -addext "subjectAltName=DNS:wisecow.local"

kubectl create secret tls wisecow-tls \
  --cert=tls.crt --key=tls.key
```

Return to the repository directory and run:

```bash
kubectl apply -f k8s/ingress.yaml

kubectl port-forward -n ingress-nginx \
  service/ingress-nginx-controller 8443:443
```

Test HTTPS from another terminal:

```bash
curl -v --max-time 20 \
  --cacert ~/wisecow-tls/tls.crt \
  --resolve wisecow.local:8443:127.0.0.1 \
  https://wisecow.local:8443
```

### TLS Verification

Successfully tested TLS 1.3, certificate verification and HTTP 200.

![TLS Verification](tls.png)

## Problem 2 - Bash Scripts

### System Health Monitoring

Monitors CPU, memory, root filesystem usage and process count.
Generates alerts when CPU, memory or disk usage reaches 80%.

```bash
./scripts/system-health.sh
```

Logs: `~/system-health.log`

### Application Health Checker

Checks application availability using HTTP status codes.

```bash
./scripts/app-health.sh https://github.com
./scripts/app-health.sh http://localhost:9999
```

Test results:

```
UP: https://github.com (HTTP 200)
DOWN: http://localhost:9999 (HTTP 000)
```

Logs: `~/app-health.log`

## Notes

- TLS uses a self-signed certificate.
- CI/CD deploys to a temporary Kubernetes cluster, not a persistent production environment.
- Both monitoring scripts can be scheduled using cron.
- No paid cloud services were used.

## Original Project

https://github.com/nyrahul/wisecow
