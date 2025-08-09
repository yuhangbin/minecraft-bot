#!/bin/bash

# Minecraft Bot Deployment Script
# Deploys the bot to your Minecraft server at 117.72.94.17

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Server details from SSH config
SERVER_HOST="minecraft"
SERVER_USER="yuhangbin"
SERVER_IP="117.72.94.17"
BOT_DIR="~/minecraft-bot"

echo -e "${GREEN}=== Minecraft Bot Deployment Script ===${NC}"
echo -e "${YELLOW}Deploying to: ${SERVER_USER}@${SERVER_IP}${NC}\n"

# Step 1: Check SSH connection
echo -e "${YELLOW}Step 1: Testing SSH connection...${NC}"
if ssh -q -o BatchMode=yes -o ConnectTimeout=5 ${SERVER_HOST} exit; then
    echo -e "${GREEN}✓ SSH connection successful${NC}\n"
else
    echo -e "${RED}✗ Cannot connect to server. Please check your SSH config and try again.${NC}"
    exit 1
fi

# Step 2: Check if Node.js is installed on server
echo -e "${YELLOW}Step 2: Checking Node.js on server...${NC}"
NODE_VERSION=$(ssh ${SERVER_HOST} "node --version 2>/dev/null || echo 'not installed'")
if [[ "$NODE_VERSION" == "not installed" ]]; then
    echo -e "${YELLOW}Node.js not found. Installing Node.js...${NC}"
    ssh ${SERVER_HOST} << 'ENDSSH'
        curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash -
        sudo apt-get install -y nodejs
ENDSSH
    echo -e "${GREEN}✓ Node.js installed${NC}\n"
else
    echo -e "${GREEN}✓ Node.js already installed: ${NODE_VERSION}${NC}\n"
fi

# Step 3: Create bot directory on server
echo -e "${YELLOW}Step 3: Setting up bot directory on server...${NC}"
ssh ${SERVER_HOST} "mkdir -p ${BOT_DIR}"
echo -e "${GREEN}✓ Directory created/verified${NC}\n"

# Step 4: Copy bot files to server
echo -e "${YELLOW}Step 4: Copying bot files to server...${NC}"
scp -q bot.js package.json ${SERVER_HOST}:${BOT_DIR}/
echo -e "${GREEN}✓ Files copied${NC}\n"

# Step 5: Copy .env file (create if doesn't exist)
echo -e "${YELLOW}Step 5: Setting up environment configuration...${NC}"
if [ ! -f .env ]; then
    echo -e "${YELLOW}Creating default .env file...${NC}"
    cat > .env << EOF
MC_HOST=localhost
MC_PORT=25565
MC_USERNAME=ChatBot
MC_PASSWORD=
MC_VERSION=auto
EOF
    echo -e "${GREEN}✓ Created default .env file${NC}"
fi
scp -q .env ${SERVER_HOST}:${BOT_DIR}/.env
echo -e "${GREEN}✓ Environment configuration uploaded${NC}\n"

# Step 6: Install dependencies
echo -e "${YELLOW}Step 6: Installing bot dependencies...${NC}"
ssh ${SERVER_HOST} "cd ${BOT_DIR} && npm install"
echo -e "${GREEN}✓ Dependencies installed${NC}\n"

# Step 7: Check if PM2 is installed
echo -e "${YELLOW}Step 7: Setting up PM2 process manager...${NC}"
PM2_VERSION=$(ssh ${SERVER_HOST} "pm2 --version 2>/dev/null || echo 'not installed'")
if [[ "$PM2_VERSION" == "not installed" ]]; then
    echo -e "${YELLOW}Installing PM2...${NC}"
    ssh ${SERVER_HOST} "sudo npm install -g pm2"
    echo -e "${GREEN}✓ PM2 installed${NC}\n"
else
    echo -e "${GREEN}✓ PM2 already installed: v${PM2_VERSION}${NC}\n"
fi

# Step 8: Stop existing bot if running
echo -e "${YELLOW}Step 8: Checking for existing bot process...${NC}"
ssh ${SERVER_HOST} << 'ENDSSH'
    if pm2 list | grep -q minecraft-bot; then
        echo "Stopping existing bot..."
        pm2 stop minecraft-bot
        pm2 delete minecraft-bot
    fi
ENDSSH
echo -e "${GREEN}✓ Process check complete${NC}\n"

# Step 9: Start the bot
echo -e "${YELLOW}Step 9: Starting the bot...${NC}"
ssh ${SERVER_HOST} << ENDSSH
    cd ~/minecraft-bot
    pm2 start bot.js --name minecraft-bot
    pm2 save
    pm2 startup systemd -u $USER --hp /home/$USER 2>/dev/null || true
ENDSSH
echo -e "${GREEN}✓ Bot started successfully${NC}\n"

# Step 10: Show bot status
echo -e "${YELLOW}Step 10: Verifying bot status...${NC}"
ssh ${SERVER_HOST} "pm2 status minecraft-bot"

echo -e "\n${GREEN}=== Deployment Complete! ===${NC}"
echo -e "${GREEN}Bot is now running on your Minecraft server${NC}\n"

echo -e "${YELLOW}Useful commands:${NC}"
echo -e "  Check logs:    ${GREEN}ssh ${SERVER_HOST} 'pm2 logs minecraft-bot'${NC}"
echo -e "  Bot status:    ${GREEN}ssh ${SERVER_HOST} 'pm2 status minecraft-bot'${NC}"
echo -e "  Restart bot:   ${GREEN}ssh ${SERVER_HOST} 'pm2 restart minecraft-bot'${NC}"
echo -e "  Stop bot:      ${GREEN}ssh ${SERVER_HOST} 'pm2 stop minecraft-bot'${NC}"
echo -e "  Monitor:       ${GREEN}ssh ${SERVER_HOST} 'pm2 monit'${NC}"