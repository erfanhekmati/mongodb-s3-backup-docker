# ==========================================================
# MongoDB Backup to S3 - by Erfan Hekmati
# Base image: Ubuntu 22.04 (Jammy)
# ==========================================================
FROM ubuntu:22.04

LABEL maintainer="Erfan Hekmati <erfanhekmati8@gmail.com>" \
      description="A lightweight Docker image to backup MongoDB databases to S3-compatible storage (e.g. MinIO, AWS S3)." \
      version="1.0.0"

# Prevent interactive timezone selection
ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=UTC

# Install dependencies
RUN apt-get update && \
    apt-get install -y curl gnupg cron awscli tzdata && \
    # Add official MongoDB repository for tools
    curl -fsSL https://pgp.mongodb.com/server-7.0.asc | gpg --dearmor -o /usr/share/keyrings/mongodb-server-7.0.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/mongodb-server-7.0.gpg] https://repo.mongodb.org/apt/ubuntu jammy/mongodb-org/7.0 multiverse" > /etc/apt/sources.list.d/mongodb-org-7.0.list && \
    apt-get update && \
    apt-get install -y mongodb-database-tools && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

# Create directories
RUN mkdir -p /scripts /backups /var/log

# Copy backup script
COPY backup.sh /scripts/backup.sh
RUN chmod +x /scripts/backup.sh

# Default cron schedule (or override with CRON_PRESET like EVERY_HOUR)
ENV CRON_SCHEDULE="0 */6 * * *"

# Copy entrypoint to export env vars for cron before starting
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# Start cron in foreground
ENTRYPOINT ["/entrypoint.sh"]
