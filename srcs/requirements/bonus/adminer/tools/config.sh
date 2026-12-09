#!/bin/bash

wget "http://www.adminer.org/latest.php" -O /var/www/html/index.php

chown www-data:www-data /var/www/html/index.php
chmod 755 /var/www/html/index.php

exec php -S 0.0.0.0:80 -t /var/www/html
