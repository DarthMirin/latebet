require('dotenv').config();
const { Client, GatewayIntentBits } = require('discord.js');
const { joinVoiceChannel } = require('@discordjs/voice');
const WebSocket = require('ws');
const prism = require('prism-media');
const https = require('https');
const fs = require('fs');

// Validate environment variables
const DISCORD_TOKEN = process.env.SERVER16_BOT_TOKEN;
const CHANNEL_ID = process.env.SERVER16_CHANNEL_ID;
const PORT = process.env.SERVER16_PORT || 8016;

if (!DISCORD_TOKEN) {
  console.error('Ошибка: SERVER16_BOT_TOKEN не указан в .env файле');
  process.exit(1);
}
if (!CHANNEL_ID) {
  console.error('Ошибка: SERVER16_CHANNEL_ID не указан в .env файле');
  process.exit(1);
}
console.log('SERVER16_BOT_TOKEN:', DISCORD_TOKEN ? 'Загружен' : 'Не загружен');
console.log('SERVER16_CHANNEL_ID:', CHANNEL_ID);

// HTTPS server options
const options = {
  cert: fs.readFileSync('./certs/fullchain.pem'),
  key: fs.readFileSync('./certs/privkey.pem'),
};

// Initialize HTTPS server and WebSocket
const server = https.createServer(options);
const wss = new WebSocket.Server({ server });
const wsClients = new Set();

wss.on('connection', (ws) => {
  wsClients.add(ws);
  console.log(`Новый слушатель на event. Всего: ${wsClients.size}`);
  ws.on('close', () => {
    wsClients.delete(ws);
    console.log(`Слушатель отключился от event. Всего: ${wsClients.size}`);
  });
  ws.on('error', (error) => {
    console.error('WebSocket ошибка:', error.message);
  });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Server3 запущен на порту ${PORT}`);
});

// Initialize Discord client
const client = new Client({
  intents: [
    GatewayIntentBits.Guilds,
    GatewayIntentBits.GuildVoiceStates,
    GatewayIntentBits.GuildMessages,
  ],
});

// Store active streams and decoders
const streams = new Map(); // Map<userId, stream>
const decoders = new Map(); // Map<userId, decoder>

// Simple PCM mixing function
function mixPcmBuffers(buffers) {
  if (buffers.length === 0) return null;
  if (buffers.length === 1) return buffers[0];

  // Ensure all buffers are the same length
  const maxLength = Math.max(...buffers.map((b) => b.length));
  const mixed = Buffer.alloc(maxLength);

  for (const buffer of buffers) {
    for (let i = 0; i < buffer.length; i += 2) {
      // Mix 16-bit PCM samples (sum and clamp)
      const sample = mixed.readInt16LE(i) + buffer.readInt16LE(i);
      mixed.writeInt16LE(Math.max(-32768, Math.min(32767, sample)), i);
    }
  }
  return mixed;
}

client.on('ready', async () => {
  console.log(`Бот ${client.user.tag} онлайн на event!`);
  const channel = client.channels.cache.get(CHANNEL_ID);

  if (!channel) {
    console.error(`Ошибка: Канал с ID ${CHANNEL_ID} не найден`);
    return;
  }
  if (!channel.isVoiceBased()) {
    console.error(`Ошибка: Канал с ID ${CHANNEL_ID} не является голосовым`);
    return;
  }

  try {
    const connection = joinVoiceChannel({
      channelId: channel.id,
      guildId: channel.guild.id,
      adapterCreator: channel.guild.voiceAdapterCreator,
    });
    console.log(`Бот подключился к голосовому каналу: ${channel.name}`);

    const receiver = connection.receiver;

    // Function to subscribe to a user's audio
    const subscribeUser = (userId) => {
      if (streams.has(userId)) return; // Already subscribed
      console.log(`Начинаем захват аудио от пользователя: ${userId}`);
      const stream = receiver.subscribe(userId, { end: 'manual' });
      const decoder = new prism.opus.Decoder({
        frameSize: 960,
        channels: 2,
        rate: 48000,
      });

      stream.pipe(decoder);
      streams.set(userId, stream);
      decoders.set(userId, decoder);

      // Collect PCM chunks in a buffer for mixing
      const pcmChunks = new Map();
      decoder.on('data', (chunk) => {
        pcmChunks.set(userId, chunk);
        // Mix all available chunks
        const mixed = mixPcmBuffers([...pcmChunks.values()]);
        if (mixed) {
          console.log(`Отправка смешанного аудио: ${mixed.length} байт`);
          for (const ws of wsClients) {
            if (ws.readyState === WebSocket.OPEN) {
              ws.send(mixed);
            }
          }
        }
      });

      stream.on('error', (error) => {
        console.error(`Ошибка аудио-потока для ${userId}:`, error.message);
      });
      decoder.on('error', (error) => {
        console.error(`Ошибка декодера для ${userId}:`, error.message);
      });
    };

    // Function to unsubscribe from a user's audio
    const unsubscribeUser = (userId) => {
      if (streams.has(userId)) {
        console.log(`Прекращаем захват аудио от пользователя: ${userId}`);
        streams.get(userId).destroy();
        decoders.get(userId).destroy();
        streams.delete(userId);
        decoders.delete(userId);
      }
    };

    // Subscribe to all current users in the voice channel
    channel.members.forEach((member) => {
      if (!member.user.bot) { // Exclude bots
        subscribeUser(member.user.id);
      }
    });

    // Handle voice state updates (users joining/leaving/speaking)
    client.on('voiceStateUpdate', (oldState, newState) => {
      const userId = newState.member?.id;
      if (!userId || newState.member?.user.bot) return; // Ignore bots

      // User joined or moved to the target channel
      if (
        newState.channelId === CHANNEL_ID &&
        oldState.channelId !== CHANNEL_ID
      ) {
        subscribeUser(userId);
      }

      // User left the target channel
      if (
        oldState.channelId === CHANNEL_ID &&
        newState.channelId !== CHANNEL_ID
      ) {
        unsubscribeUser(userId);
      }
    });

  } catch (error) {
    console.error('Ошибка при подключении к голосовому каналу:', error.message);
  }
});

client.on('error', (error) => {
  console.error('Ошибка клиента Discord:', error.message);
});

// Login to Discord
client.login(DISCORD_TOKEN).catch((error) => {
  console.error('Ошибка входа в Discord:', error.message);
  process.exit(1);
});

// Send listener stats periodically
setInterval(() => {
  const data = {
    listeners: wsClients.size,
    uptime: Math.floor(process.uptime()),
  };
  for (const ws of wsClients) {
    if (ws.readyState === WebSocket.OPEN) {
      ws.send(JSON.stringify(data));
    }
  }
}, 1000);