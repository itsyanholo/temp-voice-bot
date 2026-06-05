# 🤖 Enterprise Discord Bot

A production-grade Discord bot built with **Discord.js v14**, **MongoDB**, and an **Express.js dashboard**. Includes moderation, security/anti-nuke, leveling, economy, tickets, giveaways, music, and more — all organized in a clean, modular architecture.

---

## 📁 Project Structure

```
discord-bot/
├── src/
│   ├── index.js                    # Bootstrap: DB, handlers, login
│   ├── commands/
│   │   ├── moderation/             # ban, kick, mute, warn, clear, lock…
│   │   ├── security/               # security config command
│   │   ├── leveling/               # rank, leaderboard
│   │   ├── tickets/                # ticket panel + handler
│   │   ├── giveaways/              # giveaway create/end/reroll
│   │   ├── reaction-roles/         # button & select-menu role panels
│   │   ├── economy/                # balance, daily, work, bank, shop
│   │   ├── music/                  # play, skip, stop, queue, loop…
│   │   └── utility/                # avatar, userinfo, serverinfo, poll…
│   ├── events/
│   │   ├── ready.js
│   │   ├── interactionCreate.js    # slash + button + select routing
│   │   ├── messageCreate.js        # XP grants + auto-mod
│   │   ├── guildMemberAdd.js       # welcome messages + auto-roles
│   │   ├── guildMemberRemove.js    # leave messages
│   │   ├── messageDelete.js        # delete logging
│   │   ├── messageUpdate.js        # edit logging
│   │   ├── voiceStateUpdate.js     # voice XP + voice logging
│   │   └── securityEvents.js       # anti-nuke, anti-mass-ban, anti-bot
│   ├── handlers/
│   │   ├── commandHandler.js       # recursive command loader
│   │   ├── eventHandler.js         # event file loader
│   │   ├── deployCommands.js       # one-shot deploy script
│   │   └── cronHandler.js          # giveaway expiry, reminders, mute expiry
│   ├── database/
│   │   └── schemas/
│   │       ├── GuildSettings.js    # per-guild config (all systems)
│   │       ├── UserProfile.js      # XP, levels, economy, warnings
│   │       ├── Ticket.js
│   │       ├── Giveaway.js
│   │       ├── Reminder.js
│   │       ├── Mute.js
│   │       └── ShopItem.js
│   ├── utils/
│   │   ├── logger.js               # Winston logger w/ daily rotation
│   │   ├── helpers.js              # embed builders, XP math, formatters
│   │   └── permissionChecker.js    # user/bot permission middleware
│   └── dashboard/
│       ├── server.js               # Express app + passport OAuth2
│       ├── routes/
│       │   ├── auth.js             # /auth/login, /auth/callback, /auth/logout
│       │   ├── dashboard.js        # HTML page routes
│       │   └── api.js              # REST JSON API for AJAX
│       ├── views/
│       │   ├── layout.ejs
│       │   └── dashboard/
│       │       └── guild.ejs
│       └── public/
│           ├── css/dashboard.css
│           └── js/dashboard.js
├── logs/                           # Auto-created by logger
├── .env.example
├── .gitignore
├── Dockerfile
├── docker-compose.yml
├── ecosystem.config.js             # PM2 config
└── package.json
```

---

## ⚙️ Prerequisites

| Tool       | Version  |
|------------|----------|
| Node.js    | ≥ 18.0.0 |
| MongoDB    | ≥ 6.0    |
| npm        | ≥ 9.0    |

---

## 🚀 Quick Start

### 1. Clone & install

```bash
git clone https://github.com/yourname/discord-bot.git
cd discord-bot
npm install
```

### 2. Configure environment

```bash
cp .env.example .env
# Fill in all values in .env
```

Required values:

| Variable              | Description                                      |
|-----------------------|--------------------------------------------------|
| `DISCORD_TOKEN`       | Your bot token from Discord Developer Portal     |
| `DISCORD_CLIENT_ID`   | Application (client) ID                          |
| `DISCORD_CLIENT_SECRET` | Used for OAuth2 dashboard login                |
| `MONGODB_URI`         | MongoDB connection string                        |
| `SESSION_SECRET`      | Random 32+ char string for session signing       |
| `DASHBOARD_URL`       | Full public URL of your dashboard (for OAuth2)   |

### 3. Deploy slash commands

```bash
# Deploy to one guild instantly (development)
node src/handlers/deployCommands.js --guild

# Deploy globally (up to 1 hour to propagate)
node src/handlers/deployCommands.js
```

### 4. Start the bot

```bash
# Development (with auto-restart)
npm run dev

# Production
npm start
```

---

## 🐳 Docker Deployment

```bash
# Copy and fill in .env first
cp .env.example .env

# Build and start everything (bot + MongoDB)
docker-compose up -d

# View logs
docker-compose logs -f bot

# Rebuild after code changes
docker-compose up -d --build
```

---

## ⚡ PM2 Deployment (VPS)

```bash
npm install -g pm2

# Start bot + dashboard as separate processes
pm2 start ecosystem.config.js --env production

# Save process list for auto-restart on reboot
pm2 save
pm2 startup

# Monitor
pm2 monit
pm2 logs discord-bot
```

---

## 🛡️ Security Best Practices

1. **Never commit `.env`** — it's in `.gitignore`; use environment variables in CI/CD
2. **Rotate `SESSION_SECRET`** periodically; invalidates all existing sessions
3. **Restrict MongoDB** — use `authSource=admin` and a dedicated user, never expose port 27017 publicly
4. **Whitelist trusted admins** in the security system before enabling anti-nuke
5. **Use `NODE_ENV=production`** — disables debug logs, enables cookie `secure` flag
6. **Run as non-root** — the Dockerfile already creates a `botuser` account
7. **Keep dependencies updated** — run `npm audit` regularly

---

## 📋 Available Slash Commands

### Moderation
| Command       | Description                          |
|---------------|--------------------------------------|
| `/ban`        | Ban a member (with optional temp ban)|
| `/kick`       | Kick a member                        |
| `/mute`       | Role-based mute with duration        |
| `/timeout`    | Discord native timeout (up to 28d)   |
| `/warn`       | Issue a warning                      |
| `/warnings`   | List / clear / remove warnings       |
| `/clear`      | Bulk delete messages                 |
| `/slowmode`   | Set channel slowmode                 |
| `/lock`       | Lock a channel                       |
| `/unlock`     | Unlock a channel                     |

### Security
| Command          | Description                        |
|------------------|------------------------------------|
| `/security enable`   | Enable anti-nuke system        |
| `/security status`   | View all security settings     |
| `/security whitelist`| Whitelist a trusted user       |
| `/security punishment`| Set kick / ban / strip        |
| `/security threshold` | Configure action thresholds   |

### Leveling
| Command        | Description              |
|----------------|--------------------------|
| `/rank`        | View XP rank card        |
| `/leaderboard` | Server XP leaderboard    |

### Economy
| Command      | Description           |
|--------------|-----------------------|
| `/balance`   | View wallet & bank    |
| `/daily`     | Claim daily reward    |
| `/work`      | Work for coins        |
| `/bank`      | Deposit / withdraw    |
| `/transfer`  | Send coins to a user  |
| `/shop`      | Browse / buy / inventory |

### Tickets
| Command          | Description             |
|------------------|-------------------------|
| `/ticket setup`  | Configure ticket system |
| `/ticket panel`  | Send open-ticket button |
| `/ticket close`  | Close current ticket    |
| `/ticket claim`  | Claim current ticket    |

### Giveaways
| Command            | Description           |
|--------------------|-----------------------|
| `/giveaway create` | Start a giveaway      |
| `/giveaway end`    | End early             |
| `/giveaway reroll` | Pick new winners      |
| `/giveaway list`   | View active giveaways |

### Music
| Command          | Description           |
|------------------|-----------------------|
| `/music play`    | Play / queue a track  |
| `/music skip`    | Skip current track    |
| `/music stop`    | Stop and clear queue  |
| `/music queue`   | View queue            |
| `/music volume`  | Set volume (0–200)    |
| `/music loop`    | Set loop mode         |

### Utility
| Command          | Description             |
|------------------|-------------------------|
| `/avatar`        | Show user avatar        |
| `/userinfo`      | Detailed user info      |
| `/serverinfo`    | Server statistics       |
| `/poll`          | Create a quick poll     |
| `/remind`        | Set a DM reminder       |
| `/config`        | Server configuration    |
| `/reactionroles` | Role panel management   |

---

## 🌐 Dashboard

The dashboard is available at `http://localhost:3000` (or your configured `DASHBOARD_URL`).

- Login with Discord OAuth2
- Manage logging channels
- Toggle auto-moderation features
- View and close tickets
- Configure the welcome system
- Adjust leveling XP rates
- Review economy leaderboards

---

## 🔧 Adding New Commands

1. Create `src/commands/<category>/mycommand.js`
2. Export `{ data, execute }`:

```js
const { SlashCommandBuilder } = require('discord.js');

module.exports = {
  data: new SlashCommandBuilder()
    .setName('mycommand')
    .setDescription('Does something cool'),

  cooldown: 5,                           // optional, seconds
  guildOnly: true,                       // optional
  userPermissions: [],                   // optional PermissionFlagsBits[]

  async execute(interaction, client) {
    await interaction.reply('Hello!');
  },
};
```

3. Re-run `node src/handlers/deployCommands.js --guild` to register it.

---

## 📄 License

MIT — free to use, modify, and distribute.
