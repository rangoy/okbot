#!/usr/bin/env bash
# Deploy index.html to https://okbot.rangoy.com/ (static site on rangoya.no, see /srv/hosting/README.md)
set -euo pipefail
cd "$(dirname "$0")"
rsync -c --chmod=F644 --rsync-path='sudo -u hosting rsync' index.html \
    rangoy@rangoy.com:/srv/hosting/sites/okbot.rangoy.com/docs/index.html
curl -fsS -o /dev/null -w 'https://okbot.rangoy.com/ -> %{http_code}\n' https://okbot.rangoy.com/
