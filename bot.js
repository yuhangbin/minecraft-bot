const mineflayer = require('mineflayer');
require('dotenv').config();

const bot = mineflayer.createBot({
  host: process.env.MC_HOST || 'localhost',
  port: parseInt(process.env.MC_PORT) || 25565,
  username: process.env.MC_USERNAME || 'ChatBot',
  password: process.env.MC_PASSWORD || null,
  version: process.env.MC_VERSION || 'auto'
});

bot.on('spawn', () => {
  console.log('Bot has spawned in the server!');
  bot.chat('Hello! I\'m your friendly chatbot. Type !help for commands.');
});

bot.on('chat', (username, message) => {
  if (username === bot.username) return;
  
  console.log(`<${username}> ${message}`);
  
  if (message.startsWith('!help')) {
    bot.chat('Available commands: !help, !joke, !time, !players, !hello');
    return;
  }
  
  if (message.startsWith('!joke')) {
    const jokes = [
      'Why don\'t skeletons fight each other? They don\'t have the guts!',
      'What do you call a sleeping bull in Minecraft? A bulldozer!',
      'Why did the creeper go to therapy? It had explosive anger issues!',
      'What\'s a zombie\'s favorite type of music? Dead metal!',
      'Why don\'t endermen ever win at poker? They always teleport when they get a good hand!'
    ];
    const randomJoke = jokes[Math.floor(Math.random() * jokes.length)];
    bot.chat(randomJoke);
    return;
  }
  
  if (message.startsWith('!time')) {
    const timeOfDay = bot.time.timeOfDay;
    const minecraftHours = Math.floor((timeOfDay + 6000) / 1000) % 24;
    const minecraftMinutes = Math.floor(((timeOfDay + 6000) % 1000) / 16.67);
    bot.chat(`Current time: ${minecraftHours.toString().padStart(2, '0')}:${minecraftMinutes.toString().padStart(2, '0')}`);
    return;
  }
  
  if (message.startsWith('!players')) {
    const playerCount = Object.keys(bot.players).length;
    bot.chat(`There are ${playerCount} players online.`);
    return;
  }
  
  if (message.startsWith('!hello')) {
    bot.chat(`Hello ${username}! Nice to meet you!`);
    return;
  }
  
  if (message.toLowerCase().includes('hello') || message.toLowerCase().includes('hi')) {
    bot.chat(`Hello ${username}!`);
    return;
  }
  
  if (message.toLowerCase().includes('how are you')) {
    const responses = [
      'I\'m doing great, thanks for asking!',
      'Pretty good! Just enjoying the blocky world.',
      'Fantastic! Ready to help with anything you need.',
      'Good as always! How are you doing?'
    ];
    const randomResponse = responses[Math.floor(Math.random() * responses.length)];
    bot.chat(randomResponse);
    return;
  }
  
  if (message.toLowerCase().includes('thank')) {
    bot.chat('You\'re welcome! Happy to help!');
    return;
  }
});

bot.on('playerJoined', (player) => {
  console.log(`${player.username} joined the server.`);
  setTimeout(() => {
    bot.chat(`Welcome to the server, ${player.username}! Type !help for commands.`);
  }, 1000);
});

bot.on('playerLeft', (player) => {
  console.log(`${player.username} left the server.`);
  bot.chat(`Goodbye ${player.username}! Come back soon!`);
});

bot.on('kicked', (reason, loggedIn) => {
  console.log(`Bot was kicked from the server: ${reason}`);
});

bot.on('error', (err) => {
  console.log('Bot error:', err);
});

bot.on('end', () => {
  console.log('Bot disconnected from server');
  setTimeout(() => {
    console.log('Attempting to reconnect...');
    bot.connect();
  }, 5000);
});

process.on('SIGINT', () => {
  console.log('Shutting down bot...');
  bot.quit('Bot shutting down');
  process.exit(0);
});