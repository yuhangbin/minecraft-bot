#!/bin/bash

# View bot logs from remote server

SERVER_HOST="minecraft"

echo "=== Minecraft Bot Logs ==="
echo "Press Ctrl+C to exit"
echo ""

ssh ${SERVER_HOST} "pm2 logs minecraft-bot --lines 50"