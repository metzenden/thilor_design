#!/usr/bin/env bash
#
# Script de mise à jour du VPS de recette THILOR DESIGN.
# À lancer directement sur le serveur, depuis n'importe quel dossier :
#
#   bash /var/www/thilor-design/thilor_design/deploy.sh
#
# Récupère le dernier code depuis GitHub, réinstalle les dépendances si besoin,
# reconstruit les assets front-end, vide les caches et relance PHP-FPM.

set -euo pipefail

PROJECT_DIR="/var/www/thilor-design/thilor_design"
PHP_FPM_SERVICE="php8.3-fpm"

echo "==> Déploiement THILOR DESIGN — $(date '+%Y-%m-%d %H:%M:%S')"

cd "$PROJECT_DIR"

echo "==> git pull"
git pull origin main

echo "==> composer install"
composer install --no-dev --optimize-autoloader --no-interaction

echo "==> npm install"
npm install

echo "==> npm run build"
npm run build

echo "==> migrations (sans danger si aucune nouvelle migration)"
php artisan migrate --force

echo "==> vidage des caches"
php artisan optimize:clear

echo "==> redémarrage de PHP-FPM"
sudo systemctl restart "$PHP_FPM_SERVICE"

echo "==> Terminé. Site : http://51.91.58.139:5000"
