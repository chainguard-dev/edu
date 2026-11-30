FROM cgr.dev/chainguard/nginx:latest@sha256:d239032a6d1b60f24b60dc3366fcd4130e27b1a8f6c0c112c234b88db09755b9

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
