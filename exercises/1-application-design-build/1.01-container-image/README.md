# 1.01 Build and modify a container image

**Domain:** Application Design and Build • **Namespace:** `ex-1-01` • **Time:** ~8 min

## Context
A team handed you a simple image with an HTTP server. The platform requires containers to run
as a non-root user and listen on a port > 1024.
The source files are in `answers/1.01/build/` (copied there by `ckad start`).

## Task
1. Modify `answers/1.01/build/Dockerfile` so that:
   - `httpd` listens on port **8080** and the image declares `EXPOSE 8080`,
   - the image has the label `org.opencontainers.image.version=1.0`,
   - the process runs as user **65534**.
2. Build the image `ckad/hello:1.0` (Docker or Podman).
3. Save the image to the archive `answers/1.01/hello-1.0.tar`.
4. Load the image onto the nodes of the kind cluster (`ckad`).
5. Create Pod `hello` in namespace `ex-1-01` using this image (without pulling from a registry), with container port 8080.

## Criteria (checked by `ckad check 1.01`)
- The local image `ckad/hello:1.0` has the label, `EXPOSE 8080` and `USER 65534`.
- The archive `hello-1.0.tar` exists and is a valid image archive.
- Pod `hello` is running and responds on port 8080 with `CKAD lab`.

<details>
<summary>💡 Hint</summary>

- `docker build -t NAME:TAG DIR`, `docker save NAME:TAG -o FILE.tar`
- Podman: `podman build`, `podman save --format docker-archive -o FILE.tar`
- `kind load docker-image NAME:TAG --name ckad` or `kind load image-archive FILE.tar --name ckad`
- An image with a tag other than `latest` gets `imagePullPolicy: IfNotPresent` by default.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/containers/images/
- https://docs.docker.com/reference/dockerfile/
