{{/*
AuthorizationPolicy resources keyed by name, collected from all rendered routes (route and routes).
They target the app Service, so a name may only be used once; kitapp.validate.gateway enforces that.
Returns YAML; use with fromYaml.
*/}}
{{- define "kitapp.gateway.authorizationPolicies" -}}
{{- $out := dict -}}
{{- range (include "kitapp.gateway.routes" . | fromYaml).items -}}
{{- $out = merge $out .authorizationPolicies -}}
{{- end -}}
{{- toYaml $out -}}
{{- end -}}

{{/*
RequestAuthentication resources keyed by name, collected from all rendered HTTPRoutes (they need decrypted traffic).
Returns YAML; use with fromYaml.
*/}}
{{- define "kitapp.gateway.requestAuthentications" -}}
{{- $out := dict -}}
{{- range (include "kitapp.gateway.routes" . | fromYaml).items -}}
{{- if eq .type "HTTPRoute" -}}
{{- $out = merge $out .requestAuthentications -}}
{{- end -}}
{{- end -}}
{{- toYaml $out -}}
{{- end -}}

{{/*
metadata and targetRefs for a policy targeting the chart's own Service. Takes a dict with "root" and "name".
*/}}
{{- define "kitapp.gateway.policyMetadata" -}}
metadata:
  name: {{ printf "%s-%s" (include "kitapp.name" .root) .name | quote }}
  namespace: {{ .root.Release.Namespace | quote }}
  labels:
    {{- include "kitapp.labels" .root | nindent 4 }}
{{- end -}}

{{- define "kitapp.gateway.serviceTargetRefs" -}}
targetRefs:
  - name: {{ include "kitapp.name" . | quote }}
    kind: Service
    group: ""
{{- end -}}
