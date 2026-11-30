#!/bin/sh
# 为「站点禁止 iframe 嵌入」的产品生成封面截图
# 用法： ./scripts/fetch-cover.sh <slug> <站点URL>
# 例：   ./scripts/fetch-cover.sh qinshu https://qinshu.vercel.app/
# 产物： public/covers/<slug>.jpg，可直接填进产品的 cover 字段
set -eu
slug="${1:?缺少 slug}"
url="${2:?缺少站点 URL}"
mkdir -p public/covers
tmp="$(mktemp -d)"
enc=$(node -e 'console.log(encodeURIComponent(process.argv[1]))' "$url")

echo "→ 抓取 $url"
if curl -sS -L -m 75 -o "$tmp/shot.png" \
  "https://api.microlink.io/?url=$enc&screenshot=true&meta=false&embed=screenshot.url" \
  && file "$tmp/shot.png" | grep -q PNG; then
  echo "  microlink 成功"
else
  echo "  microlink 未返回图片，改用 thum.io（首次请求可能是占位图，会自动重试）"
  for _ in 1 2 3 4 5; do
    curl -sS -L -m 60 -o "$tmp/shot.png" \
      "https://image.thum.io/get/width/1440/crop/900/$url" || true
    file "$tmp/shot.png" 2>/dev/null | grep -q PNG && break
    sleep 15
  done
fi

file "$tmp/shot.png" | grep -q PNG || { echo "两种截图服务都失败，请稍后重试"; exit 1; }

sips -s format jpeg -s formatOptions 82 -Z 1600 "$tmp/shot.png" --out "public/covers/$slug.jpg" >/dev/null
rm -rf "$tmp"
echo "→ 已生成 public/covers/$slug.jpg"
echo "  在产品里填 cover: /covers/$slug.jpg"
