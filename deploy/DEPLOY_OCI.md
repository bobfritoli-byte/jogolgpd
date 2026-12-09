# Publicar o Detetive LGPD na OCI (Oracle Cloud)

**Sim, roda em Linux.** O jogo é exportado para a Web (HTML + JavaScript + WebAssembly)
e fica pronto na pasta `build/web`. O servidor só entrega arquivos estáticos; quem roda
o jogo é o navegador de cada jogador (computador ou celular). Qualquer VM Linux da OCI,
inclusive a gratuita (Always Free, x86 ou ARM Ampere), dá conta.

## Caminho recomendado: VM + nginx (uns 10 minutos)

### 1. Criar a VM (no console da OCI)
1. **Compute > Instances > Create instance**.
2. Imagem: **Ubuntu 22.04/24.04** ou **Oracle Linux 8/9**. Shape: qualquer um Always Free.
3. Em *Networking*, deixe **Assign a public IPv4 address** marcado.
4. Baixe a chave SSH que o console oferece (ou use a sua) e crie a instância.

### 2. Abrir a porta 80 na rede da OCI
1. Na página da instância, clique na **Subnet** > **Security Lists** > a lista padrão.
2. **Add Ingress Rules**: Source CIDR `0.0.0.0/0`, IP Protocol `TCP`, Destination Port `80`.
   (Se for usar HTTPS depois, repita com a porta `443`.)

### 3. Instalar o jogo na VM
Entre por SSH (usuário `ubuntu` no Ubuntu, `opc` no Oracle Linux):

```bash
ssh -i sua-chave.key ubuntu@IP_DA_VM
sudo apt-get install -y git || sudo dnf install -y git
git clone https://github.com/bobfritoli-byte/jogolgpd.git
cd jogolgpd
sudo bash deploy/instalar_oci.sh
```

O script instala o nginx, copia `build/web` para `/var/www/detetive-lgpd`, libera a
porta 80 no firewall da própria VM (iptables no Ubuntu, firewalld e SELinux no Oracle
Linux) e mostra o endereço para abrir no navegador.

### 4. Atualizar depois de mudar o jogo
No seu computador: exporte de novo (`deploy/exportar.sh`), faça commit e push.
Na VM:

```bash
cd jogolgpd && git pull && sudo bash deploy/instalar_oci.sh
```

## Alternativa: Docker

```bash
docker build -t detetive-lgpd .
docker run -d --restart unless-stopped -p 80:80 --name detetive-lgpd detetive-lgpd
```

A porta 80 precisa estar liberada na Security List e no firewall da VM, como acima.

## HTTPS (opcional, precisa de um domínio)
Aponte o domínio para o IP da VM e rode na VM:

```bash
sudo apt-get install -y certbot python3-certbot-nginx   # Ubuntu
sudo certbot --nginx -d seu.dominio.com.br
```

## Problemas comuns
| Sintoma | Causa provável |
|---|---|
| O navegador não conecta | Porta 80 fechada na Security List ou no firewall da VM |
| Tela preta, erro de "wasm" no console | Servidor sem o tipo `application/wasm` (o `deploy/nginx.conf` já resolve) |
| 403 Forbidden no Oracle Linux | SELinux: o script roda `chcon`; rode de novo |
| Jogo antigo depois de atualizar | Cache do navegador: Ctrl+F5 |

O jogo não precisa dos cabeçalhos COOP/COEP: ele foi exportado sem threads
(`variant/thread_support=false`), justamente para funcionar em qualquer servidor.
