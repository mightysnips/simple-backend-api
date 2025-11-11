# VS Code Setup and Usage Guide

## How to Run the Project in VS Code

### Method 1: Using VS Code Debugger (Recommended)

1. **Open the project in VS Code:**
   - Open VS Code
   - File → Open Folder
   - Navigate to: `C:\Users\Dharmi\OneDrive\Desktop\dharmichallenge`
   - Click "Select Folder"

2. **Run the server:**
   - Press `F5` OR
   - Go to Run and Debug (Ctrl+Shift+D)
   - Select "Run API Server (Port 3000 - No Admin)" from the dropdown
   - Click the green play button

3. **Access the API:**
   - Open browser: `http://localhost:3000/sayHello`
   - You should see: `{"message":"Hello User"}`

**Note:** The "Port 3000" option doesn't require admin privileges. Use "Run API Server" (port 80) only if you run VS Code as Administrator.

### Method 2: Using Integrated Terminal

1. **Open Terminal in VS Code:**
   - Press `` Ctrl+` `` (backtick) OR
   - View → Terminal

2. **Install dependencies (if not done):**
   ```bash
   npm install
   ```

3. **Run the server:**
   ```bash
   npm start
   ```
   (For port 80, you need to run VS Code as Administrator)

4. **Or run on a different port:**
   ```bash
   $env:PORT=3000; node server.js
   ```

### Method 3: Using npm Scripts

1. **Open Terminal in VS Code** (Ctrl+`)

2. **Run:**
   ```bash
   npm start
   ```

## Debugging in VS Code

1. Set breakpoints by clicking left of line numbers
2. Press `F5` to start debugging
3. Use debug controls:
   - Continue (F5)
   - Step Over (F10)
   - Step Into (F11)
   - Step Out (Shift+F11)
   - Restart (Ctrl+Shift+F5)
   - Stop (Shift+F5)

## VS Code Extensions (Optional but Recommended)

- **ES6 String HTML** - Better syntax highlighting
- **JavaScript (ES6) code snippets** - Code snippets
- **Prettier** - Code formatter
- **GitLens** - Enhanced Git capabilities

## Quick Commands

- **Open Terminal**: `` Ctrl+` ``
- **Run/Debug**: `F5`
- **Stop Debugging**: `Shift+F5`
- **Toggle Terminal**: `` Ctrl+` ``
- **Command Palette**: `Ctrl+Shift+P`

