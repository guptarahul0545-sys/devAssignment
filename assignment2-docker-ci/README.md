# Assignment 2: Dockerize a Small App with a Basic CI Check

A containerized Python Flask application with a GitHub Actions workflow that builds the Docker image and verifies the `/health` endpoint on every push.

## Files

- `app.py` — Flask web app exposing `/` and `/health` on port `5000`.
- `requirements.txt` — Python dependencies (`flask`).
- `Dockerfile` — Multi-layer image using `python:3.12-slim` and a non-root user (`appuser`).
- `.dockerignore` — Excludes VCS metadata, caches, and docs from the Docker build context.
- `.github/workflows/build.yml` — GitHub Actions CI workflow that builds the image and checks `/health` on every push.

## Running Locally with Docker

Build the image:

```bash
docker build -t myapp .
```

Run the container:

```bash
docker run -d --name myapp -p 5000:5000 myapp
```

> **macOS note:** macOS AirPlay Receiver (`ControlCenter`) binds to port `5000` by default. If port `5000` is already in use locally, run with `-p 5001:5000` and query `localhost:5001`, or disable AirPlay Receiver in System Settings.

### Verify Endpoints

Check `/` and `/health`:

```bash
curl -i http://localhost:5000/
curl -i http://localhost:5000/health
```

Observed verification output (run via `-p 5001:5000` on macOS where port `5000` is used by `ControlCenter`, verifying the container's port `5000` Flask server):

```text
$ docker exec myapp-verify id
uid=1000(appuser) gid=1000(appuser) groups=1000(appuser),100(users)

$ curl -i -sS http://localhost:5001/
HTTP/1.1 200 OK
Server: Werkzeug/3.1.9 Python/3.12.16
Date: Fri, 27 Nov 2026 12:56:50 GMT
Content-Type: text/html; charset=utf-8
Content-Length: 18
Connection: close

Hello from DevOps!

$ curl -i -sS http://localhost:5001/health
HTTP/1.1 200 OK
Server: Werkzeug/3.1.9 Python/3.12.16
Date: Fri, 27 Nov 2026 12:56:50 GMT
Content-Type: application/json
Content-Length: 16
Connection: close

{"status":"ok"}
```

Stop and remove the container when finished:

```bash
docker rm -f myapp
```

## GitHub Actions CI (`.github/workflows/build.yml`)

Triggered on every `push`:
1. Checks out the repository.
2. Builds the Docker image (`docker build -t myapp:ci .`).
3. Runs the container on port `5000` and polls `http://localhost:5000/health` (bonus).
4. Cleans up the test container (`if: always()`).

## Task 4: Bug Analysis & Fixes

Teammate's original `Dockerfile` and run command:

```dockerfile
FORM python:3.12-slim
WORKDIR /app
COPY . .
RUN pip install -r requirement.txt
CMD ["python", "app.py"]
```

```bash
docker run -p 5000:8080 myapp
```

### Problems Found & Fixes

1. **Invalid Dockerfile instruction (`FORM` instead of `FROM`)**
   - **Problem:** `FORM python:3.12-slim` is a typo and fails Docker build parsing because the instruction must be `FROM`.
   - **Fix:** Replace `FORM python:3.12-slim` with `FROM python:3.12-slim`.

2. **Wrong requirements filename (`requirement.txt` instead of `requirements.txt`)**
   - **Problem:** `RUN pip install -r requirement.txt` is missing the trailing `s`, so `pip` fails because the file is named `requirements.txt`.
   - **Fix:** Change it to `RUN pip install --no-cache-dir -r requirements.txt` (and copy `requirements.txt` before `COPY . .` for better layer caching).

3. **Container port mismatch (`-p 5000:8080` instead of `-p 5000:5000`)**
   - **Problem:** `app.py` listens on `0.0.0.0:5000`, but `docker run -p 5000:8080 myapp` forwards host port `5000` to container port `8080`, where nothing is listening—making the app unreachable.
   - **Fix:** Map host port `5000` to container port `5000` with `docker run -p 5000:5000 myapp` (and declare `EXPOSE 5000` in the `Dockerfile`).

## Bonus Features Included

- `.dockerignore` file to keep unnecessary files out of the build context.
- Non-root container user (`appuser`, UID `1000`) configured via `adduser` and `USER appuser`.
- CI workflow step that runs the container and verifies `GET /health` with `curl`.
