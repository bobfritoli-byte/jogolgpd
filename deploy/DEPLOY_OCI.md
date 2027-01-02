# Publicar o Detetive LGPD na OCI (Oracle Cloud)

> **Desde o Caso 3, o jogo tem autocadastro.** Além dos arquivos estáticos, a VM roda
> uma API pequena em Python (`deploy/api.py`, só biblioteca padrão + SQLite) que guarda
> nome, origem, e-mail e notas. O `instalar_oci.sh` instala tudo: nginx, a API como
> serviço `detetive-lgpd-api` e a senha do painel `/admin`.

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

O script instala o nginx e a API, copia `build/web` para `/var/www/detetive-lgpd`, libera a
porta 80 no firewall da própria VM (iptables no Ubuntu, firewalld e SELinux no Oracle
Linux) e mostra no final:
- o **link de convite** (`http://IP/`), que é o que você manda para os participantes;
- o **painel** `http://IP/admin` (usuário `admin`) e a **senha**, que aparece só na
  primeira instalação (depois: `sudo cat /etc/detetive-lgpd/admin_senha`).

No painel você vê quem se cadastrou, a melhor nota de cada caso, baixa a planilha (CSV)
e apaga participantes que pedirem a exclusão dos dados.

**Antes de divulgar o link:** revise o aviso de privacidade com a encarregada de dados
(DPO) da sua organização. Ele fica em `/etc/detetive-lgpd/aviso_privacidade.txt` na VM
e o jogo lê a versão atual a cada cadastro (não precisa exportar de novo).

**Use HTTPS se possível** (seção abaixo): sem ele, a senha do painel e os e-mails dos
participantes trafegam sem criptografia.

Os dados ficam em `/var/lib/detetive-lgpd/dados.db`. Para backup:
`sudo cp /var/lib/detetive-lgpd/dados.db ~/backup-$(date +%F).db`.

### 4. Atualizar depois de mudar o jogo
No seu computador: exporte de novo (`deploy/exportar.sh`), faça commit e push.
Na VM:

```bash
cd jogolgpd && git pull && sudo bash deploy/instalar_oci.sh
```

**Para pôr no ar o jogo novo, com o Modo História** (ramo `jogo-completo`), na VM:

```bash
cd jogolgpd && git fetch && git checkout jogo-completo && sudo bash deploy/instalar_oci.sh
```

Para voltar ao anterior: `git checkout main && sudo bash deploy/instalar_oci.sh`. Os dados do
painel ficam como estão. Nesse ramo o cadastro é opcional: se a VM serve a um treinamento,
ligue `cadastro_obrigatorio` e exporte antes (veja o README).

## Alternativa: Docker

```bash
docker build -t detetive-lgpd .
docker run -d --restart unless-stopped -p 80:8060 -v detetive-dados:/dados \
  -e ADMIN_SENHA='escolha-uma-senha-forte' --name detetive-lgpd detetive-lgpd
```
O contêiner serve o jogo e a API na mesma porta; os dados ficam no volume `detetive-dados`.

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
| Cadastro diz "sem conexão com o servidor" | API parada: `sudo systemctl status detetive-lgpd-api` e `sudo journalctl -u detetive-lgpd-api -n 30` |
| 502 Bad Gateway em /api | Mesma causa: a API não está rodando na porta 8070 |
| Jogo antigo depois de atualizar | Cache do navegador: Ctrl+F5 |

O jogo não precisa dos cabeçalhos COOP/COEP: ele foi exportado sem threads
(`variant/thread_support=false`), justamente para funcionar em qualquer servidor.

## Atualizar uma instalação existente

Rodar o instalador de novo é seguro: ele copia a nova `api.py` e o novo `build/web`, e o
banco é migrado sozinho na primeira inicialização (colunas e tabela de respostas novas;
os dados antigos ficam). A senha do `/admin` continua a mesma. Depois, confira
`/api/ranking` e as exportações em `/admin` (veja `DADOS_DASHBOARD.md`).

O instalador **não sobrescreve** um aviso de privacidade já editado em
`/etc/detetive-lgpd/aviso_privacidade.txt`. Numa instalação antiga, acrescente o parágrafo
sobre o ranking e as respostas (veja `deploy/aviso_privacidade.txt`) e revise com a DPO.
