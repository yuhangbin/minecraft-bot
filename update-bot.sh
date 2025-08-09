#!/bin/bash

# Quick update script for updating bot code on server

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

SERVER_HOST="minecraft"
BOT_DIR="~/minecraft-bot"

echo -e "${GREEN}=== Updating Minecraft Bot ===${NC}"

# Upload updated files
echo -e "${YELLOW}Uploading updated bot files...${NC}"
scp -q bot.js ${SERVER_HOST}:${BOT_DIR}/

# Restart bot
echo -e "${YELLOW}Restarting bot...${NC}"
ssh ${SERVER_HOST} "pm2 restart minecraft-bot"

# Show logs
echo -e "${GREEN}✓ Bot updated and restarted${NC}\n"
echo -e "${YELLOW}Recent logs:${NC}"
ssh ${SERVER_HOST} "pm2 logs minecraft-bot --lines 10 --nostream"

echo -e "\n${GREEN}Update complete!${NC}"