FROM cgr.dev/chainguard/nginx:latest@sha256:87f510fa94ad0a5b217424a61b974ba09e5a5a16918681b85c726e3303720d5d

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
