# Kubernetes Deployment on GitHub Tag

This repository contains Kubernetes manifests and GitHub Actions workflows to automatically deploy a test application whenever a new tag is pushed to the repository.

## Files Structure

- `k8s/deployment.yaml` - Kubernetes Deployment, Service, and ConfigMap manifests
- `.github/workflows/deploy-on-tag.yaml` - GitHub Actions workflow that triggers on tag pushes
- `k8s/kustomization.yaml` - Kustomize configuration for managing deployments

## Setup Instructions

### 1. Kubernetes Cluster Access

You need to configure Kubernetes cluster access for GitHub Actions:

1. Generate a base64-encoded kubeconfig:
   ```bash
   cat ~/.kube/config | base64 -w 0
   ```

2. Add it as a GitHub Secret:
   - Go to your repository → Settings → Secrets and variables → Actions
   - Add a new secret named `KUBECONFIG` with the base64-encoded value

### 2. Docker Registry Authentication

If using GitHub Container Registry (ghcr.io), ensure your workflow has permission to push images:
- Repository → Settings → Actions → General
- Under "Workflow permissions", enable "Read and write permissions"

### 3. Dockerfile

Make sure you have a `Dockerfile` in the root of your repository. If not, create one:

```dockerfile
FROM nginx:alpine
COPY . /usr/share/nginx/html
EXPOSE 80
```

### 4. Customize the Manifest

Edit `k8s/deployment.yaml` to match your application:
- Update image registry and name
- Adjust resource limits and requests
- Modify health check endpoints
- Update environment variables

### 5. Trigger Deployment

Create and push a tag to trigger the deployment:

```bash
git tag kavida-v18.2.0
git push origin kavida-v18.2.0
```

The workflow will:
1. Build a Docker image tagged with the version
2. Push it to the container registry
3. Update the Kubernetes manifest with the new tag
4. Deploy to your Kubernetes cluster

## Workflow Details

The GitHub Actions workflow (`deploy-on-tag.yaml`) triggers on:
- Tags matching pattern `kavida-v*.*.*` (e.g., kavida-v18.2.0, kavida-v19.1.5)

## Manual Deployment

You can also deploy manually using kubectl:

```bash
# Replace placeholders
sed -i "s|{{IMAGE_TAG}}|kavida-v18.2.0|g" k8s/deployment.yaml
sed -i "s|{{IMAGE_NAME}}|your-app-name|g" k8s/deployment.yaml
sed -i "s|{{IMAGE_REGISTRY}}|ghcr.io|g" k8s/deployment.yaml

# Apply
kubectl apply -f k8s/deployment.yaml
```

## Troubleshooting

### Push Error: "refusing to allow a Personal Access Token to create or update workflow without `workflow` scope"

If you encounter this error when trying to push, your Personal Access Token (PAT) doesn't have the required `workflow` scope.

**Solution: Update your Personal Access Token**

1. Go to GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
2. Either:
   - Edit your existing token and check the `workflow` scope, OR
   - Create a new token with the `workflow` scope enabled
3. Update your git credential helper or re-authenticate with the new token:
   ```bash
   git credential-manager-core erase
   # Then try pushing again - it will prompt for credentials
   ```

**Alternative Solution: Use GitHub CLI or GitHub Desktop**

- Use GitHub CLI (`gh`) which handles authentication automatically
- Use GitHub Desktop which has proper permissions
- Push through the GitHub web interface (create a branch and PR)

## Notes

- The deployment uses placeholders (`{{IMAGE_TAG}}`, `{{IMAGE_NAME}}`, `{{IMAGE_REGISTRY}}`) that are replaced during the CI/CD process
- Health checks are configured assuming your app has `/health` and `/ready` endpoints
- Adjust resource limits based on your application requirements
