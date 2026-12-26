# CoordinatorDB Helm Chart

Deploy **CoordinatorDB** on Kubernetes as a standalone instance or as an equal-peer multi-shard cluster with an embedded Raft metastore.

## Prerequisites

- Kubernetes `>= 1.24`
- Helm `>= 3.8` (for OCI registry support)
- A default `StorageClass` (unless `persistence.enabled=false`)

## Installing the Chart

### From GHCR (OCI)

```bash
helm install coordinatordb oci://ghcr.io/coordinatordb/charts/coordinatordb \
  --namespace coordinatordb \
  --create-namespace
```

### From GitHub Pages Helm Repository

```bash
helm repo add coordinatordb https://coordinatordb.github.io/coordinatordb-helm
helm repo update
helm install coordinatordb coordinatordb/coordinatordb \
  --namespace coordinatordb \
  --create-namespace
```

## Security & Architecture Notes

- **Non-root by default**: Runs as non-root `UID/GID 10001` on a minimal distroless runtime image with `readOnlyRootFilesystem: true` and all Linux capabilities dropped.
- **Loopback-only HTTP by design**: CoordinatorDB restricts its built-in HTTP listener (`:24702`) to loopback (`127.0.0.1`).
  - Health probes use built-in `coordinatordb ping --url http://127.0.0.1:24702/ping` inside the container (or a TCP probe on `:24700` when HTTP is disabled).
  - To access the HTTP SQL API (Go, JS/TS, Rust, JDBC clients) or Browser Playground from other pods or an Ingress, enable `httpProxy.enabled=true` **together with `auth.enabled=true`**. The chart deploys a non-root `nginx/nginx-unprivileged` sidecar with proxy buffering disabled and WebSocket support for `/play` (note: this optional third-party sidecar image has its own upstream security lifecycle).
- **SQL RBAC Authentication (zero-restart, Raft-replicated)**: Set `auth.enabled=true` with `auth.existingSecret` (recommended for GitOps) or `auth.adminPassword` to bootstrap the initial SQL `ADMIN` account on first boot (requires CoordinatorDB `>= 0.1.40`). The chart mounts the Secret key read-only at `/etc/coordinatordb/secrets/admin-password` and sets `COORDINATORDB_ADMIN_USER` and `COORDINATORDB_ADMIN_PASSWORD_FILE`. CoordinatorDB hashes the initial password with salted `Argon2id` once when the database has 0 users and safely ignores these variables on subsequent restarts. Manage all additional users, roles, and privileges live with SQL (`CREATE USER`, `CREATE ROLE`, `GRANT`, `REVOKE`); in multi-shard clusters, RBAC changes replicate automatically via the embedded Raft metastore with zero restarts.
- **Multi-shard Raft Cluster**: Set `replicaCount: 3` (or `5`) and `cluster.enabled: true`. All pods mount the same static read-only `config.xml` from the ConfigMap and read the inter-node secret directly via `<secret_file>` from a mounted Kubernetes `Secret`. CoordinatorDB natively expands `${POD_NAME}` in `<self><id>` and `<self><address>` and automatically excludes itself from the shared `<nodes>` peer list (`<pod>.<headless-svc>.<ns>.svc.cluster.local:24700`) without an init container or shell scripts.

## Key Configuration Values

| Key | Default | Description |
| --- | --- | --- |
| `replicaCount` | `1` | Number of CoordinatorDB StatefulSet pods |
| `image.repository` | `ghcr.io/coordinatordb/coordinatordb` | Container image repository |
| `image.tag` | `""` (`Chart.appVersion`) | Container image tag |
| `persistence.enabled` | `true` | Create a PVC per pod via `volumeClaimTemplates` |
| `persistence.size` | `20Gi` | Persistent volume size per pod |
| `persistence.storageClass` | `""` | Custom `StorageClass` name (empty = cluster default) |
| `service.type` | `ClusterIP` | Kubernetes Service type (`ClusterIP`, `NodePort`, `LoadBalancer`) |
| `service.nativePort` | `24700` | Native TCP / TLS protocol port |
| `service.httpPort` | `24702` | HTTP Service port (exposed only when `httpProxy.enabled=true`) |
| `httpProxy.enabled` | `false` | Deploy a non-root `nginx/nginx-unprivileged` reverse-proxy sidecar forwarding to `127.0.0.1:24702` |
| `ingress.enabled` | `false` | Create an Ingress targeting the HTTP proxy sidecar (`httpProxy.enabled` must be `true`) |
| `auth.enabled` | `false` | Bootstrap an initial SQL `ADMIN` user on first start via `COORDINATORDB_ADMIN_USER` and `COORDINATORDB_ADMIN_PASSWORD_FILE` |
| `auth.adminUser` | `"admin"` | Initial SQL `ADMIN` username (`COORDINATORDB_ADMIN_USER`) |
| `auth.adminPassword` | `""` | Inline initial admin password stored in a chart-managed Secret when `existingSecret` is empty |
| `auth.existingSecret` | `""` | Pre-existing Secret containing the initial admin password (recommended for GitOps) |
| `auth.existingSecretPasswordKey` | `"admin-password"` | Key in the Secret mounted read-only at `/etc/coordinatordb/secrets/admin-password` |
| `tls.enabled` | `false` | Enable native TCP TLS (`<native><tls>`) from `tls.existingSecret` |
| `tls.peerTls` | `false` | Also enable TLS on inter-node cluster links using `tls.caFile` |
| `cluster.enabled` | `false` | Enable equal-peer multi-shard clustering with embedded Raft metastore |
| `cluster.existingSecret` | `""` | Pre-existing Secret containing the inter-node cluster secret |
| `cluster.sharedSecret` | `""` | Inter-node secret (auto-generated and preserved on upgrades if empty) |
| `config.limits.maxServerMemory` | `""` | Memory cap (set to ~70–80% of container memory limit) |
| `config.http.playground.enabled` | `false` | Enable `/play` Browser Playground |
| `config.storage.extraXml` | `""` | Extra XML inside `<storage>` (e.g. S3/R2 `<disks>`, `<policies>`) |
| `config.extraXml` | `""` | Extra XML inside `<coordinator>` (e.g. `<connections>`) |
| `podDisruptionBudget.enabled` | `false` | Enable `PodDisruptionBudget` (recommended for clusters) |

## Upgrading

```bash
helm upgrade coordinatordb oci://ghcr.io/coordinatordb/charts/coordinatordb \
  --namespace coordinatordb \
  -f values.yaml
```

## Uninstalling

```bash
helm uninstall coordinatordb --namespace coordinatordb
```

> PersistentVolumeClaims created by the `StatefulSet` are retained by Kubernetes after uninstall to prevent accidental data loss. Delete them manually if you want to remove stored data.
