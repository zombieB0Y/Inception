#!/bin/bash
set -e

echo "Wait MariaDB"
until mariadb-admin ping -h"mariadb" --silent; do
    echo "sleep"
    sleep 2
done
echo "MariaDB up"

if [ ! -f /var/www/html/wp-config.php ]; then
    echo "configuring WordPress"
    wp core download --allow-root --path='/var/www/html'

    wp config create --allow-root \
        --dbname="${MYSQL_DATABASE}" \
        --dbuser="${MYSQL_USER}" \
        --dbpass="${MYSQL_PASSWORD}" \
        --dbhost="mariadb:3306" \
        --path='/var/www/html'

    wp core install --allow-root \
        --url="https://${DOMAIN_NAME}" \
        --title="Inception" \
        --admin_user="${WP_ADMIN_USER}" \
        --admin_password="${WP_ADMIN_PASSWORD}" \
        --admin_email="${WP_ADMIN_EMAIL}" \
        --path='/var/www/html'

    # 4. Create the mandatory second (non-admin) user
    wp user create --allow-root \
        "${WP_USER}" "${WP_EMAIL}" \
        --user_pass="${WP_PASSWORD}" \
        --role=author \
        --path='/var/www/html'

    echo "WordPress installation complete!"
else
    echo "WordPress is already installed and configured."
fi

# Ensure web root ownership is set to www-data (Nginx / PHP-FPM default user)
chown -R www-data:www-data /var/www/html

# Start PHP-FPM in the foreground (-F flag stops it from daemonizing/exiting)
echo "Starting PHP-FPM..."
exec php-fpm7.4 -F