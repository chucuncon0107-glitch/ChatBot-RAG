#!/bin/bash
set -e

echo "=================================================="
echo "   Cấu hình Tự động khởi động OpenNotebook        "
echo "=================================================="

# Thư mục đích cài đặt binary trong user space
LOCAL_BIN="/home/server/.local/bin"
LOCAL_NODE="/home/server/.local/node"
mkdir -p "$LOCAL_BIN"
mkdir -p "$LOCAL_NODE"

# Cập nhật PATH trong phiên chạy hiện tại
export PATH="$LOCAL_BIN:$LOCAL_NODE/bin:$PATH"

# 1. Cài đặt uv nếu chưa có
if ! command -v uv &> /dev/null; then
    echo "1. Đang cài đặt uv..."
    curl -LsSf https://astral.sh/uv/install.sh | sh
    if [ -f "$HOME/.local/bin/uv" ]; then
        cp "$HOME/.local/bin/uv" "$LOCAL_BIN/uv" 2>/dev/null || true
    elif [ -f "$HOME/.cargo/bin/uv" ]; then
        cp "$HOME/.cargo/bin/uv" "$LOCAL_BIN/uv"
    fi
else
    echo "1. uv đã được cài đặt."
fi

# 2. Cài đặt Node.js v22 (LTS) nếu chưa có
if ! command -v node &> /dev/null; then
    echo "2. Đang tải và cài đặt Node.js v22..."
    NODE_VERSION="v22.11.0"
    NODE_TAR="node-${NODE_VERSION}-linux-x64.tar.xz"
    curl -sSfL "https://nodejs.org/dist/${NODE_VERSION}/${NODE_TAR}" -o "/tmp/${NODE_TAR}"
    tar -xJf "/tmp/${NODE_TAR}" -C "$LOCAL_NODE" --strip-components=1
    rm "/tmp/${NODE_TAR}"
    echo "✓ Đã cài đặt Node.js thành công."
else
    echo "2. Node.js đã được cài đặt."
fi

# 3. Cài đặt SurrealDB v2.1.2 nếu chưa có
if ! command -v surreal &> /dev/null; then
    echo "3. Đang tải và cài đặt SurrealDB v2.1.2..."
    SURREAL_TAR="surreal-v2.1.2.linux-amd64.tgz"
    curl -sSfL "https://github.com/surrealdb/surrealdb/releases/download/v2.1.2/${SURREAL_TAR}" -o "/tmp/${SURREAL_TAR}"
    mkdir -p "/tmp/surreal_extract"
    tar -xzf "/tmp/${SURREAL_TAR}" -C "/tmp/surreal_extract"
    mv "/tmp/surreal_extract/surreal" "$LOCAL_BIN/surreal"
    rm -rf "/tmp/surreal_extract" "/tmp/${SURREAL_TAR}"
    echo "✓ Đã cài đặt SurrealDB thành công."
else
    echo "3. SurrealDB đã được cài đặt."
fi

# Xác minh các lệnh
echo "Xác minh các công cụ cài đặt:"
uv --version
node --version
npm --version
surreal version

# 4. Chuẩn bị file cấu hình .env
PROJECT_DIR="/home/server/Music/NotebookLM-main"
cd "$PROJECT_DIR"

if [ ! -f ".env" ]; then
    if [ -f "/home/server/Documents/NotebookLM-main/.env" ]; then
        echo "4. Đang copy file cấu hình .env từ Documents/NotebookLM-main..."
        cp /home/server/Documents/NotebookLM-main/.env .env
    else
        echo "4. Đang tạo file cấu hình .env từ .env.example..."
        cp .env.example .env
        RANDOM_KEY=$(openssl rand -hex 16 2>/dev/null || head -c 32 /dev/urandom | xxd -p -c 32 2>/dev/null || echo "random-secret-key-$(date +%s)")
        sed -i "s/OPEN_NOTEBOOK_ENCRYPTION_KEY=change-me-to-a-secret-string/OPEN_NOTEBOOK_ENCRYPTION_KEY=${RANDOM_KEY}/g" .env
        sed -i "s|SURREAL_URL=ws://surrealdb:8000/rpc|SURREAL_URL=ws://127.0.0.1:8000/rpc|g" .env
    fi
    echo "✓ Đã chuẩn bị file .env thành công."
else
    echo "4. File .env đã tồn tại."
fi

# 5. Cài đặt dependencies cho frontend
echo "5. Dependencies cho frontend đã được sao chép sẵn."
cd "$PROJECT_DIR/frontend"

# 6. Đăng ký systemd user service
echo "6. Đang đăng ký systemd user service..."
SYSTEMD_USER_DIR="$HOME/.config/systemd/user"
mkdir -p "$SYSTEMD_USER_DIR"

cp "$PROJECT_DIR/scripts/autostart/open-notebook.service" "$SYSTEMD_USER_DIR/open-notebook.service"

# Reload daemon và kích hoạt service
systemctl --user daemon-reload
systemctl --user enable open-notebook.service
systemctl --user restart open-notebook.service

echo "✓ Đã đăng ký và khởi động service thành công."

# 7. Đăng ký tự động mở trình duyệt khi đăng nhập giao diện (GUI)
echo "7. Đang cấu hình tự động mở trình duyệt khi đăng nhập..."
AUTOSTART_DIR="$HOME/.config/autostart"
mkdir -p "$AUTOSTART_DIR"
cp "$PROJECT_DIR/scripts/autostart/open-notebook.desktop" "$AUTOSTART_DIR/open-notebook.desktop"
chmod +x "$AUTOSTART_DIR/open-notebook.desktop"
echo "✓ Đã cấu hình tự động mở trình duyệt thành công."

# 8. Kích hoạt lingering để chạy service sau khi thoát terminal
echo "8. Đang thiết lập linger cho user để dịch vụ chạy ngầm khi log out..."
loginctl enable-linger server || echo "Lưu ý: Không thể chạy loginctl enable-linger, dịch vụ vẫn hoạt động khi bạn đang đăng nhập."

echo "=================================================="
echo "   Hoàn tất cài đặt!                             "
echo "   Trạng thái service:                           "
systemctl --user status open-notebook.service --no-pager | head -n 15
echo "=================================================="
