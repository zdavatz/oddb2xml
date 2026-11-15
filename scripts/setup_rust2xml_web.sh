#!/usr/bin/env bash
#
# setup_rust2xml_web.sh — serve the rust2xml search page at
# https://mediupdatexml.oddb.org/suche/ (the counterpart of trindex.oddb.org
# in cosmon, user 15.11.2026).
#
# rust2xml-web (rust2xml repo, src/web.rs) listens on 127.0.0.1:3020 and reads
# the database the 03:00 run publishes, artikelstamm/rust2xml/rust2xml.sqlite.
# Apache proxies /suche/ to it; the page uses relative URLs, so the prefix is
# stripped. run_artikelstamm.sh (re)starts the server after every nightly
# build through rust2xml/scripts/rust2xml_web.sh; the @reboot line below
# brings it back after a reboot.
#
# Run with:  sudo scripts/setup_rust2xml_web.sh
# Idempotent: safe to re-run.
#
# Environment:
#   RUN_USER      build/cron user            (default zdavatz)
#   RUST2XML_DIR  rust2xml checkout          (default /home/$RUN_USER/software/rust2xml)
#   BIND          where rust2xml-web listens (default 127.0.0.1:3020)
#   SKIP_CRON     set to 1 to leave /etc/cron.d/mediupdatexml alone
set -euo pipefail

RUN_USER="${RUN_USER:-zdavatz}"
RUST2XML_DIR="${RUST2XML_DIR:-/home/$RUN_USER/software/rust2xml}"
BIND="${BIND:-127.0.0.1:3020}"
STATE_DIR="${STATE_DIR:-/home/$RUN_USER/oddb2xml-state}"
CRON_FILE=/etc/cron.d/mediupdatexml
CONF=/etc/apache2/conf-available/mediupdatexml-suche.conf

step() { printf '\n==> %s\n' "$*"; }

if [[ $EUID -ne 0 ]]; then
  echo "Please run as root:  sudo $0" >&2
  exit 1
fi

step "Enabling mod_proxy + mod_proxy_http"
a2enmod proxy proxy_http >/dev/null

step "Writing $CONF (/suche/ -> http://$BIND/)"
cat > "$CONF" <<EOF
# rust2xml-web: search page over rust2xml.sqlite (rust2xml/src/web.rs).
# Served on both the HTTP and HTTPS vhosts of mediupdatexml.oddb.org.
# Managed by oddb2xml/scripts/setup_rust2xml_web.sh; edit there, not here.
RedirectMatch 301 ^/suche$ /suche/
ProxyPass        /suche/ http://$BIND/
ProxyPassReverse /suche/ http://$BIND/
EOF
a2enconf mediupdatexml-suche >/dev/null

if [[ "${SKIP_CRON:-0}" != "1" ]]; then
  step "Scheduling the server start after a reboot"
  if [[ ! -f "$CRON_FILE" ]]; then
    echo "!! $CRON_FILE does not exist yet — run setup_new_server.sh first,"
    echo "   it writes the full schedule including this entry."
  elif grep -q 'rust2xml_web.sh' "$CRON_FILE"; then
    echo "entry already present in $CRON_FILE"
  else
    cat >> "$CRON_FILE" <<EOF

# @reboot  rust2xml-web, the search page at /suche/ (run_artikelstamm.sh
#          restarts it after each nightly build).
@reboot      $RUN_USER  [ -x $RUST2XML_DIR/scripts/rust2xml_web.sh ] && sleep 30 && $RUST2XML_DIR/scripts/rust2xml_web.sh start >> $STATE_DIR/rust2xml_web.log 2>&1
EOF
    echo "appended to $CRON_FILE"
  fi
fi

step "Testing config and reloading Apache"
apache2ctl configtest
systemctl reload apache2

step "Checking that rust2xml-web answers"
code=$(curl -s -o /dev/null -w '%{http_code}' "http://$BIND/api/stand" || true)
if [[ "$code" == "200" ]]; then
  echo "rust2xml-web answers on $BIND."
else
  echo "!! rust2xml-web does not answer on $BIND (HTTP $code). As $RUN_USER:"
  echo "     $RUST2XML_DIR/scripts/rust2xml_web.sh start"
fi
