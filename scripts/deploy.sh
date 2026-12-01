#!/bin/sh
# Déploie la page de maintenance AutoTracker sur le VPS.
# Le mot de passe vient de la variable VPS_PASSWORD (jamais écrit ici).
set -eu
HOST=root@141.11.185.92
DOCROOT=/var/www/autotracker-maintenance
ROOTDIR=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
[ -n "${VPS_PASSWORD:-}" ] || { echo "VPS_PASSWORD manquant"; exit 1; }
export SSHPASS="$VPS_PASSWORD"
SSH="sshpass -e ssh -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=$HOME/.ssh/known_hosts_vps -o PreferredAuthentications=password -o PubkeyAuthentication=no"
$SSH $HOST "mkdir -p $DOCROOT /var/www/certbot"
rsync -az --delete \
  --exclude '.git/' \
  --exclude '.gitignore' \
  --exclude 'scripts/' \
  --exclude 'deploy/' \
  --exclude 'README.md' \
  --exclude 'NOTICE' \
  -e "$SSH" \
  "$ROOTDIR"/ $HOST:$DOCROOT/
rsync -az -e "$SSH" "$ROOTDIR/deploy/nginx-autotracker.fr.conf" $HOST:/tmp/autotracker.fr.conf
$SSH $HOST 'set -e
V=/etc/nginx/sites-available/autotracker.fr
if ! cmp -s /tmp/autotracker.fr.conf $V; then
  [ -f $V ] && cp $V /root/autotracker.fr.conf.bak
  cp /tmp/autotracker.fr.conf $V
  ln -sf $V /etc/nginx/sites-enabled/autotracker.fr
  if nginx -t 2>/dev/null; then
    systemctl reload nginx
    echo "vhost mis à jour"
  else
    if [ -f /root/autotracker.fr.conf.bak ]; then cp /root/autotracker.fr.conf.bak $V; else rm -f /etc/nginx/sites-enabled/autotracker.fr; fi
    nginx -t && echo "nginx -t a échoué : ancien vhost remis"
    exit 1
  fi
else
  echo "vhost inchangé"
fi
chown -R www-data:www-data /var/www/autotracker-maintenance
'
echo "Déployé dans $DOCROOT"
