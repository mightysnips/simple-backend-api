# GitHub Repository Setup Guide

This guide walks you through setting up the GitHub repository and configuring GitHub Actions for automated deployment.

## Step 1: Create GitHub Repository

1. Go to [GitHub](https://github.com) and sign in
2. Click the "+" icon in the top right corner
3. Select "New repository"
4. Name your repository (e.g., `simple-backend-api`)
5. Set visibility to **Private**
6. **Do NOT** initialize with README, .gitignore, or license (we already have these)
7. Click "Create repository"

## Step 2: Initialize Local Git Repository

1. Open terminal in the project directory:
```bash
cd simple-backend-api
```

2. Initialize git repository:
```bash
git init
```

3. Add all files:
```bash
git add .
```

4. Commit files:
```bash
git commit -m "Initial commit: Simple backend API with deployment workflow"
```

5. Add remote repository (replace with your repo URL):
```bash
git remote add origin https://github.com/YOUR_USERNAME/simple-backend-api.git
```

6. Push to GitHub:
```bash
git branch -M main
git push -u origin main
```

## Step 3: Generate SSH Key for VM Access

1. Generate a new SSH key pair (if you don't have one for the VM):
```bash
ssh-keygen -t rsa -b 4096 -C "github-actions-deploy" -f ~/.ssh/vm_deploy_key
```

2. Copy the **public key** to your VM:
```bash
# Option 1: Use ssh-copy-id
ssh-copy-id -i ~/.ssh/vm_deploy_key.pub azureuser@20.51.236.86

# Option 2: Manual copy
cat ~/.ssh/vm_deploy_key.pub
# Then SSH into VM and add it to ~/.ssh/authorized_keys
```

3. Test SSH connection:
```bash
ssh -i ~/.ssh/vm_deploy_key azureuser@20.51.236.86
```

## Step 4: Configure GitHub Secrets

1. Go to your GitHub repository
2. Click on **Settings** (top menu)
3. Click on **Secrets and variables** > **Actions** (left sidebar)
4. Click **New repository secret**

Add the following secrets:

### Secret 1: VM_HOST
- **Name**: `VM_HOST`
- **Value**: `20.51.236.86`
- Click **Add secret**

### Secret 2: VM_USERNAME
- **Name**: `VM_USERNAME`
- **Value**: `azureuser`
- Click **Add secret**

### Secret 3: VM_SSH_KEY
- **Name**: `VM_SSH_KEY`
- **Value**: Copy the entire contents of your **private key**:
  ```bash
  cat ~/.ssh/vm_deploy_key
  ```
  Copy the entire output including `-----BEGIN OPENSSH PRIVATE KEY-----` and `-----END OPENSSH PRIVATE KEY-----`
- Click **Add secret**

## Step 5: Prepare VM

SSH into your VM and run the following:

```bash
ssh azureuser@20.51.236.86
```

### Install Node.js

```bash
# Update package list
sudo apt update

# Install Node.js 18.x
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Verify installation
node --version
npm --version
```

### Configure Sudo Access (if needed)

Ensure the azureuser can run sudo commands for port 80:

```bash
# Check if user is in sudo group
groups

# If not, add to sudo group (requires root/admin access)
sudo usermod -aG sudo azureuser
```

### Configure Firewall

Allow HTTP traffic on port 80:

```bash
# If using ufw
sudo ufw allow 80/tcp
sudo ufw allow 22/tcp  # SSH
sudo ufw status
```

## Step 6: Test Deployment

1. Make a small change to trigger the workflow:
```bash
# Edit server.js or any file
git add .
git commit -m "Test deployment"
git push
```

2. Go to GitHub repository > **Actions** tab
3. You should see the workflow running
4. Click on the workflow run to see logs
5. Wait for deployment to complete

## Step 7: Verify Deployment

1. Test the API endpoint:
```bash
curl http://20.51.236.86/sayHello
```

Expected response:
```json
{
  "message": "Hello User"
}
```

2. Check server status on VM:
```bash
ssh azureuser@20.51.236.86
ps aux | grep node
curl http://localhost:80/sayHello
```

## Troubleshooting

### Workflow Fails: SSH Connection Error

**Issue**: Cannot connect to VM

**Solutions**:
- Verify SSH key is correctly added to GitHub secrets
- Ensure public key is in VM's `~/.ssh/authorized_keys`
- Check VM firewall allows SSH (port 22)
- Test SSH connection manually: `ssh -i ~/.ssh/vm_deploy_key azureuser@20.51.236.86`

### Workflow Fails: Permission Denied on Port 80

**Issue**: Server cannot bind to port 80

**Solutions**:
- Ensure azureuser can use sudo
- Check if port 80 is already in use: `sudo netstat -tulpn | grep :80`
- Verify setcap is working: `sudo setcap 'cap_net_bind_service=+ep' $(which node)`

### Workflow Fails: Node.js Not Found

**Issue**: npm/node command not found on VM

**Solutions**:
- Install Node.js on VM (see Step 5)
- Verify Node.js is in PATH: `which node`
- Check Node.js version: `node --version`

### API Not Accessible from Internet

**Issue**: Cannot access API from external machines

**Solutions**:
- Check VM firewall: `sudo ufw status`
- Verify Azure/cloud provider security group allows port 80
- Test locally on VM: `curl http://localhost:80/sayHello`
- Check server is running: `ps aux | grep node`

## Security Best Practices

1. **Use Private Repository**: Keep the repository private to protect your code and secrets
2. **Rotate SSH Keys**: Regularly rotate SSH keys for security
3. **Limit Sudo Access**: Consider using specific sudo rules instead of full sudo access
4. **Monitor Logs**: Regularly check application and deployment logs
5. **Use Environment Variables**: Store sensitive configuration in environment variables
6. **Enable Firewall**: Ensure firewall is properly configured on the VM

## Next Steps

- Set up monitoring and logging
- Configure automatic SSL certificates (Let's Encrypt)
- Set up reverse proxy (nginx) for better security
- Implement health checks and automatic restarts
- Set up backup and recovery procedures

