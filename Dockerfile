# H3 ComfyUI 镜像（AutoDL Art 发布用）
# 基于现有实例 785995070f4d 的完整环境：ComfyUI + MiniMax H3 全套 + 加速插件

FROM nvidia/cuda:12.1.0-cudnn8-devel-ubuntu22.04

ENV DEBIAN_FRONTEND=noninteractive
ENV PATH=/root/miniconda3/bin:$PATH

# 1. 基础工具
RUN apt-get update && apt-get install -y --no-install-recommends \
    git wget curl vim unzip zip \
    && rm -rf /var/lib/apt/lists/*

# 2. Miniconda
RUN wget -q https://mirrors.tuna.tsinghua.edu.cn/anaconda/miniconda/Miniconda3-latest-Linux-x86_64.sh -O /tmp/miniconda.sh \
    && bash /tmp/miniconda.sh -b -p /root/miniconda3 \
    && rm /tmp/miniconda.sh

# 3. ComfyUI
RUN git clone --depth 1 https://github.com/comfyanonymous/ComfyUI.git /root/ComfyUI

# 4. 关键插件（U04 工作流依赖 + H3 加速生态）
RUN cd /root/ComfyUI/custom_nodes && \
    git clone --depth 1 https://github.com/rgthree/rgthree-comfy && \
    git clone --depth 1 https://github.com/evanspearman/ComfyMath && \
    git clone --depth 1 https://github.com/crystian/ComfyUI-Crystools && \
    git clone --depth 1 https://github.com/Suzie1/ComfyUI_Comfyroll_CustomNodes && \
    git clone --depth 1 https://github.com/kijai/ComfyUI-KJNodes && \
    git clone --depth 1 https://github.com/WhiteJade-Image/comfyui-WhiteJade-Image && \
    git clone --depth 1 https://github.com/xmarre/ComfyUI-Spectrum-MiniMax-H3 && \
    git clone --depth 1 https://github.com/NikoDemon80/ComfyUI-H3-Motion-Context && \
    git clone --depth 1 https://github.com/T8mars/comfyui-minimax-h3-audio-T8 && \
    git clone --depth 1 https://github.com/T8mars/comfyui-minimax-h3-blockcache-T8 && \
    git clone --depth 1 https://github.com/nkxx188/ComfyUI-MiniMaxH3-Easy

# 5. Python 依赖（阿里云源加速）
RUN pip config set global.index-url https://mirrors.aliyun.com/pypi/simple/ && \
    pip install --upgrade pip && \
    cd /root/ComfyUI && \
    grep -v "comfyui-frontend-package\|comfyui-workflow-templates" requirements.txt > /tmp/req.txt && \
    pip install -r /tmp/req.txt && \
    pip install torch torchvision torchaudio --index-url https://mirrors.aliyun.com/pytorch-wheels/cu121/

# 6. 启动脚本 + 模型软链脚本
COPY start.sh /root/start.sh
COPY link_models.sh /root/link_models.sh
RUN chmod +x /root/start.sh /root/link_models.sh

# 7. 工作流（U04 加速版等）
COPY workflows/ /root/ComfyUI/user/default/workflows/U视频-MINIMAX-H3/

EXPOSE 6006 6008 8443
CMD ["/root/start.sh"]
