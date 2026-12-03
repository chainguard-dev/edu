FROM cgr.dev/chainguard/nginx:latest@sha256:4ac89a9a480cb9108ed55825a4f1fdedcc27148d580de02b647b2bc2533d39b7

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
