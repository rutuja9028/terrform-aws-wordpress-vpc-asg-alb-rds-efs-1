#!/bin/bash
set -xe

yum update -y
amazon-linux-extras enable php8.1
yum install -y httpd php php-mysqlnd php-gd php-xml php-mbstring php-json php-curl amazon-efs-utils wget

systemctl enable httpd
systemctl start httpd

mkdir -p /var/www/html

echo "Mounting EFS..."
mount -t efs ${efs_id}:/ /var/www/html
echo "${efs_id}:/ /var/www/html efs _netdev,tls 0 0" >> /etc/fstab

if [ ! -f /var/www/html/wp-config.php ]; then
  cd /tmp
  wget https://wordpress.org/latest.tar.gz
  tar -xzf latest.tar.gz
  cp -r wordpress/* /var/www/html/
  cp /var/www/html/wp-config-sample.php /var/www/html/wp-config.php
  sed -i "s/database_name_here/wordpress_db/" /var/www/html/wp-config.php
  sed -i "s/username_here/admin/" /var/www/html/wp-config.php
  sed -i "s/password_here/${db_password}/" /var/www/html/wp-config.php
  sed -i "s/localhost/${db_id}/" /var/www/html/wp-config.php

  chown -R apache:apache /var/www/html
  chmod -R 755 /var/www/html
fi

systemctl restart httpd
