#!/bin/bash
# ============================================
# FileBrowser + OnlyOffice 一键部署脚本
# 适用于飞牛OS / Debian / Ubuntu 等 Linux 系统
# ============================================

set -e

# ---------- 颜色输出 ----------
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[INFO]${NC}  $1"; }
log_warn()  { echo -e "${YELLOW}[WARN]${NC}  $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# ---------- 默认配置 ----------
FB_PORT="${FB_PORT:-8080}"
OO_PORT="${OO_PORT:-8083}"
SERVER_IP="${SERVER_IP:-192.168.0.11}"
JWT_SECRET="${JWT_SECRET:-}"
DATA_DIR="${DATA_DIR:-./data}"
CONFIG_DIR="${CONFIG_DIR:-./config}"
DATABASE_DIR="${DATABASE_DIR:-./database}"
FILES_DIR="${FILES_DIR:-/srv/files}"
USER_UID="${USER_UID:-1000}"
USER_GID="${USER_GID:-1000}"
FB_ADMIN_USER="${FB_ADMIN_USER:-admin}"
FB_ADMIN_PASS="${FB_ADMIN_PASS:-admin}"

# ---------- 检查依赖 ----------
check_deps() {
    log_info "检查系统依赖..."

    if ! command -v docker &> /dev/null; then
        log_error "Docker 未安装，请先安装 Docker"
        exit 1
    fi

    if ! docker compose version &> /dev/null && ! docker-compose version &> /dev/null; then
        log_error "Docker Compose 未安装"
        exit 1
    fi

    if ! command -v openssl &> /dev/null; then
        log_error "OpenSSL 未安装，请执行: apt install openssl"
        exit 1
    fi

    log_info "依赖检查通过"
}

# ---------- 生成 JWT 密钥 ----------
generate_secret() {
    if [ -z "$JWT_SECRET" ]; then
        JWT_SECRET=$(openssl rand -base64 32)
        log_info "已生成随机 JWT 密钥"
    else
        log_info "使用自定义 JWT 密钥"
    fi
}

# ---------- 创建目录 ----------
create_dirs() {
    log_info "创建目录结构..."
    mkdir -p "$CONFIG_DIR" "$DATABASE_DIR" "$DATA_DIR"
    log_info "目录创建完成"
}

# ---------- 写入 config.yaml ----------
write_config() {
    log_info "写入 FileBrowser 配置..."
    cat > "$CONFIG_DIR/config.yaml" << EOF
server:
  externalUrl: "http://${SERVER_IP}:${FB_PORT}"
  internalUrl: "http://${SERVER_IP}:${FB_PORT}"
  sources:
    - path: /srv
      name: files

integrations:
  office:
    url: "http://${SERVER_IP}:${OO_PORT}"
    internalUrl: "http://onlyoffice-documentserver:80"
    secret: "${JWT_SECRET}"
EOF
    log_info "配置写入完成"
}

# ---------- 写入 docker-compose.yaml ----------
write_compose() {
    log_info "写入 docker-compose.yaml..."
    cat > docker-compose.yaml << EOF
services:
  filebrowser:
    image: gtstef/filebrowser:stable
    container_name: filebrowser
    user: "${USER_UID}:${USER_GID}"
    ports:
      - "${FB_PORT}:80"
    environment:
      - FILEBROWSER_CONFIG=/config/config.yaml
      - FILEBROWSER_DATABASE=/database/filebrowser.db
      - FILEBROWSER_ONLYOFFICE_SECRET=${JWT_SECRET}
      - FB_ADMIN_USER=${FB_ADMIN_USER}
      - FB_ADMIN_PASS=${FB_ADMIN_PASS}
    volumes:
      - ${FILES_DIR}:/srv
      - ./database:/database
      - ./config:/config
    restart: unless-stopped

  onlyoffice:
    image: onlyoffice/documentserver:latest
    container_name: onlyoffice-documentserver
    ports:
      - "${OO_PORT}:80"
    environment:
      - JWT_ENABLED=true
      - JWT_SECRET=${JWT_SECRET}
    restart: unless-stopped
EOF
    log_info "docker-compose.yaml 写入完成"
}

# ---------- 启动服务 ----------
start_services() {
    log_info "启动容器服务..."
    docker compose down --remove-orphans 2>/dev/null || true
    docker compose up -d
    log_info "容器启动完成"
}

# ---------- 等待服务就绪 ----------
wait_ready() {
    log_info "等待服务就绪..."

    # 等待 FileBrowser
    local max_wait=60
    local waited=0
    while [ $waited -lt $max_wait ]; do
        if curl -s -o /dev/null -w "%{http_code}" "http://${SERVER_IP}:${FB_PORT}/health" 2>/dev/null | grep -q "200"; then
            log_info "FileBrowser 已就绪"
            break
        fi
        sleep 2
        waited=$((waited + 2))
    done

    # 等待 OnlyOffice（启动较慢）
    waited=0
    while [ $waited -lt 120 ]; do
        if curl -s -o /dev/null -w "%{http_code}" "http://${SERVER_IP}:${OO_PORT}/welcome/" 2>/dev/null | grep -q "200"; then
            log_info "OnlyOffice 已就绪"
            break
        fi
        sleep 3
        waited=$((waited + 3))
    done
}

# ---------- 输出结果 ----------
print_result() {
    echo ""
    echo "============================================"
    echo -e "  ${GREEN}部署完成！${NC}"
    echo "============================================"
    echo ""
    echo "  FileBrowser:  http://${SERVER_IP}:${FB_PORT}"
    echo "  OnlyOffice:   http://${SERVER_IP}:${OO_PORT}/welcome/"
    echo "  默认账号:     ${FB_ADMIN_USER} / ${FB_ADMIN_PASS}"
    echo "  JWT 密钥:     ${JWT_SECRET}"
    echo ""
    echo "  ⚠️  登录后请立即修改默认密码"
    echo "============================================"
}

# ---------- 主流程 ----------
main() {
    echo ""
    echo "============================================"
    echo "  FileBrowser + OnlyOffice 一键部署"
    echo "============================================"
    echo ""

    check_deps
    generate_secret
    create_dirs
    write_config
    write_compose
    start_services
    wait_ready
    print_result
}

main "$@"
