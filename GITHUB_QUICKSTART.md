# GitHub Setup - Quick Start

Follow these steps to push your project to GitHub and enable automatic deployment.

## Step 1: Create GitHub Repository

1. Go to [GitHub.com](https://github.com) and sign in
2. Click the **"+"** icon (top right) → **"New repository"**
3. Repository name: `simple-backend-api` (or any name you prefer)
4. Set visibility to **Private** (important!)
5. **DO NOT** check "Add a README file" (we already have one)
6. Click **"Create repository"**

## Step 2: Initialize Git and Push Code

Open PowerShell or VS Code Terminal in your project folder:

```powershell
# Navigate to project (if not already there)
cd C:\Users\Dharmi\OneDrive\Desktop\dharmichallenge

# Initialize git repository
git init

# Add all files
git add .

# Create first commit
git commit -m "Initial commit: Simple backend API with deployment workflow"

# Add your GitHub repository (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/simple-backend-api.git

# Rename branch to main
git branch -M main

# Push to GitHub (you'll be prompted for username and password/token)
git push -u origin main
```

**Note:** If you have 2FA enabled, you'll need a Personal Access Token instead of password:
- Go to GitHub → Settings → Developer settings → Personal access tokens → Tokens (classic)
- Generate new token with `repo` permissions
- Use the token as your password

## Step 3: Generate SSH Key for VM Deployment

```powershell
# Generate SSH key (press Enter to accept default location)
ssh-keygen -t rsa -b 4096 -C "github-actions-deploy" -f $env:USERPROFILE\.ssh\vm_deploy_key

# When prompted for passphrase, press Enter (no passphrase needed for automation)
```

**Copy the public key to your VM:**

```powershell
# Display the public key
Get-Content $env:USERPROFILE\.ssh\vm_deploy_key.pub

# Copy the output, then SSH into your VM and add it:
ssh azureuser@20.51.236.86
# Then on the VM, run:
mkdir -p ~/.ssh
echo "PASTE_YOUR_PUBLIC_KEY_HERE" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
chmod 700 ~/.ssh
exit
```

**Or use ssh-copy-id (if available on Windows):**
```powershell
# Install OpenSSH if needed, then:
type $env:USERPROFILE\.ssh\vm_deploy_key.pub | ssh azureuser@20.51.236.86 "cat >> ~/.ssh/authorized_keys"
```

## Step 4: Add GitHub Secrets

1. Go to your GitHub repository
2. Click **Settings** (top menu)
3. Click **Secrets and variables** → **Actions** (left sidebar)
4. Click **New repository secret**

Add these 3 secrets:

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
- **Value**: Copy the entire private key:
  ```powershell
  Get-Content $env:USERPROFILE\.ssh\vm_deploy_key
  ```
  Copy **everything** including:
  ```
  -----BEGIN OPENSSH PRIVATE KEY-----
  ...
  -----END OPENSSH PRIVATE KEY-----
  ```
- Click **Add secret**

## Step 5: Prepare VM (One-time setup)

SSH into your VM:

```powershell
ssh azureuser@20.51.236.86
```

Then run these commands on the VM:

```bash
# Update system
sudo apt update

# Install Node.js 18.x
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Verify installation
node --version
npm --version

# Configure firewall
sudo ufw allow 80/tcp
sudo ufw allow 22/tcp
sudo ufw status

# Exit VM
exit
```

## Step 6: Test Deployment

Make a small change and push to trigger deployment:

```powershell
# Make a small change (or just add a comment)
# Then:
git add .
git commit -m "Test deployment"
git push
```

1. Go to your GitHub repository
2. Click **Actions** tab
3. You should see "Deploy to VM" workflow running
4. Click on it to see the progress
5. Wait for "Deployment successful!" message

## Step 7: Verify Deployment

Test your deployed API:

```powershell
curl http://20.51.236.86/sayHello
```

Expected response:
```json
{"message":"Hello User"}
```

## Troubleshooting

### Git Push Fails: Authentication Error
- Use Personal Access Token instead of password
- Or set up SSH keys for GitHub

### Workflow Fails: SSH Connection Error
- Verify SSH key is correctly added to GitHub secrets
- Ensure public key is in VM's `~/.ssh/authorized_keys`
- Test SSH manually: `ssh -i ~/.ssh/vm_deploy_key azureuser@20.51.236.86`

### Workflow Fails: Permission Denied
- Ensure azureuser has sudo access on VM
- Check if port 80 is available: `sudo netstat -tulpn | grep :80`

## That's It! 🎉

Your project is now:
- ✅ On GitHub (private repository)
- ✅ Automatically deploying on every push
- ✅ Running on your VM at port 80

Every time you push code, GitHub Actions will automatically deploy it!

