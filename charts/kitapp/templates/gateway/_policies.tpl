{{/*
AuthorizationPolicy resources keyed by name: the top-level authorizationPolicies merged with the deprecated
route.authorizationPolicies. Returns YAML; use with fromYaml.
*/}}
{{- define "kitapp.gateway.authorizationPolicies" -}}
{{- merge (deepCopy (.Values.authorizationPolicies | default dict)) (.Values.route.authorizationPolicies | default dict) | toYaml -}}
{{- end -}}

{{/*
RequestAuthentication resources keyed by name: the top-level requestAuthentications merged with the deprecated
route.requestAuthentications. Returns YAML; use with fromYaml.
*/}}
{{- define "kitapp.gateway.requestAuthentications" -}}
{{- merge (deepCopy (.Values.requestAuthentications | default dict)) (.Values.route.requestAuthentications | default dict) | toYaml -}}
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
