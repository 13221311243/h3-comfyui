#!/bin/bash
# H3 ComfyUI 启动脚本（AutoDL Art 镜像入口）
set -e

# 1. 模型软链（公共模型库 → ComfyUI 模型目录）
bash /root/link_models.sh || echo "模型软链失败（可手动处理）"

# 2. 启动 ComfyUI（6006 端口，AutoDL 映射到公网 8443）
cd /root/ComfyUI
exec python main.py --listen 0.0.0.0 --port 6006
