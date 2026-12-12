FROM cgr.dev/chainguard/nginx:latest@sha256:38bc8b9a7546297b3d30acf5ecbe6607375812d0f36c025364808b283f2e5e50

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
