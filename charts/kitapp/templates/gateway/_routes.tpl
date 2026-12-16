{{/*
Resolved backend port for a gateway route.
Priority: the route's own port → oauth2.proxyPort (when oauth2 enabled) → applicationPort.port.
Takes a dict with "root" and "port" (the route's own port, may be empty).
*/}}
{{- define "kitapp.gateway.resolvedPort" -}}
{{- $root := .root -}}
{{- if not (empty .port) -}}
{{- .port | int -}}
{{- else if $root.Values.oauth2.enabled -}}
{{- $root.Values.oauth2.proxyPort | int -}}
{{- else -}}
{{- $root.Values.applicationPort.port | int -}}
{{- end -}}
{{- end -}}

{{/*
Defaults for fields a routes entry leaves out. Kept equal to the route defaults in values.yaml.
*/}}
{{- define "kitapp.gateway.routeDefaults" -}}
type: HTTPRoute
gateway:
  name: ingressgateway
  namespace: istio-ingress
  sectionName: ""
clusterIssuer: letsencrypt-prod-istio
exposeMetrics: false
rules: []
{{- end -}}

{{/*
Normalizes one route (route or a routes entry) into a flat dict. Both share the same schema.
Fields a routes entry leaves out fall back to kitapp.gateway.routeDefaults.
Takes a dict with "root", "key" ("" for route) and "route".
*/}}
{{- define "kitapp.gateway.normalizeRoute" -}}
{{- $root := .root -}}
{{- $base := include "kitapp.gateway.routeDefaults" $root | fromYaml -}}
{{- $r := .route -}}
{{- $gw := default dict $r.gateway -}}
{{- $baseGw := default dict $base.gateway -}}
{{- $name := include "kitapp.name" $root -}}
{{- if .key -}}
{{- $name = printf "%s-%s" $name .key | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- $out := dict
      "name" $name
      "source" (ternary (printf "routes.%s" .key) "route" (ne .key ""))
      "type" (ternary $r.type $base.type (hasKey $r "type"))
      "hostnames" ($r.hostnames | default list)
      "port" (include "kitapp.gateway.resolvedPort" (dict "root" $root "port" $r.port) | int)
      "gatewayName" (ternary $gw.name $baseGw.name (hasKey $gw "name"))
      "gatewayNamespace" (ternary $gw.namespace $baseGw.namespace (hasKey $gw "namespace"))
      "sectionName" (ternary $gw.sectionName $baseGw.sectionName (hasKey $gw "sectionName"))
      "clusterIssuer" (ternary $r.clusterIssuer $base.clusterIssuer (hasKey $r "clusterIssuer"))
      "exposeMetrics" (ternary $r.exposeMetrics $base.exposeMetrics (hasKey $r "exposeMetrics"))
      "rules" ((ternary $r.rules $base.rules (hasKey $r "rules")) | default list)
      "authorizationPolicies" ($r.authorizationPolicies | default dict)
      "requestAuthentications" ($r.requestAuthentications | default dict)
-}}
{{- toYaml $out -}}
{{- end -}}

{{/*
All routes to render: route (when enabled) followed by the enabled routes entries, sorted by key.
Returns YAML with an "items" list; use with fromYaml.
*/}}
{{- define "kitapp.gateway.routes" -}}
{{- $root := . -}}
{{- $items := list -}}
{{- if .Values.route.enabled -}}
{{- $items = append $items (include "kitapp.gateway.normalizeRoute" (dict "root" $root "key" "" "route" .Values.route) | fromYaml) -}}
{{- end -}}
{{- range $key, $r := .Values.routes -}}
{{- if and $r (ne (toString $r.enabled) "false") -}}
{{- $items = append $items (include "kitapp.gateway.normalizeRoute" (dict "root" $root "key" $key "route" $r) | fromYaml) -}}
{{- end -}}
{{- end -}}
{{- dict "items" $items | toYaml -}}
{{- end -}}

{{/*
Hostnames of all HTTPRoutes, in route order. Used for oauth2-proxy settings.
Returns YAML with a "hostnames" list; use with fromYaml.
*/}}
{{- define "kitapp.gateway.httpHostnames" -}}
{{- $hostnames := list -}}
{{- range (include "kitapp.gateway.routes" . | fromYaml).items -}}
{{- if eq .type "HTTPRoute" -}}
{{- $hostnames = concat $hostnames .hostnames -}}
{{- end -}}
{{- end -}}
{{- dict "hostnames" $hostnames | toYaml -}}
{{- end -}}
