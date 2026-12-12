#!/bin/sh
set -eu

TEMPLATE="/usr/share/nginx/html/index.html.tpl"
OUTPUT="/usr/share/nginx/html/index.html"

[ -f "$TEMPLATE" ] || exit 0

cp "$TEMPLATE" "$OUTPUT"

# 将文本中的 HTML 特殊字符转义，避免破坏标签结构
html_escape() {
    printf '%s' "$1" | awk '{
        gsub(/&/, "\\&amp;")
        gsub(/</, "\\&lt;")
        gsub(/>/, "\\&gt;")
        gsub(/"/, "\\&quot;")
        printf "%s", $0
    }'
}

# 替换带有 data-env="KEY" 的单行标签文本；若 remove_if_empty=1 且变量显式为空则移除该行
render_var() {
    key="$1"
    remove_if_empty="${2:-0}"

    eval "is_set=\${$key+set}"
    [ "$is_set" = "set" ] || return 0

    eval "val=\${$key}"

    if [ "$remove_if_empty" = "1" ] && [ -z "$val" ]; then
        awk -v key="$key" '
            index($0, "data-env=\"" key "\"") == 0 { print }
        ' "$OUTPUT" > "${OUTPUT}.tmp" && mv "${OUTPUT}.tmp" "$OUTPUT"
        return 0
    fi

    escaped="$(html_escape "$val")"
    awk -v key="$key" -v val="$escaped" '
        {
            marker = "data-env=\"" key "\""
            pos = index($0, marker)
            if (pos > 0) {
                rest = substr($0, pos)
                gt = index(rest, ">")
                lt = index(substr(rest, gt + 1), "</")
                if (gt > 0 && lt > 0) {
                    prefix = substr($0, 1, pos + gt - 1)
                    suffix = substr(rest, gt + lt)
                    print prefix val suffix
                    next
                }
            }
            print
        }
    ' "$OUTPUT" > "${OUTPUT}.tmp" && mv "${OUTPUT}.tmp" "$OUTPUT"
}

render_var PAGE_TITLE
render_var BADGE_TEXT
render_var MAIN_HEADING
render_var SUBTITLE
render_var STATUS_LABEL
render_var STATUS_TITLE
render_var STATUS_DESC
render_var REDIRECT_LABEL
render_var REDIRECT_TITLE
render_var REDIRECT_DESC
render_var FOOTER_NOTE
render_var ICP_NUMBER 1
render_var PSB_NUMBER 1

# 若同时提供了跳转链接，将右侧面板转为可点击跳转卡片
if [ -n "${REDIRECT_URL:-}" ]; then
    escaped_url="$(html_escape "$REDIRECT_URL")"
    awk -v url="$escaped_url" '
        BEGIN { in_panel = 0 }
        index($0, "data-env-panel=\"REDIRECT_URL\"") > 0 {
            in_panel = 1
            print "      <a class=\"panel\" href=\"" url "\" target=\"_blank\" rel=\"noopener noreferrer\">"
            next
        }
        in_panel == 1 && index($0, "data-env=\"REDIRECT_TITLE\"") > 0 {
            sub(/<\/div>/, "<span class=\"panel-arrow\" aria-hidden=\"true\">↗</span></div>")
            print
            next
        }
        in_panel == 1 && $0 ~ /^      <\/div>$/ {
            in_panel = 0
            print "      </a>"
            next
        }
        { print }
    ' "$OUTPUT" > "${OUTPUT}.tmp" && mv "${OUTPUT}.tmp" "$OUTPUT"
fi
