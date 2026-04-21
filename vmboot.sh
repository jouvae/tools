#!/usr/bin/env bash
set -e

echo "=============================="
echo "  JOUVAE VM BOOTSTRAP START  "
echo "=============================="

export DEBIAN_FRONTEND=noninteractive

# ------------------------------
# 1. SYSTEM UPDATE
# ------------------------------
echo "[1/8] Updating system..."
apt update -y && apt upgrade -y

# ------------------------------
# 2. BASE PACKAGES
# ------------------------------
echo "[2/8] Installing base packages..."
apt install -y \
  git curl wget unzip \
  build-essential \
  ca-certificates \
  gnupg \
  lsb-release \
  software-properties-common \
  tmux \
  nginx

# ------------------------------
# 3. CLEAN DOCKER STATE
# ------------------------------
echo "[3/8] Cleaning Docker repo conflicts..."
rm -f /etc/apt/sources.list.d/docker.*
rm -f /etc/apt/keyrings/docker.*

mkdir -p /etc/apt/keyrings

echo "[3.1] Installing Docker GPG key..."
curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
| gpg --dearmor -o /etc/apt/keyrings/docker.gpg

echo "[3.2] Adding Docker repo..."
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
> /etc/apt/sources.list.d/docker.list

apt update -y

echo "[3.3] Installing Docker..."
apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

systemctl enable docker
systemctl start docker

# ------------------------------
# 4. NODE.JS 20
# ------------------------------
echo "[4/8] Installing Node.js 20..."
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt install -y nodejs

# ------------------------------
# 5. GO INSTALL
# ------------------------------
echo "[5/8] Installing Go..."
GO_VERSION=1.22.5

wget -q https://go.dev/dl/go${GO_VERSION}.linux-amd64.tar.gz
rm -rf /usr/local/go
tar -C /usr/local -xzf go${GO_VERSION}.linux-amd64.tar.gz
rm go${GO_VERSION}.linux-amd64.tar.gz

echo 'export PATH=$PATH:/usr/local/go/bin' >> /etc/profile

# ------------------------------
# 6. DEV USER SETUP
# ------------------------------
echo "[6/8] Creating dev user..."
if ! id dev &>/dev/null; then
  adduser --disabled-password --gecos "" dev
fi

usermod -aG docker dev

# Prevent systemd user lingering issues
loginctl disable-linger dev || true

# ------------------------------
# 7. NGINX ENABLE
# ------------------------------
echo "[7/8] Enabling nginx..."
systemctl enable nginx
systemctl restart nginx

# ------------------------------
# 8. CLEANUP
# ------------------------------
echo "[8/8] Cleanup..."
apt autoremove -y
apt clean

echo "=============================="
echo "  BOOTSTRAP COMPLETE ✔️       "
echo "=============================="

echo ""
echo "Next steps:"
echo "  reboot"
echo "  docker version"
echo "  node -v"
echo "  go version"
echo ""

