# Imagem com o jogo pronto: docker build -t detetive-lgpd . && docker run -d -p 80:80 detetive-lgpd
FROM nginx:1.27-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY build/web/ /usr/share/nginx/html/
EXPOSE 80
