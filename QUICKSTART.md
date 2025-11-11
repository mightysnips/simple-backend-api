# Quick Start Guide

Get your API deployed in 5 minutes!

## Step 1: Create GitHub Repository (2 minutes)

1. Create a new **private** repository on GitHub
2. Don't initialize with any files

## Step 2: Push Code to GitHub (1 minute)

```bash
cd simple-backend-api
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git
git branch -M main
git push -u origin main
```

## Step 3: Set Up SSH Key (1 minute)

```bash
# Generate SSH key
ssh-keygen -t rsa -b 4096 -C "github-actions" -f ~/.ssh/vm_deploy_key

# Copy public key to VM
ssh-copy-id -i ~/.ssh/vm_deploy_key.pub azureuser@20.51.236.86

# Test connection
ssh -i ~/.ssh/vm_deploy_key azureuser@20.51.236.86
```

## Step 4: Configure GitHub Secrets (1 minute)

Go to: Repository → Settings → Secrets and variables → Actions

Add these secrets:
- **VM_HOST**: `20.51.236.86`
- **VM_USERNAME**: `azureuser`
- **VM_SSH_KEY**: Content of `~/.ssh/vm_deploy_key` (private key)

## Step 5: Prepare VM (Run once)

```bash
ssh azureuser@20.51.236.86

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt-get install -y nodejs

# Configure firewall
sudo ufw allow 80/tcp
sudo ufw allow 22/tcp
```

## Step 6: Deploy!

Push any change to trigger deployment:

```bash
git add .
git commit -m "Trigger deployment"
git push
```

Check deployment status:
- Go to: Repository → Actions
- Watch the workflow run
- Wait for "Deployment successful!" message

## Step 7: Verify

```bash
curl http://20.51.236.86/sayHello
```

Expected: `{"message":"Hello User"}`

## That's It! 🎉

Your API is now live and will automatically deploy on every push to main/master.

## Need Help?

- See `README.md` for detailed documentation
- See `GITHUB_SETUP.md` for detailed setup instructions
- See `CHECKLIST.md` for troubleshooting

