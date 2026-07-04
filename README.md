---
AIGC:
    Label: "1"
    ContentProducer: 001191440300708461136T1XGW3
    ProduceID: abe6133914ee3e4fa85012c13790dbd4_2eb3e79b779b11f1a7da5254006c9bbf
    ReservedCode1: mQBpwGwICNUoDklRh3date1+YgyDJ4nCuSIuxkqtQ2ua9IdxaVM2P+EmsVgGtMMAL8Rn0bP8u3XNL+Yw8w4jlrf3SSdNf0CG8tZeG5FbaJsJjJIGSRbnBH/7tAacZ4lS61ut5/ysgmFo9GMGWe2jry70I3bTdKkRaKyndEJmntKdzC6Ykf0mnzecSuM=
    ContentPropagator: 001191440300708461136T1XGW3
    PropagateID: abe6133914ee3e4fa85012c13790dbd4_2eb3e79b779b11f1a7da5254006c9bbf
    ReservedCode2: mQBpwGwICNUoDklRh3date1+YgyDJ4nCuSIuxkqtQ2ua9IdxaVM2P+EmsVgGtMMAL8Rn0bP8u3XNL+Yw8w4jlrf3SSdNf0CG8tZeG5FbaJsJjJIGSRbnBH/7tAacZ4lS61ut5/ysgmFo9GMGWe2jry70I3bTdKkRaKyndEJmntKdzC6Ykf0mnzecSuM=
---

# FileBrowser + OnlyOffice 一键部署

在飞牛OS / Debian / Ubuntu 等 Linux 系统上，一键部署带 OnlyOffice 在线预览的 FileBrowser Quantum。

## 功能

- 一键部署 FileBrowser Quantum（支持 OnlyOffice 集成的增强版）
- 自动部署 OnlyOffice DocumentServer
- 在 FileBrowser 中直接在线预览和编辑 `.docx` `.xlsx` `.pptx` 文件
- 自动生成 JWT 密钥保障通信安全
- 两个容器同网络，容器间内网直连

## 快速开始

```bash
# 克隆项目
git clone https://github.com/你的用户名/filebrowser-onlyoffice.git
cd filebrowser-onlyoffice

# 赋予执行权限
chmod +x deploy.sh

# 一键部署（使用默认配置）
sudo ./deploy.sh
```

## 自定义配置

通过环境变量覆盖默认值：

```bash
# 自定义端口和IP
sudo FB_PORT=9090 OO_PORT=9091 SERVER_IP=192.168.1.100 ./deploy.sh

# 自定义 JWT 密钥
sudo JWT_SECRET=你的密钥 ./deploy.sh

# 自定义管理员账号
sudo FB_ADMIN_USER=myuser FB_ADMIN_PASS=mypassword ./deploy.sh

# 自定义文件存储目录
sudo FILES_DIR=/mnt/data ./deploy.sh
```

## 环境变量说明

| 变量 | 默认值 | 说明 |
|------|--------|------|
| `SERVER_IP` | `192.168.0.11` | 服务器 IP 地址 |
| `FB_PORT` | `8080` | FileBrowser 访问端口 |
| `OO_PORT` | `8083` | OnlyOffice 访问端口 |
| `JWT_SECRET` | 自动生成 | JWT 认证密钥 |
| `FB_ADMIN_USER` | `admin` | FileBrowser 管理员用户名 |
| `FB_ADMIN_PASS` | `admin` | FileBrowser 管理员密码 |
| `FILES_DIR` | `/srv/files` | 文件存储目录 |
| `USER_UID` | `1000` | 容器运行用户 UID |
| `USER_GID` | `1000` | 容器运行用户 GID |

## 部署后访问

| 服务 | 地址 |
|------|------|
| FileBrowser | `http://你的IP:8080` |
| OnlyOffice 欢迎页 | `http://你的IP:8083/welcome/` |

默认账号：**admin / admin**（登录后请立即修改）

## 使用方式

1. 浏览器打开 FileBrowser
2. 登录后进入任意目录
3. 点击 `.docx` / `.xlsx` / `.pptx` 文件
4. 自动调用 OnlyOffice 在线预览和编辑

## 系统要求

- Docker 20.10+
- Docker Compose v2
- OpenSSL
- 至少 4GB 可用内存（OnlyOffice 需要）
- 约 5GB 磁盘空间

## 项目结构

```
.
├── deploy.sh              # 一键部署脚本
├── docker-compose.yaml    # 自动生成
├── config/
│   └── config.yaml        # FileBrowser 配置（自动生成）
├── database/              # 数据库目录
└── data/                  # 持久化数据
```

## 故障排查

```bash
# 查看容器状态
sudo docker ps

# 查看 FileBrowser 日志
sudo docker logs filebrowser --tail 30

# 查看 OnlyOffice 日志
sudo docker logs onlyoffice-documentserver --tail 30

# 重启服务
sudo docker compose restart
```

## 安全建议

1. 部署后立即修改 admin 密码
2. 生产环境使用 `JWT_SECRET` 指定强密钥
3. 对外暴露时配置 HTTPS 反向代理
4. 定期更新镜像：`sudo docker compose pull && sudo docker compose up -d`

## 许可

MIT
*（内容由AI生成，仅供参考）*
