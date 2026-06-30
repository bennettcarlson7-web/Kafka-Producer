# Kafka Producer & Consumer System

Hands-on labs for learning Apache Kafka.

## Prerequisites

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running

## Quick Start

```powershell
# 1. Start Kafka
docker compose up -d

# 2. Run Topic 3 lab (create & manage topics)
.\scripts\topic-3-lab.ps1

# 3. Stop Kafka when done
docker compose down
```

## Labs

| Topic | Folder / File | Description |
|-------|---------------|-------------|
| 3 | [docs/TOPIC-3-NOTES.md](docs/TOPIC-3-NOTES.md) | Create and manage Kafka topics |
