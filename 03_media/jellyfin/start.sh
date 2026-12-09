
#!/usr/bin/env bash
set -euo pipefail

# 스크립트가 위치한 디렉터리를 기준으로 실행
cd "$(dirname "$0")"

# .env 파일 확인
if [[ ! -f .env ]]; then
    echo "ERROR: .env 파일이 없습니다."
    exit 1
fi

# .env에서 UID/GID 읽기
set -a
source .env
set +a

# 필수 변수 확인
: "${PUID:?PUID가 설정되지 않았습니다.}"
: "${PGID:?PGID가 설정되지 않았습니다.}"

echo "=== Jellyfin 디렉터리 초기화 ==="

# 디렉터리 자동 생성
mkdir -p config cache

# config/cache 소유권 설정
sudo chown -R "${PUID}:${PGID}" config cache

# fonts는 읽기 전용으로 사용하므로 일반 읽기 권한 설정
sudo chmod -R a+rX fonts

echo "=== Docker Compose 실행 ==="

docker compose up -d

echo "=== Jellyfin 실행 완료 ==="
