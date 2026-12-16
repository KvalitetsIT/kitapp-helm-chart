{{/*
metadata for a route-owned resource (HTTPRoute, TLSRoute or ListenerSet).
Takes a dict with "root", "route" (one item from kitapp.gateway.routes) and optional "annotations".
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
