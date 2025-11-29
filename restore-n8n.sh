#!/bin/bash

# n8n数据恢复脚本
# 使用方法: ./restore-n8n.sh <备份文件路径>

set -e

# 检查参数
if [ $# -eq 0 ]; then
    echo "❌ 使用方法: $0 <备份文件路径>"
    echo "💡 示例: $0 backups/n8n_backup_20251129_095500.tar.gz"
    exit 1
fi

BACKUP_FILE="$1"
CONFIG_FILE="${BACKUP_FILE/_data_/_config_}"
CONFIG_FILE="${CONFIG_FILE/.tar.gz/.yml}"

# 检查备份文件是否存在
if [ ! -f "$BACKUP_FILE" ]; then
    echo "❌ 备份文件不存在: $BACKUP_FILE"
    exit 1
fi

# 配置
VOLUME_NAME="n8n_n8n_data"
CONTAINER_NAME="n8n"
TEMP_CONTAINER="n8n_restore_temp"

echo "🔄 开始恢复n8n数据..."

# 停止现有容器
echo "📦 停止n8n容器..."
docker-compose down

# 删除现有数据卷
echo "🗑️ 删除现有数据卷..."
docker volume rm "$VOLUME_NAME" 2>/dev/null || echo "数据卷不存在，继续..."

# 创建新的数据卷
echo "📁 创建新的数据卷..."
docker volume create "$VOLUME_NAME"

# 恢复数据
echo "💾 恢复数据到卷: $VOLUME_NAME"
docker run --rm \
    --name "$TEMP_CONTAINER" \
    -v "$VOLUME_NAME:/data" \
    -v "$(dirname $BACKUP_FILE):/backup:ro" \
    alpine tar xzf "/backup/$(basename $BACKUP_FILE)" -C /data

# 恢复配置文件（如果存在）
if [ -f "$CONFIG_FILE" ]; then
    echo "📋 恢复配置文件..."
    cp "$CONFIG_FILE" docker-compose.yml
    echo "✅ 配置文件已恢复"
else
    echo "⚠️ 配置文件未找到: $CONFIG_FILE"
    echo "将使用现有的docker-compose.yml文件"
fi

# 启动服务
echo "🚀 启动n8n服务..."
docker-compose up -d

# 等待容器启动
echo "⏳ 等待n8n容器启动..."
sleep 10

# 验证恢复
if docker ps | grep -q "$CONTAINER_NAME"; then
    echo "✅ n8n容器启动成功!"
    echo "🌐 访问地址: http://localhost:5678"
else
    echo "❌ n8n容器启动失败"
    echo "📋 检查日志: docker-compose logs n8n"
    exit 1
fi

echo "🎉 n8n数据恢复完成!"
echo ""
echo "📋 后续步骤:"
echo "1. 检查工作流是否完整: http://localhost:5678"
echo "2. 验证凭据和配置是否正确"
echo "3. 测试工作流是否正常运行"
echo ""
echo "🔧 如有问题，请查看日志: docker-compose logs -f n8n"