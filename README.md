# Wisecow – Containerization and Kubernetes Deployment

A containerized deployment of the Wisecow application using Docker and Kubernetes, with an automated CI/CD workflow powered by GitHub Actions.

## Project Overview

This project demonstrates how to containerize an existing application, deploy it to Kubernetes, expose it through a Kubernetes Service, and automate image building and deployment using GitHub Actions.

It also implements HTTPS using TLS termination through a Kubernetes Ingress.

## Architecture

The deployment follows this workflow:

1. Application source code is packaged into a Docker image.
2. GitHub Actions builds the image whenever changes are pushed to `main`.
3. The image is pushed to Docker Hub.
4. The deployment workflow creates a Kubernetes environment and deploys the application.
5. Kubernetes exposes the application through a ClusterIP Service.
6. An Ingress resource defines HTTPS routing for `wisecow.local`.

## Technology Stack

- **Application:** Bash
- **Containerization:** Docker
- **Container Registry:** Docker Hub
- **Orchestration:** Kubernetes
- **Ingress:** Traefik
- **TLS:** Kubernetes TLS Secret and self-signed certificate
- **CI/CD:** GitHub Actions
- **Local Kubernetes Environment:** Minikube

## Repository Structure

```text
wisecow/
├── .github/
│   └── workflows/
│       └── ci-cd.yml
├── k8s/
│   ├── deployment.yaml
│   ├── service.yaml
│   └── ingress.yaml
├── scripts/
│   ├── system-monitor/
│   │   ├── system_health.sh
│   │   └── README.md
│   └── app-health-checker/
│       ├── app_health_checker.py
│       └── README.md
├── Dockerfile
├── wisecow.sh
├── README.md
└── LICENSE
```

## Running with Docker

### Build the image

```bash
docker build -t wisecow:local .
```

### Run the container

```bash
docker run -d \
  --name wisecow \
  -p 4499:4499 \
  wisecow:local
```

### Access the application

Open:

```text
http://localhost:4499
```

### Stop and remove the container

```bash
docker stop wisecow
docker rm wisecow
```

## Kubernetes Deployment

The Kubernetes manifests are located in the `k8s/` directory.

### Components

- **Deployment:** Runs two Wisecow replicas and defines container health probes and resource settings.
- **Service:** Exposes the application internally on port `4499`.
- **Ingress:** Defines host-based routing and HTTPS configuration for `wisecow.local`.

### Deploy the application

Ensure that your Kubernetes cluster is running and that the required Ingress controller is installed.

Create the TLS secret using your certificate and private key:

```bash
kubectl create secret tls wisecow-tls-secret \
  --cert=wisecow.crt \
  --key=wisecow.key
```

Apply the Kubernetes manifests:

```bash
kubectl apply -f k8s/
```

Check deployment status:

```bash
kubectl get pods
kubectl get services
kubectl get ingress
```

Check rollout progress:

```bash
kubectl rollout status deployment/wisecow-deployment
```

## TLS Configuration

HTTPS is configured through the Kubernetes Ingress resource.

The Ingress references a Kubernetes TLS Secret named `wisecow-tls-secret`, which contains the certificate and private key.

The configured hostname is:

```text
wisecow.local
```

The certificate used for local testing is self-signed. For production deployments, use a certificate issued by a trusted Certificate Authority.

**Security note:** Do not commit private keys, credentials, or other secrets to the repository.

## CI/CD Pipeline

The GitHub Actions workflow is located at:

```text
.github/workflows/ci-cd.yml
```

The pipeline performs the following steps:

1. Checks out the repository.
2. Builds the Docker image.
3. Authenticates with Docker Hub using GitHub repository secrets.
4. Pushes the image using the commit SHA and `latest` tags.
5. Creates an ephemeral Kubernetes cluster using Kind.
6. Creates a TLS Secret for the test deployment.
7. Deploys the Kubernetes manifests.
8. Waits for the deployment rollout.
9. Runs a smoke test against the application through the Kubernetes Service.

### Required GitHub Secrets

Configure these repository secrets under **Settings → Secrets and variables → Actions**:

| Secret | Description |
|---|---|
| `DOCKERHUB_USERNAME` | Docker Hub username |
| `DOCKERHUB_TOKEN` | Docker Hub access token with read and write permissions |

The workflow uses these secrets to authenticate without exposing registry credentials in the repository.

**Deployment scope:** The current workflow validates deployment in a temporary Kind cluster on the GitHub Actions runner. It does not deploy to a persistent production Kubernetes cluster.

## Security and Reliability Considerations

- Runs the application as a non-root user inside the container.
- Uses `tini` for process management and clean shutdown.
- Configures Kubernetes readiness and liveness probes.
- Defines CPU and memory resource requests and limits.
- Uses GitHub repository secrets for registry authentication.
- Keeps private keys and certificate files out of Git.
- Supports HTTPS routing through Kubernetes Ingress.

## Testing and Validation

The project has been validated through:

- Docker image build and container execution.
- Local application access on port `4499`.
- Kubernetes manifest validation using client-side dry runs.
- GitHub Actions workflow validation.
- Successful CI/CD workflow execution, including image publishing and the Kind deployment smoke test.
- Local Kubernetes and TLS testing.

## Operational Utilities

This repository also includes two lightweight utilities developed
to demonstrate Bash and Python scripting for operational monitoring.

### 1. Linux System Health Monitor

Location: `scripts/system-monitor/`

A Bash utility that monitors:

- CPU utilization.
- Memory utilization.
- Root filesystem usage.
- Total process count.
- Top CPU-consuming processes.

It supports configurable thresholds through environment variables
and reports warnings when configured limits are reached.

Run:

\```bash
cd scripts/system-monitor
./system_health.sh
\```

See [System Monitor Documentation](scripts/system-monitor/README.md).

### 2. Python Application Health Checker

Location: `scripts/app-health-checker/`

A Python utility that checks application availability through HTTP GET
requests and reports whether an application is UP or DOWN.

Features include:

- HTTP response status evaluation.
- Connection and HTTP error handling.
- Request timeout handling.
- Command-line URL input.
- No external Python dependencies.

Run:

\```bash
cd scripts/app-health-checker
python3 app_health_checker.py http://localhost:4499
\```

See [Application Health Checker Documentation](scripts/app-health-checker/README.md).

## Cleanup

Remove the deployed Kubernetes resources:

```bash
kubectl delete -f k8s/
```

Remove the TLS Secret:

```bash
kubectl delete secret wisecow-tls-secret
```

## Assessment Objectives

This project addresses the containerization and Kubernetes deployment requirements by demonstrating:

- Docker image creation.
- Kubernetes Deployment and Service configuration.
- Automated image building and publishing.
- Kubernetes deployment automation.
- TLS configuration through Ingress.

## Acknowledgements

The original Wisecow application is based on the upstream project by [nyrahul/wisecow](https://github.com/nyrahul/wisecow). This repository extends the application with containerization, Kubernetes deployment resources, and CI/CD automation.

See the [LICENSE](LICENSE) file for licensing information.