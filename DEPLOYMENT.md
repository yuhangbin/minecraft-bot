# Minecraft Bot Deployment Guide

Complete guide to deploy your chatbot to your Minecraft server.

## Deployment Options

### Option 1: Run on Your Local Computer (Easiest)
Best for: Testing, small servers, personal use

### Option 2: Run on Same Machine as Minecraft Server
Best for: Better performance, 24/7 uptime

### Option 3: Run on Separate VPS/Cloud Server
Best for: Professional deployment, multiple bots

---

## Option 1: Local Computer Deployment

### Step 1: Configure Connection
Edit `.env` file with your server details:
```env
MC_HOST=your.server.ip      # Replace with your server IP
MC_PORT=25565               # Your server port
MC_USERNAME=ChatBot         # Bot's username
MC_PASSWORD=                # Leave blank for offline mode
MC_VERSION=1.20.1           # Match your server version
```

### Step 2: Test Connection
```bash
node bot.js
```

### Step 3: Keep Bot Running (Windows)
Create `start-bot.bat`:
```batch
@echo off
:loop
node bot.js
echo Bot crashed! Restarting in 5 seconds...
timeout /t 5
goto loop
```

### Step 3: Keep Bot Running (Mac/Linux)
Create `start-bot.sh`:
```bash
#!/bin/bash
while true; do
    node bot.js
    echo "Bot crashed! Restarting in 5 seconds..."
    sleep 5
done
```

Make it executable:
```bash
chmod +x start-bot.sh
./start-bot.sh
```

---

## Option 2: Deploy on Minecraft Server Machine

### Prerequisites
- SSH access to your server
- Node.js installed on server

### Step 1: Connect to Your Server
```bash
ssh username@your-server-ip
```

### Step 2: Install Node.js (if not installed)

**Ubuntu/Debian:**
```bash
curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
sudo apt-get install -y nodejs
```

**CentOS/RHEL:**
```bash
curl -fsSL https://rpm.nodesource.com/setup_20.x | sudo bash -
sudo yum install nodejs
```

### Step 3: Upload Bot Files

**Using Git (Recommended):**
```bash
# On server
cd /home/username
git clone https://github.com/yourusername/minecraft-bot.git
cd minecraft-bot
npm install
```

**Using SCP:**
```bash
# From your local machine
scp -r minecraft-bot/ username@server-ip:/home/username/
```

### Step 4: Configure Environment
```bash
cd /home/username/minecraft-bot
nano .env
```

Update with local connection:
```env
MC_HOST=localhost     # Since bot is on same machine
MC_PORT=25565
MC_USERNAME=ChatBot
MC_PASSWORD=
MC_VERSION=auto
```

### Step 5: Use PM2 for Process Management
PM2 keeps your bot running 24/7 and auto-restarts on crashes.

```bash
# Install PM2 globally
sudo npm install -g pm2

# Start bot with PM2
pm2 start bot.js --name minecraft-bot

# Configure auto-start on server reboot
pm2 startup
pm2 save

# Useful PM2 commands
pm2 status              # Check bot status
pm2 logs minecraft-bot  # View logs
pm2 restart minecraft-bot
pm2 stop minecraft-bot
```

---

## Option 3: Cloud Deployment

### Popular Cloud Providers

#### Free Options:
- **Replit** - Free tier available
- **Glitch** - Free hosting with limitations
- **Oracle Cloud** - Always free tier

#### Paid Options:
- **DigitalOcean** - $5/month VPS
- **Linode** - $5/month VPS
- **AWS EC2** - t2.micro free tier (1 year)
- **Google Cloud** - $300 free credits

### Deploy to DigitalOcean (Example)

#### Step 1: Create Droplet
1. Sign up at [DigitalOcean](https://digitalocean.com)
2. Create new Droplet:
   - Choose Ubuntu 22.04
   - Select $5/month plan
   - Choose region close to your Minecraft server
   - Add SSH key

#### Step 2: Connect to Droplet
```bash
ssh root@your-droplet-ip
```

#### Step 3: Setup Environment
```bash
# Update system
apt update && apt upgrade -y

# Install Node.js
curl -fsSL https://deb.nodesource.com/setup_20.x | bash -
apt-get install -y nodejs

# Install Git
apt-get install git

# Create user for bot
adduser botuser
su - botuser
```

#### Step 4: Deploy Bot
```bash
# Clone your repository
git clone https://github.com/yourusername/minecraft-bot.git
cd minecraft-bot

# Install dependencies
npm install

# Configure environment
nano .env
```

#### Step 5: Setup PM2
```bash
# Install PM2
sudo npm install -g pm2

# Start bot
pm2 start bot.js --name minecraft-bot

# Setup auto-restart
pm2 startup systemd
pm2 save
```

---

## Docker Deployment

### Create Dockerfile
```dockerfile
FROM node:20-alpine

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .

CMD ["node", "bot.js"]
```

### Create docker-compose.yml
```yaml
version: '3.8'

services:
  minecraft-bot:
    build: .
    restart: unless-stopped
    env_file: .env
    environment:
      - MC_HOST=minecraft-server
      - MC_PORT=25565
    networks:
      - minecraft-network

networks:
  minecraft-network:
    external: true
```

### Deploy with Docker
```bash
# Build and run
docker-compose up -d

# View logs
docker-compose logs -f

# Stop bot
docker-compose down
```

---

## Security Configuration

### Firewall Rules
Bot only needs outbound connections. No inbound ports required.

```bash
# UFW (Ubuntu)
sudo ufw allow out 25565/tcp

# iptables
sudo iptables -A OUTPUT -p tcp --dport 25565 -j ACCEPT
```

### Secure Your .env File
```bash
# Set proper permissions
chmod 600 .env

# Never commit .env to Git
echo ".env" >> .gitignore
```

---

## Monitoring & Maintenance

### Setup Logging
Create `ecosystem.config.js` for PM2:
```javascript
module.exports = {
  apps: [{
    name: 'minecraft-bot',
    script: 'bot.js',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '200M',
    error_file: 'logs/error.log',
    out_file: 'logs/out.log',
    log_file: 'logs/combined.log',
    time: true
  }]
};
```

### Monitor Resources
```bash
# Check bot memory/CPU usage
pm2 monit

# View real-time logs
pm2 logs --lines 100

# Check system resources
htop
```

### Auto-Update Script
Create `update.sh`:
```bash
#!/bin/bash
cd /home/botuser/minecraft-bot
git pull
npm install
pm2 restart minecraft-bot
```

Schedule with cron:
```bash
# Edit crontab
crontab -e

# Add daily update at 3 AM
0 3 * * * /home/botuser/update.sh
```

---

## Troubleshooting Deployment

### Bot Can't Connect

**Check server properties:**
```properties
# server.properties
online-mode=false    # For offline mode bots
```

**Whitelist issues:**
```bash
# In Minecraft server console
whitelist add ChatBot
```

**Version mismatch:**
```javascript
// In .env, specify exact version
MC_VERSION=1.20.1
```

### Bot Keeps Disconnecting

**Add reconnection logic:**
```javascript
bot.on('end', () => {
  console.log('Disconnected, reconnecting...');
  setTimeout(createBot, 5000);
});
```

**Check server settings:**
- `max-tick-time` in server.properties
- Anti-cheat plugins may kick bots

### Performance Issues

**Reduce bot features:**
```javascript
// Disable physics for better performance
const bot = mineflayer.createBot({
  host: process.env.MC_HOST,
  physics: false,
  checkTimeoutInterval: 60000
});
```

---

## Multiple Bot Deployment

### Running Multiple Bots
Create `multi-bot.js`:
```javascript
const mineflayer = require('mineflayer');

const bots = [
  { username: 'Bot1', role: 'greeter' },
  { username: 'Bot2', role: 'helper' },
  { username: 'Bot3', role: 'moderator' }
];

bots.forEach(config => {
  const bot = mineflayer.createBot({
    host: process.env.MC_HOST,
    username: config.username
  });
  
  // Different logic based on role
  setupBot(bot, config.role);
});
```

---

## Quick Deployment Checklist

- [ ] Node.js installed on deployment machine
- [ ] Bot files uploaded/cloned
- [ ] `.env` configured with correct server details
- [ ] Dependencies installed (`npm install`)
- [ ] Bot tested with `node bot.js`
- [ ] Process manager (PM2) configured
- [ ] Auto-restart on crash enabled
- [ ] Auto-start on server reboot configured
- [ ] Logs directory created
- [ ] Monitoring setup complete

---

## Command Reference

### Local Testing
```bash
node bot.js                    # Run bot once
npm start                      # Run with npm script
```

### Production (PM2)
```bash
pm2 start bot.js               # Start bot
pm2 stop minecraft-bot         # Stop bot
pm2 restart minecraft-bot      # Restart bot
pm2 logs minecraft-bot         # View logs
pm2 delete minecraft-bot       # Remove from PM2
```

### Docker
```bash
docker-compose up -d           # Start in background
docker-compose logs -f         # View logs
docker-compose restart         # Restart bot
docker-compose down            # Stop and remove
```

---

*Need help? Check the TUTORIAL.md for bot development or create an issue on GitHub!*