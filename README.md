# AutoTracker — page de maintenance

Page « arrive bientôt » pour [autotracker.fr](https://autotracker.fr) : rapports d’historique véhicule, marque Tracker (sœur de [Fuel Tracker](https://fueltracker.fr)), un projet [Shai Company](https://shaicompany.com).

La mise en page reprend celle du dépôt [Shai-company-website](https://github.com/Shai-Company-Ltd/Shai-company-website) (elle-même adaptée de la [page de maintenance Stadtpuls](https://github.com/technologiestiftung/stadtpuls-maintenance-page), licence MIT — voir `NOTICE`). Les couleurs sont celles d’AutoTracker : bleu `#2563EB` et vert de la famille Tracker `#12B76A`.

## Contenu

- `index.html` : la page
- `maintenance/` : polices, styles, logo et mosaïque
- `assets/` : image de fond (WebP + JPEG)
- `robots.txt` : `Disallow: /` (la page a aussi une balise `noindex`)
- `deploy/nginx-autotracker.fr.conf` : vhost nginx (HTTP 503 + `Retry-After` pour le HTML ; les fichiers statiques restent en 200)
- `scripts/deploy.sh` : copie vers le VPS

## Déploiement

VPS `141.11.185.92`, racine web `/var/www/autotracker-maintenance`, vhost `autotracker.fr`.

```bash
export VPS_PASSWORD='…'   # ne jamais l’écrire dans le dépôt
./scripts/deploy.sh
```

Le script teste `nginx -t` avant de recharger nginx. Il ne touche pas aux autres sites.

## DNS (à remplir chez OVH)

Le domaine `autotracker.fr` est déjà enregistré chez OVH. Il pointe encore vers l’hébergement d’attente OVH, pas vers le VPS. À créer ou modifier dans la zone DNS :

| Type | Nom | Cible |
|------|-----|--------|
| A | `@` (autotracker.fr) | `141.11.185.92` |
| A | `www` | `141.11.185.92` |

**IPv6 (AAAA) :** aujourd’hui un enregistrement AAAA pointe encore vers l’hébergement OVH. Il faut le **supprimer** pour `@` et `www`, sinon les visiteurs en IPv6 iront sur la page d’attente OVH au lieu du VPS. Comme pour fueltracker.fr et shaicompany.com, on ne publie pas d’AAAA vers le VPS.

Ne pas modifier les enregistrements MX, TXT ou SPF (mail).

La propagation peut prendre de quelques minutes à quelques heures.

## HTTPS

HTTPS est en place (Let’s Encrypt, renouvellement par `certbot.timer`). Le fichier `deploy/nginx-autotracker.fr.conf` reprend le vhost avec les lignes gérées par Certbot : un `git pull` puis `./scripts/deploy.sh` ne doit pas les retirer. Si le certificat doit être recréé :

```bash
certbot --nginx -d autotracker.fr -d www.autotracker.fr --non-interactive --agree-tos --no-eff-email --redirect
```

## Vérification (avant le DNS)

```bash
curl -sI --resolve autotracker.fr:80:141.11.185.92 http://autotracker.fr/
```

On attend un `HTTP/1.1 503`, un en-tête `Retry-After`, et le HTML de la page.
