# Simple Backend API

A simple Express.js backend API with a `/sayHello` route that returns a JSON response.

## Features

- Single GET endpoint `/sayHello` that returns `{ "message": "Hello User" }`
- Runs on port 80
- Automated deployment via GitHub Actions
- Health check endpoint at `/health`

## Project Structure

```
simple-backend-api/
├── server.js              # Main server file
├── package.json           # Node.js dependencies
├── package-lock.json      # Locked dependency versions
├── deploy.sh              # Deployment script (optional)
├── .github/
│   └── workflows/
│       └── deploy.yml     # GitHub Actions workflow
└── README.md              # This file
```

## Local Development

### Prerequisites

- Node.js (v14 or higher)
- npm

### Installation

1. Clone the repository:
```bash
git clone <your-repo-url>
cd simple-backend-api
```

2. Install dependencies:
```bash
npm install
```

3. Start the server:
```bash
npm start
```

Note: Running on port 80 requires root/sudo privileges on Linux/macOS. For local development, you may want to change the port in `server.js` to 3000 or another non-privileged port.

### Testing

Test the API endpoint:
```bash
curl http://localhost:80/sayHello
```

Expected response:
```json
{
  "message": "Hello User"
}
```

## Deployment

### GitHub Actions Setup

The project includes a GitHub Actions workflow that automatically deploys to a VM on every push to `main` or `master` branch.

#### Required GitHub Secrets

Configure the following secrets in your GitHub repository (Settings > Secrets and variables > Actions):

1. **VM_HOST**: The IP address or hostname of your VM
   - Example: `<VM_IP>`

2. **VM_USERNAME**: SSH username for the VM
   - Example: `azureuser`

3. **VM_SSH_KEY**: Private SSH key for authentication
   - Generate an SSH key pair if you don't have one:
     ```bash
     ssh-keygen -t rsa -b 4096 -C "your_email@example.com"
     ```
   - Add the public key to the VM's `~/.ssh/authorized_keys`
   - Add the private key content to the GitHub secret

#### SSH Key Setup on VM

1. Connect to your VM:
```bash
ssh azureuser@<VM_IP>
```

2. Ensure SSH key authentication is set up:
```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
# Add your public key to ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

3. Install Node.js on the VM (if not already installed):
```bash
# For Ubuntu/Debian
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Verify installation
node --version
npm --version
```

4. Ensure the VM user can use sudo (for port 80):
```bash
# The azureuser should be able to run sudo commands
# This is typically configured in /etc/sudoers
```

### Deployment Process

The GitHub Actions workflow:

1. **Checks out the code** from the repository
2. **Sets up Node.js** environment
3. **Installs dependencies** locally (for validation)
4. **Creates a deployment package** (tar.gz) with necessary files
5. **Copies the package** to the VM via SCP
6. **Extracts and deploys** on the VM:
   - Creates/updates the app directory
   - Installs production dependencies
   - Stops any existing server instance
   - Configures port 80 access (using setcap or sudo)
   - Starts the server
   - Verifies the server is running
   - Tests the `/sayHello` endpoint

### Manual Deployment (Alternative)

If you need to deploy manually:

1. Copy files to VM:
```bash
scp -r * azureuser@<VM_IP>:/home/azureuser/app
```

2. SSH into VM:
```bash
ssh azureuser@<VM_IP>
cd /home/azureuser/app
```

3. Install dependencies and start:
```bash
npm ci --production
sudo setcap 'cap_net_bind_service=+ep' $(which node)
node server.js
```

Or use sudo:
```bash
sudo node server.js
```

## Verification

After deployment, verify the API is running:

```bash
# From the VM
curl http://localhost:80/sayHello

# From external machine
curl http://<VM_IP>/sayHello
```

Expected response:
```json
{
  "message": "Hello User"
}
```

## Port 80 Configuration

Running on port 80 (HTTP) requires elevated privileges. The deployment script handles this by:

1. **First attempt**: Using `setcap` to grant the Node.js binary the capability to bind to privileged ports without root
2. **Fallback**: Using `sudo` to run the server with root privileges

### Security Considerations

- Running with sudo grants the process root privileges
- For production, consider using a reverse proxy (nginx) in front of the Node.js app
- Alternatively, run the app on a non-privileged port (e.g., 3000) and use iptables to forward port 80

## Troubleshooting

### Server won't start on port 80

**Issue**: `EACCES: permission denied, bind 0.0.0.0:80`

**Solutions**:
1. Ensure `setcap` is configured: `sudo setcap 'cap_net_bind_service=+ep' $(which node)`
2. Use sudo: `sudo node server.js`
3. Check if port 80 is already in use: `sudo netstat -tulpn | grep :80`

### SSH Connection Issues

**Issue**: Cannot connect to VM via SSH

**Solutions**:
1. Verify SSH key is correctly added to GitHub secrets
2. Check VM firewall allows SSH (port 22)
3. Verify SSH key is in VM's `~/.ssh/authorized_keys`
4. Test SSH connection manually: `ssh -i ~/.ssh/your_key azureuser@<VM_IP>`

### GitHub Actions Workflow Fails

**Issue**: Deployment workflow fails

**Solutions**:
1. Check workflow logs in GitHub Actions tab
2. Verify all secrets are correctly configured
3. Ensure VM has Node.js installed
4. Check VM has sufficient disk space
5. Verify VM user has necessary permissions

### Endpoint Not Responding

**Issue**: API endpoint returns connection refused

**Solutions**:
1. Check if server is running: `ps aux | grep node`
2. Check server logs: `cat /home/azureuser/app/app.log`
3. Verify firewall allows port 80: `sudo ufw status`
4. Test locally on VM: `curl http://localhost:80/sayHello`

## Challenges Faced and Solutions

### Challenge 1: Port 80 Privileges

**Problem**: Node.js cannot bind to port 80 without root privileges by default.

**Solution**: 
- Implemented `setcap` to grant Node.js the capability to bind to privileged ports
- Added fallback to use `sudo` if setcap fails
- This allows the server to run on port 80 without requiring the entire process to run as root

### Challenge 2: Process Management

**Problem**: Need to ensure the server stays running and can be restarted on deployment.

**Solution**:
- Used `nohup` to run the server in the background
- Implemented process cleanup before starting new deployment
- Added verification steps to ensure server starts successfully

### Challenge 3: Automated Deployment

**Problem**: Setting up fully automated deployment without manual intervention on the VM.

**Solution**:
- Created GitHub Actions workflow that handles entire deployment process
- Used SCP to transfer files securely
- Implemented deployment script that runs entirely via SSH
- Added verification steps to confirm successful deployment

### Challenge 4: SSH Authentication

**Problem**: Securely storing and using SSH credentials in GitHub Actions.

**Solution**:
- Used GitHub Secrets to store VM host, username, and SSH key
- Secrets are encrypted and never exposed in logs
- Used dedicated SSH actions (appleboy/scp-action and appleboy/ssh-action) for secure file transfer and command execution

## License

ISC

## Author

Created for automated deployment demonstration.


## Documentation

Longer setup and deployment guides live in [`docs/`](docs):

- [QUICKSTART.md](docs/QUICKSTART.md): fastest path from clone to running server
- [GITHUB_SETUP.md](docs/GITHUB_SETUP.md): configuring the GitHub Actions deployment secrets
- [DEPLOYMENT_SUMMARY.md](docs/DEPLOYMENT_SUMMARY.md): what gets deployed and where
- [CHECKLIST.md](docs/CHECKLIST.md): step-by-step verification after a deploy
- [VSCODE_GUIDE.md](docs/VSCODE_GUIDE.md): working on the project in VS Code

> Replace `<VM_IP>` and `<VM_USER>` in the docs with your own server details. Never commit real credentials or keys.
