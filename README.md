<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://raw.githubusercontent.com/coordinatordb/coordinatordb/main/.github/assets/logo-dark.png">
    <source media="(prefers-color-scheme: light)" srcset="https://raw.githubusercontent.com/coordinatordb/coordinatordb/main/.github/assets/logo-light.png">
    <img alt="CoordinatorDB" src="https://raw.githubusercontent.com/coordinatordb/coordinatordb/main/.github/assets/logo-light.png" width="442">
  </picture>
</p>

<h3 align="center">
  Official Helm Charts for CoordinatorDB
</h3>

<p align="center">
  <a href="https://github.com/coordinatordb/coordinatordb-helm/actions/workflows/ci.yml"><img src="https://img.shields.io/github/actions/workflow/status/coordinatordb/coordinatordb-helm/ci.yml?style=flat-square&label=ci" alt="CI Status"></a>
  <a href="https://coordinatordb.com"><img src="https://img.shields.io/badge/docs-coordinatordb.com-0A66C2?style=flat-square" alt="Documentation"></a>
  <a href="https://github.com/coordinatordb/coordinatordb/releases"><img src="https://img.shields.io/github/v/release/coordinatordb/coordinatordb?style=flat-square&display_name=tag" alt="Latest CoordinatorDB Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-Elastic%202.0-0A66C2?style=flat-square" alt="Elastic License 2.0"></a>
</p>

Official [Helm](https://helm.sh/) charts for deploying **CoordinatorDB** and its ecosystem components on Kubernetes.

## Available Charts

| Chart | Path | Description |
| --- | --- | --- |
| `coordinatordb` | [`charts/coordinatordb`](charts/coordinatordb) | Standalone and multi-shard clustered CoordinatorDB (`StatefulSet`, PVC, Raft metastore, optional RBAC/TLS, optional HTTP reverse-proxy sidecar) |

## Quick Start

### Install from GHCR (OCI — Recommended)

Requires Helm 3.8+:

```bash
helm install coordinatordb oci://ghcr.io/coordinatordb/charts/coordinatordb \
  --namespace coordinatordb \
  --create-namespace
```

### Install from Helm Repository (GitHub Pages)

```bash
helm repo add coordinatordb https://coordinatordb.github.io/coordinatordb-helm
helm repo update
helm install coordinatordb coordinatordb/coordinatordb \
  --namespace coordinatordb \
  --create-namespace
```

### Verify and Connect

```bash
# Run built-in Helm connection test
helm test coordinatordb -n coordinatordb

# Open interactive SQL CLI inside the pod
kubectl exec -it -n coordinatordb coordinatordb-0 -c coordinatordb -- coordinator-db client
```

## Example Configurations

Ready-to-use `values.yaml` overlays live in [`examples/`](examples/):

- [`examples/values-standalone-auth.yaml`](examples/values-standalone-auth.yaml) — Single node with `users.xml` RBAC, HTTP reverse-proxy sidecar (`:24702`), and Ingress.
- [`examples/values-cluster.yaml`](examples/values-cluster.yaml) — 3-node equal-peer multi-shard cluster with embedded Raft metastore, `PodDisruptionBudget`, and pod anti-affinity.
- [`examples/values-s3-tiering.yaml`](examples/values-s3-tiering.yaml) — Cloud-tiered storage policy using S3/R2 with a ServiceAccount (IRSA / Workload Identity).

See [`charts/coordinatordb/README.md`](charts/coordinatordb/README.md) for the complete configuration reference.

## Repository Layout

```text
coordinatordb-helm/
├── charts/
│   └── coordinatordb/       # Main CoordinatorDB Helm chart
├── examples/                # Production-ready values overlays
├── .github/workflows/       # CI (lint + kind e2e) and dual OCI + GitHub Pages release
├── artifacthub-repo.yml     # Artifact Hub publisher metadata
└── cr.yaml                  # chart-releaser configuration
```

## Development

```bash
make lint
make template
make template-cluster
```

## Links & License

- **Database Repository**: [github.com/coordinatordb/coordinatordb](https://github.com/coordinatordb/coordinatordb)
- **Documentation**: [coordinatordb.com/docs](https://coordinatordb.com/docs/overview)
- **Go Client**: [github.com/coordinatordb/coordinatordb-go](https://github.com/coordinatordb/coordinatordb-go)
- **JavaScript / TypeScript Client**: [github.com/coordinatordb/coordinatordb-js](https://github.com/coordinatordb/coordinatordb-js)
- **Rust Client**: [github.com/coordinatordb/coordinatordb-rs](https://github.com/coordinatordb/coordinatordb-rs)
- **JDBC Driver**: [github.com/coordinatordb/coordinatordb-jdbc](https://github.com/coordinatordb/coordinatordb-jdbc)
- **Homebrew Tap**: [github.com/coordinatordb/homebrew-tap](https://github.com/coordinatordb/homebrew-tap)
- **Agent Skills**: [github.com/coordinatordb/agent-skills](https://github.com/coordinatordb/agent-skills)
- **License**: [Elastic License 2.0 (ELv2)](LICENSE)
