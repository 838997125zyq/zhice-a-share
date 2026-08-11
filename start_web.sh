#!/bin/bash
# 智策 Web 启动脚本
# 用法: bash start_web.sh [port]
PORT=${1:-8460}
cd "$(dirname "$0")"

# 使用 /opt/tradingagents venv
VENV_PYTHON="/opt/tradingagents/bin/python"
if [ ! -f "$VENV_PYTHON" ]; then
    echo "❌ venv python not found: $VENV_PYTHON"
    exit 1
fi

# ── SSL 证书自动修复 ──────────────────────────────────────────
# Python.org 安装的 Python 在某些 macOS 版本上缺少根证书，
# 导致 urllib HTTPS 请求报 SSL: CERTIFICATE_VERIFY_FAILED。
# 自动检测并链接 certifi 证书包。
SSL_CERT_PATH="$("$VENV_PYTHON" -c "import ssl; print(ssl.get_default_verify_paths().openssl_cafile)" 2>/dev/null)"
if [ -n "$SSL_CERT_PATH" ] && [ ! -f "$SSL_CERT_PATH" ]; then
    CERTIFI_BUNDLE="$("$VENV_PYTHON" -c "import certifi; print(certifi.where())" 2>/dev/null)"
    if [ -n "$CERTIFI_BUNDLE" ] && [ -f "$CERTIFI_BUNDLE" ]; then
        echo "🔐 检测到 SSL 证书缺失，自动链接 certifi 证书包..."
        mkdir -p "$(dirname "$SSL_CERT_PATH")"
        ln -sf "$CERTIFI_BUNDLE" "$SSL_CERT_PATH" 2>/dev/null || {
            echo "⚠️  无法创建证书链接，尝试用环境变量绕过..."
            export SSL_CERT_FILE="$CERTIFI_BUNDLE"
        }
    fi
fi

echo "🚀 启动智策 Web 服务 (端口 $PORT)..."
echo "   前端页面: http://0.0.0.0:$PORT"
echo "   股票搜索: http://0.0.0.0:$PORT/api/search?keyword=茅台"
echo "   分析接口: http://0.0.0.0:$PORT/api/analyze?ticker=600519&date=2025-06-16"
echo ""
exec "$VENV_PYTHON" -m uvicorn webapp:app --host 0.0.0.0 --port "$PORT" --log-level info
