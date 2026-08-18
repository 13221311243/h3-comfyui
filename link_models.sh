#!/bin/bash
# H3 模型软链脚本
# 模型源：AutoDL 公共模型库 /.autodl/（平台预置）或 HuggingFace 下载
# 说明：镜像不打包大模型（64G+），启动时从公共模型库软链，客户实例立即可用

set -e
MODELS=/root/ComfyUI/models

# 目标目录
mkdir -p $MODELS/diffusion_models/minimax
mkdir -p $MODELS/text_encoders
mkdir -p $MODELS/vae

# 1. 优先从 AutoDL 公共模型库软链（如果存在）
# 公共模型库路径：/.autodl/ 下的哈希目录（AutoDL Art 实例会挂载）
SRC_ROOT=/.autodl

# 模型文件名 → 公共库搜索（按文件名模糊匹配）
link_if_exists() {
    local fname="$1" dest="$2"
    # 搜索公共库中的模型文件
    local found=$(find $SRC_ROOT -maxdepth 4 -name "$fname" 2>/dev/null | head -1)
    if [ -n "$found" ]; then
        ln -sf "$found" "$dest"
        echo "✅ 软链: $fname -> $dest"
        return 0
    fi
    return 1
}

# 2. 核心模型（U04 工作流必需）
link_if_exists "minimax_h3_ref2va_int8_convrot.safetensors" "$MODELS/diffusion_models/minimax/minimax_h3_ref2va_int8_convrot.safetensors" || \
    echo "⚠️ ref2va 模型未在公共库找到（需手动下载到 $MODELS/diffusion_models/minimax/）"

link_if_exists "qwen3vl_32b_minimax_h3_int8_convrot.safetensors" "$MODELS/text_encoders/qwen3vl_32b_minimax_h3_int8_convrot.safetensors" || \
    echo "⚠️ qwen3vl 模型未在公共库找到"

link_if_exists "minimax_h3_video_vae_fp16.safetensors" "$MODELS/vae/minimax_h3_video_vae_fp16.safetensors" || \
    echo "⚠️ 视频VAE未找到"

link_if_exists "minimax_h3_audio_vae_fp32.safetensors" "$MODELS/vae/minimax_h3_audio_vae_fp32.safetensors" || \
    echo "⚠️ 音频VAE未找到"

echo "模型软链完成。未找到的模型请从 HuggingFace MiniMaxAI/MiniMax-H3 下载："
echo "  https://huggingface.co/MiniMaxAI/MiniMax-H3"
