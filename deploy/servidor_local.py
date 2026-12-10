"""Servidor local para testar o jogo com cadastro: python deploy/servidor_local.py [porta]

Serve build/web (com o tipo MIME certo para .wasm) e a API de cadastro na mesma porta.
Os dados de teste ficam em dados_local.db (fora do git). Painel: /admin (admin / admin).
"""
import pathlib
import sys

sys.argv = [sys.argv[0], "--porta", sys.argv[1] if len(sys.argv) > 1 else "8060",
            "--estatico", str(pathlib.Path(__file__).resolve().parent.parent / "build" / "web")]
sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import api  # noqa: E402

api.main()
