# Pre-Deployment Checklist

Use this checklist to ensure everything is set up correctly before deploying.

## GitHub Repository Setup

- [ ] GitHub repository created (private)
- [ ] Local git repository initialized
- [ ] All files committed and pushed to GitHub
- [ ] Repository is set to private

## GitHub Secrets Configuration

- [ ] `VM_HOST` secret added (value: `20.51.236.86`)
- [ ] `VM_USERNAME` secret added (value: `azureuser`)
- [ ] `VM_SSH_KEY` secret added (private SSH key content)
- [ ] All secrets verified and saved

## SSH Key Setup

- [ ] SSH key pair generated
- [ ] Public key added to VM's `~/.ssh/authorized_keys`
- [ ] SSH connection tested: `ssh -i ~/.ssh/your_key azureuser@20.51.236.86`
- [ ] Private key content copied to GitHub secret `VM_SSH_KEY`

## VM Preparation

- [ ] Node.js installed on VM (version 18.x or higher)
- [ ] npm installed and working
- [ ] Sudo access configured for azureuser
- [ ] Port 80 is available (not in use)
- [ ] Firewall configured to allow port 80
- [ ] Firewall configured to allow SSH (port 22)

## Local Development (Optional)

- [ ] Node.js installed locally
- [ ] Dependencies installed: `npm install`
- [ ] Server tested locally (may need to change port to 3000)
- [ ] `/sayHello` endpoint tested

## GitHub Actions Workflow

- [ ] Workflow file exists: `.github/workflows/deploy.yml`
- [ ] Workflow triggers on push to `main` or `master`
- [ ] All steps are correctly configured
- [ ] Secrets are referenced correctly in workflow

## First Deployment

- [ ] Code pushed to GitHub
- [ ] GitHub Actions workflow triggered
- [ ] Workflow completes successfully
- [ ] Server is running on VM
- [ ] API endpoint responds: `curl http://20.51.236.86/sayHello`

## Verification

- [ ] Server process is running: `ps aux | grep node`
- [ ] Port 80 is listening: `sudo netstat -tulpn | grep :80`
- [ ] API responds correctly: `curl http://localhost:80/sayHello`
- [ ] API accessible from external: `curl http://20.51.236.86/sayHello`
- [ ] Logs are being written: `cat /home/azureuser/app/app.log`

## Troubleshooting

If any step fails:

1. Check GitHub Actions logs for errors
2. Verify all secrets are correctly configured
3. Test SSH connection manually
4. Check VM logs: `cat /home/azureuser/app/app.log`
5. Verify Node.js is installed: `node --version`
6. Check port 80 is available: `sudo netstat -tulpn | grep :80`
7. Verify firewall settings: `sudo ufw status`

## Post-Deployment

- [ ] API is accessible from internet
- [ ] Server stays running after deployment
- [ ] Logs are being written correctly
- [ ] Deployment can be repeated (test with another push)

## Security Checklist

- [ ] Repository is private
- [ ] SSH keys are secure and not shared
- [ ] GitHub secrets are properly configured
- [ ] VM firewall is configured
- [ ] Sudo access is properly restricted (if possible)
- [ ] Regular security updates are planned

## Documentation

- [ ] README.md reviewed
- [ ] GITHUB_SETUP.md reviewed
- [ ] DEPLOYMENT_SUMMARY.md reviewed
- [ ] All documentation is up to date

