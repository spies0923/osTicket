#!/bin/bash
set -e

# Function to wait for MySQL to be ready
wait_for_mysql() {
    echo "Waiting for MySQL to be ready..."
    max_attempts=30
    attempt=0

    while [ $attempt -lt $max_attempts ]; do
        if mysql -h"$MYSQL_HOST" -P"$MYSQL_PORT" -u"$MYSQL_USER" -p"$MYSQL_PASSWORD" -e "SELECT 1" "$MYSQL_DATABASE" >/dev/null 2>&1; then
            echo "MySQL is ready!"
            return 0
        fi

        attempt=$((attempt + 1))
        echo "MySQL is not ready yet (attempt $attempt/$max_attempts)..."
        sleep 2
    done

    echo "ERROR: MySQL is not ready after $max_attempts attempts"
    return 1
}

# Set proper permissions
echo "Setting proper file permissions..."
chown -R www-data:www-data /var/www/html
find /var/www/html -type d -exec chmod 755 {} \;
find /var/www/html -type f -exec chmod 644 {} \;

# Make setup directory writable if it exists
if [ -d "/var/www/html/setup" ]; then
    chmod -R 777 /var/www/html/setup
fi

# Check if we need to wait for MySQL
if [ -n "$MYSQL_HOST" ]; then
    wait_for_mysql
fi

# Check if osTicket is already configured
if [ ! -f "/var/www/html/include/ost-config.php" ]; then
    echo "==================================================================="
    echo "osTicket is not yet configured."
    echo "Please visit http://localhost:${HTTP_PORT:-8080}/setup/ to begin installation."
    echo ""
    echo "Database Configuration:"
    echo "  MySQL Hostname: ${MYSQL_HOST:-mysql}"
    echo "  MySQL Database: ${MYSQL_DATABASE:-osticket}"
    echo "  MySQL Username: ${MYSQL_USER:-osticket}"
    echo "  MySQL Password: ${MYSQL_PASSWORD:-osticket_password}"
    echo "==================================================================="
else
    echo "osTicket configuration file found."

    # Set configuration file permissions
    chmod 644 /var/www/html/include/ost-config.php
    chown www-data:www-data /var/www/html/include/ost-config.php
fi

# Create attachments directory if it doesn't exist
if [ ! -d "/var/www/html/include/attachments" ]; then
    echo "Creating attachments directory..."
    mkdir -p /var/www/html/include/attachments
    chown www-data:www-data /var/www/html/include/attachments
    chmod 755 /var/www/html/include/attachments
fi

echo "Starting Apache..."
exec "$@"
