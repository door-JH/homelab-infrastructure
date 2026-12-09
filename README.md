# Homelab Infrastructure

> Ubuntu 기반 홈서버 인프라 구축 및 자체 호스팅 서비스 운영 프로젝트

## Overview

개인 홈서버 환경을 구축하고 다양한 서비스를 자체 호스팅하기 위한 인프라 프로젝트입니다.

Ubuntu Server를 기반으로 Docker Compose를 활용하여 애플리케이션을 컨테이너화하고, Cloudflare Tunnel 및 Tailscale VPN을 통해 외부 및 내부 접근 환경을 분리합니다.

서버의 네트워크, 스토리지, 서비스 배포 및 운영 환경을 통합적으로 관리하는 것을 목표로 합니다.

### Goals

- Ubuntu 기반 홈서버 환경 구축
- Docker Compose를 활용한 서비스 컨테이너화
- 외부 사용자와 내부 사용자의 접근 권한 분리
- VPN 기반 안전한 내부 네트워크 구성
- Reverse Proxy를 통한 서비스 접근 통합
- 서비스별 독립적인 배포 및 관리
- 지속적인 운영과 유지보수가 가능한 인프라 설계

---

## Infrastructure

### Hardware & Environment

| Item | Specification |
|---|---|
| Host | Intel N100 Mini PC |
| OS | Ubuntu Server |
| Memory | 16GB RAM |
| Container | Docker Engine |
| Orchestration | Docker Compose |
| Remote Access | Tailscale |
| External Access | Cloudflare Tunnel |
| Reverse Proxy | Nginx |

### Architecture

```text
                    Internet
                       |
                Cloudflare Tunnel
                       |
                       v
                Nginx Reverse Proxy
                       |
          +------------+------------+
          |            |            |
          v            v            v
       Homepage    Personal AI   Photo Service
          |            |            |
          +------------+------------+
                       |
                  Docker Network


    External User       Me / Authorized User
          |                      |
          v                      v
    Cloudflare Tunnel       Tailscale VPN
                                 |
                                 v
                          Ubuntu Host
                                 |
                    +------------+------------+
                    |                         |
                  Docker                    Home LAN
                    |                         |
              +-----+------+             +----+----+
              |            |             |         |
           Jellyfin     Nginx          SMB / NAS  Devices
```

> The architecture diagram represents the intended access structure. Actual service connectivity and deployment configurations are maintained separately.

### Access Control

| Access Type | Connection | Available Services |
|---|---|---|
| External User | Cloudflare Tunnel | Public-facing services |
| Me / Authorized User | Tailscale VPN | Authorized internal services |
| Home Devices | Home LAN | Internal services and NAS |

Access permissions are managed independently from application deployment.

---

## Services

### Network & Infrastructure

| Service | Description | Deployment |
|---|---|---|
| Cloudflare Tunnel | Secure external access without directly exposing the home server | Docker |
| Tailscale | Private VPN connectivity | Ubuntu Host |
| Nginx Reverse Proxy | Centralized routing for web services | Docker |
| Samba | Local network file sharing | Ubuntu Host |
| UFW | Host firewall and access control | Ubuntu Host |

### Applications

| Service | Description | Status |
|---|---|---|
| Homepage | Self-hosted service dashboard | Planned |
| Jellyfin | Personal media streaming server | Planned |
| Personal AI | Private AI and document search environment | Planned |
| Photo Service | Self-hosted photo management | Planned |
| Management Page | Docker and infrastructure management | Planned |

### Supporting Components

Additional components may be deployed depending on application requirements.

- PostgreSQL
- Redis
- Ollama
- Open WebUI
- Portainer
- Monitoring tools

---

## Directory Structure

```text
homelab-infrastructure/
│
├── docker/
│   ├── 01.network/
│   │   ├── nginx/
│   │   └── cloudflared/
│   │
│   ├── 02.web/
│   │   ├── homepage/
│   │   └── admin/
│   │
│   ├── 03.media/
│   │   ├── jellyfin/
│   │   └── photo/
│   │
│   ├── 04.ai/
│   │   ├── open-webui/
│   │   └── ollama/
│   │
│   └── 05.monitoring/
│
├── ansible/
│   ├── inventory/
│   ├── playbooks/
│   └── roles/
│
├── nginx/
├── samba/
├── scripts/
│
└── README.md
```

### Data Management

Application configuration and persistent data are separated.

| Path | Purpose |
|---|---|
| `/home/ubuntu/docker/` | Docker Compose files and application configurations |
| `/mnt/data/media/` | Media files |
| `/mnt/data/photos/` | Photo storage |
| `/mnt/data/documents/` | Documents |
| `/mnt/data/ai/` | AI-related data |
| `/mnt/data/backup/` | Backup files |

Persistent data is stored outside individual containers using Docker Bind Mounts or Docker Volumes.

---

## Deployment

### Prerequisites

- Ubuntu Server
- Docker Engine
- Docker Compose Plugin
- Git
- Tailscale (for private network access)

### Clone Repository

```bash
git clone https://github.com/door-JH/homelab-infrastructure.git

cd homelab-infrastructure
```

### Start a Service

Each service is managed independently through Docker Compose.

```bash
cd docker/01.network/nginx

docker compose up -d
```

### Stop a Service

```bash
docker compose down
```

### Check Container Status

```bash
docker ps -a
```

### View Logs

```bash
docker compose logs -f
```

---

## Container Management

Long-running services use Docker restart policies.

```yaml
services:
  app:
    image: example:latest
    container_name: app
    restart: unless-stopped
```

Docker is configured to start automatically when Ubuntu boots.

```bash
sudo systemctl enable docker
```

With the appropriate restart policies, existing containers automatically restart after a server reboot without manually executing every Compose file.

---

## Security

Security is managed through network segmentation and access control.

- External services are accessed through Cloudflare Tunnel.
- Private services are accessed through Tailscale VPN.
- SSH access is restricted to authorized users.
- UFW manages host-level firewall rules.
- Unnecessary container ports are not exposed externally.
- Sensitive information such as API tokens and passwords is managed through environment variables.
- Persistent data and application configurations are maintained separately.

---

## Backup & Recovery

The backup strategy focuses on protecting application configurations and persistent data.

- Docker Compose configuration backup
- Application configuration backup
- Database backup
- Media and photo data backup
- Environment variable backup through a secure storage mechanism

Recovery procedures will be documented for each service.

---

## Roadmap

- [ ] Ubuntu Server initial configuration
- [ ] Docker Engine and Compose installation
- [ ] Tailscale VPN configuration
- [ ] Samba / NAS configuration
- [ ] Cloudflare Tunnel deployment
- [ ] Nginx Reverse Proxy deployment
- [ ] Homepage deployment
- [ ] Jellyfin deployment
- [ ] Personal AI environment
- [ ] Photo management service
- [ ] Docker management interface
- [ ] Monitoring and resource management
- [ ] Ansible-based server configuration automation
- [ ] Backup and recovery automation

---

## License

This project is primarily intended for personal infrastructure management and learning purposes.

Application images, software, and third-party components are subject to their respective licenses.