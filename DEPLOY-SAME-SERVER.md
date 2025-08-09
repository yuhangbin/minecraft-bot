# Deploy Bot on Same Cloud Server as Minecraft

Since you already have a cloud server running Minecraft with server.jar, here's how to add the chatbot to the same server.

## Quick Setup Guide

### Step 1: Connect to Your Cloud Server
```bash
ssh your-username@your-server-ip
```

### Step 2: Check Node.js Installation
```bash
node --version
```

If not installed, install Node.js:
```bash
# For Ubuntu/Debian
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs

# For CentOS/RHEL
curl -fsSL https://rpm.nodesource.com/setup_20.x | sudo bash -
sudo yum install nodejs
```

### Step 3: Create Bot Directory
```bash
# Go to home directory
cd ~

# Create directory for bot
mkdir minecraft-bot
cd minecraft-bot
```

### Step 4: Upload Bot Files

**Option A: Using wget (Quick)**
```bash
# Download files directly
wget https://raw.githubusercontent.com/yourusername/minecraft-bot/main/bot.js
wget https://raw.githubusercontent.com/yourusername/minecraft-bot/main/package.json

# Or create them manually
nano bot.js
# Copy and paste the bot.js content

nano package.json
# Copy and paste the package.json content
```

**Option B: Using SCP from your local machine**
```bash
# Run this from your local machine
scp bot.js package.json username@server-ip:~/minecraft-bot/
```

### Step 5: Install Dependencies
```bash
cd ~/minecraft-bot
npm install
```

### Step 6: Create Environment Configuration
```bash
nano .env
```

Add this configuration (using localhost since bot is on same server):
```env
MC_HOST=localhost
MC_PORT=25565
MC_USERNAME=ChatBot
MC_PASSWORD=
MC_VERSION=auto
```

### Step 7: Test the Bot
```bash
node bot.js
```

You should see "Bot has spawned in the server!" and the bot should appear in-game.

Press `Ctrl+C` to stop the test.

## Make Bot Run 24/7 with PM2

### Step 8: Install PM2
```bash
sudo npm install -g pm2
```

### Step 9: Start Bot with PM2
```bash
# Start the bot
pm2 start bot.js --name minecraft-bot

# Make it auto-start on server reboot
pm2 startup
# Follow the command it gives you
pm2 save
```

### Step 10: Useful PM2 Commands
```bash
pm2 status                    # Check if bot is running
pm2 logs minecraft-bot        # View bot logs
pm2 restart minecraft-bot     # Restart the bot
pm2 stop minecraft-bot        # Stop the bot
pm2 monit                     # Monitor CPU/Memory usage
```

## Running Both Minecraft Server and Bot

### Option 1: Using Screen (Recommended)
```bash
# Install screen if not installed
sudo apt-get install screen

# Create screen for Minecraft server
screen -S minecraft
cd /path/to/minecraft/server
java -Xmx2G -Xms1G -jar server.jar nogui

# Detach with Ctrl+A, then D

# Create screen for bot
screen -S bot
cd ~/minecraft-bot
node bot.js

# Detach with Ctrl+A, then D

# List screens
screen -ls

# Reattach to screens
screen -r minecraft
screen -r bot
```

### Option 2: Using Systemd Services

Create Minecraft service:
```bash
sudo nano /etc/systemd/system/minecraft.service
```

```ini
[Unit]
Description=Minecraft Server
After=network.target

[Service]
Type=simple
User=minecraft
WorkingDirectory=/path/to/minecraft/server
ExecStart=/usr/bin/java -Xmx2G -Xms1G -jar server.jar nogui
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

Create Bot service:
```bash
sudo nano /etc/systemd/system/minecraft-bot.service
```

```ini
[Unit]
Description=Minecraft Bot
After=network.target minecraft.service
Requires=minecraft.service

[Service]
Type=simple
User=youruser
WorkingDirectory=/home/youruser/minecraft-bot
ExecStart=/usr/bin/node bot.js
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Enable and start services:
```bash
sudo systemctl daemon-reload
sudo systemctl enable minecraft minecraft-bot
sudo systemctl start minecraft
sudo systemctl start minecraft-bot

# Check status
sudo systemctl status minecraft
sudo systemctl status minecraft-bot
```

## Simple All-in-One Start Script

Create `start-all.sh`:
```bash
#!/bin/bash

# Start Minecraft server in background
cd /path/to/minecraft/server
screen -dmS minecraft java -Xmx2G -Xms1G -jar server.jar nogui

# Wait for server to start
echo "Waiting for Minecraft server to start..."
sleep 30

# Start bot
cd ~/minecraft-bot
pm2 start bot.js --name minecraft-bot

echo "Minecraft server and bot are running!"
echo "Use 'screen -r minecraft' to access server console"
echo "Use 'pm2 logs minecraft-bot' to see bot logs"
```

Make it executable:
```bash
chmod +x start-all.sh
./start-all.sh
```

## Server Configuration

### Allow Bot in server.properties
```properties
# In your Minecraft server folder
nano server.properties

# Make sure these are set:
online-mode=false       # If bot doesn't have premium account
max-players=20         # Ensure there's room for bot
```

### Whitelist Bot (if using whitelist)
```bash
# In Minecraft server console or game
/whitelist add ChatBot
```

## Resource Management

### Check Server Resources
```bash
# Check available memory
free -h

# Check CPU usage
top

# Check disk space
df -h
```

### Recommended Minimum Resources
- **RAM**: 4GB total (2GB for Minecraft, 200MB for bot, rest for system)
- **CPU**: 2 cores minimum
- **Disk**: 10GB free space

### Optimize if Low on Resources
```javascript
// In bot.js, disable unnecessary features
const bot = mineflayer.createBot({
  host: 'localhost',
  username: 'ChatBot',
  physics: false,           // Disable physics
  checkTimeoutInterval: 60000,
  keepAlive: false,
  viewDistance: 'tiny'      // Reduce view distance
});
```

## Monitoring Both Services

### Create Monitoring Script
```bash
nano ~/monitor.sh
```

```bash
#!/bin/bash

echo "=== Server Status ==="
echo "Minecraft Server:"
screen -ls | grep minecraft
echo ""
echo "Bot Status:"
pm2 status minecraft-bot
echo ""
echo "Memory Usage:"
free -h
echo ""
echo "Top Processes:"
top -b -n 1 | head -20
```

```bash
chmod +x ~/monitor.sh
./monitor.sh
```

## Troubleshooting

### Bot Can't Connect to Local Server

1. **Check if server is running:**
```bash
netstat -tlnp | grep 25565
```

2. **Check server logs:**
```bash
screen -r minecraft
# or
tail -f /path/to/minecraft/server/logs/latest.log
```

3. **Try connecting with IP:**
```env
MC_HOST=127.0.0.1
# instead of localhost
```

### Bot Times Out

Add to server.properties:
```properties
max-tick-time=60000
```

### Permission Issues

Make sure bot user can read/write:
```bash
chmod 755 ~/minecraft-bot
chmod 644 ~/minecraft-bot/.env
```

## Quick Commands Reference

```bash
# Minecraft Server
screen -r minecraft          # Access server console
screen -ls                   # List all screens

# Bot
pm2 logs minecraft-bot       # View bot logs
pm2 restart minecraft-bot    # Restart bot
pm2 status                   # Check bot status

# System
htop                        # Monitor resources
df -h                       # Check disk space
free -h                     # Check memory

# Services (if using systemd)
sudo systemctl status minecraft
sudo systemctl status minecraft-bot
sudo systemctl restart minecraft-bot
```

## Daily Maintenance

Create a cron job for daily restart (optional):
```bash
crontab -e
```

Add:
```cron
# Restart both at 4 AM daily
0 4 * * * systemctl restart minecraft && sleep 30 && pm2 restart minecraft-bot
```

---

Your bot should now be running on the same server as your Minecraft server with minimal latency and maximum reliability!