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

echo ">> Instalando a API de cadastro (Python 3, sem dependências extras)"
command -v python3 >/dev/null || { command -v apt-get >/dev/null && apt-get install -y python3 || dnf install -y python3; }
id detetive >/dev/null 2>&1 || useradd --system --no-create-home --shell /usr/sbin/nologin detetive
mkdir -p /opt/detetive-lgpd /var/lib/detetive-lgpd /etc/detetive-lgpd
cp "$RAIZ/deploy/api.py" /opt/detetive-lgpd/api.py
if [ ! -f /etc/detetive-lgpd/aviso_privacidade.txt ]; then
  cp "$RAIZ/deploy/aviso_privacidade.txt" /etc/detetive-lgpd/aviso_privacidade.txt
fi
ln -sf /etc/detetive-lgpd/aviso_privacidade.txt /opt/detetive-lgpd/aviso_privacidade.txt
NOVA_SENHA=""
if [ ! -s /etc/detetive-lgpd/admin_senha ]; then
  NOVA_SENHA="$(head -c 18 /dev/urandom | base64 | tr -d '/+=' | head -c 20)"
  printf '%s' "$NOVA_SENHA" > /etc/detetive-lgpd/admin_senha
fi
chown -R detetive /var/lib/detetive-lgpd
chown root:detetive /etc/detetive-lgpd/admin_senha
chmod 640 /etc/detetive-lgpd/admin_senha
chmod 700 /var/lib/detetive-lgpd
cat > /etc/systemd/system/detetive-lgpd-api.service <<UNIT
[Unit]
Description=Detetive LGPD - API de cadastro e resultados
After=network.target

[Service]
User=detetive
ExecStart=/usr/bin/python3 /opt/detetive-lgpd/api.py --host 127.0.0.1 --porta 8070 --banco /var/lib/detetive-lgpd/dados.db --senha-arquivo /etc/detetive-lgpd/admin_senha --zairo-banco /opt/zairo_web/dados/zairo.db --zairo-roteiro /opt/zairo_web/roteiro.json
Restart=on-failure
NoNewPrivileges=true
ProtectSystem=strict
ReadWritePaths=/var/lib/detetive-lgpd
ProtectHome=true
PrivateTmp=true

[Install]
WantedBy=multi-user.target
UNIT
systemctl daemon-reload
systemctl enable detetive-lgpd-api
systemctl restart detetive-lgpd-api
# SELinux (Oracle Linux): deixa o nginx falar com a API local
if command -v setsebool >/dev/null && [ "$(getenforce 2>/dev/null)" != "Disabled" ]; then
  setsebool -P httpd_can_network_connect 1 || true
fi

echo ">> Copiando o jogo para $DESTINO"
mkdir -p "$DESTINO"
cp -r "$RAIZ"/build/web/. "$DESTINO"/
# Comprime uma vez só, aqui, para o nginx não fazer isso a cada visita.
for f in index.wasm index.js; do gzip -9 -c "$DESTINO/$f" > "$DESTINO/$f.gz"; done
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
sleep 1
if curl -sf http://127.0.0.1/api/saude >/dev/null; then echo ">> API respondendo"; else echo "ATENÇÃO: a API não respondeu. Veja: sudo journalctl -u detetive-lgpd-api -n 30"; fi
echo "Pronto! Abra http://$IP no navegador."
echo "Link de convite (autocadastro): http://$IP/"
echo "Painel de participantes: http://$IP/admin  (usuário: admin)"
if [ -n "$NOVA_SENHA" ]; then
  echo "Senha do painel (anote agora, ela não aparece de novo): $NOVA_SENHA"
else
  echo "Senha do painel: a mesma de antes (sudo cat /etc/detetive-lgpd/admin_senha)"
fi
echo "Aviso de privacidade (revise com a sua DPO): /etc/detetive-lgpd/aviso_privacidade.txt"
echo "Se não abrir, libere a porta 80 na Security List da VCN (veja deploy/DEPLOY_OCI.md)."
