#!/usr/bin/env bash
#
# Script de mise à jour du VPS de recette THILOR DESIGN.
# À lancer directement sur le serveur, depuis n'importe quel dossier :
#
#   bash /var/www/thilor-design/thilor_design/deploy.sh
#
# Récupère le dernier code depuis GitHub, réinstalle les dépendances si besoin,
# reconstruit les assets front-end, vide les caches et relance PHP-FPM.
#
# Site servi en production par Nginx + PHP-FPM (php8.4-fpm) sur
# https://thilordesign.com — voir /etc/nginx/sites-available/thilordesign.com.

set -euo pipefail

PROJECT_DIR="/var/www/thilor-design/thilor_design"
PHP_FPM_SERVICE="php8.4-fpm"

echo "==> Déploiement THILOR DESIGN — $(date '+%Y-%m-%d %H:%M:%S')"

cd "$PROJECT_DIR"

echo "==> git pull"
git pull origin main

echo "==> composer install"
composer install --no-dev --optimize-autoloader --no-interaction

echo "==> npm install"
npm install

# npm bloque par sécurité les scripts d'installation natifs (ex. esbuild,
# utilisé par Vite) tant qu'ils ne sont pas explicitement approuvés — sans
# ça, le binaire esbuild n'est pas correctement installé et "npm run build"
# échoue avec une erreur de permission. "|| true" : ne bloque pas si déjà
# approuvé ou si la commande n'existe pas sur une version de npm plus ancienne.
npm install-scripts approve esbuild 2>/dev/null || true

echo "==> npm run build"
npm run build

echo "==> migrations (sans danger si aucune nouvelle migration)"
php artisan migrate --force

echo "==> vidage des caches"
php artisan optimize:clear

# Si ce script est lancé en root (ex. via "sudo -i"), les fichiers récupérés/
# générés (git, composer, npm) lui appartiennent au lieu de www-data, ce qui
# peut empêcher PHP-FPM d'écrire dans storage/ ensuite.
echo "==> permissions (www-data)"
sudo chown -R www-data:www-data "$PROJECT_DIR"

echo "==> redémarrage de PHP-FPM"
sudo systemctl restart "$PHP_FPM_SERVICE"

echo "==> Terminé. Site : https://thilordesign.com"
