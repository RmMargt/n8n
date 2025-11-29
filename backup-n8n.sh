#!/bin/bash

# n8n数据备份脚本
# 使用方法: ./backup-n8n.sh [备份文件名前缀]

set -e

# 配置
BACKUP_DIR="${PWD}/backups"
CONTAINER_NAME="n8n"
VOLUME_NAME="n8n_n8n_data"
TIMESTAMP=$(date +"%Y%m%d_%H%M%S")
BACKUP_PREFIX=${1:-"n8n_backup"}

# 创建备份目录
mkdir -p "$BACKUP_DIR"

echo "🚀 开始备份n8n数据..."

# 停止容器以确保数据一致性
echo "📦 停止n8n容器..."
docker-compose stop n8n

# 创建数据卷备份
BACKUP_FILE="${BACKUP_DIR}/${BACKUP_PREFIX}_${TIMESTAMP}.tar.gz"
echo "💾 备份数据卷: $VOLUME_NAME"
docker run --rm \
  -v "$VOLUME_NAME:/data:ro" \
  -v "$BACKUP_DIR:/backup" \
  alpine tar czf "/backup/$(basename $BACKUP_FILE)" -C /data .

# 备份docker-compose配置文件
CONFIG_BACKUP="${BACKUP_DIR}/${BACKUP_PREFIX}_config_${TIMESTAMP}.yml"
echo "📋 备份配置文件..."
cp docker-compose.yml "$CONFIG_BACKUP"

# 重启容器
echo "🔄 重启n8n容器..."
docker-compose start n8n

# 创建备份信息文件
INFO_FILE="${BACKUP_DIR}/${BACKUP_PREFIX}_info_${TIMESTAMP}.txt"
cat > "$INFO_FILE" << EOF
n8n备份信息
============
备份时间: $(date)
备份文件: $BACKUP_FILE
配置文件: $CONFIG_BACKUP
Docker卷: $VOLUME_NAME
容器名称: $CONTAINER_NAME

恢复方法:
1. 将备份文件复制到目标机器
2. 运行 restore-n8n.sh 脚本
EOF

echo "✅ 备份完成!"
echo "📁 备份文件位置: $BACKUP_FILE"
echo "📋 配置备份: $CONFIG_BACKUP"
echo "📄 备份信息: $INFO_FILE"

# 显示备份文件大小
BACKUP_SIZE=$(du -h "$BACKUP_FILE" | cut -f1)
echo "💽 备份文件大小: $BACKUP_SIZE"