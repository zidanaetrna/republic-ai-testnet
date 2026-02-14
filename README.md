# Republic AI Testnet Node - Automated Installation

Automated installation script for Republic AI testnet node on Ubuntu 22.04, featuring GLIBC 2.38+ compatibility fix.

```
   ___    ______ ______ ____   _   __ ___    
  /   |  / ____/_  __// __ \ / | / //   |   
 / /| | / __/   / /  / /_/ //  |/ // /| |   
/ ___ |/ /___  / /  / _, _// /|  // ___ |   
/_/  |_/_____/ /_/  /_/ |_|/_/ |_//_/  |_|   
```

## Quick Start

```bash
# Clone the repository
git clone https://github.com/zidanaetrna/republic-ai-testnet.git
cd republic-ai-testnet

# Make the script executable
chmod +x scripts/install.sh

# Run the installation
./scripts/install.sh
```

The script will prompt you for:
- Node name (moniker)
- Port prefix (2-digit number)

Then it will automatically install and configure everything.

## Features

- **Fully Automated**: One-command installation process
- **Interactive Setup**: Prompts for essential configuration
- **GLIBC 2.39 Fix**: Handles Ubuntu 22.04 compatibility automatically
- **Safe Installation**: Isolated GLIBC installation, no system modifications
- **Comprehensive Logging**: Colored output with progress tracking
- **Error Handling**: Built-in validation and error recovery
- **Systemd Integration**: Automatic service creation and startup

## What Gets Installed

The script automatically handles:

1. System dependencies (curl, git, jq, patchelf)
2. GLIBC 2.39 (isolated installation)
3. Go 1.22.5 (if not already installed)
4. Cosmovisor (for automatic upgrades)
5. Republic AI binary (v0.1.0, patched for GLIBC)
6. Node initialization and configuration
7. Systemd service setup

## Requirements

- **OS**: Ubuntu 22.04 LTS
- **Architecture**: x86_64 (amd64)
- **RAM**: Minimum 4GB (8GB recommended)
- **Storage**: Minimum 100GB SSD
- **Permissions**: Root or sudo access

## Documentation

- **[Installation Guide](docs/INSTALL.md)** - Comprehensive guide for automated installation
- **[Manual Installation Guide](https://github.com/coinsspor/Republic-AI-Testnet-Node-Installation-Guide-Ubuntu-22.04-Compatible)** - Step-by-step manual installation guide by @coinsspor

## Network Information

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

## Post-Installation

After installation completes:

### 1. Check Node Status

```bash
# View logs
sudo journalctl -u republicd -f -o cat

# Check sync status
republicd status --home $HOME/.republicd 2>&1 | jq '.sync_info'
```

### 2. Create Wallet

```bash
# Create new wallet
republicd keys add wallet --home $HOME/.republicd

# Or import existing wallet
republicd keys add wallet --recover --home $HOME/.republicd
```

### 3. Get Testnet Tokens

Join Discord and request tokens: https://discord.com/invite/therepublic

### 4. Create Validator

Wait for full sync, then:

```bash
republicd tx staking create-validator \
  --amount=1000000000000000000000arai \
  --pubkey=$(republicd comet show-validator --home $HOME/.republicd) \
  --moniker="YourNodeName" \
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

## Troubleshooting

### Service Not Starting

```bash
# Check service status
sudo systemctl status republicd

# View error logs
sudo journalctl -u republicd -n 100 --no-pager
```

### GLIBC Error

```bash
# Verify patchelf settings
patchelf --print-interpreter /usr/local/bin/republicd
# Should output: /opt/glibc-2.39/lib/ld-linux-x86-64.so.2
```

### Port Conflicts

```bash
# Check if port is in use (replace 36656 with your port)
sudo lsof -i :36656
```

For more troubleshooting help, see the [Installation Guide](docs/INSTALL.md).

## Repository Structure

```
republic-ai-testnet/
├── scripts/
│   ├── install.sh              # Automated installation script
│   └── README.md               # Scripts documentation
├── docs/
│   ├── INSTALL.md              # Automated installation guide
│   └── README.md               # Documentation overview
├── .gitignore                  # Git ignore rules
├── LICENSE                     # MIT License
└── README.md                   # This file
```

## Credits

- **Script Author**: [github.com/zidanaetrna](https://github.com/zidanaetrna)
- **Manual Installation Reference**: Based on the guide by [@coinsspor](https://github.com/coinsspor/Republic-AI-Testnet-Node-Installation-Guide-Ubuntu-22.04-Compatible)
- **GLIBC 2.39 Fix**: [@coinsspor](https://github.com/coinsspor)
- **Republic AI Team**: For the testnet infrastructure

## Resources

- **Official GitHub**: https://github.com/RepublicAI/networks
- **Discord**: https://discord.com/invite/therepublic
- **Documentation**: https://github.com/RepublicAI/networks/issues

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

**Note**: This installation script is provided as-is for the Republic AI testnet community. Use at your own risk.
