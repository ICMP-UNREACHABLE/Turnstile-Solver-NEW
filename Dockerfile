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
    && rm -rf /var/lib/apt/lists/*

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# 安装 patchright chromium（README 中默认 --browser_type 为 chrome，如需使用 chromium 可通过参数或安装对应浏览器指定）
RUN python -m patchright install chromium

COPY . .

EXPOSE 5072

# 默认启动参数（可根据需要调整 --browser_type、--thread、--proxy 等）
CMD ["python", "api.py", "--host", "0.0.0.0", "--port", "5072", "--browser_type", "chromium"]
