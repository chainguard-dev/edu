FROM cgr.dev/chainguard/nginx:latest@sha256:5a05746d8547d16191123477acd43757f85c7b31b8bdd081a333502f2f87c839

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
