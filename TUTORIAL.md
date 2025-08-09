# Minecraft Bot Development Tutorial

Learn to create and customize Minecraft chatbots step by step!

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Understanding the Basics](#understanding-the-basics)
3. [Setting Up Your First Bot](#setting-up-your-first-bot)
4. [Basic Bot Structure](#basic-bot-structure)
5. [Handling Chat Messages](#handling-chat-messages)
6. [Creating Commands](#creating-commands)
7. [Advanced Features](#advanced-features)
8. [Customization Examples](#customization-examples)
9. [Troubleshooting](#troubleshooting)
10. [Next Steps](#next-steps)

## Prerequisites

Before starting, you'll need:
- **Node.js** (version 16 or higher) - [Download here](https://nodejs.org/)
- **A Minecraft server** (Java Edition) to test with
- **Basic JavaScript knowledge** (variables, functions, if statements)
- **Text editor** (VS Code, Atom, or any code editor)

### Verifying Your Setup
```bash
node --version  # Should show v16.0.0 or higher
npm --version   # Should show 8.0.0 or higher
```

## Understanding the Basics

### What is Mineflayer?
Mineflayer is a JavaScript library that creates Minecraft bots. It:
- Connects to Minecraft servers like a regular player
- Can read chat messages, player movements, and world data
- Can perform actions like chatting, moving, and interacting with blocks

### How Minecraft Bots Work
1. **Connection**: Bot connects to server using username/password
2. **Events**: Bot listens for events (chat, player join/leave, etc.)
3. **Responses**: Bot reacts to events with actions (chat, movement, etc.)

## Setting Up Your First Bot

### Step 1: Create Project Directory
```bash
mkdir my-minecraft-bot
cd my-minecraft-bot
```

### Step 2: Initialize Node.js Project
```bash
npm init -y
```

### Step 3: Install Required Packages
```bash
npm install mineflayer dotenv
```

### Step 4: Create Environment Configuration
Create `.env` file:
```env
MC_HOST=localhost
MC_PORT=25565
MC_USERNAME=MyBot
MC_PASSWORD=
MC_VERSION=auto
```

## Basic Bot Structure

### Step 5: Create Your First Bot
Create `basic-bot.js`:

```javascript
const mineflayer = require('mineflayer');
require('dotenv').config();

// Create bot with server connection details
const bot = mineflayer.createBot({
  host: process.env.MC_HOST || 'localhost',
  port: parseInt(process.env.MC_PORT) || 25565,
  username: process.env.MC_USERNAME || 'MyBot'
});

// Event: Bot successfully joins server
bot.on('spawn', () => {
  console.log('Bot joined the server!');
});

// Event: Bot receives error
bot.on('error', (err) => {
  console.log('Error:', err);
});

// Event: Bot disconnects from server
bot.on('end', () => {
  console.log('Bot disconnected');
});
```

### Step 6: Test Your Bot
```bash
node basic-bot.js
```

**What should happen:**
- Console shows "Bot joined the server!"
- Bot appears in your Minecraft server player list

## Handling Chat Messages

### Step 7: Listening to Chat
Add this to your bot:

```javascript
// Event: Someone sends a chat message
bot.on('chat', (username, message) => {
  // Ignore bot's own messages
  if (username === bot.username) return;
  
  console.log(`<${username}> ${message}`);
  
  // Simple response
  if (message === 'hello bot') {
    bot.chat(`Hello ${username}!`);
  }
});
```

### Understanding Chat Events
- `username`: Who sent the message
- `message`: The actual message content
- Always ignore your bot's own messages to prevent loops!

## Creating Commands

### Step 8: Command System
Let's create a proper command system:

```javascript
bot.on('chat', (username, message) => {
  if (username === bot.username) return;
  
  // Commands start with !
  if (!message.startsWith('!')) return;
  
  const args = message.slice(1).split(' ');
  const command = args[0].toLowerCase();
  
  switch (command) {
    case 'hello':
      bot.chat(`Hello ${username}!`);
      break;
      
    case 'time':
      const time = bot.time.timeOfDay;
      bot.chat(`Game time: ${time}`);
      break;
      
    case 'help':
      bot.chat('Commands: !hello, !time, !help');
      break;
      
    default:
      bot.chat(`Unknown command: ${command}`);
  }
});
```

### Step 9: Test Your Commands
In Minecraft chat, try:
- `!hello`
- `!time`  
- `!help`

## Advanced Features

### Step 10: Player Events
```javascript
// Player joins server
bot.on('playerJoined', (player) => {
  console.log(`${player.username} joined`);
  bot.chat(`Welcome ${player.username}!`);
});

// Player leaves server
bot.on('playerLeft', (player) => {
  console.log(`${player.username} left`);
  bot.chat(`Goodbye ${player.username}!`);
});
```

### Step 11: More Complex Commands
```javascript
case 'players':
  const playerCount = Object.keys(bot.players).length;
  const playerNames = Object.keys(bot.players).join(', ');
  bot.chat(`${playerCount} players online: ${playerNames}`);
  break;

case 'weather':
  const isRaining = bot.isRaining;
  const weatherMsg = isRaining ? 'It\'s raining!' : 'Clear skies!';
  bot.chat(weatherMsg);
  break;

case 'health':
  bot.chat(`My health: ${bot.health}/20, Food: ${bot.food}/20`);
  break;
```

### Step 12: Random Responses
```javascript
case 'joke':
  const jokes = [
    'Why don\'t creepers ever win at poker? They always explode when they get a good hand!',
    'What do you call a sleeping bull? A bulldozer!',
    'Why don\'t skeletons fight each other? They don\'t have the guts!'
  ];
  const randomJoke = jokes[Math.floor(Math.random() * jokes.length)];
  bot.chat(randomJoke);
  break;
```

## Customization Examples

### Example 1: Admin Commands
```javascript
const admins = ['YourUsername', 'AnotherAdmin'];

bot.on('chat', (username, message) => {
  if (username === bot.username) return;
  
  // Check if user is admin
  const isAdmin = admins.includes(username);
  
  if (message.startsWith('!admin') && !isAdmin) {
    bot.chat('You don\'t have permission for admin commands!');
    return;
  }
  
  if (message === '!admin restart') {
    bot.chat('Restarting bot...');
    bot.quit();
  }
});
```

### Example 2: Conversation Responses
```javascript
bot.on('chat', (username, message) => {
  if (username === bot.username) return;
  
  const lowerMessage = message.toLowerCase();
  
  // Natural language responses
  if (lowerMessage.includes('how are you')) {
    const responses = [
      'I\'m doing great!',
      'Pretty good, thanks for asking!',
      'Fantastic! How are you?'
    ];
    const response = responses[Math.floor(Math.random() * responses.length)];
    bot.chat(`${response} ${username}`);
  }
  
  if (lowerMessage.includes('thank')) {
    bot.chat('You\'re welcome!');
  }
});
```

### Example 3: Scheduled Messages
```javascript
// Send a message every 10 minutes
setInterval(() => {
  const tips = [
    'Tip: Use !help to see all commands!',
    'Did you know? This bot is powered by JavaScript!',
    'Remember to stay hydrated while gaming!'
  ];
  const tip = tips[Math.floor(Math.random() * tips.length)];
  bot.chat(tip);
}, 10 * 60 * 1000); // 10 minutes
```

## Troubleshooting

### Common Issues

**Bot won't connect:**
- Check your `.env` file settings
- Verify server is running and accessible
- Make sure username isn't already taken

**Bot joins but doesn't respond:**
- Check console for error messages
- Verify event listeners are properly set up
- Test with simple commands first

**Bot gets kicked:**
- Some servers require authentication
- Check if server has anti-bot protection
- Try different username

### Debugging Tips
```javascript
// Add more logging
bot.on('chat', (username, message) => {
  console.log(`Debug - User: ${username}, Message: ${message}`);
  // ... rest of your code
});

// Log all events
bot.on('message', (message) => {
  console.log('Raw message:', message.toString());
});
```

## Next Steps

### Intermediate Features to Add:
1. **Database Integration** - Store user data, scores, etc.
2. **Web Dashboard** - Monitor bot status via web interface
3. **Multiple Commands Files** - Organize commands in separate files
4. **Plugin System** - Make bot extensible with plugins

### Advanced Bot Ideas:
1. **Economy Bot** - Virtual currency system
2. **Mini-games** - Trivia, word games, etc.
3. **Moderation Bot** - Auto-moderation features
4. **Statistics Bot** - Track player statistics

### Learning Resources:
- [Mineflayer Documentation](https://mineflayer.prismarine.js.org/)
- [Node.js Tutorial](https://nodejs.org/en/docs/guides/)
- [JavaScript MDN Guide](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide)

### Sample Projects:
Create these bots to practice:
1. **Echo Bot** - Repeats what players say
2. **Math Bot** - Solves simple math problems
3. **Quiz Bot** - Asks questions and tracks scores
4. **Guard Bot** - Patrols an area and reports intruders

## Final Tips

1. **Start Simple** - Begin with basic features, add complexity gradually
2. **Test Frequently** - Test each feature as you add it
3. **Handle Errors** - Always include error handling
4. **Document Your Code** - Comment your functions and complex logic
5. **Join Communities** - Discord servers and forums for help

Happy botting! 🤖

---
*This tutorial covers the basics of Minecraft bot development. Experiment, break things, and most importantly - have fun learning!*