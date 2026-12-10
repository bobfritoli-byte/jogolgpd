# Guia: publicar o Detetive LGPD na OCI com o Claude Code

Este guia tem duas partes:
1. **Para você** (o dono da conta): o que preparar antes, porque envolve conta, chaves e custos.
2. **Para o Claude Code** do outro notebook: os passos que ele executa e verifica sozinho.

---

## Parte 1 · Para você (uns 15 minutos)

### 1.1 No notebook
- Instale o **git** e o **Claude Code**, e entre na sua conta do Claude.
- Abra o Claude Code numa pasta de trabalho qualquer (ex.: `Documentos/projetos`).

### 1.2 No console da OCI (cloud.oracle.com)
1. **Criar a VM:** *Compute > Instances > Create instance*.
   - Nome: `detetive-lgpd`.
   - Imagem: **Canonical Ubuntu 24.04** (ou 22.04).
   - Shape: um **Always Free** (`VM.Standard.E2.1.Micro` ou `VM.Standard.A1.Flex`).
   - Networking: deixe **Assign a public IPv4 address** marcado.
   - SSH keys: **Generate a key pair for me** e baixe a **chave privada**.
2. Guarde a chave privada no notebook:
   - Linux/macOS: `~/.ssh/oci_detetive.key`
   - Windows: `C:\Users\SEU_USUARIO\.ssh\oci_detetive.key`
3. Anote o **IP público** da instância. O usuário SSH do Ubuntu é `ubuntu`.
4. **Abrir a porta 80:** na página da instância, clique na **Subnet** > **Security Lists** >
   lista padrão > **Add Ingress Rules**: Source CIDR `0.0.0.0/0`, protocolo **TCP**,
   porta de destino **80** (repita com **443** se for usar HTTPS).

> Não cole a chave privada no chat. O Claude só precisa do **caminho** do arquivo.

### 1.3 Cole este prompt no Claude Code do notebook
Troque os dados entre `< >`:

```text
Quero publicar meu jogo Detetive LGPD na minha VM da OCI.
Repositório: https://github.com/bobfritoli-byte/jogolgpd
Clone o repositório, leia deploy/GUIA_CLAUDE_OCI.md e siga a "Parte 2 · Para o Claude Code".
IP público da VM: <IP>
Usuário SSH: ubuntu
Chave SSH (caminho): <~/.ssh/oci_detetive.key>
Já criei a VM e liberei a porta 80 na Security List.
No final, me mostre o link do jogo funcionando.
```

---

## Parte 2 · Para o Claude Code

### Contexto
- O repositório é um jogo educativo em **Godot 4.3**. A versão Web **já está exportada**
  em `build/web/` (`index.html`, `index.js`, `index.wasm` de ~35 MB, `index.pck`).
- Publicar = servir `build/web/` como arquivos estáticos com nginx. O jogo foi exportado
  **sem threads**, então **não** precisa de cabeçalhos COOP/COEP; precisa só do MIME
  `application/wasm` para `.wasm` (já está em `deploy/nginx.conf`).
- O jogo tem **autocadastro** (nome, de onde é, e-mail) e envia as notas para uma API
  em Python (`deploy/api.py`, só biblioteca padrão + SQLite), atrás do nginx em `/api/`.
  O painel dos participantes fica em `/admin`.
- O script `deploy/instalar_oci.sh` faz a instalação na VM (Ubuntu ou Oracle Linux):
  instala o nginx e a API (serviço systemd `detetive-lgpd-api`, porta local 8070),
  gera a senha do `/admin`, copia o jogo para `/var/www/detetive-lgpd`, libera a porta 80
  no firewall da VM (iptables/firewalld e SELinux) e reinicia tudo.

### Regras
- **Não** altere o código do jogo nem faça commit/push sem o usuário pedir.
- **Não** leia, imprima nem copie o conteúdo da chave SSH; use apenas o caminho.
- **Não** crie, altere nem apague recursos da OCI (VMs, Security Lists) sem confirmação
  explícita do usuário. Se a porta 80 estiver fechada na OCI, explique o passo e peça
  que o usuário faça no console.
- Mostre ao usuário cada comando que roda na VM e o resultado resumido.
- A senha do `/admin` aparece **uma vez** no final do script: entregue ao usuário e não
  a grave em arquivos do repositório. Não faça cadastros falsos no servidor de produção,
  exceto um de teste que você apague depois pelo painel.

### Passo 1 · Clonar e conferir o build
```bash
git clone https://github.com/bobfritoli-byte/jogolgpd.git
cd jogolgpd
ls -la build/web
```
Deve haver `index.html`, `index.js`, `index.pck` e `index.wasm` (~35 MB). Se faltar algo,
pare e avise o usuário.

Opcional, para testar no notebook: `python deploy/servidor_local.py` e, em outro terminal,
`curl -sI http://localhost:8060/index.wasm` deve mostrar `Content-Type: application/wasm`.
Encerre o servidor depois.

### Passo 2 · Testar o SSH
Permissões da chave:
- Linux/macOS: `chmod 600 <CHAVE>`
- Windows (PowerShell): `icacls <CHAVE> /inheritance:r /grant:r "$($env:USERNAME):(R)"`

```bash
ssh -i <CHAVE> -o StrictHostKeyChecking=accept-new ubuntu@<IP> "uname -m; . /etc/os-release; echo \$PRETTY_NAME"
```
Se der *timeout*, a porta 22 está bloqueada ou o IP está errado: peça ao usuário para
conferir. Se der *Permission denied (publickey)*, a chave ou o usuário estão errados
(Oracle Linux usa `opc`).

### Passo 3 · Instalar na VM
```bash
ssh -i <CHAVE> ubuntu@<IP> "sudo apt-get update -y && sudo apt-get install -y git && \
  (test -d jogolgpd && cd jogolgpd && git pull || git clone https://github.com/bobfritoli-byte/jogolgpd.git) && \
  cd ~/jogolgpd && sudo bash deploy/instalar_oci.sh"
```
(No Oracle Linux, troque `apt-get` por `dnf` e `ubuntu` por `opc`.)

O script termina com `Pronto! Abra http://<IP>`.

### Passo 4 · Verificar
Dentro da VM:
```bash
ssh -i <CHAVE> ubuntu@<IP> "curl -sI http://localhost/ | head -1; curl -sI http://localhost/index.wasm | grep -i content-type"
```
Esperado: `HTTP/1.1 200 OK` e `Content-Type: application/wasm`.

API e painel:
```bash
ssh -i <CHAVE> ubuntu@<IP> "curl -s http://localhost/api/saude; curl -s -o /dev/null -w '%{http_code}\n' http://localhost/admin"
```
Esperado: `{"ok": true}` e `401` (o painel pede senha).

Do notebook (de fora):
```bash
curl -sI http://<IP>/ | head -1
```
- **200 OK**: publicado. Entregue o link `http://<IP>` ao usuário.
- **Funciona dentro, mas não de fora**: é a Security List da OCI (porta 80) ou o firewall
  da VM. Na VM, `sudo iptables -L INPUT -n --line-numbers` deve mostrar `ACCEPT tcp dpt:80`
  **antes** da linha `REJECT`. Se estiver certo, peça ao usuário para conferir a regra de
  entrada da porta 80 na Security List (Parte 1, item 4).
- **403 Forbidden** (Oracle Linux): SELinux; rode o script de novo.

Se possível, abra `http://<IP>` num navegador e confirme que a tela de título aparece.

### Passo 5 · Atualizações futuras
Quando o repositório mudar (por exemplo, uma música nova):
```bash
ssh -i <CHAVE> ubuntu@<IP> "cd ~/jogolgpd && git pull && sudo bash deploy/instalar_oci.sh"
```

### Passo 4b · Entregar ao usuário
- Link de convite: `http://<IP>/` (quem abre faz o próprio cadastro e joga).
- Painel: `http://<IP>/admin`, usuário `admin`, senha mostrada pelo script.
- Lembre o usuário de revisar `/etc/detetive-lgpd/aviso_privacidade.txt` com a DPO da
  organização antes de divulgar o link, e de usar HTTPS se tiver domínio.

### Opcional · HTTPS (só se o usuário tiver um domínio)
1. O usuário aponta o domínio (registro A) para o IP e libera a porta 443 na Security List.
2. Na VM, libere a 443 no iptables (mesma regra da porta 80) e rode:
```bash
sudo apt-get install -y certbot python3-certbot-nginx
sudo certbot --nginx -d <DOMINIO>
```

### Opcional · Docker em vez de nginx direto
```bash
docker build -t detetive-lgpd .
docker run -d --restart unless-stopped -p 80:80 --name detetive-lgpd detetive-lgpd
```

### Opcional · Trocar a música de fundo
1. Coloque o arquivo em `assets/musica/fundo.ogg` ou `assets/musica/fundo.mp3`.
2. Instale o **Godot 4.3** e os **export templates 4.3** (godotengine.org/download/archive/4.3-stable).
3. Exporte: `GODOT=/caminho/do/godot deploy/exportar.sh`.
4. Teste: `godot --headless --path . res://tests/teste.tscn` deve terminar com `0 falha(s)`.
5. Com autorização do usuário: commit, push e o Passo 5 acima.

## Atualizar uma instalação existente

Rodar o instalador de novo é seguro: ele copia a nova `api.py` e o novo `build/web`, e o
banco é migrado sozinho na primeira inicialização (colunas e tabela de respostas novas;
os dados antigos ficam). A senha do `/admin` continua a mesma. Depois, confira
`/api/ranking` e as exportações em `/admin` (veja `DADOS_DASHBOARD.md`).

O instalador **não sobrescreve** um aviso de privacidade já editado em
`/etc/detetive-lgpd/aviso_privacidade.txt`. Numa instalação antiga, acrescente o parágrafo
sobre o ranking e as respostas (veja `deploy/aviso_privacidade.txt`) e revise com a DPO.
