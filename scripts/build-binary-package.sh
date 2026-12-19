#!/usr/bin/env bash
# 从 hokeshi release 的 loong64 deb 重制 WorkBuddy 免安装二进制包。
# 用法: build-binary-package.sh <version>  例如 build-binary-package.sh 5.11.6
set -euo pipefail
VER="${1:-5.11.6}"
TAG="workbuddy-${VER}"
DEB="cn.workbuddy.otohime_${VER}_loong64.deb"
BASE="https://github.com/kota-rina3/hokeshi/releases/download/${TAG}"
D="${HOME}/workbuddy"; mkdir -p "$D"; cd "$D"

echo "=== 1. 下载 deb + 校验 ==="
if [ ! -f "$DEB" ]; then
  wget -c "${BASE}/${DEB}"
fi
# 从 GitHub API 取官方 digest 比对
EXP=$(python3 -c "
import json,urllib.request
r=urllib.request.Request('https://api.github.com/repos/kota-rina3/hokeshi/releases/tags/${TAG}')
r.add_header('Accept','application/vnd.github+json')
d=json.load(urllib.request.urlopen(r,timeout=40))
print([a['digest'].split(':')[1] for a in d['assets'] if a['name']=='${DEB}'][0])
")
ACT=$(sha256sum "$DEB" | awk '{print $1}')
echo "sha256 expected=$EXP actual=$ACT"
[ "$EXP" = "$ACT" ] || { echo "SHA256 MISMATCH"; exit 1; }

echo "=== 2. ar 解包 deb ==="
rm -rf "debx${VER}" "root${VER}"; mkdir "debx${VER}" "root${VER}"
(cd "debx${VER}" && ar x "../${DEB}")
DATA=$(ls "debx${VER}"/data.tar.*)
case "$DATA" in
  *.zst) zstd -dc "$DATA" | tar -xf - -C "root${VER}";;
  *.xz)  xz -dc "$DATA"  | tar -xf - -C "root${VER}";;
  *.gz)  gzip -dc "$DATA" | tar -xf - -C "root${VER}";;
  *)     tar -xf "$DATA" -C "root${VER}";;
esac

echo "=== 3. 组装免安装二进制包 ==="
APP="root${VER}/opt/apps/cn.workbuddy.otohime"
PKG="workbuddy-${VER}-loong64"
rm -rf "$PKG"; mkdir -p "$PKG"
cp -a "$APP/files" "$APP/entries" "$APP/info" "$PKG/" 2>/dev/null || true
cat > "$PKG/run.sh" <<'RUN'
#!/usr/bin/env bash
SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
exec env -u ELECTRON_RUN_AS_NODE -u NODE_OPTIONS \
  "$SELF_DIR/files/workbuddy" --no-sandbox "$@"
RUN
chmod +x "$PKG/run.sh"
cat > "$PKG/install.sh" <<'INST'
#!/usr/bin/env bash
set -e
SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="/opt/apps/cn.workbuddy.otohime"
mkdir -p "$DEST"
cp -a "$SELF_DIR/files" "$SELF_DIR/entries" "$SELF_DIR/info" "$DEST/"
ln -sf "$DEST/files/workbuddy.sh" /usr/local/bin/workbuddy 2>/dev/null || true
[ -d /usr/share/applications ] && cp "$DEST/entries/applications/WorkBuddy.desktop" /usr/share/applications/ 2>/dev/null || true
echo "done"
INST
chmod +x "$PKG/install.sh"

echo "=== 4. 打包 ==="
tar czf "workbuddy-${VER}-loong64-binary.tar.gz" "$PKG"
sha256sum "${DEB}" "workbuddy-${VER}-loong64-binary.tar.gz" > SHA256SUMS
cat SHA256SUMS
echo "DONE"
