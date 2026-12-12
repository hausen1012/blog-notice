# 博客停更 / 迁址单页公告（Docker 版）

纯静态单页 HTML（零外部资源、零 JS 依赖），基于 `nginx:1.27-alpine` 打包。所有文案、跳转链接与备案号均支持通过 **Docker 环境变量**在容器启动时动态注入，无需修改代码或重新构建镜像。

> 本地直接双击打开 [index.html](index.html) 即可预览默认效果。

## 1. 快速部署

### 方式一：直接使用 GHCR 预构建镜像（推荐）

仓库已配置 GitHub Actions，每次推送到 `main` 分支会自动构建 `linux/amd64` 与 `linux/arm64` 多架构镜像并推送到 GHCR：

```bash
docker pull ghcr.io/hausen1012/blog-notice:latest
```

编辑 [docker-compose.yml](docker-compose.yml) 中的 `environment` 字段后直接启动：

```bash
docker compose pull
docker compose up -d
```

> 若需要本地自行构建，可执行 `docker compose up -d --build`。若宿主机已有 Nginx / Caddy / Traefik 反向代理，建议将端口映射改为 `"127.0.0.1:8080:80"`。

### 方式二：Docker Run 传参

```bash
docker build -t blog-notice:latest .

docker run -d \
  --name blog-notice \
  -p 80:80 \
  -e MAIN_HEADING="博客已迁至新域名" \
  -e REDIRECT_TITLE="前往新博客" \
  -e REDIRECT_DESC="点击此卡片直接访问新站点。" \
  -e REDIRECT_URL="https://example.com" \
  -e ICP_NUMBER="沪ICP备2026000000号-1" \
  -e PSB_NUMBER="" \
  --restart unless-stopped \
  blog-notice:latest
```

## 2. 支持的环境变量

| 变量名 | 说明 | 默认值 |
| :--- | :--- | :--- |
| `PAGE_TITLE` | 浏览器标签页标题 | `站点公告 — 博客已停更` |
| `BADGE_TEXT` | 顶部状态胶囊文案 | `SITE ARCHIVED · 站点停更公告` |
| `MAIN_HEADING` | 页面主标题 | `原博客已下线停止访问。` |
| `SUBTITLE` | 主标题下方公告正文 | `因站点长期维护成本与合规整改要求...` |
| `STATUS_LABEL` | 左侧面板小标签 | `01 / STATUS` |
| `STATUS_TITLE` | 左侧面板标题 | `内容已下线归档` |
| `STATUS_DESC` | 左侧面板说明 | `原博客动态服务与文章页面已全部停止对外访问。` |
| `REDIRECT_LABEL` | 右侧面板小标签 | `02 / REDIRECT` |
| `REDIRECT_TITLE` | 右侧面板标题 | `新址暂未公开` |
| `REDIRECT_DESC` | 右侧面板说明 | `如后续启用新域名或发布文章归档，将通过原渠道另行公告。` |
| `REDIRECT_URL` | 新站点跳转 URL（非空时右侧面板自动变为可点击跳转卡片） | 空（不跳转） |
| `FOOTER_NOTE` | 页脚左侧落款文字 | `山高水长，江湖再见。` |
| `ICP_NUMBER` | ICP 备案号（设为空 `""` 则隐藏） | `京ICP备00000000号-1` |
| `PSB_NUMBER` | 公安备案号（设为空 `""` 则隐藏） | `京公网安备 00000000000000号` |

## 3. 离线打包镜像

```bash
docker build -t blog-notice:latest .
docker save -o blog-notice.tar blog-notice:latest
# 目标服务器导入：docker load -i blog-notice.tar
```
