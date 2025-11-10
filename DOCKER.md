# osTicket Docker Setup

This repository includes Docker configuration files to easily run osTicket in containerized environments.

## Prerequisites

- Docker Engine 20.10 or later
- Docker Compose 2.0 or later

## Quick Start

1. **Clone the repository** (if not already done):
   ```bash
   git clone https://github.com/osTicket/osTicket.git
   cd osTicket
   ```

2. **Create environment file**:
   ```bash
   cp .env.example .env
   ```

3. **Edit the `.env` file** with your preferred settings:
   ```bash
   nano .env
   ```

4. **Start the containers**:
   ```bash
   docker-compose up -d
   ```

5. **Access the installation wizard**:
   - Open your browser and navigate to: `http://localhost:8080/setup/`
   - Follow the installation wizard

6. **Database configuration during installation**:
   - MySQL Hostname: `mysql` (or use the value from `MYSQL_HOST` in `.env`)
   - MySQL Database: `osticket` (or use the value from `MYSQL_DATABASE` in `.env`)
   - MySQL Username: `osticket` (or use the value from `MYSQL_USER` in `.env`)
   - MySQL Password: `osticket_password` (or use the value from `MYSQL_PASSWORD` in `.env`)

7. **Complete the installation** and delete the setup directory:
   ```bash
   docker-compose exec osticket rm -rf /var/www/html/setup
   ```

## Services

The Docker Compose setup includes three services:

### 1. osTicket Application
- **Container name**: `osticket-app`
- **Port**: `8080` (configurable via `HTTP_PORT` in `.env`)
- **Access**: `http://localhost:8080`

### 2. MySQL Database
- **Container name**: `osticket-mysql`
- **Port**: `3306` (configurable via `MYSQL_EXTERNAL_PORT` in `.env`)
- **Version**: MySQL 8.0

### 3. phpMyAdmin (Optional)
- **Container name**: `osticket-phpmyadmin`
- **Port**: `8081` (configurable via `PHPMYADMIN_PORT` in `.env`)
- **Access**: `http://localhost:8081`
- **Purpose**: Web-based database management interface

## Environment Variables

Key environment variables in `.env`:

| Variable | Default | Description |
|----------|---------|-------------|
| `HTTP_PORT` | `8080` | Port for osTicket web interface |
| `MYSQL_HOST` | `mysql` | MySQL hostname |
| `MYSQL_PORT` | `3306` | MySQL port |
| `MYSQL_DATABASE` | `osticket` | MySQL database name |
| `MYSQL_USER` | `osticket` | MySQL user |
| `MYSQL_PASSWORD` | `osticket_password` | MySQL password |
| `MYSQL_ROOT_PASSWORD` | `root_password` | MySQL root password |
| `PHPMYADMIN_PORT` | `8081` | phpMyAdmin web interface port |
| `TZ` | `UTC` | Timezone |

## Docker Commands

### Start containers
```bash
docker-compose up -d
```

### Stop containers
```bash
docker-compose down
```

### Stop containers and remove volumes (WARNING: This deletes all data)
```bash
docker-compose down -v
```

### View logs
```bash
# All services
docker-compose logs -f

# Specific service
docker-compose logs -f osticket
docker-compose logs -f mysql
```

### Restart services
```bash
docker-compose restart
```

### Access container shell
```bash
# osTicket container
docker-compose exec osticket bash

# MySQL container
docker-compose exec mysql bash
```

### Rebuild containers
```bash
docker-compose up -d --build
```

## Data Persistence

The following Docker volumes are created for data persistence:

- `mysql-data`: MySQL database files
- `osticket-data`: osTicket configuration files
- `osticket-uploads`: File attachments and uploads

To backup these volumes, you can use:

```bash
# Backup MySQL database
docker-compose exec mysql mysqldump -u root -p$MYSQL_ROOT_PASSWORD osticket > osticket-backup.sql

# Restore MySQL database
docker-compose exec -T mysql mysql -u root -p$MYSQL_ROOT_PASSWORD osticket < osticket-backup.sql
```

## Customization

### PHP Configuration

PHP settings are configured in the Dockerfile. To modify:

1. Edit the `Dockerfile` and update the PHP configuration section
2. Rebuild the container:
   ```bash
   docker-compose up -d --build osticket
   ```

### MySQL Configuration

MySQL settings can be customized in `docker/mysql/custom.cnf`.

After making changes, restart the MySQL container:
```bash
docker-compose restart mysql
```

### Apache Configuration

The Apache VirtualHost configuration is in the `Dockerfile`. To modify:

1. Edit the Apache configuration section in `Dockerfile`
2. Rebuild the container:
   ```bash
   docker-compose up -d --build osticket
   ```

## Troubleshooting

### Container won't start
```bash
# Check logs
docker-compose logs osticket

# Check MySQL connection
docker-compose exec osticket ping mysql
```

### Permission issues
```bash
# Fix permissions
docker-compose exec osticket chown -R www-data:www-data /var/www/html
```

### Database connection errors
1. Verify MySQL is running:
   ```bash
   docker-compose ps
   ```

2. Check MySQL credentials in `.env` match those used during installation

3. Test MySQL connection:
   ```bash
   docker-compose exec osticket mysql -h mysql -u osticket -p
   ```

### Reset installation
```bash
# WARNING: This will delete all data
docker-compose down -v
docker-compose up -d
```

## Production Deployment

For production use, consider:

1. **Change default passwords** in `.env`
2. **Use environment-specific `.env` files**
3. **Enable HTTPS** with a reverse proxy (nginx, Traefik, etc.)
4. **Configure regular backups** of the database and uploads
5. **Set appropriate resource limits** in `docker-compose.yml`
6. **Use Docker secrets** for sensitive data instead of `.env` files
7. **Monitor logs** and set up alerts
8. **Keep Docker images updated** regularly

### Example with nginx reverse proxy

```yaml
# docker-compose.override.yml
version: '3.8'

services:
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf:ro
      - ./ssl:/etc/nginx/ssl:ro
    depends_on:
      - osticket
```

## Upgrading osTicket

1. **Backup your data** (database and attachments)
2. **Pull the latest code**:
   ```bash
   git pull
   ```
3. **Rebuild containers**:
   ```bash
   docker-compose up -d --build
   ```
4. **Run the upgrade wizard** if prompted
5. **Clear cache** if needed

## Support

For osTicket-specific questions, please refer to:
- [osTicket Documentation](https://docs.osticket.com/)
- [osTicket Forum](https://forum.osticket.com/)

For Docker-specific issues:
- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)

## License

osTicket is released under the GPL2 license. See LICENSE.txt for details.
