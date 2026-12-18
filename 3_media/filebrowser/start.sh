
#!/usr/bin/env bash
set -euo pipefail

# 스크립트가 위치한 디렉터리를 기준으로 실행
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$SCRIPT_DIR"

# .env 파일 확인
if [[ ! -f "$SCRIPT_DIR/.env" ]]; then
    echo "ERROR: .env 파일이 없습니다."
    exit 1
fi

# .env에서 UID/GID 읽기
set -a
source "$SCRIPT_DIR/.env"
set +a

# 필수 변수 확인
: "${PUID:?PUID가 설정되지 않았습니다.}"
: "${PGID:?PGID가 설정되지 않았습니다.}"
: "${HTTP_PORT:?HTTP_PORT가 설정되지 않았습니다.}"
: "${ROOT_PATH:?ROOT_PATH가 설정되지 않았습니다.}"

if [[ "$ROOT_PATH" != /* ]]; then
    echo "ERROR: ROOT_PATH는 절대 경로여야 합니다."
    exit 1
fi

if [[ ! -d "$ROOT_PATH" ]]; then
    echo "ERROR: ROOT_PATH 디렉터리가 없습니다: $ROOT_PATH"
    exit 1
fi

echo "=== filebrowser 디렉터리 초기화 ==="

# 디렉터리 자동 생성
mkdir -p config database

# config/cache 소유권 설정
sudo chown -R "${PUID}:${PGID}" config database

echo "=== Docker Compose 실행 ==="

docker compose -f "$SCRIPT_DIR/docker-compose.yml" --env-file "$SCRIPT_DIR/.env" up -d

echo "=== filebrowser 실행 완료 ==="
