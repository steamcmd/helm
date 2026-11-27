# steamcmd-api

A Helm chart for the [SteamCMD API](https://github.com/steamcmd/api), including the
web (FastAPI/Gunicorn) service, the Celery job worker, and a Redis cache.

## Requirements

- Kubernetes >= 1.27
- Helm >= 3.8

## Installation

```sh
helm repo add steamcmd https://charts.steamcmd.net
helm repo update
helm install steamcmd-api steamcmd/steamcmd-api
```

Or install directly from the repository:

```sh
helm install steamcmd-api ./charts/steamcmd-api
```

## Configuration

The following table lists the most important values. See `values.yaml` for the
full set of options and their defaults.

| Key | Description | Default |
| --- | --- | --- |
| `image.repository` | API image repository | `steamcmd/api` |
| `image.tag` | API image tag | chart `appVersion` |
| `image.pullPolicy` | API image pull policy | `IfNotPresent` |
| `config.version` | Value of the `VERSION` env var | chart `appVersion` |
| `config.cache` | Enable the cache | `true` |
| `config.cacheType` | Cache backend | `redis` |
| `config.cacheExpiration` | Cache expiration in seconds | `0` |
| `config.logLevel` | Application log level | `info` |
| `config.workers` | Gunicorn workers | `4` |
| `web.replicaCount` | Web replicas | `3` |
| `job.replicaCount` | Job replicas | `3` |
| `job.concurrency` | Celery worker concurrency | `10` |
| `job.beat` | Enable the Celery beat scheduler | `true` |
| `service.type` | API Service type | `ClusterIP` |
| `service.port` | API Service port | `80` |
| `ingress.enabled` | Enable the Ingress | `false` |
| `redis.image.repository` | Redis image repository | `redis` |
| `redis.image.tag` | Redis image tag | `7.4` |
| `redis.auth.enabled` | Enable Redis password authentication | `true` |
| `redis.auth.existingSecret` | Use an existing Secret for the password | `""` |
| `redis.auth.password` | Redis password (generated when empty) | `""` |
| `redis.config.appendonly` | Enable Redis AOF persistence | `true` |
| `redis.persistence.enabled` | Enable Redis persistence | `true` |
| `redis.persistence.size` | Redis volume size | `2Gi` |
| `redis.persistence.storageClass` | Redis storage class (empty = default) | `""` |
| `podDisruptionBudget.enabled` | Enable PDBs for web/job | `true` |
| `autoscaling.enabled` | Enable the web HPA | `false` |
| `networkPolicy.enabled` | Enable NetworkPolicies | `false` |
| `serviceMonitor.enabled` | Enable the ServiceMonitor | `false` |

### Redis authentication

By default the chart generates a random Redis password and stores it in a Secret
named `<release>-steamcmd-api-redis`. The password is preserved across upgrades.
You can instead provide a password:

```sh
helm install steamcmd-api ./charts/steamcmd-api \
  --set redis.auth.password='my-secret-password'
```

Or reference an existing Secret:

```sh
helm install steamcmd-api ./charts/steamcmd-api \
  --set redis.auth.existingSecret=my-redis-secret \
  --set redis.auth.existingSecretPasswordKey=redis-password
```

### Ingress

The Ingress is disabled by default. The configuration used by the public
`api.steamcmd.net` deployment is:

```yaml
ingress:
  enabled: true
  className: nginx
  annotations:
    cert-manager.io/cluster-issuer: letsencrypt-production
    nginx.ingress.kubernetes.io/enable-cors: "true"
    nginx.ingress.kubernetes.io/cors-allow-origin: "*"
    nginx.ingress.kubernetes.io/denylist-source-range: 91.198.19.9,50.80.183.49
  hosts:
    - host: api.steamcmd.net
      paths:
        - path: /
          pathType: Prefix
  tls:
    - secretName: steamcmd-api-tls
      hosts:
        - api.steamcmd.net
```

### Redis persistence

Redis uses a StatefulSet `volumeClaimTemplates` entry with a 2Gi volume. When
`redis.persistence.storageClass` is empty, the cluster's default StorageClass is
used. The PVCs are retained when the StatefulSet is deleted or scaled down.

### Network policy

The NetworkPolicy is disabled by default. When enabled, it allows ingress to the
web component from the ingress controller and egress from the web and job
components to Redis and DNS. The API and job may also need outbound access to
Steam; add the required rules under `networkPolicy.extraEgress`.

### ServiceMonitor

The ServiceMonitor is disabled by default. Enabling it requires the Prometheus
Operator CRDs and an application that exposes the configured metrics path.

## Tests

The chart includes `helm test` hooks that check the web `/health` endpoint and
Redis connectivity:

```sh
helm test steamcmd-api
```

## License

[MIT](../../LICENSE)
