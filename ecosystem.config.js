// ecosystem.config.js — PM2 process manager configuration
module.exports = {
  apps: [
    {
      name:         'discord-bot',
      script:       'src/index.js',
      instances:    1,               // Discord bots should always be single-instance
      autorestart:  true,
      watch:        false,           // Never watch in production
      max_memory_restart: '512M',
      env_production: {
        NODE_ENV: 'production',
      },
      // Graceful shutdown
      kill_timeout:  5000,
      listen_timeout: 10000,
      // Log management
      log_date_format: 'YYYY-MM-DD HH:mm:ss',
      error_file:  './logs/pm2-error.log',
      out_file:    './logs/pm2-out.log',
      merge_logs:  true,
    },
    {
      // Optional: run dashboard as a separate process
      name:        'discord-dashboard',
      script:      'src/dashboard/server.js',
      instances:   1,
      autorestart: true,
      watch:       false,
      env_production: {
        NODE_ENV:        'production',
        START_DASHBOARD: 'true',
      },
      error_file: './logs/dashboard-error.log',
      out_file:   './logs/dashboard-out.log',
    },
  ],
};
