# LLM + ROS 2 Jazzy (GPU-ready) + Interbotix ViperX-300S
# 使用 NVIDIA AI-IOT Transformers 映像 (基於 Ubuntu 24.04，支援 CUDA 13.0)
# 此映像為 ARM64 SBSA 架構 (適用於 Jetson Orin 等設備)
# 注意: Ubuntu 24.04 支援 ROS 2 Jazzy (不支援 Humble)
FROM ghcr.io/nvidia-ai-iot/transformers:r38.2.arm64-sbsa-cu130-24.04

# 設定環境變數
ENV DEBIAN_FRONTEND=noninteractive \
    TZ=Asia/Taipei \
    LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8 \
    ROS_DISTRO=jazzy \
    PIP_NO_CACHE_DIR=1 \
    PIP_BREAK_SYSTEM_PACKAGES=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    YOLO_CONFIG_DIR=/workspace/.ultralytics \
    ROS_DOMAIN_ID=15 \
    ROS_LOCALHOST_ONLY=0 \
    CUDA_HOME=/usr/local/cuda \
    PATH=/usr/local/cuda/bin:${PATH}

# 修復 HPC-X 庫衝突問題 - 從 LD_LIBRARY_PATH 中移除 HPC-X 路徑
# 這解決了 libucc.so.1 的 undefined symbol: ucs_config_doc_nop 錯誤
ENV LD_LIBRARY_PATH=/usr/local/cuda/lib64:/usr/local/cuda/targets/aarch64-linux/lib:/usr/lib/aarch64-linux-gnu:${LD_LIBRARY_PATH}

# 設定時區
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# 修復 HPC-X/UCC 庫衝突 - 移除或重命名有問題的庫
# 這解決了 PyTorch 導入時的 "undefined symbol: ucs_config_doc_nop" 錯誤
RUN if [ -d /opt/hpcx ]; then \
        echo "檢測到 HPC-X,正在處理庫衝突..."; \
        mv /opt/hpcx /opt/hpcx.backup || true; \
    fi

# 添加 ROS 2 apt repository 和金鑰
RUN apt-get update && apt-get install -y --no-install-recommends \
    gnupg2 \
    lsb-release \
    curl \
    ca-certificates \
    && curl -sSL https://raw.githubusercontent.com/ros/rosdistro/master/ros.key \
      -o /usr/share/keyrings/ros-archive-keyring.gpg \
    && echo "deb [arch=arm64 signed-by=/usr/share/keyrings/ros-archive-keyring.gpg] \
    http://packages.ros.org/ros2/ubuntu $(lsb_release -cs) main" \
      > /etc/apt/sources.list.d/ros2.list \
    && rm -rf /var/lib/apt/lists/*

# 基本工具與開發套件 (包含 GUI、多媒體、串口支援)
RUN apt-get update && apt-get install -y --no-install-recommends \
    git wget curl vim nano \
    locales \
    python3 \
    python3-pip \
    python3-dev \
    python3-zmq \
    build-essential cmake \
    software-properties-common \
    sudo \
    udev \
    usbutils \
    libasound2-dev \
    ffmpeg \
    libsm6 \
    libxext6 \
    libxrender-dev \
    libglib2.0-0 \
    unzip \
    qtbase5-dev \
    qtchooser \
    qt5-qmake \
    qtbase5-dev-tools \
    python3-pyqt5 \
    libxkbcommon-x11-0 \
    libxcb-icccm4 \
    libxcb-image0 \
    libxcb-keysyms1 \
    libxcb-randr0 \
    libxcb-render-util0 \
    libxcb-xinerama0 \
    libxcb-xinput0 \
    libxcb-xfixes0 \
    libxcb-shape0 \
    libxcb-shm0 \
    libxcb-sync1 \
    libxcb-xkb1 \
    libxcb1 \
    libx11-xcb1 \
    libdbus-1-3 \
    libfontconfig1 \
    libfreetype6 \
    x11-apps \
    x11-utils \
    x11-xserver-utils \
    mesa-utils \
    libgl1-mesa-dri \
    mesa-utils-extra \
    libglvnd0 \
    libgl1 \
    libglx0 \
    libegl1 \
    libgles2 \
    libosmesa6 \
    && locale-gen en_US en_US.UTF-8 \
    && update-locale LANG=en_US.UTF-8 LC_ALL=en_US.UTF-8 \
    && rm -rf /var/lib/apt/lists/*

# Install ROS 2 Jazzy Base and essential packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-jazzy-ros-base \
    ros-jazzy-rosbridge-server \
    ros-jazzy-rosapi \
    python3-colcon-common-extensions \
    python3-rosdep \
    python3-vcstool \
    python3-argcomplete \
    whiptail \
    iproute2 \
    ros-jazzy-tf2-ros \
    ros-jazzy-tf2-tools \
    ros-jazzy-tf-transformations \
    ros-jazzy-joint-state-publisher \
    ros-jazzy-robot-state-publisher \
    ros-jazzy-xacro \
    ros-jazzy-cv-bridge \
    ros-jazzy-image-transport \
    ros-jazzy-camera-calibration-parsers \
    ros-jazzy-camera-info-manager \
    && rm -rf /var/lib/apt/lists/*

# 安裝 MoveIt2 和相關依賴
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-jazzy-moveit \
    ros-jazzy-moveit-servo \
    ros-jazzy-moveit-ros-perception \
    ros-jazzy-graph-msgs \
    ros-jazzy-rviz-visual-tools \
    && rm -rf /var/lib/apt/lists/*

# 安裝 Intel RealSense SDK 2.0 依賴套件
# 注意: Ubuntu 24.04 尚未有官方 librealsense2 套件，需要從源碼編譯
RUN apt-get update && apt-get install -y --no-install-recommends \
    libusb-1.0-0-dev \
    libglfw3-dev \
    libssl-dev \
    pkg-config \
    git \
    cmake \
    && rm -rf /var/lib/apt/lists/*

# 從源碼編譯並安裝 librealsense2 和 pyrealsense2 Python 綁定
# ARM64 平台沒有預編譯的 pyrealsense2 wheel，必須從源碼編譯
RUN cd /tmp && \
    git clone https://github.com/IntelRealSense/librealsense.git && \
    cd librealsense && \
    git checkout v2.55.1 && \
    mkdir build && cd build && \
    cmake .. \
        -DBUILD_PYTHON_BINDINGS=ON \
        -DPYTHON_EXECUTABLE=/opt/venv/bin/python3 \
        -DPYTHON_INSTALL_DIR=/opt/venv/lib/python3.12/site-packages \
        -DCMAKE_BUILD_TYPE=Release \
        -DBUILD_EXAMPLES=OFF \
        -DBUILD_GRAPHICAL_EXAMPLES=OFF && \
    make -j$(nproc) && \
    make install && \
    ldconfig && \
    # 手動複製 Python 綁定到 venv
    cp Release/pyrealsense2*.so /opt/venv/lib/python3.12/site-packages/ && \
    # 清理編譯檔案以減少映像大小
    cd / && rm -rf /tmp/librealsense

# 設定 RealSense udev 規則 (手動創建)
RUN mkdir -p /etc/udev/rules.d && \
    echo '# Intel RealSense D400 系列' > /etc/udev/rules.d/99-realsense-libusb.rules && \
    echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="8086", ATTRS{idProduct}=="0ad1", MODE="0666", GROUP="plugdev"' >> /etc/udev/rules.d/99-realsense-libusb.rules && \
    echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="8086", ATTRS{idProduct}=="0ad2", MODE="0666", GROUP="plugdev"' >> /etc/udev/rules.d/99-realsense-libusb.rules && \
    echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="8086", ATTRS{idProduct}=="0ad3", MODE="0666", GROUP="plugdev"' >> /etc/udev/rules.d/99-realsense-libusb.rules && \
    echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="8086", ATTRS{idProduct}=="0ad4", MODE="0666", GROUP="plugdev"' >> /etc/udev/rules.d/99-realsense-libusb.rules && \
    echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="8086", ATTRS{idProduct}=="0b07", MODE="0666", GROUP="plugdev"' >> /etc/udev/rules.d/99-realsense-libusb.rules && \
    echo 'SUBSYSTEM=="usb", ATTRS{idVendor}=="8086", ATTRS{idProduct}=="0b3a", MODE="0666", GROUP="plugdev"' >> /etc/udev/rules.d/99-realsense-libusb.rules

# 安裝 RealSense ROS2 driver (如果可用，否則跳過)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-jazzy-realsense2-camera \
    ros-jazzy-realsense2-description \
    || echo "RealSense ROS2 套件不可用，稍後需要從源碼編譯" \
    && rm -rf /var/lib/apt/lists/*

# 安裝 Dynamixel SDK 和 ros2_control 相關套件 (Interbotix 需要)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-jazzy-dynamixel-sdk \
    ros-jazzy-controller-manager \
    ros-jazzy-joint-state-broadcaster \
    ros-jazzy-joint-trajectory-controller \
    ros-jazzy-ros2-control \
    ros-jazzy-ros2-controllers \
    && rm -rf /var/lib/apt/lists/*

# 安裝 AprilTag 相關套件 (用於視覺定位)
RUN apt-get update && apt-get install -y --no-install-recommends \
    ros-jazzy-apriltag \
    ros-jazzy-image-transport \
    ros-jazzy-cv-bridge \
    ros-jazzy-image-geometry \
    libfreeimage-dev \
    && rm -rf /var/lib/apt/lists/*

# Initialize rosdep database
RUN rosdep init 2>/dev/null || true && rosdep update

# Use bash for subsequent RUN commands so we can 'source'
SHELL ["/bin/bash", "-lc"]

# Python dependencies
# 注意: nvcr.io/nvidia/pytorch 已包含 PyTorch, torchvision, numpy 等基礎套件
# 檢查已安裝的套件版本
RUN python3 -c "import torch; print(f'PyTorch: {torch.__version__}')" && \
    python3 -c "import numpy; print(f'NumPy: {numpy.__version__}')" || true

# 手動移除 distutils 安裝的 transforms3d (避免衝突)
RUN rm -rf /usr/local/lib/python3.*/dist-packages/transforms3d* \
           /usr/lib/python3/dist-packages/transforms3d* \
           /usr/local/lib/python3.*/site-packages/transforms3d* 2>/dev/null || true

# 安裝額外的 Python 套件
RUN pip3 install --no-cache-dir \
    'transformers>=4.30.0' \
    'accelerate>=0.20.0' \
    'soundfile>=0.12.0' \
    'ultralytics>=8.0.0' \
    'sentencepiece>=0.1.99' \
    'protobuf>=3.20.0' \
    'fastapi>=0.100.0' \
    'uvicorn[standard]>=0.23.0' \
    'gradio>=4.0.0' \
    'modern_robotics>=1.0.0' \
    'pyserial>=3.5' \
    'urchin>=0.0.27' \
    'transforms3d>=0.4.2' \
    'opencv-python>=4.8.0' \
    'scipy>=1.10.0' \
    'bitsandbytes'

# 設定 udev 規則 (為 Dynamixel U2D2)
RUN echo '# Dynamixel U2D2 (FTDI USB-Serial)' > /etc/udev/rules.d/99-interbotix.rules && \
    echo 'SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", MODE="0666"' >> /etc/udev/rules.d/99-interbotix.rules && \
    echo 'SUBSYSTEM=="tty", ATTRS{idVendor}=="0403", ATTRS{idProduct}=="6014", MODE="0666", GROUP="dialout"' >> /etc/udev/rules.d/99-interbotix.rules

# 將 root 用戶加入 dialout 組 (允許訪問串口設備)
RUN usermod -aG dialout root

# 驗證 CUDA 和 GPU 可用性
RUN echo '#!/bin/bash\n\
echo "=== GPU 資訊 ==="\n\
nvidia-smi 2>/dev/null || echo "nvidia-smi 不可用"\n\
echo ""\n\
echo "=== CUDA 版本 ==="\n\
nvcc --version 2>/dev/null || echo "CUDA 編譯器未安裝"\n\
echo ""\n\
echo "=== cuDNN 和 TensorRT ==="\n\
dpkg -l | grep -E "cuda|cudnn|tensorrt|nvinfer" | grep "^ii"\n\
echo ""\n\
echo "=== Python GPU 測試 ==="\n\
python3 -c "import torch; print(f\"PyTorch: {torch.__version__}\"); print(f\"CUDA 可用: {torch.cuda.is_available()}\"); print(f\"GPU 數量: {torch.cuda.device_count()}\"); print(f\"GPU 名稱: {torch.cuda.get_device_name(0) if torch.cuda.is_available() else '\''N/A'\''}\")" 2>/dev/null || echo "PyTorch GPU 測試失敗"\n\
' > /usr/local/bin/check-gpu && chmod +x /usr/local/bin/check-gpu


WORKDIR /workspace

# Copy entire project into the image
COPY . /workspace

# Bootstrap a ros2_ws (non-fatal if empty)
RUN mkdir -p /workspace/ros2_ws/src && \
    source /opt/ros/${ROS_DISTRO}/setup.bash && \
    cd /workspace/ros2_ws && colcon build --symlink-install || true

# 預設進入容器後 source ROS2 & workspace
RUN echo "source /opt/ros/jazzy/setup.bash" >> /root/.bashrc && \
    echo "if [ -f /workspace/ros2_ws/install/setup.bash ]; then source /workspace/ros2_ws/install/setup.bash; fi" >> /root/.bashrc && \
    echo "export PS1='\\u@\\h:\\w# '" >> /root/.bashrc && \
    echo "# 設定 GPU 環境變數 (for RViz and OpenGL)" >> /root/.bashrc && \
    echo "export LIBGL_ALWAYS_INDIRECT=0" >> /root/.bashrc && \
    echo "export __GLX_VENDOR_LIBRARY_NAME=nvidia" >> /root/.bashrc && \
    echo "# 檢查是否為 SSH X11 forwarding" >> /root/.bashrc && \
    echo 'if [[ "$DISPLAY" == localhost:* ]]; then' >> /root/.bashrc && \
    echo '  export LIBGL_ALWAYS_INDIRECT=1' >> /root/.bashrc && \
    echo 'fi' >> /root/.bashrc && \
    echo "echo '================================='" >> /root/.bashrc && \
    echo "echo 'ROS2 Jazzy + NVIDIA GPU + ViperX-300S 環境已就緒!'" >> /root/.bashrc && \
    echo "echo '================================='" >> /root/.bashrc && \
    echo "echo '執行 check-gpu 檢查 GPU 狀態'" >> /root/.bashrc && \
    echo "echo '執行 nvidia-smi 監控 GPU 資源'" >> /root/.bashrc && \
    echo "echo '================================='" >> /root/.bashrc

# Ensure login shells also load .bashrc (for docker exec -it bash -l)
RUN printf '%s\n' "if [ -f ~/.bashrc ]; then" \
    ". ~/.bashrc" \
    "fi" > /root/.bash_profile

# Keep container alive for interactive work
CMD ["sleep", "infinity"]
