{{/*
Shared building blocks for the Gateway API resources. Each takes a dict with "root" (the chart context)
and "route" (one item from kitapp.gateway.routes) unless noted otherwise.
*/}}

{{/*
metadata for a route-owned resource (route or ListenerSet). Optional "annotations" dict.
*/}}
{{- define "kitapp.gateway.metadata" -}}
metadata:
  name: {{ .route.name }}
  namespace: {{ .root.Release.Namespace }}
  labels:
    {{- include "kitapp.labels" .root | nindent 4 }}
  {{- with .annotations }}
  annotations:
    {{- range $k, $v := . }}
    {{ $k }}: {{ $v | quote }}
    {{- end }}
  {{- end }}
{{- end -}}

{{/*
parentRefs: the Gateway listener when sectionName is set, otherwise the route's own ListenerSet.
*/}}
{{- define "kitapp.gateway.parentRefs" -}}
parentRefs:
  {{- if .route.sectionName }}
  - name: {{ .route.gatewayName | quote }}
    namespace: {{ .route.gatewayNamespace | quote }}
    kind: Gateway
    group: gateway.networking.k8s.io
    sectionName: {{ .route.sectionName | quote }}
  {{- else }}
  - name: {{ .route.name | quote }}
    kind: ListenerSet
    group: gateway.networking.k8s.io
  {{- end }}
{{- end -}}

{{/*
hostnames of the route.
*/}}
{{- define "kitapp.gateway.hostnames" -}}
hostnames:
  {{- range .route.hostnames }}
  - {{ . | quote }}
  {{- end }}
{{- end -}}

{{/*
Rule sending traffic to the chart's own Service on the route's resolved port.
Set "catchAll" to add a PathPrefix / match (HTTPRoute).
*/}}
{{- define "kitapp.gateway.serviceRule" -}}
- backendRefs:
    - group: ""
      kind: Service
      name: {{ include "kitapp.name" .root | quote }}
      port: {{ .route.port }}
      weight: 1
  {{- if .catchAll }}
  matches:
    - path:
        type: PathPrefix
        value: /
  {{- end }}
{{- end -}}

{{/*
HTTPRoute rule that blocks metrics.path. Empty backendRefs returns 404 in Istio's Gateway API implementation:
https://github.com/istio/istio/blob/2ca2c3cbf76713c720d22b57e6995bdd5ad65153/pilot/pkg/config/kube/gateway/conversion.go#L231-L235
Takes the chart context.
*/}}
{{- define "kitapp.gateway.blockMetricsRule" -}}
- matches:
    - path:
        type: PathPrefix
        value: {{ .Values.metrics.path | quote }}
  backendRefs: []
{{- end -}}

{{/*
ListenerSet listener for one hostname. Takes a dict with "root", "route", "index" and "hostname".
HTTPRoute terminates TLS with a Secret named after the hostname; TLSRoute passes TLS through.
*/}}
{{- define "kitapp.gateway.listener" -}}
{{- if eq .route.type "HTTPRoute" -}}
- name: {{ ternary "https" (printf "https-%d" .index) (eq .index 0) | quote }}
  hostname: {{ .hostname | quote }}
  protocol: HTTPS
  port: 443
  allowedRoutes:
    namespaces:
      from: Same
  tls:
    mode: Terminate
    certificateRefs:
      - group: ""
        kind: Secret
        name: {{ .hostname | quote }}
        namespace: {{ .root.Release.Namespace | quote }}
{{- else -}}
- name: {{ ternary "tls" (printf "tls-%d" .index) (eq .index 0) | quote }}
  hostname: {{ .hostname | quote }}
  protocol: TLS
  port: 443
  allowedRoutes:
    namespaces:
      from: Same
  tls:
    mode: Passthrough
{{- end -}}
{{- end -}}
