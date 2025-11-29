# n8n 完整迁移指南

本指南将帮助你将n8n从一个电脑完整迁移到另一个电脑，包括所有工作流、凭据、配置和历史数据。

## 📋 迁移概述

n8n的数据包括：
- **工作流** (Workflows) - 所有创建的自动化流程
- **凭据** (Credentials) - API密钥、数据库连接等
- **用户设置** (User settings) - 界面配置、偏好设置
- **执行历史** (Execution history) - 工作流运行记录

## 🚀 快速迁移步骤

### 1. 在源电脑上备份数据

```bash
# 进入n8n项目目录
cd n8n

# 运行备份脚本
./backup-n8n.sh

# 可选：指定备份文件名前缀
./backup-n8n.sh my_n8n_backup
```

备份完成后，会在 `backups/` 目录下生成：
- `n8n_backup_YYYYMMDD_HHMMSS.tar.gz` - 数据备份文件
- `n8n_backup_config_YYYYMMDD_HHMMSS.yml` - 配置文件备份
- `n8n_backup_info_YYYYMMDD_HHMMSS.txt` - 备份信息文件

### 2. 传输备份文件

将备份文件传输到目标电脑，方法包括：
- **USB驱动器** - 直接复制文件
- **云存储** - 上传到Google Drive、Dropbox等
- **网络传输** - 使用scp、rsync等命令
- **压缩包** - 打包成zip文件传输

### 3. 在目标电脑上恢复

```bash
# 创建n8n目录并进入
mkdir n8n && cd n8n

# 复制备份文件到此目录
# (根据实际传输方式调整路径)
cp /path/to/backup/n8n_backup_*.tar.gz .

# 运行恢复脚本
./restore-n8n.sh n8n_backup_*.tar.gz
```

## 🔧 详细步骤

### 准备源电脑

1. **确保n8n运行正常**
   ```bash
   cd n8n
   docker-compose ps
   ```

2. **备份最新数据**
   ```bash
   ./backup-n8n.sh production_backup
   ```

3. **验证备份文件**
   ```bash
   ls -la backups/
   # 确认文件存在且大小合理
   ```

### 准备目标电脑

1. **安装Docker和Docker Compose**
   ```bash
   # 检查安装
   docker --version
   docker-compose --version
   ```

2. **创建n8n项目**
   ```bash
   mkdir n8n && cd n8n
   ```

3. **传输备份文件**
   - 使用USB、云存储或网络传输
   - 确保备份文件完整性

4. **恢复数据**
   ```bash
   # 下载恢复脚本（如果需要）
   # 从源电脑复制 restore-n8n.sh 脚本

   # 运行恢复
   ./restore-n8n.sh production_backup_YYYYMMDD_HHMMSS.tar.gz
   ```

### 验证迁移结果

1. **检查容器状态**
   ```bash
   docker-compose ps
   docker-compose logs n8n
   ```

2. **访问n8n界面**
   - 浏览器打开：http://localhost:5678
   - 使用原账号密码登录

3. **验证数据完整性**
   - 检查所有工作流是否存在
   - 测试关键凭据是否有效
   - 查看执行历史是否完整

## 📁 文件结构说明

```
n8n/
├── docker-compose.yml          # 容器配置
├── backup-n8n.sh              # 备份脚本
├── restore-n8n.sh             # 恢复脚本
├── backups/                   # 备份目录
│   ├── n8n_backup_20251129_095500.tar.gz
│   ├── n8n_backup_config_20251129_095500.yml
│   └── n8n_backup_info_20251129_095500.txt
└── MIGRATION_GUIDE.md         # 本指南文档
```

## ⚠️ 注意事项

### 备份时
- 确保n8n完全停止后再备份
- 检查备份文件大小是否合理
- 保留多个版本的备份

### 传输时
- 验证文件完整性（使用MD5或SHA校验）
- 安全传输敏感数据（加密压缩包）
- 备份文件存储在安全位置

### 恢复时
- 确保目标环境兼容（Docker版本等）
- 恢复前停止所有相关服务
- 恢复后验证数据完整性

### 环境差异处理
如果目标电脑环境不同，需要修改 `docker-compose.yml`：

```yaml
# 修改端口映射（如5678被占用）
ports:
  - "8080:5678"  # 改为其他端口

# 修改认证信息
environment:
  - N8N_BASIC_AUTH_USER=new_admin
  - N8N_BASIC_AUTH_PASSWORD=new_password
```

## 🔄 定期备份建议

设置定时备份（在源电脑）：

```bash
# 添加到crontab
crontab -e

# 每天凌晨2点备份
0 2 * * * /path/to/n8n/backup-n8n.sh daily_backup

# 每周日凌晨3点备份
0 3 * * 0 /path/to/n8n/backup-n8n.sh weekly_backup
```

## 🆘 故障排除

### 常见问题

1. **端口冲突**
   ```bash
   # 查看端口占用
   lsof -i :5678

   # 修改docker-compose.yml中的端口
   ports:
     - "8080:5678"
   ```

2. **权限问题**
   ```bash
   # 确保脚本有执行权限
   chmod +x backup-n8n.sh restore-n8n.sh
   ```

3. **Docker卷问题**
   ```bash
   # 查看现有卷
   docker volume ls

   # 删除问题卷
   docker volume rm n8n_n8n_data
   ```

4. **容器启动失败**
   ```bash
   # 查看详细日志
   docker-compose logs n8n

   # 重新创建容器
   docker-compose down
   docker-compose up -d
   ```

### 恢复失败处理

如果恢复失败，可以：
1. 检查备份文件完整性
2. 重新执行恢复步骤
3. 手动恢复（使用Docker命令）

```bash
# 手动恢复步骤
docker volume create n8n_n8n_data
docker run --rm -v n8n_n8n_data:/data -v $(pwd):/backup alpine tar xzf /backup/backup.tar.gz -C /data
```

## 📞 支持

如果遇到问题：
1. 检查Docker日志：`docker-compose logs n8n`
2. 查看容器状态：`docker-compose ps`
3. 验证网络连接：确保端口5678可访问
4. 重试备份恢复流程

---

**版本**: 1.0
**更新日期**: 2025-11-29
**适用n8n版本**: Latest (Docker)