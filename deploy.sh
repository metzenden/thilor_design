#!/usr/bin/env bash
#
# Script de mise à jour du VPS de recette THILOR DESIGN.
# À lancer directement sur le serveur, depuis n'importe quel dossier :
#
#   bash /var/www/thilor-design/thilor_design/deploy.sh
#
# Récupère le dernier code depuis GitHub, réinstalle les dépendances si besoin,
# reconstruit les assets front-end, vide les caches et relance le serveur.
#
# NOTE — architecture actuelle de ce VPS de recette : le site est servi
# directement par le serveur de développement intégré de PHP
# (`php artisan serve`), PAS par Nginx + PHP-FPM comme prévu dans
# docs/DEPLOIEMENT_UBUNTU_NGINX.md. Ce n'est pas adapté à une vraie mise en
# production (pas de redémarrage automatique en cas de crash/reboot, un seul
# process). À remplacer par le vrai Nginx + PHP-FPM documenté dès que
# possible.

set -euo pipefail

PROJECT_DIR="/var/www/thilor-design/thilor_design"
APP_PORT=5000
SERVE_LOG="/var/log/thilor-design-serve.log"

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

echo "==> redémarrage du serveur applicatif (port $APP_PORT)"
fuser -k "${APP_PORT}/tcp" 2>/dev/null || true
sleep 1
nohup php artisan serve --host=0.0.0.0 --port="$APP_PORT" > "$SERVE_LOG" 2>&1 &
disown

echo "==> Terminé. Site : http://51.91.58.139:${APP_PORT}"
