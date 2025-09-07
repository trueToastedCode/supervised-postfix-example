FROM boky/postfix:latest

# Install bash
RUN apt-get update && apt-get install -y bash supervisor tini && rm -rf /var/lib/apt/lists/*

# Expand configurations
RUN cat >> /etc/supervisord.conf <<EOL

[program:background]
command=/usr/local/bin/background.sh
stdout_logfile=/dev/stdout
stdout_logfile_maxbytes=0
stderr_logfile=/dev/stderr
stderr_logfile_maxbytes=0
autorestart=true
autostart=true
priority=2
stopwaitsecs=5
stopsignal=TERM

[eventlistener:watcher]
command=/usr/local/bin/watcher.sh
events=PROCESS_STATE_EXITED
autostart=true
autorestart=false
stderr_logfile=/dev/stderr
stderr_logfile_maxbytes=0
stdout_logfile=/dev/stdout
stdout_logfile_maxbytes=0
buffer_size=100
EOL

# Copy scripts
COPY background.sh /usr/local/bin/background.sh
COPY watcher.sh /usr/local/bin/watcher.sh
COPY setup-functions.sh /usr/local/bin/setup-functions.sh
ADD additional-config.sh /docker-init.db/

# Make script executable
RUN chmod +x /usr/local/bin/background.sh /usr/local/bin/watcher.sh /usr/local/bin/setup-functions.sh /docker-init.db/additional-config.sh

# Use tini as PID 1 for proper init behavior
CMD ["/usr/bin/tini", "--", "/scripts/run.sh"]
