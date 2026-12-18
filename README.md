# Homelab Infrastructure

> Ubuntu 기반의 개인 홈서버 인프라 및 자체 호스팅 서비스 구성 저장소

## 개요

Docker Compose로 네트워크, 웹, 미디어 및 모니터링 서비스를 분리하고, 
Ubuntu 호스트의 Samba와 Tailscale로 내부 네트워크 및 파일 접근을 구성합니다.

## 호스트 환경

| 항목 | 구성 |
|---|---|
| Host | Intel N100 Mini PC |
| OS | Ubuntu Server |
| Runtime | Docker Engine, Docker Compose |
| External Access | Cloudflare Tunnel |
| Internal Access | Tailscale |
| Reverse Proxy | Nginx |
| File Sharing | Samba |

## 접근 구조

```text
Internet
   |
   +--> Cloudflare Tunnel --> cloudflared --> nginx-proxy
                                                   |
                                                   +--> test-homepage

Tailscale / Home LAN
   |
   +--> Ubuntu Host
             +--> Jellyfin
             +--> File Browser
             +--> Portainer
             +--> Samba
```

Nginx와 클라이언트 서비스는 `proxy` 외부 Docker 네트워크를 공유합니다.

## 저장소 구성

```text
homelab-infrastructure/
├── 1_network/
│   ├── nginx/
│   │   ├── docker-compose.yml
│   │   └── conf.d/homepage.conf
│   └── cloudflare/
│       ├── docker-compose.yml
│       └── .env.example
├── 2_web/
│   └── test-web/docker-compose.yml
├── 3_media/
│   ├── jellyfin/
│   │   ├── docker-compose.yml
│   │   ├── start.sh
│   │   ├── download-nanum-fonts.sh
│   │   └── .env.example
│   └── filebrowser/
│       ├── docker-compose.yml
│       ├── start.sh
│       └── .env.example
├── 4_monitoring/
│   └── portainer/
│       ├── docker-compose.yml
│       ├── start.sh
│       └── .env.example
├── 5_config/
│   ├── smb.conf
│   └── install-tailscale.sh
├── mermaid-diagram.png
└── README.md
```

`.env`와 실행 중 생성되는 데이터는 `.gitignore`에 등록되어 Git 저장소에 포함되지 않습니다.

## 서비스 구성

| 영역 | 서비스 | 실행 위치 | 기본 접근 |
|---|---|---|---|
| Network | Nginx Reverse Proxy | `1_network/nginx` | 80 |
| Network | Cloudflare Tunnel | `1_network/cloudflare` | 외부 공개용 |
| Web | test-homepage | `2_web/test-web` | Nginx 프록시 |
| Media | Jellyfin | `3_media/jellyfin` | `${HTTP_PORT}` |
| Media | File Browser | `3_media/filebrowser` | `${HTTP_PORT}` |
| Monitoring | Portainer | `4_monitoring/portainer` | `${HTTPS_PORT}` |
| Host | Samba | `5_config/smb.conf` | SMB/LAN |
| Host | Tailscale | `5_config/install-tailscale.sh` | VPN |

## 사전 준비

- Ubuntu Server
- Docker Engine
- Docker Compose Plugin
- Git

```bash
git clone https://github.com/door-JH/homelab-infrastructure.git
cd homelab-infrastructure

docker network create proxy
```

`proxy` 네트워크는 Nginx, Cloudflare Tunnel 및 웹 컨테이너가 공유합니다.

## 환경 변수 설정

각 서비스의 `.env.example`을 복사해 `.env`로 만든 뒤 실제 값을 입력합니다.

```bash
cp 1_network/cloudflare/.env.example 1_network/cloudflare/.env
cp 3_media/jellyfin/.env.example 3_media/jellyfin/.env
cp 3_media/filebrowser/.env.example 3_media/filebrowser/.env
cp 4_monitoring/portainer/.env.example 4_monitoring/portainer/.env
```

환경 변수와 실제 용도는 다음과 같습니다.

| 위치 | 변수 | 용도 |
|---|---|---|
| Cloudflare | `TUNNEL_TOKEN` | Cloudflare Tunnel 인증 토큰 |
| Jellyfin | `PUID`, `PGID` | 파일 소유 권한 |
| Jellyfin | `HTTP_PORT` | 호스트 접속 포트 |
| Jellyfin | `MEDIA_PATH` | 호스트의 미디어 저장 경로 |
| File Browser | `CONTAINER_NAME` | 컨테이너 이름 |
| File Browser | `PUID`, `PGID` | 파일 소유 권한 |
| File Browser | `HTTP_PORT` | 호스트 접속 포트 |
| File Browser | `ROOT_PATH` | 브라우저로 제공할 호스트 경로 |
| Portainer | `CONTAINER_NAME` | 컨테이너 이름 |
| Portainer | `HTTPS_PORT` | HTTPS 접속 포트 |

비밀번호, 토큰 및 개인 경로를 Git에 커밋하지 마십시오.
`MEDIA_PATH`와 `ROOT_PATH`는 실행 위치와 관계없이 사용될 수 있도록 호스트의 절대 경로로 설정합니다.

## 서비스 실행

### Nginx와 테스트 홈페이지

```bash
docker compose -f 2_web/test-web/docker-compose.yml up -d
docker compose -f 1_network/nginx/docker-compose.yml up -d
```

Nginx 설정의 호스트명과 `proxy_pass` 대상은 [1_network/nginx/conf.d/homepage.conf](1_network/nginx/conf.d/homepage.conf)에 있습니다.

### Cloudflare Tunnel

```bash
docker compose -f 1_network/cloudflare/docker-compose.yml --env-file 1_network/cloudflare/.env up -d
```

### Jellyfin

```bash
cd 3_media/jellyfin
./download-nanum-fonts.sh
./start.sh
```

Jellyfin은 `/config`, `/cache`에 데이터를 저장하고 `MEDIA_PATH`를 `/media`에 읽기 전용으로 마운트합니다.

### File Browser

```bash
cd 3_media/filebrowser
./start.sh
```

### Portainer

```bash
cd 4_monitoring/portainer
./start.sh
```

## 호스트 설정

### Tailscale

Ubuntu 호스트에 Tailscale을 설치하고 활성화합니다.

```bash
chmod +x 5_config/install-tailscale.sh
./5_config/install-tailscale.sh
sudo tailscale up
```

원격 접속과 호스트 보안을 위해 처음 실행 시 제공되는 인증 URL을 사용해 로그인합니다.

### Samba

설정 예시는 [5_config/smb.conf](5_config/smb.conf)입니다. 기본 공유 이름은 `shared`이며 호스트 경로는 `/srv/samba/shared`입니다.

```bash
sudo apt-get update
sudo apt-get install -y samba
sudo install -d -m 0775 -o root -g sambashare /srv/samba/shared
sudo cp 5_config/smb.conf /etc/samba/smb.conf
sudo testparm
sudo smbpasswd -a <username>
sudo usermod -aG sambashare <username>
sudo systemctl enable --now smbd nmbd
```

공유는 다음 경로로 접속할 수 있습니다.

```text
\\<ubuntu-host-ip>\shared
```

변경 후 Samba 설정을 다시 적용하려면 다음 명령을 실행합니다.

```bash
sudo systemctl restart smbd nmbd
```

## 운영 명령

```bash
# 실행 상태
docker ps -a

# 컨테이너 로그
docker compose -f <compose-file> logs -f

# 서비스 중지
docker compose -f <compose-file> down

# 모든 컨테이너 중지
docker compose down
```

각 Compose 서비스는 `restart: unless-stopped`로 설정되어 Docker가 재시작되면 컨테이너도 함께 복구됩니다.

```bash
sudo systemctl enable docker
```

## 보안

- 외부 사용자용 경로는 Cloudflare Tunnel을 사용합니다.
- 개인 내부 접근은 Tailscale 또는 홈 LAN으로 제한합니다.
- Compose 포트를 호스트에 필요한 경우에만 노출합니다.
- `.env`에 토큰과 비밀번호를 보관하고 Git에서 제외합니다.
- Ubuntu 호스트의 UFW와 SSH 접근 권한을 별도로 관리합니다.
- `smb.conf`의 Samba 사용자 권한을 최소 권한으로 설정합니다.

## 백업

우선 다음 항목을 백업 대상으로 관리합니다.

- Docker Compose 및 환경 변수 템플릿
- Jellyfin `config` 및 `cache`
- File Browser `database` 및 `config`
- Portainer `data`
- Jellyfin 미디어 및 Font 설정
- Samba 공유 데이터

실제 백업 및 복구 절차는 별도 운영 스크립트로 문서화할 예정입니다.

## License

각 Docker 이미지와 외부 소프트웨어의 라이선스는 해당 프로젝트의 정책을 따릅니다.

## Comment

이 저장소의 목적은 개인 인프라 운영 및 학습입니다.
개인 서버를 운영함에 있어 필요하다고 생각한 요소를 패키징 했습니다.