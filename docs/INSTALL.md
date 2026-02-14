# Republic AI Testnet - Auto Installation Guide

This guide provides instructions for using the automated installation script for Republic AI testnet node on Ubuntu 22.04.

## Table of Contents

- [Overview](#overview)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [What the Script Does](#what-the-script-does)
- [Installation Steps](#installation-steps)
- [Post-Installation](#post-installation)
- [Troubleshooting](#troubleshooting)
- [Manual Installation](#manual-installation)
- [Credits](#credits)

---

## Overview

The `install.sh` script automates the complete installation process of a Republic AI testnet node on Ubuntu 22.04. It handles the GLIBC 2.38+ compatibility issue using the patchelf method, ensuring your system remains safe while running the required binary.

**Key Features:**
- Fully automated installation process
- Interactive configuration (node name and port prefix)
- GLIBC 2.39 isolated installation
- Automatic dependency management
- Systemd service setup
- Comprehensive error handling and logging

**Author:** github.com/zidanaetrna

---

## Prerequisites

### System Requirements

- **Operating System:** Ubuntu 22.04 LTS
- **Architecture:** x86_64 (amd64)
- **RAM:** Minimum 4GB (8GB recommended)
- **Storage:** Minimum 100GB SSD
- **Network:** Stable internet connection

### User Permissions

- Root or sudo access required
- User should be in sudoers group

### Port Availability

Ensure the following port ranges are available:
- P2P: XX656 (where XX is your chosen prefix)
- RPC: XX657
- gRPC: XX090
- API: XX317
- EVM RPC: XX545
- EVM WebSocket: XX546
- Prometheus: XX660
- Profiling: XX060

---

## Quick Start

### Download and Run

```bash
# Clone or download the repository
git clone https://github.com/zidanaetrna/republic-ai-testnet.git
cd republic-ai-testnet

# Make the script executable
chmod +x install.sh

# Run the installation script
./install.sh
```

### Interactive Prompts

The script will ask for:

1. **Node Name (Moniker):** Your validator/node identifier
   ```
   Example: MyRepublicNode
   ```

2. **Port Prefix:** A 2-digit number for port configuration
   ```
   Example: 36, 37, 38, 39
   Common: Use 36 if no conflicts exist
   ```

3. **Confirmation:** Review configuration before proceeding
   ```
   The script displays all settings and asks for final confirmation
   ```

---

## What the Script Does

### Automated Installation Steps

The script performs 14 automated steps:

#### Step 1: System Update and Dependencies
- Updates package lists
- Upgrades existing packages
- Installs: curl, git, jq, patchelf, wget

#### Step 2: GLIBC 2.39 Installation
- Downloads pre-built GLIBC 2.39
- Extracts to isolated location (/opt/glibc-2.39)
- Verifies installation
- Does NOT affect system GLIBC

#### Step 3: Go Installation
- Checks for existing Go installation
- Installs Go 1.22.5 if not present
- Configures environment variables
- Updates PATH

#### Step 4: Cosmovisor Installation
- Installs Cosmovisor for automatic upgrades
- Configures for Republic AI binary

#### Step 5: Republic Binary Setup
- Downloads republicd binary (v0.1.0)
- Patches with patchelf for GLIBC 2.39
- Moves to /usr/local/bin
- Verifies binary functionality

#### Step 6: Node Initialization
- Initializes node with chosen moniker
- Downloads genesis.json
- Verifies genesis hash
- Backs up existing data if present

#### Step 7: Cosmovisor Configuration
- Creates directory structure
- Copies binary to genesis folder
- Prepares for future upgrades

#### Step 8: Peer Configuration
- Configures persistent peers
- Connects to Republic AI testnet

#### Step 9: Port Configuration
- Applies custom port prefix
- Updates config.toml
- Updates app.toml
- Configures all service ports

#### Step 10: Gas and Pruning
- Sets minimum gas price: 250000000arai
- Configures custom pruning:
  - Keep recent: 100 blocks
  - Pruning interval: 19 blocks

#### Step 11: Environment Variables
- Saves REPUBLIC_HOME to .bash_profile
- Ensures persistence across sessions

#### Step 12: Systemd Service
- Creates republicd.service
- Configures Cosmovisor integration
- Sets restart policies
- Configures file limits

#### Step 13: Service Start
- Reloads systemd daemon
- Enables service on boot
- Starts the node

#### Step 14: Verification
- Checks service status
- Provides next steps
- Displays useful commands

---

## Installation Steps

### Step-by-Step Process

#### 1. Prepare Your Server

```bash
# Update system (optional, script does this)
sudo apt update && sudo apt upgrade -y

# Ensure you have sudo access
sudo -v
```

#### 2. Download the Script

```bash
# Option A: Clone repository
git clone https://github.com/zidanaetrna/republic-ai-testnet.git
cd republic-ai-testnet
chmod +x scripts/install.sh
./scripts/install.sh

# Option B: Download script directly
wget https://raw.githubusercontent.com/zidanaetrna/republic-ai-testnet/main/scripts/install.sh
chmod +x install.sh
./install.sh
```

#### 3. Run the Installation

```bash
./install.sh
```

#### 4. Provide Configuration

When prompted:

```
Enter your node name (moniker): YourNodeName
Enter port prefix (2-digit number, e.g., 36, 37, 38): 36
```

#### 5. Review and Confirm

The script displays:
```
=== Configuration Summary ===
Moniker:        YourNodeName
Chain ID:       raitestnet_77701-1
Home Directory: /home/user/.republicd
Port Prefix:    36
P2P Port:       36656
RPC Port:       36657
...
============================

Continue with installation? (y/n):
```

Type `y` and press Enter.

#### 6. Wait for Completion

The installation takes approximately 5-10 minutes depending on:
- Internet connection speed
- Server performance
- Download speeds

#### 7. Verify Installation

After completion, check the service:

```bash
sudo systemctl status republicd
```

Expected output:
```
● republicd.service - Republic AI Node
   Loaded: loaded
   Active: active (running)
```

---

## Post-Installation

### Check Node Status

#### View Logs

```bash
# Follow logs in real-time
sudo journalctl -u republicd -f -o cat

# View last 100 lines
sudo journalctl -u republicd -n 100 --no-pager
```

#### Check Sync Status

```bash
republicd status --home $HOME/.republicd 2>&1 | jq '.sync_info'
```

Look for:
- `catching_up: false` - Node is fully synced
- `catching_up: true` - Node is still syncing

#### Check Peers

```bash
# Using RPC (replace 36657 with your RPC port)
curl -s localhost:36657/net_info | jq '.result.n_peers'
```

### Create Wallet

After the node is running:

```bash
# Create new wallet
republicd keys add wallet --home $HOME/.republicd
```

**IMPORTANT:** Save the mnemonic phrase securely!

#### Import Existing Wallet

```bash
republicd keys add wallet --recover --home $HOME/.republicd
```

#### Check Wallet Address

```bash
republicd keys show wallet -a --home $HOME/.republicd
```

### Get Testnet Tokens

1. Join Republic AI Discord: https://discord.com/invite/therepublic
2. Navigate to faucet channel
3. Request tokens using your wallet address

### Check Balance

```bash
republicd query bank balances $(republicd keys show wallet -a --home $HOME/.republicd) --home $HOME/.republicd
```

### Create Validator

Wait until:
- Node is fully synced (`catching_up: false`)
- Wallet has sufficient tokens (minimum 1000 RAI)

```bash
republicd tx staking create-validator \
  --amount=1000000000000000000000arai \
  --pubkey=$(republicd comet show-validator --home $HOME/.republicd) \
  --moniker="YourNodeName" \
  --identity="" \
  --details="Your validator description" \
  --website="https://your-website.com" \
  --chain-id=raitestnet_77701-1 \
  --commission-rate="0.10" \
  --commission-max-rate="0.20" \
  --commission-max-change-rate="0.01" \
  --min-self-delegation="1" \
  --gas=auto \
  --gas-adjustment=1.5 \
  --gas-prices="250000000arai" \
  --from=wallet \
  --home $HOME/.republicd \
  -y
```

---

## Troubleshooting

### Service Not Starting

#### Check Service Status

```bash
sudo systemctl status republicd
```

#### Check Logs for Errors

```bash
sudo journalctl -u republicd -n 100 --no-pager
```

#### Common Issues

**GLIBC Error:**
```bash
# Verify patchelf settings
patchelf --print-interpreter /usr/local/bin/republicd
# Should output: /opt/glibc-2.39/lib/ld-linux-x86-64.so.2

patchelf --print-rpath /usr/local/bin/republicd
# Should output: /opt/glibc-2.39/lib
```

**Port Conflicts:**
```bash
# Check if ports are in use (replace 36656 with your port)
sudo lsof -i :36656
sudo netstat -tulpn | grep 36656
```

**Permission Issues:**
```bash
# Ensure correct ownership
sudo chown -R $USER:$USER $HOME/.republicd
```

### Node Not Syncing

#### Check Peers

```bash
curl -s localhost:36657/net_info | jq '.result.n_peers'
```

If peers = 0:
- Check firewall settings
- Verify P2P port is accessible
- Check peer configuration in config.toml

#### Reset Node (Last Resort)

```bash
# Stop service
sudo systemctl stop republicd

# Backup current data
mv $HOME/.republicd/data $HOME/.republicd/data_backup

# Re-initialize
republicd init YourNodeName --chain-id raitestnet_77701-1 --home $HOME/.republicd

# Download genesis again
curl -s https://raw.githubusercontent.com/RepublicAI/networks/main/testnet/genesis.json > $HOME/.republicd/config/genesis.json

# Restart service
sudo systemctl start republicd
```

### Binary Version Mismatch

```bash
# Check current version
republicd version

# If upgrade needed, download new binary
curl -L "https://media.githubusercontent.com/media/RepublicAI/networks/main/testnet/releases/NEW_VERSION/republicd-linux-amd64" -o republicd_new
chmod +x republicd_new

# Patch it
patchelf --set-interpreter /opt/glibc-2.39/lib/ld-linux-x86-64.so.2 republicd_new
patchelf --set-rpath /opt/glibc-2.39/lib republicd_new

# Replace binary
sudo systemctl stop republicd
sudo mv republicd_new /usr/local/bin/republicd
sudo systemctl start republicd
```

---

## Manual Installation

If you prefer manual installation or need to customize the process, please refer to the comprehensive manual installation guide:

**[Republic AI Testnet Node Installation Guide](https://github.com/coinsspor/Republic-AI-Testnet-Node-Installation-Guide-Ubuntu-22.04-Compatible)** by @coinsspor

The manual process gives you more control over:
- Custom directory locations
- Specific version selections
- Advanced configuration options
- Debugging during installation
- Understanding each step in detail

---

## Useful Commands

### Service Management

```bash
# Check status
sudo systemctl status republicd

# Start service
sudo systemctl start republicd

# Stop service
sudo systemctl stop republicd

# Restart service
sudo systemctl restart republicd

# View logs
sudo journalctl -u republicd -f -o cat

# View logs with timestamps
sudo journalctl -u republicd -f
```

### Node Operations

```bash
# Check sync status
republicd status --home $HOME/.republicd 2>&1 | jq '.sync_info'

# Get node ID
republicd comet show-node-id --home $HOME/.republicd

# Get validator info
republicd query staking validator $(republicd keys show wallet --bech val -a --home $HOME/.republicd) --home $HOME/.republicd
```

### Wallet Operations

```bash
# List all keys
republicd keys list --home $HOME/.republicd

# Show specific key
republicd keys show wallet --home $HOME/.republicd

# Get address
republicd keys show wallet -a --home $HOME/.republicd

# Get validator address
republicd keys show wallet --bech val -a --home $HOME/.republicd

# Check balance
republicd query bank balances $(republicd keys show wallet -a --home $HOME/.republicd) --home $HOME/.republicd
```

### Staking Operations

```bash
# Delegate tokens
republicd tx staking delegate <VALIDATOR_ADDRESS> <AMOUNT>arai \
  --from wallet --chain-id raitestnet_77701-1 \
  --gas auto --gas-adjustment 1.5 --gas-prices 250000000arai \
  --home $HOME/.republicd -y

# Unjail validator
republicd tx slashing unjail \
  --from wallet --chain-id raitestnet_77701-1 \
  --gas auto --gas-adjustment 1.5 --gas-prices 250000000arai \
  --home $HOME/.republicd -y

# Withdraw rewards
republicd tx distribution withdraw-all-rewards \
  --from wallet --chain-id raitestnet_77701-1 \
  --gas auto --gas-adjustment 1.5 --gas-prices 250000000arai \
  --home $HOME/.republicd -y
```

---

## Network Information

### Chain Details

| Property | Value |
|----------|-------|
| Chain ID | `raitestnet_77701-1` |
| EVM Chain ID | `77701` |
| Denom | `arai` (base), `RAI` (display) |
| Decimals | `18` |
| Min Gas Price | `250000000arai` |
| Binary Version | `v0.1.0` |

### Public Endpoints

| Service | URL |
|---------|-----|
| Cosmos RPC | https://rpc.republicai.io |
| REST API | https://rest.republicai.io |
| gRPC | grpc.republicai.io:443 |
| EVM JSON-RPC | https://evm-rpc.republicai.io |

---

## Credits

- **Script Author:** github.com/zidanaetrna
- **Manual Installation Reference:** This automated script is based on the manual installation guide by [@coinsspor](https://github.com/coinsspor/Republic-AI-Testnet-Node-Installation-Guide-Ubuntu-22.04-Compatible)
- **GLIBC 2.39 Fix:** [@coinsspor](https://github.com/coinsspor)
- **Republic AI Team:** For the testnet infrastructure
- **Community:** For testing and feedback

---

## Resources

- **Official GitHub:** https://github.com/RepublicAI/networks
- **Discord:** https://discord.com/invite/therepublic
- **Script Repository:** https://github.com/zidanaetrna/republic-ai-testnet
- **Issues:** https://github.com/RepublicAI/networks/issues

---

## License

This project is licensed under the MIT License - see the [LICENSE](../LICENSE) file for details.

This installation script is provided as-is for the Republic AI testnet community. Use at your own risk.

---

Last updated: February 2026
