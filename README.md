# DevSecCops Assignments

This workspace contains both assignments built from scratch:

1. **[Assignment 1: Linux Shell Scripting and Git](./assignment1-linux-git/README.md)** (`assignment1-linux-git/`)
   - `sysinfo.sh` — System metrics report + daily log file (`sysinfo_YYYY-MM-DD.log`) + hourly cron example.
   - `log_report.sh` — Access log analyzer (total requests, 404 count, top 3 IPs, usage guard).
   - `sample_access.log` — Sample log used to test `log_report.sh`.

2. **[Assignment 2: Dockerize a Small App with a Basic CI Check](./assignment2-docker-ci/README.md)** (`assignment2-docker-ci/`)
   - `app.py` & `requirements.txt` — Flask application (`/` and `/health`).
   - `Dockerfile` & `.dockerignore` — Non-root `python:3.12-slim` image.
   - `.github/workflows/build.yml` — GitHub Actions workflow building the image and testing `/health` on every push.
   - `README.md` — Build/run instructions, `curl` verification output, and bug fixes for the broken Dockerfile/command.
