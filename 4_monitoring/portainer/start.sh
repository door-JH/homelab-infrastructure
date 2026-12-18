
#!/usr/bin/env bash
set -euo pipefail

# 스크립트가 위치한 디렉터리로 이동
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$SCRIPT_DIR"

# .env 파일 확인
if [[ ! -f "$SCRIPT_DIR/.env" ]]; then
    echo "ERROR: .env 파일이 없습니다."
    exit 1
fi

# 환경변수 로드
set -a
source "$SCRIPT_DIR/.env"
set +a

# 필수 변수 확인
: "${CONTAINER_NAME:?CONTAINER_NAME이 설정되지 않았습니다.}"
: "${HTTPS_PORT:?HTTPS_PORT가 설정되지 않았습니다.}"

echo "=== Portainer 초기화 ==="

# Docker Socket 확인
if [[ ! -S /var/run/docker.sock ]]; then
    echo "ERROR: Docker Socket을 찾을 수 없습니다."
    exit 1
fi

# 데이터 디렉터리 자동 생성
mkdir -p data

echo "=== 디렉터리 생성 완료 ==="

# Compose 설정 검증
docker compose -f "$SCRIPT_DIR/docker-compose.yml" --env-file "$SCRIPT_DIR/.env" config -q

# 컨테이너 실행
docker compose -f "$SCRIPT_DIR/docker-compose.yml" --env-file "$SCRIPT_DIR/.env" up -d

echo "=== Portainer 실행 완료 ==="
