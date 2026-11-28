#!/usr/bin/env bash
# solution - reference solution (ckad solution / ckad solve)
. "${CKAD_ROOT:-$(git -C "$(dirname "$0")" rev-parse --show-toplevel)}/scripts/lib.sh"

cd "$CKAD_ANSWERS/1.01/build" || exit 1

# 1. Dockerfile: port 8080, EXPOSE, LABEL, USER (non-root)
cat > Dockerfile <<'EOF'
FROM busybox:1.36
LABEL org.opencontainers.image.version="1.0"
COPY index.html /www/index.html
USER 65534
EXPOSE 8080
CMD ["httpd", "-f", "-p", "8080", "-h", "/www"]
EOF

# 2-3. build + save to an archive
docker build -t ckad/hello:1.0 .
docker save ckad/hello:1.0 -o ../hello-1.0.tar

# 4. image onto the kind nodes (alternative: kind load image-archive ../hello-1.0.tar --name ckad)
kind load docker-image ckad/hello:1.0 --name ckad

# 5. Pod (tag != latest => imagePullPolicy: IfNotPresent, so the image on the node is enough)
kubectl -n ex-1-01 run hello --image=ckad/hello:1.0 --port=8080 --image-pull-policy=IfNotPresent
kubectl -n ex-1-01 wait --for=condition=Ready pod/hello --timeout=60s
