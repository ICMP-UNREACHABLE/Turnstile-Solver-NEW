FROM python:3.11-slim

WORKDIR /app

# 安装 Playwright / Patchright 浏览器运行所需的系统依赖
RUN apt-get update && apt-get install -y --no-install-recommends \
    wget \
    ca-certificates \
    fonts-liberation \
    libasound2 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libcups2 \
    libdbus-1-3 \
    libdrm2 \
    libgbm1 \
    libgtk-3-0 \
    libnspr4 \
    libnss3 \
    libx11-xcb1 \
    libxcomposite1 \
    libxdamage1 \
    libxfixes3 \
    libxrandr2 \
    xdg-utils \
    xvfb \
    xauth \
    && rm -rf /var/lib/apt/lists/*

# Docker 内 Firefox 沙盒需要 user namespace，容器默认 EPERM，禁用之
ENV MOZ_DISABLE_CONTENT_SANDBOX=1

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 安装 patchright chromium（默认浏览器之一，可通过 --browser_type 参数指定）
RUN python -m patchright install chromium

# 安装 camoufox 浏览器二进制（--browser_type camoufox 使用；x86_64 构建）
RUN python -m camoufox fetch

# Xvfb 需要 X11 unix socket 目录，slim 镜像里不存在会导致 xvfb-run 直接退出(exit 3)
RUN mkdir -p /tmp/.X11-unix && chmod 1777 /tmp/.X11-unix

COPY . .

EXPOSE 5072

# 默认启动参数（可根据需要调整 --browser_type、--thread、--proxy 等）
CMD ["xvfb-run", "--auto-servernum", "python", "api.py", "--host", "0.0.0.0", "--port", "5072", "--browser_type", "camoufox"]
