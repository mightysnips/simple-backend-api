#!/bin/bash
set -e

APP_DIR="/home/azureuser/app"
LOG_FILE="$APP_DIR/app.log"

echo "Starting deployment..."

# Create app directory if it doesn't exist
mkdir -p $APP_DIR
cd $APP_DIR

# Install/update dependencies
echo "Installing dependencies..."
npm ci --production

# Stop existing process if running
echo "Stopping existing server..."
pkill -f "node server.js" || true
sleep 2

# Set capability to bind to port 80 without root (alternative to sudo)
# This allows Node.js to bind to privileged ports
echo "Setting capabilities for port 80..."
sudo setcap 'cap_net_bind_service=+ep' $(which node) || {
    echo "Warning: Could not set capabilities. Server may need to run with sudo."
}

# Start the application
echo "Starting server..."
nohup node server.js > $LOG_FILE 2>&1 &
SERVER_PID=$!

# Wait for server to start
sleep 3

# Verify the server is running
if ps -p $SERVER_PID > /dev/null; then
    echo "Server started successfully with PID: $SERVER_PID"
else
    echo "Server failed to start. Checking logs..."
    cat $LOG_FILE
    exit 1
fi

# Test the endpoint
echo "Testing endpoint..."
sleep 2
if curl -f http://localhost:80/sayHello; then
    echo "Deployment successful!"
else
    echo "Endpoint test failed. Checking logs..."
    cat $LOG_FILE
    exit 1
fi

