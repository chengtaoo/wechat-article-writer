#!/usr/bin/env bash
# wechat-article-writer - render_html.sh
# 将 Markdown 文章转换为微信公众号兼容 HTML

set -euo pipefail

# 默认参数
TITLE="公众号文章"
COVER=""
STYLE="modern"
INPUT=""
OUTPUT=""

usage() {
    cat <<EOF
用法: $0 --input <md文件> --output <html文件> [选项]

选项:
  --title <标题>      文章标题 (默认: 公众号文章)
  --cover <URL>       封面图 URL
  --style <主题>      样式主题: modern|fresh|tech|business (默认: modern)
  -h, --help          显示帮助

示例:
  $0 --input article.md --output article.html --title "AI改变办公" --style modern
EOF
    exit 1
}

while [[ $# -gt 0 ]]; do
    case $1 in
        --input) INPUT="$2"; shift 2 ;;
        --output) OUTPUT="$2"; shift 2 ;;
        --title) TITLE="$2"; shift 2 ;;
        --cover) COVER="$2"; shift 2 ;;
        --style) STYLE="$2"; shift 2 ;;
        -h|--help) usage ;;
        *) echo "❌ 未知参数: $1"; usage ;;
    esac
done

if [[ -z "${INPUT}" ]] || [[ -z "${OUTPUT}" ]]; then
    echo "❌ 缺少 --input 或 --output 参数"
    usage
fi

if [[ ! -f "${INPUT}" ]]; then
    echo "❌ 输入文件不存在: ${INPUT}"
    exit 1
fi

# 样式定义
declare -A STYLES
STYLES[modern]='#1a1a1a|#333|#07c160|#f8f8f8|#888|15px|1.8|18px'
STYLES[fresh]='#4a3728|#5c4a3a|#e8b86d|#fdf6ee|#9b8c7c|15px|1.8|18px'
STYLES[tech]='#0a0e27|#c9d1d9|#58a6ff|#161b22|#8b949e|15px|1.8|18px'
STYLES[business]='#1a1a2e|#2d2d44|#c9a96e|#f5f5f0|#6b6b7b|15px|1.8|18px'

IFS='|' read -r TITLE_COLOR BODY_COLOR ACCENT BG_COLOR META_COLOR FONT_SIZE LINE_HEIGHT HEADING_SIZE <<< "${STYLES[$STYLE]}"

# 读取 Markdown 内容
MD_CONTENT=$(cat "$INPUT")

# 生成 HTML（微信兼容格式）
cat > "$OUTPUT" << HTMLEOF
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no">
<title>${TITLE}</title>
</head>
<body style="margin:0;padding:0;background-color:#f0f0f0;font-family:-apple-system,BlinkMacSystemFont,'PingFang SC','Microsoft YaHei',sans-serif;">

<!-- 文章容器 -->
<section style="max-width:640px;margin:0 auto;background-color:#fff;">

<!-- 封面图 -->
$(if [[ -n "${COVER}" ]]; then
cat <<IMG
<section style="width:100%;overflow:hidden;">
    <img src="${COVER}" style="width:100%;display:block;margin:0;" alt="封面图">
</section>
IMG
fi)

<!-- 正文区域 -->
<section style="padding:20px 16px 30px 16px;">

<!-- 标题 -->
<h1 style="font-size:22px;font-weight:700;color:${TITLE_COLOR};line-height:1.4;margin:0 0 12px 0;text-align:center;">${TITLE}</h1>

<!-- Markdown 转换的正文 -->
<section style="font-size:${FONT_SIZE};color:${BODY_COLOR};line-height:${LINE_HEIGHT};word-break:break-all;text-align:justify;">
$(echo "$MD_CONTENT" | sed \
    -e "s/^# \(.*\)$/<h2 style=\"font-size:${HEADING_SIZE};font-weight:700;color:${TITLE_COLOR};margin:24px 0 12px 0;padding-left:8px;border-left:3px solid ${ACCENT};\">\1<\/h2>/" \
    -e "s/^## \(.*\)$/<h3 style=\"font-size:17px;font-weight:600;color:${TITLE_COLOR};margin:20px 0 10px 0;\">\1<\/h3>/" \
    -e "s/^### \(.*\)$/<h3 style=\"font-size:16px;font-weight:600;color:${BODY_COLOR};margin:16px 0 8px 0;\">\1<\/h3>/" \
    -e "s/^> \(.*\)$/<blockquote style=\"background-color:${BG_COLOR};border-left:3px solid ${ACCENT};padding:10px 14px;margin:16px 0;font-size:14px;color:${META_COLOR};border-radius:0 4px 4px 0;\">\1<\/blockquote>/" \
    -e "s/^---$/<\/section><hr style=\"border:none;border-top:1px solid #e0e0e0;margin:24px 0;\"><section style=\"font-size:${FONT_SIZE};color:${BODY_COLOR};line-height:${LINE_HEIGHT};\">/" \
    -e "s/!\[\(.*\)\](\(.*\))/<p style=\"text-align:center;margin:16px 0;\"><img src=\"\2\" alt=\"\1\" style=\"max-width:100%;display:block;margin:0 auto;border-radius:4px;\"><\/p><p style=\"text-align:center;font-size:13px;color:${META_COLOR};margin:4px 0 16px 0;\">▲ \1<\/p>/" \
    -e "s/\*\*\(.*\)\*\*/<strong style=\"color:${TITLE_COLOR};\">\1<\/strong>/g" \
    -e "s/\*\(.*\)\*/<em>\1<\/em>/g" \
    -e "s/\[\(.*\)\](\(.*\))/<a href=\"\2\" style=\"color:${ACCENT};text-decoration:none;\">\1<\/a>/g"
)

$(echo "$MD_CONTENT" | grep -q '^---$' || echo '</section>')
</section>

<!-- 底部引导 -->
<section style="text-align:center;padding:20px 16px;border-top:1px solid #e8e8e8;margin-top:10px;">
    <p style="font-size:13px;color:${META_COLOR};margin:0 0 8px 0;">— END —</p>
    <p style="font-size:14px;color:${ACCENT};margin:0;">
        <strong>长按识别二维码，关注我们</strong>
    </p>
</section>

</section>

</body>
</html>
HTMLEOF

echo "✅ 微信文章 HTML 已生成: ${OUTPUT}"
echo "📐 样式主题: ${STYLE}"
echo "📏 文件大小: $(wc -c < "${OUTPUT}") bytes"
