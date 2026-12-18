FROM cgr.dev/chainguard/nginx:latest@sha256:7ff998da7f7fefcffe972025e06e69d1e4f351f37f51a512d2a0c22baeb8605a

COPY public/ /usr/share/nginx/html/
COPY public/_aliases /etc/nginx/aliases
COPY nginx.conf /etc/nginx/nginx.conf
