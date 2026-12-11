FROM cgr.dev/chainguard/nginx:latest@sha256:faf8c04a996ab78cbdb2a94afbf5ab8c7c3eeaba04a250bf6cd32ddcc4576af5

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
