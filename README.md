# Minecraft Chatbot

A fun text-based chatbot for your Minecraft server that responds to player messages and commands.

## Features

- **Interactive Chat**: Responds to greetings and common phrases
- **Commands**: Built-in commands for jokes, time, player count, and more
- **Welcome Messages**: Greets new players when they join
- **Auto-reconnect**: Automatically reconnects if disconnected

## Setup

1. **Install Dependencies**
   ```bash
   npm install
   ```

2. **Configure Environment**
   Copy `.env.example` to `.env` and update with your server details:
   ```bash
   cp .env.example .env
   ```

3. **Update Configuration**
   Edit `.env` file with your Minecraft server settings:
   - `MC_HOST`: Your server hostname/IP
   - `MC_PORT`: Server port (default: 25565)
   - `MC_USERNAME`: Bot's username
   - `MC_PASSWORD`: Password (leave empty for offline mode)
   - `MC_VERSION`: Minecraft version (auto-detect by default)

4. **Run the Bot**
   ```bash
   node bot.js
   ```

## Available Commands

- `!help` - Show available commands
- `!joke` - Get a random Minecraft joke
- `!time` - Show current in-game time
- `!players` - Show number of online players
- `!hello` - Personal greeting

## Chat Responses

The bot also responds to natural conversations:
- Greetings (hello, hi)
- "How are you?" questions
- Thank you messages

## Requirements

- Node.js 16+
- A Minecraft server (Java Edition)
- Network access to the Minecraft server

## Troubleshooting

- Make sure your Minecraft server allows bot connections
- For premium servers, you may need to set a password
- Check that the server version matches your configuration
- Verify network connectivity to the server

## Extending the Bot

You can easily add more commands and responses by modifying the `bot.on('chat')` event handler in `bot.js`.