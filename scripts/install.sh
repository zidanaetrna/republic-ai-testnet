#!/bin/bash

#####################################################################
# Republic AI Testnet Node - Auto Installation Script
# Compatible with Ubuntu 22.04
# Includes GLIBC 2.38+ fix using patchelf method
#####################################################################

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Banner
echo -e "${GREEN}"
cat << "EOF"
   ___    ______ ______ ____   _   __ ___    
  /   |  / ____/_  __// __ \ / | / //   |   
 / /| | / __/   / /  / /_/ //  |/ // /| |   
/ ___ |/ /___  / /  / _, _// /|  // ___ |   
/_/  |_/_____/ /_/  /_/ |_|/_/ |_//_/  |_|   
                                             
Republic AI Testnet Node - Auto Installer
Ubuntu 22.04 Compatible | GLIBC 2.38+ Fix
GitHub: github.com/zidanaetrna

EOF
echo -e "${NC}"

#####################################################################
# Configuration Section
#####################################################################

log_info "Starting configuration..."

# Prompt for node name
read -p "Enter your node name (moniker): " MONIKER
if [ -z "$MONIKER" ]; then
    log_error "Moniker cannot be empty!"
    exit 1
fi

# Prompt for port prefix
read -p "Enter port prefix (2-digit number, e.g., 36, 37, 38): " PORT_PREFIX
if ! [[ "$PORT_PREFIX" =~ ^[0-9]{2}$ ]]; then
    log_error "Port prefix must be a 2-digit number!"
    exit 1
fi

# Network configuration
CHAIN_ID="raitestnet_77701-1"
REPUBLIC_HOME="$HOME/.republicd"
VERSION="v0.1.0"
GO_VERSION="1.22.5"

# Calculate ports from prefix
P2P_PORT="${PORT_PREFIX}656"
RPC_PORT="${PORT_PREFIX}657"
GRPC_PORT="${PORT_PREFIX}090"
API_PORT="${PORT_PREFIX}317"
PPROF_PORT="${PORT_PREFIX}060"
PROMETHEUS_PORT="${PORT_PREFIX}660"
EVM_RPC_PORT="${PORT_PREFIX}545"
EVM_WS_PORT="${PORT_PREFIX}546"

# Peers
PEERS="e281dc6e4ebf5e32fb7e6c4a111c06f02a1d4d62@3.92.139.74:26656,cfb2cb90a241f7e1c076a43954f0ee6d42794d04@54.173.6.183:26656,dc254b98cebd6383ed8cf2e766557e3d240100a9@54.227.57.160:26656"

log_success "Configuration completed!"
echo ""
echo "=== Configuration Summary ==="
echo "Moniker:        $MONIKER"
echo "Chain ID:       $CHAIN_ID"
echo "Home Directory: $REPUBLIC_HOME"
echo "Port Prefix:    $PORT_PREFIX"
echo "P2P Port:       $P2P_PORT"
echo "RPC Port:       $RPC_PORT"
echo "gRPC Port:      $GRPC_PORT"
echo "API Port:       $API_PORT"
echo "EVM RPC Port:   $EVM_RPC_PORT"
echo "EVM WS Port:    $EVM_WS_PORT"
echo "=============================="
echo ""

read -p "Continue with installation? (y/n): " CONFIRM
if [[ ! "$CONFIRM" =~ ^[Yy]$ ]]; then
    log_warning "Installation cancelled by user."
    exit 0
fi

#####################################################################
# Step 1: Update System and Install Dependencies
#####################################################################

log_info "Step 1/14: Updating system and installing dependencies..."
sudo apt update && sudo apt upgrade -y
sudo apt install -y curl git jq patchelf wget
log_success "Dependencies installed!"

#####################################################################
# Step 2: Install GLIBC 2.39 (Isolated)
#####################################################################

log_info "Step 2/14: Installing GLIBC 2.39 (isolated)..."
cd $HOME

# Download pre-built GLIBC 2.39
if [ ! -f "glibc-2.39-ubuntu24.tar.gz" ]; then
    wget -O glibc-2.39-ubuntu24.tar.gz https://raw.githubusercontent.com/coinsspor/coinsspor/main/glibc-2.39-ubuntu24.tar.gz
fi

# Extract
tar -xzvf glibc-2.39-ubuntu24.tar.gz

# Move to /opt (isolated location)
sudo mkdir -p /opt/glibc-2.39/lib
sudo mv glibc-transfer/* /opt/glibc-2.39/lib/

# Verify
GLIBC_VERSION=$(/opt/glibc-2.39/lib/ld-linux-x86-64.so.2 --version | head -n1)
log_success "GLIBC 2.39 installed: $GLIBC_VERSION"

# Cleanup
rm -rf glibc-transfer glibc-2.39-ubuntu24.tar.gz

#####################################################################
# Step 3: Install Go (if not installed)
#####################################################################

log_info "Step 3/14: Checking Go installation..."
if ! command -v go &> /dev/null; then
    log_info "Go not found. Installing Go ${GO_VERSION}..."
    cd $HOME
    wget "https://golang.org/dl/go${GO_VERSION}.linux-amd64.tar.gz"
    sudo rm -rf /usr/local/go
    sudo tar -C /usr/local -xzf "go${GO_VERSION}.linux-amd64.tar.gz"
    rm "go${GO_VERSION}.linux-amd64.tar.gz"
    
    # Add to profile if not already there
    if ! grep -q "export GOROOT=/usr/local/go" $HOME/.bash_profile; then
        echo 'export GOROOT=/usr/local/go' >> $HOME/.bash_profile
        echo 'export GOPATH=$HOME/go' >> $HOME/.bash_profile
        echo 'export GO111MODULE=on' >> $HOME/.bash_profile
        echo 'export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin' >> $HOME/.bash_profile
    fi
    
    source $HOME/.bash_profile
    log_success "Go ${GO_VERSION} installed!"
else
    log_success "Go already installed: $(go version)"
fi

#####################################################################
# Step 4: Install Cosmovisor
#####################################################################

log_info "Step 4/14: Installing Cosmovisor..."
if ! command -v cosmovisor &> /dev/null; then
    export PATH=$PATH:/usr/local/go/bin:$HOME/go/bin
    go install cosmossdk.io/tools/cosmovisor/cmd/cosmovisor@latest
    log_success "Cosmovisor installed!"
else
    log_success "Cosmovisor already installed!"
fi

#####################################################################
# Step 5: Download and Patch Republic Binary
#####################################################################

log_info "Step 5/14: Downloading and patching Republic binary..."
cd $HOME

# Download binary
curl -L "https://media.githubusercontent.com/media/RepublicAI/networks/main/testnet/releases/${VERSION}/republicd-linux-amd64" -o republicd
chmod +x republicd

# Patch binary to use GLIBC 2.39
patchelf --set-interpreter /opt/glibc-2.39/lib/ld-linux-x86-64.so.2 republicd
patchelf --set-rpath /opt/glibc-2.39/lib republicd

# Move to bin
sudo mv republicd /usr/local/bin/republicd

# Test
REPUBLICD_VERSION=$(republicd version 2>&1 || echo "unknown")
log_success "Republic binary installed: $REPUBLICD_VERSION"

#####################################################################
# Step 6: Initialize Node
#####################################################################

log_info "Step 6/14: Initializing node..."

# Remove old data if exists
if [ -d "$REPUBLIC_HOME" ]; then
    log_warning "Existing Republic home directory found. Backing up..."
    mv $REPUBLIC_HOME ${REPUBLIC_HOME}_backup_$(date +%Y%m%d_%H%M%S)
fi

# Initialize
republicd init $MONIKER --chain-id $CHAIN_ID --home $REPUBLIC_HOME

# Download genesis
curl -s https://raw.githubusercontent.com/RepublicAI/networks/main/testnet/genesis.json > $REPUBLIC_HOME/config/genesis.json

# Verify genesis
GENESIS_HASH=$(sha256sum $REPUBLIC_HOME/config/genesis.json | awk '{print $1}')
log_success "Node initialized! Genesis hash: $GENESIS_HASH"

#####################################################################
# Step 7: Setup Cosmovisor
#####################################################################

log_info "Step 7/14: Setting up Cosmovisor..."

# Create directories
mkdir -p $REPUBLIC_HOME/cosmovisor/genesis/bin
mkdir -p $REPUBLIC_HOME/cosmovisor/upgrades

# Copy binary
cp /usr/local/bin/republicd $REPUBLIC_HOME/cosmovisor/genesis/bin/

log_success "Cosmovisor configured!"

#####################################################################
# Step 8: Configure Peers
#####################################################################

log_info "Step 8/14: Configuring peers..."
sed -i "s/^persistent_peers *=.*/persistent_peers = \"$PEERS\"/" $REPUBLIC_HOME/config/config.toml
log_success "Peers configured!"

#####################################################################
# Step 9: Configure Custom Ports
#####################################################################

log_info "Step 9/14: Configuring custom ports..."

# config.toml
sed -i "s|laddr = \"tcp://0.0.0.0:26656\"|laddr = \"tcp://0.0.0.0:$P2P_PORT\"|" $REPUBLIC_HOME/config/config.toml
sed -i "s|laddr = \"tcp://127.0.0.1:26657\"|laddr = \"tcp://127.0.0.1:$RPC_PORT\"|" $REPUBLIC_HOME/config/config.toml
sed -i "s|pprof_laddr = \"localhost:6060\"|pprof_laddr = \"localhost:$PPROF_PORT\"|" $REPUBLIC_HOME/config/config.toml
sed -i "s|prometheus_listen_addr = \":26660\"|prometheus_listen_addr = \":$PROMETHEUS_PORT\"|" $REPUBLIC_HOME/config/config.toml

# app.toml
sed -i "s|address = \"tcp://localhost:1317\"|address = \"tcp://localhost:$API_PORT\"|" $REPUBLIC_HOME/config/app.toml
sed -i "s|address = \"localhost:9090\"|address = \"localhost:$GRPC_PORT\"|" $REPUBLIC_HOME/config/app.toml
sed -i "s|address = \"127.0.0.1:8545\"|address = \"127.0.0.1:$EVM_RPC_PORT\"|" $REPUBLIC_HOME/config/app.toml
sed -i "s|ws-address = \"127.0.0.1:8546\"|ws-address = \"127.0.0.1:$EVM_WS_PORT\"|" $REPUBLIC_HOME/config/app.toml

log_success "Custom ports configured!"

#####################################################################
# Step 10: Configure Gas Price and Pruning
#####################################################################

log_info "Step 10/14: Configuring gas price and pruning..."

# Set minimum gas price
sed -i 's/minimum-gas-prices = "0arai"/minimum-gas-prices = "250000000arai"/' $REPUBLIC_HOME/config/app.toml

# Configure pruning
sed -i -e 's|^pruning *=.*|pruning = "custom"|' \
  -e 's|^pruning-keep-recent *=.*|pruning-keep-recent = "100"|' \
  -e 's|^pruning-keep-every *=.*|pruning-keep-every = "0"|' \
  -e 's|^pruning-interval *=.*|pruning-interval = "19"|' \
  $REPUBLIC_HOME/config/app.toml

log_success "Gas price and pruning configured!"

#####################################################################
# Step 11: Save Environment Variables
#####################################################################

log_info "Step 11/14: Saving environment variables..."

# Add to bash_profile if not already there
if ! grep -q "export REPUBLIC_HOME=" $HOME/.bash_profile; then
    echo "export REPUBLIC_HOME=$REPUBLIC_HOME" >> $HOME/.bash_profile
fi

source $HOME/.bash_profile
log_success "Environment variables saved!"

#####################################################################
# Step 12: Create Systemd Service
#####################################################################

log_info "Step 12/14: Creating systemd service..."

COSMOVISOR_PATH=$(which cosmovisor)

sudo tee /etc/systemd/system/republicd.service > /dev/null << EOF
[Unit]
Description=Republic AI Node
After=network-online.target

[Service]
User=$USER
ExecStart=$COSMOVISOR_PATH run start --home $REPUBLIC_HOME
Restart=on-failure
RestartSec=10
LimitNOFILE=65535
Environment="DAEMON_HOME=$REPUBLIC_HOME"
Environment="DAEMON_NAME=republicd"
Environment="DAEMON_ALLOW_DOWNLOAD_BINARIES=false"
Environment="DAEMON_RESTART_AFTER_UPGRADE=true"
Environment="UNSAFE_SKIP_BACKUP=true"

[Install]
WantedBy=multi-user.target
EOF

log_success "Systemd service created!"

#####################################################################
# Step 13: Enable and Start Service
#####################################################################

log_info "Step 13/14: Enabling and starting service..."

# Reload systemd
sudo systemctl daemon-reload

# Enable service
sudo systemctl enable republicd

# Start node
sudo systemctl start republicd

log_success "Service started!"

#####################################################################
# Step 14: Verification
#####################################################################

log_info "Step 14/14: Verifying installation..."

sleep 5

# Check service status
if sudo systemctl is-active --quiet republicd; then
    log_success "Service is running!"
else
    log_error "Service failed to start. Check logs with: sudo journalctl -u republicd -f"
fi

#####################################################################
# Installation Complete
#####################################################################

echo ""
echo -e "${GREEN}"
cat << "EOF"
========================================================
    Installation Complete!
    Republic AI Testnet Node is now running
========================================================
EOF
echo -e "${NC}"

echo ""
echo "=== Next Steps ==="
echo ""
echo "1. Check logs:"
echo "   sudo journalctl -u republicd -f -o cat"
echo ""
echo "2. Check sync status:"
echo "   republicd status --home $REPUBLIC_HOME 2>&1 | jq '.sync_info'"
echo ""
echo "3. Create wallet (after node is synced):"
echo "   republicd keys add wallet --home $REPUBLIC_HOME"
echo ""
echo "4. Get testnet tokens from Discord:"
echo "   https://discord.com/invite/therepublic"
echo ""
echo "5. Create validator (after synced and funded):"
echo "   See README.md for validator creation command"
echo ""
echo "=== Useful Commands ==="
echo ""
echo "Check service status:  sudo systemctl status republicd"
echo "Restart service:       sudo systemctl restart republicd"
echo "Stop service:          sudo systemctl stop republicd"
echo "View logs:             sudo journalctl -u republicd -f -o cat"
echo ""
echo "=== Port Configuration ==="
echo "P2P:        $P2P_PORT"
echo "RPC:        $RPC_PORT"
echo "gRPC:       $GRPC_PORT"
echo "API:        $API_PORT"
echo "EVM RPC:    $EVM_RPC_PORT"
echo "EVM WS:     $EVM_WS_PORT"
echo "Prometheus: $PROMETHEUS_PORT"
echo ""
echo -e "${GREEN}Happy validating! 🚀${NC}"
echo ""
