#!/usr/bin/env bash
# Instala o Detetive LGPD numa VM Linux da OCI (Ubuntu ou Oracle Linux) com nginx.
# Uso, dentro da pasta do repositório clonado:  sudo bash deploy/instalar_oci.sh
set -euo pipefail

DESTINO=/var/www/detetive-lgpd
RAIZ="$(cd "$(dirname "$0")/.." && pwd)"

if [ "$(id -u)" -ne 0 ]; then
  echo "Rode com sudo: sudo bash deploy/instalar_oci.sh"; exit 1
fi
if [ ! -f "$RAIZ/build/web/index.html" ]; then
  echo "Não achei build/web/index.html. O repositório veio completo?"; exit 1
fi

echo ">> Instalando nginx"
if command -v apt-get >/dev/null; then
  apt-get update -y && apt-get install -y nginx
  CONF=/etc/nginx/sites-available/detetive-lgpd
  rm -f /etc/nginx/sites-enabled/default
else
  dnf install -y nginx
  CONF=/etc/nginx/conf.d/detetive-lgpd.conf
fi

echo ">> Copiando o jogo para $DESTINO"
mkdir -p "$DESTINO"
cp -r "$RAIZ"/build/web/. "$DESTINO"/
sed "s#/usr/share/nginx/html#$DESTINO#" "$RAIZ/deploy/nginx.conf" > "$CONF"
if [ -d /etc/nginx/sites-enabled ]; then
  ln -sf "$CONF" /etc/nginx/sites-enabled/detetive-lgpd
fi

# Oracle Linux usa SELinux: libera o nginx para ler a pasta.
if command -v chcon >/dev/null && command -v getenforce >/dev/null && [ "$(getenforce)" != "Disabled" ]; then
  chcon -R -t httpd_sys_content_t "$DESTINO"
fi

echo ">> Liberando a porta 80 no firewall da VM"
if command -v firewall-cmd >/dev/null && systemctl is-active --quiet firewalld; then
  firewall-cmd --permanent --add-service=http
  firewall-cmd --reload
elif command -v iptables >/dev/null; then
  # As imagens Ubuntu da OCI bloqueiam tudo com iptables, exceto SSH.
  if ! iptables -C INPUT -p tcp --dport 80 -j ACCEPT 2>/dev/null; then
    N="$(iptables -L INPUT --line-numbers | awk '/REJECT/ {print $1; exit}')"
    if [ -n "$N" ]; then
      iptables -I INPUT "$N" -m state --state NEW -p tcp --dport 80 -j ACCEPT
    else
      iptables -A INPUT -m state --state NEW -p tcp --dport 80 -j ACCEPT
    fi
  fi
  if command -v netfilter-persistent >/dev/null; then netfilter-persistent save; fi
fi

nginx -t
systemctl enable nginx
systemctl restart nginx
IP="$(curl -s --max-time 5 ifconfig.me || hostname -I | awk '{print $1}')"
echo
echo "Pronto! Abra http://$IP no navegador."
echo "Se não abrir, libere a porta 80 na Security List da VCN (veja deploy/DEPLOY_OCI.md)."
