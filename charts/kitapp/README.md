# kitapp

Small generic Helm chart for deploying a Kubernetes application as a Deployment.

**Homepage:** <https://github.com/KvalitetsIT>

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| KvalitetsIT | <kithosting@kvalitetsit.dk> | <https://github.com/KvalitetsIT/helm-repo> |

## Source Code

* <https://github.com/KvalitetsIT/kitapp-helm-chart>
* <https://github.com/KvalitetsIT/kitapp-helm-chart/tree/main/charts/kitapp>

## Values

### Deployment

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| nameOverride | string | "" | Override the release name used for resource naming and labels. |
| replicas | int | 2 | Number of pod replicas. |
| autoscaling | object | see values.yaml | Horizontal Pod Autoscaler settings. When enabled, the chart renders an HPA targeting the Deployment and the Deployment `replicas` field is omitted so the autoscaler owns the replica count. |
| autoscaling.enabled | bool | false | Enable HorizontalPodAutoscaler creation. |
| autoscaling.minReplicas | int | 2 | Lower bound for the number of pod replicas. |
| autoscaling.maxReplicas | int | 5 | Upper bound for the number of pod replicas. |
| autoscaling.targetCPUUtilizationPercentage | int | 80 | Average CPU utilization target percentage across pods. Set to `null` to disable CPU-based autoscaling. |
| autoscaling.targetMemoryUtilizationPercentage | string | null | Average memory utilization target percentage across pods. Set to `null` to disable memory-based autoscaling. |
| autoscaling.behavior | object | {} | Optional HPA behavior tuning (scaleUp/scaleDown stabilization and policies). Requires autoscaling/v2-compatible clusters. |
| strategy | object | see values.yaml | Deployment strategy configuration. |
| strategy.type | string | RollingUpdate | Deployment strategy type. |
| revisionHistoryLimit | int | 5 | Number of old ReplicaSets to retain for Deployment rollback history. |
| imagePullSecrets | list | [] | Optional list of image pull secrets. |
| podLabels | object | {} | Extra labels to add to the pod. |
| podAnnotations | object | {} | Extra pod annotations. |
| nodeSelector | object | {} | Node selector labels for pod scheduling. |
| tolerations | list | [] | Pod tolerations for scheduling onto tainted nodes. |
| hostAliases | list | [] | Extra /etc/hosts entries for the pod, passed through as-is (list of `ip` + `hostnames`). Applies to all containers in the pod, including injected sidecars. |
| affinity | object | see values.yaml | Kubernetes affinity rules for pod scheduling. Defaults to preferred pod anti-affinity across nodes for replicas from the same release. |
| serviceAccount | object | see values.yaml | Service account settings. |
| serviceAccount.create | bool | false | Create a dedicated ServiceAccount. |
| serviceAccount.name | string | "" | Existing ServiceAccount name to use (or generated when empty and create=true). |
| serviceAccount.annotations | object | {} | Annotations for the ServiceAccount. |
| serviceAccount.automountServiceAccountToken | bool | false | Mount the ServiceAccount token into pods. |
| podSecurityContext | object | see values.yaml | Security context applied to the pod (e.g. fsGroup, runAsUser, runAsGroup). |

### Runtime

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| image | object | see values.yaml | Container image settings. |
| image.repository | string | "" | Container image repository (required). |
| image.tag | string | "" | Container image tag. Required when image.digest is empty. |
| image.digest | string | "" | Container image digest (recommended). Required when image.tag is empty. When both image.tag and image.digest are set, the rendered image is `repository:tag@digest`. |
| image.pullPolicy | string | IfNotPresent | Image pull policy. |
| command | list | [] | Optional container command override. |
| args | list | [] | Optional container args override. |
| env | list | [] | Environment variables for the container. |
| extraEnvs | list | [] | Additional environment variables appended after `env`. Useful for overlay values files to extend env without replacing shared base entries. |
| envFrom | list | [] | Environment variable sources (ConfigMapRef/SecretRef) for the container. |
| extraEnvFrom | list | [] | Additional environment variable sources appended after `envFrom`. Useful for overlay values files to extend envFrom without replacing shared base entries. |
| resources | object | {} | Container resource requests and limits. |
| livenessProbe | object | {} | Kubernetes liveness probe. |
| readinessProbe | object | {} | Kubernetes readiness probe. |
| startupProbe | object | {} | Kubernetes startup probe. |
| lifecycle | object | {} | Kubernetes lifecycle hooks for the application container (preStop, postStart). |
| terminationGracePeriodSeconds | int | null | Pod termination grace period in seconds. If empty, the Kubernetes default (30) is used. Must be longer than any preStop hook, or the container is killed before the hook finishes. |
| containerSecurityContext | object | see values.yaml | Security context applied to the application container. |

### Service

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| applicationPort | object | see values.yaml | Primary application port exposed by the container and Service. |
| applicationPort.name | string | http | Primary application port name. |
| applicationPort.port | int | 8080 | Primary application container port. |
| applicationPort.protocol | string | TCP | Primary application protocol. |
| additionalApplicationPorts | list | [] | Additional named application ports exposed on both container and Service. Each item supports name, port, and optional protocol. |
| servicePort | object | see values.yaml | Primary Service port exposed by the Service. |
| servicePort.name | string | null | Primary Service port name. If empty, falls back to applicationPort.name. |
| servicePort.port | string | null | Primary Service port number. If empty, defaults to applicationPort.port. |
| servicePort.protocol | string | null | Primary Service protocol. If empty, falls back to applicationPort.protocol. |
| additionalServicePorts | list | [] | Additional Service-only ports. Each item supports `name`, `port`, optional `targetPort`, and optional `protocol`. If `targetPort` is omitted, it defaults to the same value as `port`. |
| service | object | see values.yaml | Service settings for exposing the application. |
| service.type | string | ClusterIP | Kubernetes Service type. |
| service.annotations | object | {} | Annotations for the Service. |
| service.labels | object | see values.yaml | Labels for the Service. |
| service.labels."istio.io/use-waypoint" | string | `"waypoint"` | Route traffic through the Istio waypoint proxy for L7 policy enforcement. |
| service.labels."istio.io/ingress-use-waypoint" | string | `"true"` | Apply waypoint enforcement to ingress traffic only (not east-west mesh traffic). |

### Persistence

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| volumes | list | [] | Structured volume definitions. Each entry defines both the container mount and the pod volume source. |
| extraVolumes | list | [] | Additional structured volume definitions appended after `volumes`. Use to share common volumes in base values and extend per environment overlays. |

### Metrics

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| metrics | object | see values.yaml | Metrics settings for optional metrics port and ServiceMonitor. |
| metrics.enabled | bool | false | Enable metrics port exposure on container and Service. The metrics port name is always `metrics` when enabled. |
| metrics.port | string | null | Metrics port number. If empty, uses applicationPort.port. |
| metrics.path | string | /metrics | Metrics scrape path. |
| metrics.interval | string | 30s | ServiceMonitor scrape interval. |
| metrics.labels | object | {} | Extra labels for the ServiceMonitor (when metrics.enabled=true and ServiceMonitor CRD is installed). |
| metrics.annotations | object | {} | Extra annotations for the ServiceMonitor (when metrics.enabled=true and ServiceMonitor CRD is installed). |

### Route

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| route | object | see values.yaml | Deprecated: use `routes` instead. A single Gateway API route, still supported for existing releases. It renders the same resources as a `routes` entry, named after the release without a suffix. `route.authorizationPolicies` and `route.requestAuthentications` are deprecated in favour of the top-level `authorizationPolicies` and `requestAuthentications`. |
| route.enabled | bool | false | Deprecated: use `routes` instead. Enable Gateway API resources (HTTPRoute or TLSRoute, ListenerSet, and optional policies). |
| route.type | string | HTTPRoute | Route type. Supports HTTPRoute or TLSRoute. |
| route.exposeMetrics | bool | false | Expose the metrics path (metrics.path) via the HTTPRoute. Set to false to block external access to metrics. When false, a PathPrefix rule for metrics.path with no backends is prepended before the catch-all. Istio returns 404 for empty backendRefs: https://github.com/istio/istio/blob/2ca2c3cbf76713c720d22b57e6995bdd5ad65153/pilot/pkg/config/kube/gateway/conversion.go#L231-L235 HTTPRoute only. |
| route.hostnames | list | [] | Public hostname(s) for the HTTPRoute and ListenerSet. The first hostname is also used to auto-populate oauth2-proxy redirect_url. |
| route.port | string | null | Backend port for the auto-generated catch-all rule. Defaults to applicationPort.port, or 4180 when oauth2.enabled=true. |
| route.gateway | object | see values.yaml | Gateway attachment settings. |
| route.gateway.name | string | ingressgateway | Name of the Gateway to attach to. |
| route.gateway.namespace | string | istio-ingress | Namespace of the Gateway. |
| route.gateway.sectionName | string | "" | If set, skip ListenerSet creation and attach the route directly to this Gateway listener section. |
| route.clusterIssuer | string | letsencrypt-prod-istio | Cert-manager ClusterIssuer for auto-TLS on the ListenerSet. HTTPRoute only. |
| route.rules | list | [] | Explicit HTTPRoute rules prepended before the catch-all. HTTPRoute only. |
| route.authorizationPolicies | object | {} | Istio AuthorizationPolicy resources keyed by name. Supports IP-based (remoteIpBlocks), path-based, and source-identity (principals) rules. |
| route.requestAuthentications | object | {} | Istio RequestAuthentication resources keyed by name. HTTPRoute only - requires decrypted traffic. Use to require and validate JWTs from an OIDC provider (e.g. Keycloak). |
| routes | object | {} | Gateway API routes keyed by name. Each entry renders an HTTPRoute or TLSRoute, plus a ListenerSet unless `gateway.sectionName` is set. Use several entries to expose the app on more hostnames or Gateway listeners, e.g. one entry per listener. Resources are named `<release>-<key>`. Each entry takes: `hostnames` (required), `type` (HTTPRoute or TLSRoute, default HTTPRoute), `port` (default applicationPort.port, or oauth2.proxyPort when oauth2.enabled=true), `gateway.name` (default ingressgateway), `gateway.namespace` (default istio-ingress), `gateway.sectionName` (attach to this Gateway listener instead of creating a ListenerSet), `clusterIssuer` (cert-manager ClusterIssuer for the ListenerSet, default letsencrypt-prod-istio, HTTPRoute only), `exposeMetrics` (default false, HTTPRoute only), `rules` (HTTPRoute rules prepended before the catch-all, HTTPRoute only) and `enabled` (default true). A hostname may only be used by one route across `route` and `routes`. |
| authorizationPolicies | object | {} | Istio AuthorizationPolicy resources keyed by name, targeting the app Service. Supports IP-based (remoteIpBlocks), path-based, and source-identity (principals) rules. Rendered when at least one route is rendered. |
| requestAuthentications | object | {} | Istio RequestAuthentication resources keyed by name, targeting the app Service. Requires decrypted traffic. Use to require and validate JWTs from an OIDC provider (e.g. Keycloak). Rendered when at least one HTTPRoute is rendered. |

### OAuth2

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| oauth2 | object | see values.yaml | OAuth2 proxy injector integration. Adds required pod label and annotations for the KvalitetsIT oauth2-proxy-injector webhook. |
| oauth2.enabled | bool | false | Enable oauth2-proxy sidecar injection metadata on the pod. |
| oauth2.proxyPort | int | 4180 | Port oauth2-proxy listens on. Used for `http_address` in oauth2-proxy.cfg, the Service port, and the gateway backend port. |
| oauth2.image | string | "" | oauth2-proxy image passed to the injector annotation `oauth2-proxy.kitkube.dk/image`. When useAlphaConfig=true and this is empty, the image is automatically pinned to `quay.io/oauth2-proxy/oauth2-proxy:v7.15.0` because the alpha config schema can change between minor releases. Set explicitly to override the pinned version. |
| oauth2.upstream | string | "" | Dedicated upstream URL for oauth2-proxy. This is always used for `upstreams` in oauth2-proxy.cfg. Defaults to `http://127.0.0.1:<applicationPort.port>` when empty. |
| oauth2.clientId | string | "" | OIDC client ID. Used as `client_id` in the stable TOML config and `providers[0].clientID` in the alpha YAML config. Also used as the Keycloak client ID when realm is set. Optional when oauth2.realm is set - defaults to Release.Name. |
| oauth2.cookieName | string | "" | Cookie name used by oauth2-proxy. Defaults to clientId when empty. |
| oauth2.issuerUrl | string | "" | Base Keycloak URL (e.g. https://keycloak.example.com). The OIDC issuer URL is always constructed as `<issuerUrl>/realms/<realm>`. |
| oauth2.config | object | see values.yaml | Configurable oauth2-proxy settings. Commonly changed options are exposed here as named fields; everything else can be added via `oauth2.rawConfig`. |
| oauth2.config.emailDomains | list | ["*"] | Email domains allowed to authenticate. Use ["*"] to allow any domain. |
| oauth2.config.allowedGroups | string | null | Groups allowed to authenticate. Null means no group restriction is rendered. |
| oauth2.config.skipAuthRoutes | string | null | URL path patterns that bypass authentication. Null means no skip-auth routes are rendered. |
| oauth2.config.scope | string | "openid profile email" | OIDC scopes requested in the OAuth2 authorization request. Also used to derive clientDefinition.defaultClientScopes when not explicitly set. |
| oauth2.config.insecureOidcAllowUnverifiedEmail | bool | true | Allow users whose email address is unverified by the OIDC provider. |
| oauth2.config.codeChallengeMethod | string | S256 | PKCE challenge method used in the authorization request. S256 is strongly recommended. |
| oauth2.config.cookieSecure | bool | true | Require the session cookie to be sent over HTTPS only. |
| oauth2.config.cookieHttponly | bool | true | Set the HttpOnly flag on the session cookie, preventing JavaScript access. |
| oauth2.config.cookieSamesite | string | lax | SameSite policy for the session cookie. One of strict, lax, or none. |
| oauth2.config.cookieExpire | string | "8h" | How long before the cookie expires. |
| oauth2.config.cookieRefresh | string | "1h" | Refresh the cookie when this much time remains before expiry. Empty string disables refresh. |
| oauth2.config.sessionStoreType | string | cookie | Backend session storage type. Use cookie for stateless deployments or redis for server-side sessions. |
| oauth2.config.passAuthorizationHeader | bool | true | Forward the OIDC ID token to the upstream as a Bearer Authorization header. |
| oauth2.config.passAccessToken | bool | true | Forward the OAuth2 access token to the upstream as X-Forwarded-Access-Token. |
| oauth2.config.passUserHeaders | bool | true | Forward user info claims (X-Forwarded-User, X-Forwarded-Email, X-Forwarded-Preferred-Username) to the upstream. |
| oauth2.config.setXauthrequest | bool | true | Set X-Auth-Request-* response headers for use by an auth_request proxy in front of oauth2-proxy. |
| oauth2.rawConfig | object | {} | Additional oauth2-proxy TOML key/value pairs appended after the base config. Use for settings not exposed in `oauth2.config` (e.g. `redis_connection_url`, `upstream_timeout`). Keys that are hardcoded or derived by the chart are silently omitted to prevent duplicate-key errors. |
| oauth2.useAlphaConfig | bool | false | Enable oauth2-proxy alpha config via oauth2-proxy-injector. When true, the chart renders a hardcoded `oauth2-proxy-alpha.yaml` ConfigMap key and annotates the pod with `oauth2-proxy.kitkube.dk/useAlphaConfig: "true"`. |
| oauth2.alphaConfig | object | {} | Alpha config overrides merged into the auto-derived `oauth2-proxy-alpha.yaml`. Only applies when useAlphaConfig=true. Special key `defaultProvider` merges extra fields (e.g. additionalClaims, profileURL) into the single auto-derived provider without replacing the entire providers array. Set `providers` directly to fully replace the providers array (raw override). |
| oauth2.existingSecret | string | "" | Name of a pre-existing Secret containing oauth2-proxy credentials. Required when oauth2.enabled=true. You must create this secret before deploying. Required keys: OAUTH2_PROXY_COOKIE_SECRET, and (unless publicClient=true) OAUTH2_PROXY_CLIENT_SECRET. OAUTH2_PROXY_CLIENT_ID is not read by the chart or the sidecar - client_id is always taken from oauth2.clientId (baked into the rendered oauth2-proxy config). It only needs to be present in this secret when provisionClient=true, where the Keycloak operator reads both OAUTH2_PROXY_CLIENT_ID and OAUTH2_PROXY_CLIENT_SECRET from this secret to register the client - it does not write back to it. The recommended way to provision this secret is via templates.sealedSecrets in the KvalitetsIT templates chart (https://github.com/KvalitetsIT/helm-templates-chart). |
| oauth2.realm | string | "" | Keycloak realm name. Always used together with issuerUrl to construct the OIDC issuer URL. When provisionClient=true, also provisions a KeycloakClient CRD (clusterRealmRef). When provisionClient=false (default), only the issuer URL is derived. |
| oauth2.provisionClient | bool | false | When true, provisions a KeycloakClient CRD to register the application in Keycloak. Requires oauth2.existingSecret to be set. **Requires the Keycloak Operator** to be installed in the cluster - see the README's [Keycloak client provisioning](#keycloak-client-provisioning) section. |
| oauth2.clientDefinition | object | `{"attributes":{"post.logout.redirect.uris":"+"},"defaultClientScopes":null,"directAccessGrantsEnabled":false,"enabled":true,"publicClient":false,"serviceAccountsEnabled":false,"standardFlowEnabled":true,"webOrigins":["+"]}` | Keycloak ClientRepresentation fields passed to the KeycloakClient spec.definition. clientId and redirectUris are always auto-derived. Setting publicClient: true skips clientSecretRef on the KeycloakClient. |
| oauth2.clientDefinition.defaultClientScopes | string | null | Override the Keycloak client scopes. Defaults to oauth2.config.scope (minus openid, which Keycloak handles implicitly). |
| oauth2.sidecar | object | see values.yaml | Optional sidecar resource annotation settings. |
| oauth2.providerCA | object | see values.yaml | Optional provider CA annotation settings. |

### Audit

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| audit | object | see values.yaml | Audit log sidecar settings. When enabled, injects a Vector sidecar container that mounts the `vector-audit-rules` ConfigMap deployed by the project chart (helm-tenant-chart). Vector runs with --watch-config and reloads automatically when the ConfigMap changes - no pod restart needed. |
| audit.enabled | bool | false | Enable the Vector audit log sidecar. Requires the `vector-audit-rules` ConfigMap to exist in the namespace, deployed via projectDefaults.auditlog in the tenant chart. |
| audit.image.repository | string | timberio/vector | Vector container image repository. |
| audit.image.tag | string | 0.59.0-distroless-libc | Vector container image tag. |
| audit.image.pullPolicy | string | IfNotPresent | Image pull policy. |
| audit.resources | object | see values.yaml | Resource requests and limits for the Vector audit sidecar container. |
| audit.resources.requests.cpu | string | 50m | CPU request for the Vector audit sidecar. |
| audit.resources.requests.memory | string | 64Mi | Memory request for the Vector audit sidecar. |
| audit.resources.limits.memory | string | 128Mi | Memory limit for the Vector audit sidecar. |
| audit.securityContext | object | see values.yaml | Security context applied to the Vector audit sidecar container. |
| audit.config.httpPort | int | 9001 | Port the Vector HTTP source listens on inside the sidecar. The application sends audit events to this port via HTTP POST. Used only for the CiliumNetworkPolicy egress rule. |

## Usage

This chart deploys a generic Kubernetes `Deployment` with a `Service` and optional structured `volumes`.

### Required values

- `image.repository` and one of `image.tag` or `image.digest` must be set
- `applicationPort.port` must be set (defaults to `8080`)
- when `oauth2.enabled=true`: `oauth2.realm`, `oauth2.issuerUrl`, and `oauth2.existingSecret` are required
- each `routes` entry must set `hostnames`; a hostname may only be used by one route

### Image digests (recommended)

Use `image.digest` to pin immutable images. `image.tag` remains supported for compatibility,
and when both are set the rendered image becomes `repository:tag@digest`.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  digest: sha256:b5d2ef3378e61138998cb4e60edf117000594f33b9be504825921190a7109e69

applicationPort:
  name: http
  port: 8080
```

### Image digests and tags

When both `image.tag` and `image.digest` are set, the rendered image reference becomes `repository:tag@digest`.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"
  digest: sha256:b5d2ef3378e61138998cb4e60edf117000594f33b9be504825921190a7109e69

applicationPort:
  name: http
  port: 8080
```

### Minimal

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080
```

### Runtime and scheduling

Covers `additionalApplicationPorts`, `env`/`extraEnvs`, `resources`, liveness/readiness probes, and `nodeSelector`.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

additionalApplicationPorts:
  - name: actuator
    port: 9090
    protocol: TCP

env:
  - name: EXAMPLE
    value: hello

extraEnvs:
  - name: LOG_LEVEL
    value: debug

resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 300m
    memory: 256Mi

livenessProbe:
  httpGet:
    path: /
    port: http
  initialDelaySeconds: 10
  periodSeconds: 20

readinessProbe:
  httpGet:
    path: /
    port: http
  initialDelaySeconds: 5
  periodSeconds: 10

nodeSelector:
  kubernetes.io/os: linux
```

### Autoscaling

Enable `autoscaling` to render a Kubernetes `HorizontalPodAutoscaler` targeting the chart's Deployment.
When enabled, the Deployment `replicas` field is omitted so the HPA controls the replica count.
Set one or both of the utilization targets.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "v2.15.0"

applicationPort:
  name: http
  port: 8080

resources:
  requests:
    cpu: 100m
    memory: 128Mi
  limits:
    cpu: 300m
    memory: 256Mi

autoscaling:
  enabled: true
  minReplicas: 2
  maxReplicas: 5
  targetCPUUtilizationPercentage: 80
  targetMemoryUtilizationPercentage: 80
```

### Advanced runtime

Covers `command`/`args`, `envFrom`/`extraEnvFrom`, `startupProbe`, `tolerations`, and `affinity`.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

envFrom:
  - secretRef:
      name: my-app-secrets
      optional: true

extraEnvFrom:
  - configMapRef:
      name: my-app-config
      optional: true

startupProbe:
  httpGet:
    path: /
    port: http
  failureThreshold: 30
  periodSeconds: 10

tolerations:
  - key: dedicated
    operator: Equal
    value: app
    effect: NoSchedule

affinity:
  nodeAffinity:
    preferredDuringSchedulingIgnoredDuringExecution:
      - weight: 50
        preference:
          matchExpressions:
            - key: node-role
              operator: In
              values:
                - application
```

### Metrics

When `metrics.enabled=true`, the metrics port name is always `metrics`.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  port: 8080

metrics:
  enabled: true
  port: 9090
  path: /metrics
  labels:
    release: kube-prometheus-stack
```

### Volumes and PVCs

Use `volumes` to define both the container mount and the pod volume source in a single entry.
Use `extraVolumes` to append entries on top of a shared base without replacing it.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

volumes:
  - name: app-data
    mountPath: /data
    volumeSpec:
      persistentVolumeClaim:
        create: true
        accessMode: ReadWriteOnce
        size: 1Gi

  - name: app-config
    mountPath: /etc/app/config.yaml
    subPath: config.yaml
    readOnly: true
    volumeSpec:
      configMap:
        name: my-app-config
        optional: true

  - name: tmp
    mountPath: /tmp
    volumeSpec:
      emptyDir: {}

extraVolumes:
  - name: shared-cache
    mountPath: /cache
    volumeSpec:
      emptyDir: {}
```

To mount an externally managed PVC, use `existingClaim` instead of `create`:

```yaml
volumes:
  - name: app-data
    mountPath: /data
    volumeSpec:
      persistentVolumeClaim:
        existingClaim: my-existing-pvc
```

### Expose via Gateway API

Add an entry under `routes` to create an HTTPRoute and ListenerSet (with auto-TLS via cert-manager).
The backend is automatically wired to the chart's own Service. Resources are named `<release>-<key>`.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

routes:
  public:
    hostnames:
      - app.local
```

To skip ListenerSet creation and attach directly to an existing Gateway listener, set `gateway.sectionName`:

```yaml
routes:
  public:
    hostnames:
      - my-app.example.com
    gateway:
      sectionName: https-my-app
```

### Multiple routes

Use one `routes` entry per Gateway listener when the app must answer on hostnames that belong to different
listeners, for example an internal and a public domain with their own wildcard certificates. Each entry renders
its own route with its own `gateway`, `port`, `rules` and `exposeMetrics` settings.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

routes:
  internal:
    hostnames:
      - my-app.internal.example.com
    gateway:
      sectionName: https-internal
  public:
    hostnames:
      - my-app.example.com
    gateway:
      sectionName: https-public
    rules:
      - matches:
          - path:
              type: PathPrefix
              value: /admin
        backendRefs: []
```

A hostname may only be used by one route; the chart fails to render when the same hostname appears in two
entries, or in both `route` and `routes`. Set `enabled: false` on an entry to skip it.

### Migrating from route

`route` is deprecated and will be removed in a future major release. It still works, and can be combined with
`routes` while migrating. To migrate, move the settings into a `routes` entry and drop `enabled`:

```yaml
# Before
route:
  enabled: true
  hostnames:
    - my-app.example.com
  authorizationPolicies: {}

# After
routes:
  public:
    hostnames:
      - my-app.example.com
authorizationPolicies: {}
```

The route and ListenerSet are renamed from `<release>` to `<release>-<key>`, so they are recreated on the next sync.
`route.authorizationPolicies` and `route.requestAuthentications` move to the top-level `authorizationPolicies`
and `requestAuthentications`.

### TLSRoute

For passthrough TLS (e.g. gRPC-TLS or raw TCP), set `type: TLSRoute` on a `routes` entry.
No ListenerSet or cert-manager is involved.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: https
  port: 8443

routes:
  public:
    type: TLSRoute
    hostnames:
      - app.local
```

### Authorization policies and JWT validation

Use `authorizationPolicies` to create Istio `AuthorizationPolicy` resources targeting the app Service.
Use `requestAuthentications` to create Istio `RequestAuthentication` resources that validate JWTs
from an OIDC provider such as Keycloak. Both are rendered only when at least one route is rendered.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

routes:
  public:
    hostnames:
      - my-app.example.com

authorizationPolicies:
  block-metrics:
    action: DENY
    rules:
      - to:
          - operation:
              paths:
                - /metrics
  ip-allowlist:
    action: ALLOW
    rules:
      - from:
          - source:
              remoteIpBlocks:
                - "10.0.0.0/8"
  mesh-only:
    action: ALLOW
    rules:
      - from:
          - source:
              principals:
                - "cluster.local/ns/frontend/sa/frontend"

requestAuthentications:
  keycloak:
    jwtRules:
      - issuer: https://keycloak.example.com/realms/myrealm
        jwksUri: https://keycloak.example.com/realms/myrealm/protocol/openid-connect/certs
        audiences:
          - my-app
        forwardOriginalToken: false
```

### Security context

Override `podSecurityContext` and `containerSecurityContext` to harden the pod.
Enable AppArmor only on clusters where it is available on the nodes.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

serviceAccount:
  create: true
  annotations:
    this-is-a-key: this-is-a-value

podSecurityContext:
  runAsNonRoot: true
  runAsUser: 65534
  runAsGroup: 65534
  fsGroup: 65534

containerSecurityContext:
  allowPrivilegeEscalation: false
  readOnlyRootFilesystem: true
  runAsNonRoot: true
  capabilities:
    drop:
      - ALL
  seccompProfile:
    type: RuntimeDefault
```

### OAuth

Enable `oauth2` to add the injector opt-in label and required annotations automatically.

Auto-injected metadata:

- label: `oauth2-proxy.kitkube.dk/inject: "true"`
- annotations: `oauth2-proxy.kitkube.dk/configmap`, `oauth2-proxy.kitkube.dk/secret`, `checksum/oauth2-config`

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

servicePort:
  port: 8080

oauth2:
  enabled: true
  # Remember to create the referenced secret `my-app-oauth2-proxy-envs`
  # with the necessary environment variables (e.g. OAUTH2_PROXY_CLIENT_SECRET and OAUTH2_PROXY_COOKIE_SECRET) for oauth2-proxy to function.
  existingSecret: my-app-oauth2-proxy-envs
  clientId: my-app
  issuerUrl: https://keycloak.example.com
  realm: my-realm

routes:
  public:
    hostnames:
      - my-app.example.com
```

Use `oauth2.sidecar` and `oauth2.providerCA` for advanced injector annotations:

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

servicePort:
  port: 8080

oauth2:
  enabled: true
  existingSecret: my-app-oauth2-proxy-envs
  image: quay.io/oauth2-proxy/oauth2-proxy:v7.15.0
  clientId: my-app
  issuerUrl: https://keycloak.example.com
  realm: my-realm
  config:
    emailDomains:
      - example.com
    allowedGroups:
      - admins
    skipAuthRoutes:
      - ^/healthz$
  sidecar:
    requests:
      cpu: 50m
      memory: 64Mi
    limits:
      cpu: 200m
      memory: 256Mi
  providerCA:
    configMap: oidc-provider-ca
    key: ca.crt

routes:
  public:
    hostnames:
      - my-app.example.com
```

#### Alpha config

Enable `oauth2.useAlphaConfig` to render a same-ConfigMap `oauth2-proxy-alpha.yaml` key and opt the injector into passing `--alpha-config`. The alpha config key is intentionally fixed; put alpha YAML under `oauth2.alphaConfig`.

The chart auto-derives `server`, `providers`, `upstreamConfig`, and `injectRequestHeaders` from your existing `oauth2.*` values. `oauth2.alphaConfig` is deep-merged on top - except `providers`, which is an array and gets replaced entirely if set.

> [!NOTE]
> Use `alphaConfig.defaultProvider` to merge extra fields into the single auto-derived provider without
> replacing the entire array. Ideal for fields like `additionalClaims` or `profileURL`:
>
> ```yaml
> oauth2:
>   alphaConfig:
>     defaultProvider:
>       additionalClaims:
>         - department
>         - employee_id
> ```

> [!WARNING]
> When `useAlphaConfig=true`, the chart pins the injected oauth2-proxy image to `quay.io/oauth2-proxy/oauth2-proxy:v7.15.0`
> unless `oauth2.image` is set explicitly. The alpha config schema can change between minor releases of oauth2-proxy,
> so pinning prevents unexpected breakage on injector upgrades. Override `oauth2.image` to use a different version.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

servicePort:
  port: 8080

oauth2:
  enabled: true
  existingSecret: my-app-oauth2-proxy-envs
  clientId: my-app
  issuerUrl: https://keycloak.example.com
  realm: my-realm
  useAlphaConfig: true
  alphaConfig:
    upstreamConfig:
      proxyRawPath: true
      upstreams:
        - id: app
          path: /
          uri: http://127.0.0.1:8080

routes:
  public:
    hostnames:
      - my-app.example.com
```

#### Keycloak client provisioning

> [!IMPORTANT]
> This feature requires the [Keycloak Operator](https://github.com/Hostzero-GmbH/keycloak-operator) to be
> installed in the cluster. The operator registers the `KeycloakClient` CRD that this chart creates.
> Without it the operator, the chart install will fail with `"oauth2.provisionClient=true requires the KeycloakClient CRD (keycloak.hostzero.com/v1beta1) - install the Hostzero Keycloak operator or set provisionClient=false"`

Set `oauth2.provisionClient=true` to have the chart create a `KeycloakClient` CRD. You must supply
the oauth2-proxy credentials via `oauth2.existingSecret` - the chart does not generate the Secret.

The secret must exist in the cluster before deploying and contain the following keys:

| Key | Required | Description |
|-----|----------|-------------|
| `OAUTH2_PROXY_COOKIE_SECRET` | yes | 16, 24, or 32-byte URL-safe base64 value. Used to encrypt the session cookie. |
| `OAUTH2_PROXY_CLIENT_ID` | yes | Keycloak client ID. Must match `oauth2.clientId` (or the release name when unset). |
| `OAUTH2_PROXY_CLIENT_SECRET` | yes (unless `publicClient=true`) | Keycloak client secret. The Keycloak operator reads this and registers the value with Keycloak. |

Generate the values with:

```sh
# OAUTH2_PROXY_COOKIE_SECRET
dd if=/dev/urandom bs=32 count=1 2>/dev/null | base64 | tr -d -- '\n' | tr -- '+/' '-_'; echo

# OAUTH2_PROXY_CLIENT_SECRET
openssl rand -base64 32
```

The recommended way to provision this secret is via [`templates.sealedSecrets`](https://github.com/KvalitetsIT/helm-templates-chart)
in the [KvalitetsIT templates chart](https://github.com/KvalitetsIT/helm-templates-chart).

> [!WARNING]
> The chart cannot validate that the secret exists or contains the correct keys at render time -
> ArgoCD dry-run does not check secret contents. If the secret is missing or incomplete when the
> `KeycloakClient` is reconciled, the operator will fail and oauth2-proxy will start without valid credentials.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  port: 8080

routes:
  public:
    hostnames:
      - app.example.com

oauth2:
  enabled: true
  realm: my-realm
  clientId: my-app
  issuerUrl: https://keycloak.example.com
  provisionClient: true
  existingSecret: my-app-oauth2-proxy-envs
```

#### Route + OAuth2

When `routes` (or the deprecated `route`) and `oauth2.enabled=true` are both set, the chart automatically:
- Routes each HTTPRoute catch-all rule to the oauth2-proxy sidecar port `4180`
- Injects `redirect_url = https://<first-hostname>/oauth2/callback` into the oauth2-proxy ConfigMap, where the
  first hostname is taken from the first HTTPRoute (`route`, then `routes` entries sorted by key)
- Sets `cookie_domains` and `whitelist_domains` to the hostnames of all HTTPRoutes

Both are shown combined in [`ci/oauth2-minimal-values.yaml`](ci/oauth2-minimal-values.yaml).

### Audit

Enable `audit` to inject a Vector native sidecar that receives audit events from the application
over HTTP and forwards them to a Vector Aggregator (e.g. the `loki-audit` chart). The application
POSTs structured JSON to `127.0.0.1:<httpPort>` inside the pod.

The default sidecar image is Vector 0.59. Since 0.57, Vector no longer substitutes `${VAR}` in
config files; the reference is left as literal text, with no error. Custom `vector-audit-rules`
ConfigMaps must read the injected `POD_NAME`, `POD_NAMESPACE`, `NODE_NAME` and `APP_LABEL`
variables with VRL instead, e.g. `get_env_var("POD_NAME") ?? "unknown"`. See the helm-tenant-chart
CHANGELOG for other Vector changes that affect custom ConfigMaps.

#### Event schema

| Field     | Type   | Required | Description                                              |
|-----------|--------|----------|----------------------------------------------------------|
| `message` | string | yes      | Human-readable description of what happened.             |
| `actor`   | string | yes      | Identity of the user or system that performed the action.|
| `action`  | string | yes      | Machine-readable action identifier (e.g. `CREATE`).      |
| `data`    | object | no       | Arbitrary structured context for the event.              |

```json
{
  "message": "User updated patient record",
  "actor": "doctor@hospital.dk",
  "action": "UPDATE",
  "data": {
    "resourceId": "patient-42",
    "resourceType": "PatientRecord",
    "changes": {
      "diagnosis": "updated"
    }
  }
}
```

The sidecar rejects events where required fields are missing, blank, or where `data` is not an object.
Events are enriched with Kubernetes pod metadata (`pod_name`, `pod_namespace`, `node_name`, `pod_ip`) before forwarding.

```yaml
image:
  repository: docker.io/mccutchen/go-httpbin
  tag: "2.23.0"

applicationPort:
  name: http
  port: 8080

audit:
  enabled: true
```

----------------------------------------------
Autogenerated from chart metadata using [helm-docs v1.14.2](https://github.com/norwoodj/helm-docs/releases/v1.14.2)
