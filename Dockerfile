FROM cgr.dev/chainguard/nginx:latest@sha256:0116459d97c4e1556bd987c32075802d49d4b64b90e4f4f0acf9c438fe20953f

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
