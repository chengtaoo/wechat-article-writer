#!/usr/bin/env bash
# wechat-article-writer - collect_input.sh
# 交互式收集用户输入参数

set -euo pipefail

echo "📝 微信公众号文章生成器"
echo "========================================"
echo ""

# 收集参数
TITLE=""
TOPIC=""
POINTS=""
STYLE="modern"
COVER_DESC=""
IMAGES=""
VIDEO=""

# 从命令行参数读取
while [[ $# -gt 0 ]]; do
    case $1 in
        --title) TITLE="$2"; shift 2 ;;
        --topic) TOPIC="$2"; shift 2 ;;
        --points) POINTS="$2"; shift 2 ;;
        --style) STYLE="$2"; shift 2 ;;
        --cover) COVER_DESC="$2"; shift 2 ;;
        --images) IMAGES="$2"; shift 2 ;;
        --video) VIDEO="$2"; shift 2 ;;
        *) shift ;;
    esac
done

# 输出 JSON 格式的参数，方便 AI 解析
cat <<EOF
{
  "title": "${TITLE}",
  "topic": "${TOPIC}",
  "points": "${POINTS}",
  "style": "${STYLE:-modern}",
  "cover_desc": "${COVER_DESC}",
  "images": "${IMAGES}",
  "video": "${VIDEO}"
}
EOF
