const mineflayer = require('mineflayer');
require('dotenv').config();

const bot = mineflayer.createBot({
  host: process.env.MC_HOST || 'localhost',
  port: parseInt(process.env.MC_PORT) || 25565,
  username: process.env.MC_USERNAME || 'ChatBot',
  password: process.env.MC_PASSWORD || null,
  version: false,
  auth: 'offline'
});

bot.on('spawn', () => {
  console.log('Bot has spawned in the server!');
  bot.chat('Hello! I\'m an echo bot. I will repeat everything you say.');
});

bot.on('chat', (username, message) => {
  if (username === bot.username) return;
  
  console.log(`<${username}> ${message}`);
  
  // Bot commands
  if (message.startsWith('!tp ')) {
    const coords = message.slice(4).split(' ');
    if (coords.length === 3) {
      bot.chat(`/tp ${username} ${coords[0]} ${coords[1]} ${coords[2]}`);
    }
  }
  else if (message === '!help') {
    bot.chat('Commands: !tp x y z - teleport you');
  }
  else {
    // Echo the message back
    bot.chat(`${username}: ${message}`);
  }
});

bot.on('playerJoined', (player) => {
  console.log(`${player.username} joined the server.`);
  setTimeout(() => {
    bot.chat(`Welcome ${player.username}! I'm an echo bot - I'll repeat everything you say.`);
  }, 1000);
});

bot.on('playerLeft', (player) => {
  console.log(`${player.username} left the server.`);
  bot.chat(`Goodbye ${player.username}! Come back soon!`);
});

bot.on('kicked', (reason, loggedIn) => {
  console.log(`Bot was kicked from the server:`, JSON.stringify(reason, null, 2));
});

bot.on('error', (err) => {
  console.log('Bot error:', err);
});

bot.on('end', () => {
  console.log('Bot disconnected from server');
  setTimeout(() => {
    console.log('Attempting to reconnect...');
    // Create a new bot instance for reconnection
    const newBot = mineflayer.createBot({
      host: process.env.MC_HOST || 'localhost',
      port: parseInt(process.env.MC_PORT) || 25565,
      username: process.env.MC_USERNAME || 'ChatBot',
      password: process.env.MC_PASSWORD || null,
      version: false,
      auth: 'offline'
    });
  }, 5000);
});

process.on('SIGINT', () => {
  console.log('Shutting down bot...');
  bot.quit('Bot shutting down');
  process.exit(0);
});