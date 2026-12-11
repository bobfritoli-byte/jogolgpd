"""API do Detetive LGPD: autocadastro dos jogadores, resultados e painel de admin.

Só usa a biblioteca padrão do Python (3.8+) e SQLite.

Rotas:
  GET  /api/aviso             texto do aviso de privacidade (deploy/aviso_privacidade.txt)
  POST /api/cadastro          {nome, origem, email, aceite, ranking} -> {id}
  POST /api/resultado         {id, caso, titulo, nota, pontos, maximo, detalhes, respostas:[{q, tema, ok}]}
  GET  /api/ranking?id=<id>   ranking público (nomes só de quem aceitou aparecer)
  GET  /admin                 painel (usuário "admin" e a senha do arquivo de senha)
  GET  /admin/participantes.csv   uma linha por pessoa
  GET  /admin/resultados.csv      uma linha por tentativa de caso
  GET  /admin/respostas.csv       uma linha por questão respondida (base do dashboard)
  GET  /admin/zairo.csv          uma linha por jogador do Detetive Zairo (se --zairo-banco)
  GET  /admin/dados.json          tudo acima em JSON (inclui o Zairo e a leitura por eixo)
  POST /admin/apagar          id=<id>  (atende pedidos de exclusão do titular)

Uso:
  Na VM (atrás do nginx):  python3 api.py --host 127.0.0.1 --porta 8070 --banco /var/lib/detetive-lgpd/dados.db
  No computador (serve o jogo também):  python deploy/api.py --estatico build/web
"""
import argparse
import base64
import csv
import functools
import hmac
import html
import http.server
import io
import json
import pathlib
import re
import secrets
import sqlite3
import threading
import time
import urllib.parse

AQUI = pathlib.Path(__file__).resolve().parent
EMAIL = re.compile(r"^[^@\s]{1,64}@[^@\s]{1,190}\.[^@\s]{2,}$")
MAX_CORPO = 64 * 1024
CASOS = {2: "Caso 2 · O Comunicado Suspeito", 3: "Caso 3 · A Ligação do Suporte"}  # títulos de reserva
TEMAS = {
    "phishing": "Mensagens e sites falsos (phishing)",
    "engenharia_social": "Engenharia social e ligações",
    "canais_oficiais": "Confirmar por canais oficiais",
    "pagamentos": "Boletos, Pix e pagamentos",
    "dados_pessoais": "Dados pessoais e direitos (LGPD)",
    "resposta_incidente": "Resposta a incidentes",
    "seguranca_no_trabalho": "Segurança no trabalho",
    "ia_deepfake": "Golpes com IA (voz e vídeo)",
    "incidentes": "Incidentes de segurança",
    "dados_vazados": "Dados vazados",
    "geral": "Geral",
}


class Banco:
    def __init__(self, caminho):
        self.caminho = str(caminho)
        self.trava = threading.Lock()
        with self._con() as c:
            c.executescript(
                """
                CREATE TABLE IF NOT EXISTS participantes (
                    id TEXT PRIMARY KEY,
                    nome TEXT NOT NULL,
                    origem TEXT NOT NULL,
                    email TEXT NOT NULL,
                    aceite_em TEXT NOT NULL,
                    criado_em TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_part_email ON participantes(email);
                CREATE TABLE IF NOT EXISTS resultados (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    participante TEXT NOT NULL REFERENCES participantes(id) ON DELETE CASCADE,
                    caso INTEGER NOT NULL,
                    nota INTEGER NOT NULL,
                    pontos INTEGER NOT NULL,
                    maximo INTEGER NOT NULL,
                    detalhes TEXT NOT NULL,
                    criado_em TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_res_part ON resultados(participante);
                CREATE TABLE IF NOT EXISTS respostas (
                    id INTEGER PRIMARY KEY AUTOINCREMENT,
                    resultado INTEGER NOT NULL REFERENCES resultados(id) ON DELETE CASCADE,
                    participante TEXT NOT NULL REFERENCES participantes(id) ON DELETE CASCADE,
                    caso INTEGER NOT NULL,
                    tentativa INTEGER NOT NULL,
                    questao TEXT NOT NULL,
                    tema TEXT NOT NULL,
                    acertou INTEGER NOT NULL,
                    criado_em TEXT NOT NULL
                );
                CREATE INDEX IF NOT EXISTS idx_resp_part ON respostas(participante);
                CREATE INDEX IF NOT EXISTS idx_resp_caso ON respostas(caso, tentativa);
                """
            )
            # Migração de bancos criados antes do ranking e das respostas por questão.
            novas = {
                "participantes": [("ranking", "INTEGER NOT NULL DEFAULT 0")],
                "resultados": [("titulo", "TEXT NOT NULL DEFAULT ''"), ("tentativa", "INTEGER NOT NULL DEFAULT 1"),
                               ("questoes", "INTEGER NOT NULL DEFAULT 0"), ("acertos", "INTEGER NOT NULL DEFAULT 0")],
            }
            for tabela, colunas in novas.items():
                existentes = {r["name"] for r in c.execute("PRAGMA table_info(%s)" % tabela)}
                for nome, tipo in colunas:
                    if nome not in existentes:
                        c.execute("ALTER TABLE %s ADD COLUMN %s %s" % (tabela, nome, tipo))

    def _con(self):
        c = sqlite3.connect(self.caminho, timeout=10)
        c.execute("PRAGMA foreign_keys = ON")
        c.row_factory = sqlite3.Row
        return c

    def cadastrar(self, nome, origem, email, ranking=False):
        agora = time.strftime("%Y-%m-%d %H:%M:%S")
        pid = secrets.token_urlsafe(16)
        with self.trava, self._con() as c:
            c.execute(
                "INSERT INTO participantes (id, nome, origem, email, aceite_em, criado_em, ranking)"
                " VALUES (?,?,?,?,?,?,?)",
                (pid, nome, origem, email, agora, agora, 1 if ranking else 0),
            )
        return pid

    def existe(self, pid):
        with self._con() as c:
            return c.execute("SELECT 1 FROM participantes WHERE id=?", (pid,)).fetchone() is not None

    def resultado(self, pid, caso, titulo, nota, pontos, maximo, detalhes, respostas):
        """Grava uma tentativa do caso e as respostas de cada questão. Devolve o número da tentativa."""
        agora = time.strftime("%Y-%m-%d %H:%M:%S")
        acertos = sum(1 for r in respostas if r[2])
        with self.trava, self._con() as c:
            n = c.execute("SELECT COUNT(*) FROM resultados WHERE participante=? AND caso=?", (pid, caso)).fetchone()[0]
            tentativa = n + 1
            cur = c.execute(
                "INSERT INTO resultados (participante, caso, nota, pontos, maximo, detalhes, criado_em,"
                " titulo, tentativa, questoes, acertos) VALUES (?,?,?,?,?,?,?,?,?,?,?)",
                (pid, caso, nota, pontos, maximo, detalhes, agora, titulo, tentativa, len(respostas), acertos),
            )
            c.executemany(
                "INSERT INTO respostas (resultado, participante, caso, tentativa, questao, tema, acertou, criado_em)"
                " VALUES (?,?,?,?,?,?,?,?)",
                [(cur.lastrowid, pid, caso, tentativa, q, tema, 1 if ok else 0, agora) for q, tema, ok in respostas],
            )
        return tentativa

    def apagar(self, pid):
        with self.trava, self._con() as c:
            c.execute("DELETE FROM respostas WHERE participante=?", (pid,))
            c.execute("DELETE FROM resultados WHERE participante=?", (pid,))
            c.execute("DELETE FROM participantes WHERE id=?", (pid,))

    def tabela(self, sql, args=()):
        with self._con() as c:
            return [dict(r) for r in c.execute(sql, args)]

    def titulos(self):
        """Títulos dos casos já jogados: {caso: título mais recente}."""
        t = {}
        for r in self.tabela("SELECT caso, titulo FROM resultados ORDER BY id"):
            t[r["caso"]] = r["titulo"] or t.get(r["caso"]) or CASOS.get(r["caso"], "Caso %d" % r["caso"])
        return dict(sorted(t.items()))

    def resumo(self):
        """Uma linha por participante: melhor nota de cada caso e acertos de primeira (1ª tentativa)."""
        pessoas = self.tabela("SELECT * FROM participantes ORDER BY criado_em DESC")
        por_id = {p["id"]: p for p in pessoas}
        for p in pessoas:
            p.update(casos={}, questoes=0, acertos=0, pontos=0)
        for r in self.tabela(
            "SELECT participante, caso, MAX(nota) AS melhor, COUNT(*) AS vezes, MAX(criado_em) AS ultima"
            " FROM resultados GROUP BY participante, caso"
        ):
            p = por_id.get(r["participante"])
            if p:
                p["casos"][r["caso"]] = r
                p["pontos"] += r["melhor"]
        for r in self.tabela(
            "SELECT participante, COUNT(*) AS q, SUM(acertou) AS a FROM respostas WHERE tentativa=1 GROUP BY participante"
        ):
            p = por_id.get(r["participante"])
            if p:
                p["questoes"], p["acertos"] = r["q"], r["a"] or 0
        for p in pessoas:
            p["pct"] = round(100 * p["acertos"] / p["questoes"]) if p["questoes"] else 0
        return pessoas

    def ranking(self):
        """Ordem: acertos de primeira (soma), depois percentual, casos resolvidos e pontos."""
        lista = [p for p in self.resumo() if p["casos"]]
        lista.sort(key=lambda p: (-p["acertos"], -p["pct"], -len(p["casos"]), -p["pontos"], p["criado_em"]))
        for i, p in enumerate(lista, 1):
            p["pos"] = i
        return lista

    def agregado(self, chave):
        """Acertos de primeira (1ª tentativa de cada caso) agrupados por tema, caso, origem ou questão."""
        coluna = {"tema": "r.tema", "caso": "r.caso", "origem": "p.origem", "questao": "r.questao"}[chave]
        return self.tabela(
            "SELECT %s AS chave, COUNT(*) AS respostas, SUM(r.acertou) AS acertos,"
            " COUNT(DISTINCT r.participante) AS pessoas"
            " FROM respostas r JOIN participantes p ON p.id = r.participante"
            " WHERE r.tentativa = 1 GROUP BY %s ORDER BY 1.0 * SUM(r.acertou) / COUNT(*), 1" % (coluna, coluna)
        )


# Eixo de maturidade de cada tema, nos dois jogos. Ajuste aqui se quiser outra leitura.
EIXOS = ("LGPD", "IA", "Segurança da Informação")
EIXO_TEMA_LGPD = {
    "dados_pessoais": "LGPD", "dados_vazados": "LGPD",
    "ia_deepfake": "IA",
    "phishing": "Segurança da Informação", "engenharia_social": "Segurança da Informação",
    "canais_oficiais": "Segurança da Informação", "pagamentos": "Segurança da Informação",
    "seguranca_no_trabalho": "Segurança da Informação", "incidentes": "Segurança da Informação",
    "resposta_incidente": "Segurança da Informação",
}
EIXO_CENA_ZAIRO = {  # pelo tema da cena no roteiro.json do Zairo
    "Autoridade e urgência": "Segurança da Informação", "IA pública": "IA", "Phishing": "Segurança da Informação",
    "Tela destravada": "Segurança da Informação", "Avisar o incidente": "LGPD",
}


class Zairo:
    """Leitura (somente leitura) do banco do Detetive Zairo, o jogo do entrevistador."""

    def __init__(self, banco, roteiro):
        self.banco = banco
        self.cenas, self.provas = {}, {}
        if roteiro and pathlib.Path(roteiro).exists():
            r = json.loads(pathlib.Path(roteiro).read_text(encoding="utf-8"))
            self.cenas = {c["id"]: c["tema"] for c in r.get("cenas", [])}
            self.provas = {p["id"]: p.get("titulo") or p["id"] for p in r.get("provas", [])}

    def _tabela(self, c, sql):
        return [dict(r) for r in c.execute(sql)]

    def dados(self):
        """Tudo do Zairo para o painel, ou None se o banco não estiver disponível."""
        if not self.banco or not pathlib.Path(self.banco).exists():
            return None
        try:
            c = sqlite3.connect("file:%s?mode=ro" % pathlib.Path(self.banco).as_posix(), uri=True, timeout=5)
            c.row_factory = sqlite3.Row
            try:
                jogadores = self._tabela(c, "SELECT id, apelido, criado_em, concluiu_em FROM jogadores ORDER BY criado_em DESC")
                resp = self._tabela(c, "SELECT jogador_id, cena, certa FROM respostas")
                peri = self._tabela(c, "SELECT jogador_id, prova, achados, total FROM pericias")
                ideias = [r["texto"] for r in c.execute("SELECT texto FROM ideias ORDER BY RANDOM()")]
            finally:
                c.close()
        except sqlite3.Error as erro:
            return {"erro": str(erro)}
        por_id = {j["id"]: dict(j, respostas=0, acertos=0, achados=0, total=0) for j in jogadores}
        por_cena, por_prova = {}, {}
        for r in resp:
            j = por_id.get(r["jogador_id"])
            if j:
                j["respostas"] += 1
                j["acertos"] += r["certa"]
            a = por_cena.setdefault(r["cena"], {"chave": self.cenas.get(r["cena"], r["cena"]), "respostas": 0,
                                                "acertos": 0, "pessoas": set()})
            a["respostas"] += 1
            a["acertos"] += r["certa"]
            a["pessoas"].add(r["jogador_id"])
        for p in peri:
            j = por_id.get(p["jogador_id"])
            if j:
                j["achados"] += p["achados"]
                j["total"] += p["total"]
            a = por_prova.setdefault(p["prova"], {"chave": self.provas.get(p["prova"], p["prova"]), "respostas": 0,
                                                  "acertos": 0, "pessoas": set()})
            a["respostas"] += p["total"]
            a["acertos"] += p["achados"]
            a["pessoas"].add(p["jogador_id"])

        def lista(d, ordem):
            saida = []
            for k in sorted(d, key=ordem):
                v = dict(d[k], cena=k)
                v["pessoas"] = len(v["pessoas"])
                saida.append(v)
            return saida

        ordem_cenas = list(self.cenas)
        ordem_provas = list(self.provas)
        return {
            "jogadores": list(por_id.values()),
            "entraram": len(jogadores),
            "concluiram": sum(1 for j in jogadores if j["concluiu_em"]),
            "respostas": len(resp),
            "acertos": sum(r["certa"] for r in resp),
            "achados": sum(p["achados"] for p in peri),
            "itens": sum(p["total"] for p in peri),
            "por_cena": lista(por_cena, lambda k: ordem_cenas.index(k) if k in ordem_cenas else 99),
            "pericias": lista(por_prova, lambda k: ordem_provas.index(k) if k in ordem_provas else 99),
            "ideias": ideias,
        }


class Limite:
    """Limite simples por IP: no máximo N pedidos por minuto."""

    def __init__(self, por_minuto=30):
        self.por_minuto = por_minuto
        self.batidas = {}
        self.trava = threading.Lock()

    def ok(self, ip):
        agora = time.time()
        with self.trava:
            lista = [t for t in self.batidas.get(ip, []) if agora - t < 60]
            if len(lista) >= self.por_minuto:
                self.batidas[ip] = lista
                return False
            lista.append(agora)
            self.batidas[ip] = lista
            if len(self.batidas) > 10000:
                self.batidas.clear()
            return True


def limpar(texto, tamanho):
    texto = re.sub(r"[\x00-\x1f\x7f]", " ", str(texto or "")).strip()
    return re.sub(r"\s+", " ", texto)[:tamanho]


class Handler(http.server.SimpleHTTPRequestHandler):
    extensions_map = {
        **http.server.SimpleHTTPRequestHandler.extensions_map,
        ".wasm": "application/wasm",
        ".js": "application/javascript",
        ".pck": "application/octet-stream",
    }
    banco: Banco = None
    zairo: Zairo = None
    senha_admin = ""
    estatico = None
    limite = Limite()

    # ------------------------------------------------------------ util
    def _ip(self):
        return self.headers.get("X-Real-IP") or self.client_address[0]

    def _json(self, codigo, dados):
        corpo = json.dumps(dados, ensure_ascii=False).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(corpo)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(corpo)

    def _html(self, codigo, texto, tipo="text/html; charset=utf-8"):
        corpo = texto.encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", tipo)
        self.send_header("Content-Length", str(len(corpo)))
        self.send_header("Cache-Control", "no-store")
        self.send_header("X-Frame-Options", "DENY")
        self.send_header("X-Content-Type-Options", "nosniff")
        self.end_headers()
        self.wfile.write(corpo)

    def _corpo(self):
        n = int(self.headers.get("Content-Length") or 0)
        if n <= 0 or n > MAX_CORPO:
            return None
        return self.rfile.read(n)

    def _admin_ok(self):
        cab = self.headers.get("Authorization", "")
        if cab.startswith("Basic ") and self.senha_admin:
            try:
                usuario, _, senha = base64.b64decode(cab[6:]).decode("utf-8").partition(":")
            except Exception:
                return False
            return usuario == "admin" and hmac.compare_digest(senha, self.senha_admin)
        return False

    def _pedir_senha(self):
        self.send_response(401)
        self.send_header("WWW-Authenticate", 'Basic realm="Detetive LGPD - admin", charset="UTF-8"')
        self.send_header("Content-Length", "0")
        self.end_headers()

    def end_headers(self):
        if not self.path.startswith(("/api", "/admin")):
            self.send_header("Cache-Control", "no-cache")
        super().end_headers()

    def log_message(self, formato, *args):
        # Não registra corpo nem dados pessoais: só método, caminho e código.
        super().log_message(formato, *args)

    # ------------------------------------------------------------ rotas
    ARQUIVOS_ADMIN = {
        "/admin/participantes.csv": "_csv_participantes",
        "/admin/resultados.csv": "_csv_resultados",
        "/admin/respostas.csv": "_csv_respostas",
        "/admin/zairo.csv": "_csv_zairo",
    }

    def do_GET(self):
        url = urllib.parse.urlparse(self.path)
        rota = url.path
        if rota == "/api/aviso":
            arq = AQUI / "aviso_privacidade.txt"
            texto = arq.read_text(encoding="utf-8") if arq.exists() else ""
            return self._json(200, {"texto": texto})
        if rota == "/api/saude":
            return self._json(200, {"ok": True})
        if rota == "/api/ranking":
            if not self.limite.ok(self._ip()):
                return self._json(429, {"erro": "muitos pedidos, tente em um minuto"})
            pid = urllib.parse.parse_qs(url.query).get("id", [""])[0]
            return self._json(200, self._ranking(limpar(pid, 40)))
        if rota.startswith("/admin"):
            if not self._admin_ok():
                return self._pedir_senha()
            if rota in ("/admin", "/admin/"):
                return self._html(200, self._pagina_admin())
            if rota in self.ARQUIVOS_ADMIN:
                return self._html(200, getattr(self, self.ARQUIVOS_ADMIN[rota])(), "text/csv; charset=utf-8")
            if rota == "/admin/dados.json":
                return self._json(200, self._dados())
        if rota.startswith(("/api", "/admin")):
            return self._json(404, {"erro": "não encontrado"})
        if self.estatico is None:
            return self._json(404, {"erro": "não encontrado"})
        return super().do_GET()

    def do_HEAD(self):
        if self.path.startswith(("/api", "/admin")) or self.estatico is None:
            self.send_response(405)
            self.end_headers()
            return
        super().do_HEAD()

    def do_POST(self):
        rota = urllib.parse.urlparse(self.path).path
        if rota == "/admin/apagar":
            if not self._admin_ok():
                return self._pedir_senha()
            corpo = self._corpo() or b""
            pid = urllib.parse.parse_qs(corpo.decode("utf-8")).get("id", [""])[0]
            if pid:
                self.banco.apagar(pid)
            self.send_response(303)
            self.send_header("Location", "/admin")
            self.send_header("Content-Length", "0")
            self.end_headers()
            return
        if not rota.startswith("/api/"):
            return self._json(404, {"erro": "não encontrado"})
        if not self.limite.ok(self._ip()):
            return self._json(429, {"erro": "muitos pedidos, tente em um minuto"})
        corpo = self._corpo()
        try:
            dados = json.loads(corpo.decode("utf-8")) if corpo else None
        except (UnicodeDecodeError, json.JSONDecodeError):
            dados = None
        if not isinstance(dados, dict):
            return self._json(400, {"erro": "pedido inválido"})
        if rota == "/api/cadastro":
            return self._cadastro(dados)
        if rota == "/api/resultado":
            return self._resultado(dados)
        return self._json(404, {"erro": "não encontrado"})

    def _cadastro(self, d):
        nome = limpar(d.get("nome"), 80)
        origem = limpar(d.get("origem"), 80)
        email = limpar(d.get("email"), 160).lower()
        if d.get("aceite") is not True:
            return self._json(400, {"erro": "é preciso aceitar o aviso de privacidade"})
        if len(nome) < 2 or len(origem) < 2:
            return self._json(400, {"erro": "preencha nome e de onde você é"})
        if not EMAIL.match(email):
            return self._json(400, {"erro": "e-mail inválido"})
        return self._json(200, {"id": self.banco.cadastrar(nome, origem, email, d.get("ranking") is True)})

    def _resultado(self, d):
        pid = limpar(d.get("id"), 40)
        try:
            caso = int(d.get("caso"))
            nota = max(0, min(100, int(d.get("nota"))))
            maximo = max(1, min(10000, int(d.get("maximo"))))
            pontos = max(0, min(maximo, int(d.get("pontos"))))
        except (TypeError, ValueError):
            return self._json(400, {"erro": "pedido inválido"})
        if not 1 <= caso <= 99 or not self.banco.existe(pid):
            return self._json(400, {"erro": "participante ou caso desconhecido"})
        titulo = limpar(d.get("titulo"), 80) or CASOS.get(caso, "Caso %d" % caso)
        detalhes = d.get("detalhes") if isinstance(d.get("detalhes"), dict) else {}
        detalhes = {limpar(k, 40): int(v) for k, v in list(detalhes.items())[:20] if isinstance(v, (int, float))}
        respostas, vistas = [], set()
        lista = d.get("respostas") if isinstance(d.get("respostas"), list) else []
        for r in lista[:120]:
            if not isinstance(r, dict):
                continue
            q = limpar(r.get("q"), 60)
            if not q or q in vistas:
                continue
            vistas.add(q)
            respostas.append((q, limpar(r.get("tema"), 40) or "geral", r.get("ok") is True))
        tentativa = self.banco.resultado(pid, caso, titulo, nota, pontos, maximo,
                                         json.dumps(detalhes, ensure_ascii=False), respostas)
        return self._json(200, {"ok": True, "tentativa": tentativa})

    # ------------------------------------------------------------ ranking
    @staticmethod
    def _nome_publico(p):
        if not p.get("ranking"):
            return "Detetive anônimo", "—"
        partes = p["nome"].split()
        nome = partes[0] + (" %s." % partes[-1][0].upper() if len(partes) > 1 else "")
        return nome, p["origem"]

    def _ranking(self, pid):
        lista = self.banco.ranking()
        saida, voce = [], {}
        for p in lista:
            nome, origem = self._nome_publico(p)
            item = {"pos": p["pos"], "nome": nome, "origem": origem, "acertos": p["acertos"],
                    "questoes": p["questoes"], "pct": p["pct"], "casos": len(p["casos"]), "pontos": p["pontos"]}
            if pid and p["id"] == pid:
                item["voce"] = True
                voce = dict(item)
            if p["pos"] <= 50:
                saida.append(item)
        return {"ranking": saida, "voce": voce, "total": len(lista)}

    # ------------------------------------------------------------ exportações
    @staticmethod
    def _planilha(cab, linhas):
        saida = io.StringIO()
        w = csv.writer(saida, delimiter=";")
        w.writerow(cab)
        w.writerows(linhas)
        return "\ufeff" + saida.getvalue()  # BOM: o Excel abre com acentos certos

    def _csv_participantes(self):
        casos = self.banco.titulos()
        cab = ["id", "nome", "origem", "email", "cadastro", "ranking_publico", "casos_resolvidos",
               "questoes_1a_tentativa", "acertos_1a_tentativa", "pct_acertos", "soma_melhores_notas"]
        for c in casos:
            cab += ["caso%d_melhor_nota" % c, "caso%d_tentativas" % c]
        linhas = []
        for p in self.banco.resumo():
            linha = [p["id"], p["nome"], p["origem"], p["email"], p["criado_em"], "sim" if p["ranking"] else "não",
                     len(p["casos"]), p["questoes"], p["acertos"], p["pct"], p["pontos"]]
            for c in casos:
                r = p["casos"].get(c)
                linha += [r["melhor"], r["vezes"]] if r else ["", 0]
            linhas.append(linha)
        return self._planilha(cab, linhas)

    def _csv_resultados(self):
        cab = ["participante_id", "nome", "origem", "email", "caso", "titulo", "tentativa", "nota", "pontos",
               "maximo", "questoes", "acertos", "pct_acertos", "data_hora"]
        linhas = []
        for r in self.banco.tabela(
            "SELECT r.*, p.nome, p.origem, p.email FROM resultados r JOIN participantes p ON p.id = r.participante"
            " ORDER BY r.id"
        ):
            pct = round(100 * r["acertos"] / r["questoes"]) if r["questoes"] else ""
            linhas.append([r["participante"], r["nome"], r["origem"], r["email"], r["caso"], r["titulo"],
                           r["tentativa"], r["nota"], r["pontos"], r["maximo"], r["questoes"], r["acertos"], pct,
                           r["criado_em"]])
        return self._planilha(cab, linhas)

    def _csv_respostas(self):
        cab = ["participante_id", "origem", "caso", "tentativa", "questao", "tema", "tema_nome", "acertou", "data_hora"]
        linhas = [
            [r["participante"], r["origem"], r["caso"], r["tentativa"], r["questao"], r["tema"],
             TEMAS.get(r["tema"], r["tema"]), r["acertou"], r["criado_em"]]
            for r in self.banco.tabela(
                "SELECT r.*, p.origem FROM respostas r JOIN participantes p ON p.id = r.participante ORDER BY r.id"
            )
        ]
        return self._planilha(cab, linhas)

    def _dados(self):
        pessoas = self.banco.resumo()
        for p in pessoas:
            p["casos"] = {str(k): v for k, v in p["casos"].items()}
        return {
            "gerado_em": time.strftime("%Y-%m-%d %H:%M:%S"),
            "casos": self.banco.titulos(),
            "temas": TEMAS,
            "participantes": pessoas,
            "resultados": self.banco.tabela("SELECT * FROM resultados ORDER BY id"),
            "respostas": self.banco.tabela("SELECT * FROM respostas ORDER BY id"),
            "por_tema": self.banco.agregado("tema"),
            "por_caso": self.banco.agregado("caso"),
            "por_origem": self.banco.agregado("origem"),
            "zairo": self._zairo(),
            "por_eixo": self._eixos(self.banco.agregado("tema"), self._zairo()),
        }

    def _zairo(self):
        return self.zairo.dados() if self.zairo else None

    def _csv_zairo(self):
        z = self._zairo() or {}
        cab = ["apelido", "entrou", "concluiu", "cenas_respondidas", "acertos_1a_tentativa", "pct_acertos",
               "pericia_achados", "pericia_itens"]
        linhas = [[j["apelido"], j["criado_em"], j["concluiu_em"] or "", j["respostas"], j["acertos"],
                   round(100 * j["acertos"] / j["respostas"]) if j["respostas"] else "", j["achados"], j["total"]]
                  for j in z.get("jogadores", [])]
        return self._planilha(cab, linhas)

    @staticmethod
    def _eixos(por_tema_lgpd, z):
        """Acertos de primeira por eixo (LGPD, IA, Segurança da Informação), somando os dois jogos."""
        eixos = {e: {"chave": e, "lgpd": [0, 0], "zairo": [0, 0]} for e in EIXOS}
        for r in por_tema_lgpd:
            e = EIXO_TEMA_LGPD.get(r["chave"])
            if e:
                eixos[e]["lgpd"][0] += r["acertos"] or 0
                eixos[e]["lgpd"][1] += r["respostas"]
        for r in (z or {}).get("por_cena", []):
            e = EIXO_CENA_ZAIRO.get(r["chave"])
            if e:
                eixos[e]["zairo"][0] += r["acertos"]
                eixos[e]["zairo"][1] += r["respostas"]
        for v in eixos.values():
            v["acertos"] = v["lgpd"][0] + v["zairo"][0]
            v["respostas"] = v["lgpd"][1] + v["zairo"][1]
        return list(eixos.values())

    # ------------------------------------------------------------ admin
    @staticmethod
    def _barra(acertos, total):
        pct = round(100 * (acertos or 0) / total) if total else 0
        cor = "#3fb950" if pct >= 80 else "#d29922" if pct >= 60 else "#f85149"
        return ("<div class=barra><span style=\"width:%d%%;background:%s\"></span></div> <b>%d%%</b>"
                " <small>(%d de %d)</small>" % (pct, cor, pct, acertos or 0, total))

    def _barra_ou(self, acertos, total):
        return self._barra(acertos, total) if total else "<small>sem dados</small>"

    def _tabela_simples(self, titulo, linhas, rotulo="Acertos de primeira", nota=""):
        e = html.escape
        corpo = "".join("<tr><td>%s</td><td>%d</td><td>%s</td></tr>"
                        % (e(str(r["chave"])), r["pessoas"], self._barra(r["acertos"], r["respostas"])) for r in linhas)
        return ("<div class=bloco><h2>%s</h2><table><tr><th></th><th>Pessoas</th><th>%s</th></tr>%s</table>%s</div>"
                % (titulo, rotulo, corpo or "<tr><td colspan=3><small>Sem respostas ainda.</small></td></tr>",
                   "<small>%s</small>" % nota if nota else ""))

    def _html_zairo(self, z):
        e = html.escape
        if not z:
            return "<div class=caixa><small>Banco do Detetive Zairo não configurado (--zairo-banco).</small></div>"
        if "erro" in z:
            return "<div class=caixa><small>Não consegui ler o banco do Zairo: %s</small></div>" % e(z["erro"])
        ideias = "".join("<li>%s</li>" % e(t) for t in z["ideias"]) or "<li><small>Nenhuma ainda.</small></li>"
        jog = "".join(
            "<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>"
            % (e(j["apelido"]), e(j["criado_em"]), e(j["concluiu_em"] or "—"),
               self._barra_ou(j["acertos"], j["respostas"]), self._barra_ou(j["achados"], j["total"]))
            for j in z["jogadores"]
        )
        return """<div class=grade>%s%s
<div class=bloco><h2>Ideias enviadas (%d)</h2><ul>%s</ul><small>O jogo já mascara CPF, e-mail, telefone e cartão no texto.</small></div>
</div>
<div class=bloco><h2>Jogadores do Zairo</h2>
<table><tr><th>Apelido</th><th>Entrou</th><th>Concluiu</th><th>Cenas (1ª resposta)</th><th>Perícias (itens achados)</th></tr>%s</table>
<p><small>O Zairo pede só um apelido (sem e-mail), então não dá para ligar o jogador do Zairo a uma pessoa do Detetive LGPD.</small></p></div>""" % (
            self._tabela_simples("Por cena (o que a pessoa faria)", z["por_cena"]),
            self._tabela_simples("Perícias (erros encontrados nas provas)", z["pericias"], "Itens achados"),
            len(z["ideias"]), ideias, jog or "<tr><td colspan=5>Ninguém entrou ainda.</td></tr>")

    def _tabela_agregada(self, titulo, chave, nomes):
        e = html.escape
        linhas = "".join(
            "<tr><td>%s</td><td>%d</td><td>%s</td></tr>"
            % (e(str(nomes.get(r["chave"], r["chave"]))), r["pessoas"], self._barra(r["acertos"], r["respostas"]))
            for r in self.banco.agregado(chave)
        )
        return ("<div class=bloco><h2>%s</h2><table><tr><th></th><th>Pessoas</th><th>Acertos de primeira</th></tr>%s"
                "</table></div>" % (titulo, linhas or "<tr><td colspan=3><small>Sem respostas ainda.</small></td></tr>"))

    def _pagina_admin(self):
        pessoas = self.banco.resumo()
        e = html.escape
        convite = "%s://%s/" % (self.headers.get("X-Forwarded-Proto", "http"), self.headers.get("Host", "localhost"))
        casos = self.banco.titulos()
        linhas = []
        for p in pessoas:
            linhas.append(
                "<tr><td>%s</td><td>%s</td><td>%s</td><td>%s</td><td>%d</td><td>%s</td><td>%d</td><td>%s</td><td>"
                "<form method=post action=/admin/apagar onsubmit=\"return confirm('Apagar %s e todos os resultados? Não dá para desfazer.')\">"
                "<input type=hidden name=id value=\"%s\"><button>Apagar</button></form></td></tr>"
                % (e(p["nome"]), e(p["origem"]), e(p["email"]), e(p["criado_em"]), len(p["casos"]),
                   self._barra(p["acertos"], p["questoes"]) if p["questoes"] else "—", p["pontos"],
                   "sim" if p["ranking"] else "não", e(p["nome"]).replace("'", ""), e(p["id"]))
            )
        total_q = sum(p["questoes"] for p in pessoas)
        total_a = sum(p["acertos"] for p in pessoas)
        jogaram = sum(1 for p in pessoas if p["casos"])
        z = self._zairo()
        zok = z if z and "erro" not in z else {}
        eixos = self._eixos(self.banco.agregado("tema"), zok)
        eixos_html = "".join(
            "<tr><td><b>%s</b></td><td>%s</td><td>%s</td><td>%s</td></tr>"
            % (e(v["chave"]), self._barra_ou(*v["lgpd"]), self._barra_ou(*v["zairo"]),
               self._barra_ou(v["acertos"], v["respostas"]))
            for v in eixos
        )
        z_resp, z_ac = zok.get("respostas", 0), zok.get("acertos", 0)
        visao = """<div class=grade3>
<div class=bloco><h2>Detetive LGPD <small>· casos investigativos</small></h2><span class=num>%d</span> <small>cadastrados · %d jogaram</small><br>%s</div>
<div class=bloco><h2>Detetive Zairo <small>· o entrevistador</small></h2><span class=num>%d</span> <small>entraram · %d concluíram</small><br>%s<br><small>Perícias:</small> %s</div>
<div class=bloco><h2>Geral <small>· os dois jogos</small></h2><span class=num>%d</span> <small>participações</small><br>%s</div>
</div>
<div class=bloco><h2>Maturidade por eixo</h2>
<table><tr><th>Eixo</th><th>Detetive LGPD</th><th>Detetive Zairo</th><th>Geral</th></tr>%s</table>
<small>Acertos de primeira (1ª tentativa), somando os temas de cada eixo. A divisão de temas por eixo está em EIXO_TEMA_LGPD e EIXO_CENA_ZAIRO, no api.py. Participações somam os dois jogos: a mesma pessoa pode ter jogado os dois.</small></div>""" % (
            len(pessoas), jogaram, self._barra_ou(total_a, total_q),
            zok.get("entraram", 0), zok.get("concluiram", 0), self._barra_ou(z_ac, z_resp),
            self._barra_ou(zok.get("achados", 0), zok.get("itens", 0)),
            len(pessoas) + zok.get("entraram", 0), self._barra_ou(total_a + z_ac, total_q + z_resp),
            eixos_html)
        piores = self.banco.agregado("questao")[:10]
        piores_html = "".join(
            "<tr><td><code>%s</code></td><td>%d</td><td>%s</td></tr>" % (e(r["chave"]), r["pessoas"], self._barra(r["acertos"], r["respostas"]))
            for r in piores
        )
        return """<!doctype html><html lang=pt-BR><meta charset=utf-8>
<meta name=viewport content="width=device-width,initial-scale=1">
<title>Operação Dados Seguros · Painel</title>
<style>
body{font-family:system-ui,sans-serif;background:#0d1117;color:#e6edf3;margin:24px}
h1{color:#ff7b8a;font-size:22px}h2{color:#56d4c8;font-size:16px;margin:0 0 6px}a{color:#56d4c8}
table{border-collapse:collapse;width:100%%;font-size:14px}
th,td{border-bottom:1px solid #30363d;padding:6px 8px;text-align:left;vertical-align:middle}
th{color:#8b949e;font-weight:600}small{color:#8b949e}
.caixa,.bloco{background:#161b22;border:1px solid #30363d;border-radius:8px;padding:12px;margin:12px 0}
h3{color:#ffd866;font-size:18px;margin:28px 0 4px;border-top:1px solid #30363d;padding-top:16px}
.grade3{display:grid;grid-template-columns:repeat(auto-fit,minmax(300px,1fr));gap:12px}
.grade{display:grid;grid-template-columns:repeat(auto-fit,minmax(420px,1fr));gap:12px}
.num{font-size:28px;color:#ffd866;font-weight:700}
.barra{display:inline-block;width:110px;height:9px;background:#30363d;border-radius:5px;overflow:hidden;vertical-align:middle}
.barra span{display:block;height:100%%}
code{background:#0d1117;padding:2px 6px;border-radius:4px}
button{background:#3d1d22;color:#ffb3bb;border:1px solid #7a2d38;border-radius:4px;cursor:pointer}
</style>
<h1>Operação Dados Seguros · Painel de maturidade</h1>
<div class=caixa>Link de convite (autocadastro): <code id=c>%s</code>
<button onclick="navigator.clipboard.writeText(document.getElementById('c').textContent)" style="background:#1d3d3a;color:#b3fff6;border-color:#2d7a70">Copiar</button>
<br><small>Quem abrir o link faz o próprio cadastro (nome, de onde é e e-mail) e já começa a jogar.</small></div>
<h3>Visão geral</h3>
%s
<h3>Detetive LGPD</h3>
<div class=caixa>Exportar para o dashboard:
<a href=/admin/participantes.csv>participantes.csv</a> ·
<a href=/admin/resultados.csv>resultados.csv</a> ·
<a href=/admin/respostas.csv>respostas.csv</a> ·
<a href=/admin/zairo.csv>zairo.csv</a> ·
<a href=/admin/dados.json>dados.json</a>
<br><small>CSV separado por ponto e vírgula (abre direto no Excel). Veja deploy/DADOS_DASHBOARD.md.</small></div>
<div class=grade>%s%s%s
<div class=bloco><h2>Questões com mais erros</h2><table><tr><th>Questão</th><th>Pessoas</th><th>Acertos</th></tr>%s</table></div>
</div>
<div class=bloco><h2>Pessoas</h2>
<table><tr><th>Nome</th><th>De onde</th><th>E-mail</th><th>Cadastro</th><th>Casos</th><th>Acertos de primeira</th><th>Pontos</th><th>Ranking</th><th></th></tr>%s</table>
<p><small>Pontos = soma da melhor nota de cada caso. "Ranking" indica se a pessoa aceitou aparecer com o nome. "Apagar" remove a pessoa e todos os resultados e respostas dela, para atender pedidos de exclusão (LGPD, art. 18).</small></p></div>
<h3>Detetive Zairo · o entrevistador</h3>
%s
</html>""" % (
            e(convite), visao,
            self._tabela_agregada("Por tema", "tema", TEMAS),
            self._tabela_agregada("Por caso", "caso", casos),
            self._tabela_agregada("Por origem (unidade)", "origem", {}),
            piores_html or "<tr><td colspan=3><small>Sem respostas ainda.</small></td></tr>",
            "".join(linhas) or "<tr><td colspan=9>Ninguém se cadastrou ainda.</td></tr>",
            self._html_zairo(z),
        )


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--host", default="")
    ap.add_argument("--porta", type=int, default=8060)
    ap.add_argument("--banco", default=str(AQUI.parent / "dados_local.db"))
    ap.add_argument("--senha-arquivo", default="", help="arquivo com a senha do /admin")
    ap.add_argument("--estatico", default="", help="pasta do jogo (build/web) para servir junto")
    ap.add_argument("--zairo-banco", default="", help="banco do Detetive Zairo (só leitura) para a visão geral")
    ap.add_argument("--zairo-roteiro", default="", help="roteiro.json do Zairo (nomes das cenas e provas)")
    a = ap.parse_args()
    Handler.banco = Banco(a.banco)
    Handler.zairo = Zairo(a.zairo_banco, a.zairo_roteiro)
    if a.senha_arquivo:
        Handler.senha_admin = pathlib.Path(a.senha_arquivo).read_text(encoding="utf-8").strip()
    else:
        Handler.senha_admin = "admin"
        print("Aviso: sem --senha-arquivo, a senha do /admin é \"admin\" (só para teste local).")
    pasta = None
    if a.estatico:
        pasta = str(pathlib.Path(a.estatico).resolve())
        Handler.estatico = pasta
    handler = functools.partial(Handler, directory=pasta or str(AQUI))
    print("Detetive LGPD em http://localhost:%d  (admin: /admin)" % a.porta)
    http.server.ThreadingHTTPServer((a.host, a.porta), handler).serve_forever()


if __name__ == "__main__":
    main()
