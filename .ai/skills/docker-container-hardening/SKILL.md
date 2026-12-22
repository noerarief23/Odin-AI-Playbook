---
name: docker-container-hardening
description: Audit and harden Dockerfiles, Compose files, and Kubernetes pod specs. Use when writing or reviewing a Dockerfile, reducing image size or CVEs, removing root or secrets from an image, or preparing containers for production.
---

# Docker Container Hardening

## Procedure

1. Read the Dockerfile, `.dockerignore`, and the Compose or Kubernetes files together. Some gaps are covered in one of the others.
2. Check the image:
   - Base image is minimal, still supported, and pinned to a version or digest, never `latest`.
   - Multi-stage build: compilers and dev dependencies stay out of the final stage.
   - Build and runtime stages use the same C library. Native modules built on Alpine (musl) do not run on Debian or distroless (glibc).
   - `USER` is non-root in the final stage.
   - No secrets in `ARG`, `ENV`, or copied files. Use `RUN --mount=type=secret` for build-time secrets.
3. Check the runtime settings:

   | Setting | Compose | Kubernetes `securityContext` |
   |---|---|---|
   | Read-only root filesystem | `read_only: true` | `readOnlyRootFilesystem: true` |
   | Drop capabilities | `cap_drop: [ALL]` | `capabilities: { drop: ["ALL"] }` |
   | No privilege escalation | `security_opt: ["no-new-privileges:true"]` | `allowPrivilegeEscalation: false` |
   | Non-root | `user: "1000"` | `runAsNonRoot: true` |
   | Limits | `mem_limit`, `cpus` | `resources.limits` (on the container) |

4. Check health: `HEALTHCHECK` for Docker and Compose. Kubernetes ignores it and needs liveness and readiness probes.
5. Build and start the image after your changes. Non-root users and read-only filesystems often break apps that write to disk.

## Output format

````
## Summary
<Overall posture>

## Findings
### Critical / High / Medium / Low
- **[File:line]** <Issue>. **Fix**: <change>.

## Hardened Dockerfile
```dockerfile
<changed sections>
```

## Verification
<Build and run result, or "not run">
````

## Common pitfalls
- A secret deleted in a later layer is still in the image history. Rotate it.
- `docker run -e SECRET=...` keeps the secret out of the image, but it still shows in `docker inspect`. Prefer a mounted secret file.
- Mounting `/var/run/docker.sock` or using `--privileged` gives the container root on the host.

## Example

Hardened Node.js image:

```dockerfile
FROM node:24-bookworm-slim AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev
COPY src/ ./src/

FROM gcr.io/distroless/nodejs24-debian12:nonroot
WORKDIR /app
COPY --from=build /app ./
CMD ["src/server.js"]
```
