# Jogo + API num contêiner só: docker build -t detetive-lgpd .
# docker run -d -p 80:8060 -v detetive-dados:/dados -e ADMIN_SENHA=troque-isto detetive-lgpd
FROM python:3.12-alpine
WORKDIR /app
COPY deploy/api.py deploy/aviso_privacidade.txt ./
COPY build/web/ ./web/
RUN mkdir -p /dados && adduser -D -H detetive && chown detetive /dados
USER detetive
VOLUME /dados
EXPOSE 8060
CMD ["sh", "-c", "printf '%s' \"${ADMIN_SENHA:?defina ADMIN_SENHA}\" > /tmp/senha && exec python api.py --porta 8060 --banco /dados/dados.db --senha-arquivo /tmp/senha --estatico /app/web"]
