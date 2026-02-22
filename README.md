# Hello World App for AWS App Runner (Source Code)

Minimal Python (Flask) app configured for **AWS App Runner** deployment from a **source code repository** (GitHub, Bitbucket, or AWS CodeCommit). No container registry required.

## What’s included

- **app.py** – Flask app with `/` (Hello World JSON) and `/health`
- **requirements.txt** – Pinned Flask and Gunicorn
- **apprunner.yaml** – App Runner build and run config (used when you deploy from source)
- **Dockerfile** – Optional; for local Docker runs or future ECR deployment

## Run locally

```bash
python -m venv .venv
.venv\Scripts\activate   # Windows
# source .venv/bin/activate  # Linux/macOS

pip install -r requirements.txt
python app.py
```

Open http://localhost:8080. Optional: `docker build -t hello-apprunner . && docker run -p 8080:8080 hello-apprunner`

---

## Deploy to AWS App Runner (source code repository)

Deploy using **Source code repository** (not container registry). App Runner will use **apprunner.yaml** in the repo for build and run.

### 1. Push code to a supported repo

Push this project to one of:

- **GitHub**
- **Bitbucket**
- **AWS CodeCommit**

Ensure **apprunner.yaml** is in the **root** of the branch you want to deploy (or in the [source directory](https://docs.aws.amazon.com/apprunner/latest/dg/service-source-code.html#service-source-code.source-directory) you will set in App Runner).

### 2. Create the App Runner service (Console)

1. In **AWS Console** go to **App Runner** → **Create service**.
2. **Source and deployment**:
   - **Source**: **Source code repository**.
   - Connect your provider (GitHub / Bitbucket / CodeCommit) if needed and **authorize**.
   - **Repository**: choose this repo.
   - **Branch**: e.g. `main`.
   - **Deployment trigger**: Automatic (or Manual), as you prefer.
   - **Configuration source**: **Use a configuration file (apprunner.yaml)** so App Runner reads build/run from the repo.
3. **Service settings**:
   - **Service name**: e.g. `hello-apprunner`.
   - **CPU and memory**: e.g. 1 vCPU, 2 GB (or minimum for testing).
4. Create the service.

App Runner will:

- Clone the repo, read **apprunner.yaml**, run `pip install -r requirements.txt`, then start:
  `gunicorn --bind 0.0.0.0:8080 --workers 1 --threads 2 app:app` on port **8080**.

### 3. Create the App Runner service (CLI)

Create the service from source so App Runner uses **apprunner.yaml** from the repo. For GitHub/Bitbucket, create a **connection** in App Runner first and use its ARN.

```bash
# Replace CONNECTION_ARN (e.g. from AWS Console → App Runner → Connections) and repo URL/branch.
aws apprunner create-service \
  --service-name hello-apprunner \
  --source-configuration '{
    "AuthenticationConfiguration": {
      "ConnectionArn": "CONNECTION_ARN"
    },
    "AutoDeploymentsEnabled": true,
    "CodeRepository": {
      "RepositoryUrl": "https://github.com/YOUR_ORG/hello-apprunner",
      "SourceCodeVersion": {
        "Type": "BRANCH",
        "Value": "main"
      },
      "CodeConfiguration": {
        "ConfigurationSource": "REPOSITORY"
      }
    }
  }' \
  --instance-configuration '{
    "Cpu": "1024",
    "Memory": "2048"
  }'
```

**ConfigurationSource: REPOSITORY** means App Runner reads build and run settings from **apprunner.yaml** in the repo (no build/start commands in the API).

### 4. After deployment

When the service status is **Running**, open the App Runner URL (e.g. `https://xxxxx.us-east-1.awsapprunner.com/`). You should see:

```json
{ "message": "Hello, World!", "status": "ok" }
```

`/health` is available for health checks.

---

## apprunner.yaml reference

| Section   | Role |
|----------|------|
| `version` | Config format version (1.0). |
| `runtime` | Managed runtime: `python3`. |
| `build.commands.build` | Install deps: `pip install -r requirements.txt`. |
| `run.command` | Start command: Gunicorn bound to port 8080. |
| `run.network.port` | Port the app listens on (8080). |

To lock the Python version, add under `run:`:

```yaml
run:
  runtime-version: "3.12"
  command: ...
```

See [Config file reference](https://docs.aws.amazon.com/apprunner/latest/dg/config-file-ref.html) and [Config file examples](https://docs.aws.amazon.com/apprunner/latest/dg/config-file-examples.html).

## Endpoints

| Path        | Description               |
|-------------|---------------------------|
| `GET /`     | Hello World JSON response |
| `GET /health` | Health check              |

## Security notes

- No credentials in code; use IAM and App Runner env/secrets for config.
- Dependencies are pinned in **requirements.txt**; run `pip-audit` periodically.
