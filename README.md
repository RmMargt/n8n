# n8n Docker部署项目

使用Docker Compose部署的n8n自动化工作流平台，包含完整的备份和迁移解决方案。

## 🚀 快速开始

### 1. 启动n8n

```bash
# 克隆项目
git clone https://github.com/RmMargt/n8n.git
cd n8n

# 启动服务
docker-compose up -d
```

### 2. 访问n8n

- **访问地址**: http://localhost:5678
- **默认用户名**: admin
- **默认密码**: password

## 📋 项目文件说明

- `docker-compose.yml` - Docker容器配置
- `backup-n8n.sh` - 数据备份脚本
- `restore-n8n.sh` - 数据恢复脚本
- `MIGRATION_GUIDE.md` - 详细迁移指南
- `README.md` - 项目说明文档

## 🔄 备份与恢复

### 备份数据
```bash
# 创建备份
./backup-n8n.sh

# 自定义备份名称
./backup-n8n.sh my_backup
```

### 恢复数据
```bash
# 从备份恢复
./restore-n8n.sh backups/n8n_backup_YYYYMMDD_HHMMSS.tar.gz
```

## 📦 数据迁移

完整的迁移指南请参考 [MIGRATION_GUIDE.md](./MIGRATION_GUIDE.md)

## 🛠️ 常用命令

```bash
# 查看容器状态
docker-compose ps

# 查看日志
docker-compose logs -f n8n

# 停止服务
docker-compose down

# 重启服务
docker-compose restart

# 更新到最新版本
docker-compose pull && docker-compose up -d
```

## ⚙️ 配置说明

### 环境变量
- `N8N_BASIC_AUTH_ACTIVE` - 启用基础认证
- `N8N_BASIC_AUTH_USER` - 管理员用户名
- `N8N_BASIC_AUTH_PASSWORD` - 管理员密码
- `N8N_HOST` - 主机地址
- `N8N_PORT` - 端口号
- `N8N_PROTOCOL` - 协议(http/https)

### 数据持久化
- 工作流数据存储在Docker卷 `n8n_n8n_data` 中
- 可选PostgreSQL数据库支持（配置文件已包含）

## 🔒 安全建议

1. **修改默认密码**: 首次登录后立即修改管理员密码
2. **定期备份**: 设置定时备份任务
3. **网络安全**: 生产环境建议使用HTTPS和防火墙
4. **访问控制**: 根据需要配置用户权限

## 🆘 故障排除

### 常见问题

1. **端口冲突**: 修改docker-compose.yml中的端口映射
2. **容器启动失败**: 检查Docker日志 `docker-compose logs n8n`
3. **数据丢失**: 从备份文件恢复 `./restore-n8n.sh`

### 获取帮助

- [n8n官方文档](https://docs.n8n.io/)
- [Docker官方文档](https://docs.docker.com/)
- [项目Issues](https://github.com/RmMargt/n8n/issues)

## 📄 许可证

本项目采用MIT许可证 - 详见 [LICENSE](LICENSE) 文件

## 🤝 贡献

欢迎提交Issues和Pull Requests来改进这个项目！

---

**版本**: 1.0
**最后更新**: 2025-11-29