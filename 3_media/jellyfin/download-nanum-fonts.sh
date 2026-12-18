#!/usr/bin/env bash
set -euo pipefail

# 폰트를 저장할 디렉터리
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
FONT_DIR="$SCRIPT_DIR/fonts"

# 임시 작업 디렉터리
TEMP_DIR="$(mktemp -d)"

# 임시 디렉터리 정리
trap 'rm -rf "$TEMP_DIR"' EXIT

echo "=== Nanum 폰트 다운로드 시작 ==="

# 패키지 목록 갱신
sudo apt-get update

# fonts-nanum 패키지 다운로드
cd "$TEMP_DIR"
apt-get download fonts-nanum

# 다운로드한 deb 패키지 확인
DEB_FILE="$(find . -maxdepth 1 -name 'fonts-nanum_*.deb' -print -quit)"

if [[ -z "$DEB_FILE" ]]; then
    echo "오류: fonts-nanum 패키지를 찾을 수 없습니다."
    exit 1
fi

# 패키지 압축 해제
mkdir -p extracted
dpkg-deb -x "$DEB_FILE" extracted

# 폰트 파일 저장 디렉터리 생성
mkdir -p "$FONT_DIR"

# 폰트 파일만 복사
FONT_SOURCE="extracted/usr/share/fonts/truetype/nanum"

if [[ ! -d "$FONT_SOURCE" ]]; then
    echo "오류: 패키지에서 폰트 디렉터리를 찾을 수 없습니다."
    exit 1
fi

find "$FONT_SOURCE" -maxdepth 1 -type f \
    \( -iname '*.ttf' -o -iname '*.otf' -o -iname '*.ttc' \) \
    -exec cp -v {} "$FONT_DIR/" \;

# 권한 설정
chmod 644 "$FONT_DIR"/*

echo ""
echo "=== 다운로드 완료 ==="
echo "저장 위치: $FONT_DIR"
echo "폰트 파일 목록:"
ls -lh "$FONT_DIR"
