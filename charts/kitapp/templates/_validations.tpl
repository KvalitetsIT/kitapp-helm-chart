{{- define "kitapp.validate.requiredImage" -}}
  {{- if not .Values.image.repository -}}
    {{- fail "values.image.repository is required" -}}
  {{- end -}}
  {{- if and (not .Values.image.tag) (not .Values.image.digest) -}}
    {{- fail "one of values.image.tag or values.image.digest is required" -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.requiredApplicationPort" -}}
  {{- if not .Values.applicationPort.name -}}
    {{- fail "values.applicationPort.name is required" -}}
  {{- end -}}
  {{- if empty .Values.applicationPort.port -}}
    {{- fail "values.applicationPort.port is required" -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.portNumbers" -}}
  {{- if and (not (empty .Values.applicationPort.port)) (le (.Values.applicationPort.port | int) 0) -}}
    {{- fail "values.applicationPort.port must be greater than 0 when set" -}}
  {{- end -}}
  {{- if and (not (empty .Values.servicePort.port)) (le (.Values.servicePort.port | int) 0) -}}
    {{- fail "values.servicePort.port must be greater than 0 when set" -}}
  {{- end -}}
  {{- if and .Values.metrics.enabled (not (empty .Values.metrics.port)) (le (.Values.metrics.port | int) 0) -}}
    {{- fail "values.metrics.port must be greater than 0 when set" -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.portNames" -}}
  {{- $appPortNames := dict -}}
  {{- $_ := set $appPortNames .Values.applicationPort.name true -}}
  {{- range .Values.additionalApplicationPorts }}
    {{- if not .name -}}
      {{- fail "each entry in values.additionalApplicationPorts requires a name" -}}
    {{- end -}}
    {{- if le (.port | int) 0 -}}
      {{- fail "each entry in values.additionalApplicationPorts requires port > 0" -}}
    {{- end -}}
    {{- if hasKey $appPortNames .name -}}
      {{- fail (printf "duplicate port name detected: %s" .name) -}}
    {{- end -}}
    {{- $_ := set $appPortNames .name true -}}
  {{- end -}}

  {{- $servicePortNames := dict -}}
  {{- range $n, $_ := $appPortNames }}
    {{- $_ = set $servicePortNames $n true -}}
  {{- end -}}
  {{- if and (not (empty .Values.servicePort.name)) (hasKey $servicePortNames .Values.servicePort.name) -}}
    {{- fail (printf "primary service port name '%s' conflicts with existing port names" .Values.servicePort.name) -}}
  {{- end -}}
  {{- if not (empty .Values.servicePort.name) -}}
    {{- $_ = set $servicePortNames .Values.servicePort.name true -}}
  {{- end -}}
  {{- range .Values.additionalServicePorts }}
    {{- if not .name -}}
      {{- fail "each entry in values.additionalServicePorts requires a name" -}}
    {{- end -}}
    {{- if le (.port | int) 0 -}}
      {{- fail "each entry in values.additionalServicePorts requires port > 0" -}}
    {{- end -}}
    {{- if hasKey $servicePortNames .name -}}
      {{- fail (printf "duplicate service port name detected: %s" .name) -}}
    {{- end -}}
    {{- $_ := set $servicePortNames .name true -}}
  {{- end -}}
  {{- if and .Values.metrics.enabled (hasKey $servicePortNames "metrics") -}}
    {{- fail "metrics port name 'metrics' conflicts with existing service port names" -}}
  {{- end -}}
  {{- if and .Values.oauth2.enabled (hasKey $servicePortNames "oauth2-proxy") -}}
    {{- fail "reserved oauth2 service port name 'oauth2-proxy' conflicts with service port names" -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.gateway" -}}
  {{- range $key, $_ := .Values.routes -}}
    {{- if not (regexMatch "^[a-z0-9]([-a-z0-9]*[a-z0-9])?$" $key) -}}
      {{- fail (printf "values.routes key '%s' must be lowercase letters, digits and '-' (it is used in resource names)" $key) -}}
    {{- end -}}
  {{- end -}}
  {{- $seen := dict -}}
  {{- $policies := dict -}}
  {{- $auths := dict -}}
  {{- range $r := (include "kitapp.gateway.routes" . | fromYaml).items -}}
    {{- /* Policies target the app Service and are named <release>-<name>, so names must be unique across routes. */ -}}
    {{- range $name, $_ := $r.authorizationPolicies -}}
      {{- if hasKey $policies $name -}}
        {{- fail (printf "authorization policy '%s' is set in both values.%s and values.%s - policy names must be unique across route and routes" $name (get $policies $name) $r.source) -}}
      {{- end -}}
      {{- $_ := set $policies $name $r.source -}}
    {{- end -}}
    {{- range $name, $_ := $r.requestAuthentications -}}
      {{- if hasKey $auths $name -}}
        {{- fail (printf "request authentication '%s' is set in both values.%s and values.%s - names must be unique across route and routes" $name (get $auths $name) $r.source) -}}
      {{- end -}}
      {{- $_ := set $auths $name $r.source -}}
    {{- end -}}
    {{- $when := ternary "route.enabled=true" (printf "%s is set" $r.source) (eq $r.source "route") -}}
    {{- if not (has $r.type (list "HTTPRoute" "TLSRoute")) -}}
      {{- fail (printf "values.%s.type must be HTTPRoute or TLSRoute" $r.source) -}}
    {{- end -}}
    {{- if and (eq $r.type "TLSRoute") $.Values.oauth2.enabled -}}
      {{- fail (printf "oauth2 cannot be used with %s.type=TLSRoute (TLS passthrough - gateway cannot inspect HTTP)" $r.source) -}}
    {{- end -}}
    {{- if empty $r.hostnames -}}
      {{- fail (printf "values.%s.hostnames is required when %s" $r.source $when) -}}
    {{- end -}}
    {{- if not $r.gatewayName -}}
      {{- fail (printf "values.%s.gateway.name is required when %s" $r.source $when) -}}
    {{- end -}}
    {{- /* One hostname, one route: the same hostname in two routes conflicts on the Gateway, and in ListenerSet mode both would claim the same certificate Secret. */ -}}
    {{- range $r.hostnames -}}
      {{- if hasKey $seen . -}}
        {{- fail (printf "hostname '%s' is set in both values.%s and values.%s - each hostname may only be used by one route" . (get $seen .) $r.source) -}}
      {{- end -}}
      {{- $_ := set $seen . $r.source -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.autoscaling" -}}
  {{- if .Values.autoscaling.enabled -}}
    {{- $minReplicas := .Values.autoscaling.minReplicas | int -}}
    {{- $maxReplicas := .Values.autoscaling.maxReplicas | int -}}
    {{- if le $minReplicas 0 -}}
      {{- fail "values.autoscaling.minReplicas must be greater than 0 when autoscaling.enabled=true" -}}
    {{- end -}}
    {{- if lt $maxReplicas $minReplicas -}}
      {{- fail "values.autoscaling.maxReplicas must be greater than or equal to values.autoscaling.minReplicas when autoscaling.enabled=true" -}}
    {{- end -}}
    {{- if and (empty .Values.autoscaling.targetCPUUtilizationPercentage) (empty .Values.autoscaling.targetMemoryUtilizationPercentage) -}}
      {{- fail "set at least one of values.autoscaling.targetCPUUtilizationPercentage or values.autoscaling.targetMemoryUtilizationPercentage when autoscaling.enabled=true" -}}
    {{- end -}}
    {{- if and (not (empty .Values.autoscaling.targetCPUUtilizationPercentage)) (le (.Values.autoscaling.targetCPUUtilizationPercentage | int) 0) -}}
      {{- fail "values.autoscaling.targetCPUUtilizationPercentage must be greater than 0 when set" -}}
    {{- end -}}
    {{- if and (not (empty .Values.autoscaling.targetMemoryUtilizationPercentage)) (le (.Values.autoscaling.targetMemoryUtilizationPercentage | int) 0) -}}
      {{- fail "values.autoscaling.targetMemoryUtilizationPercentage must be greater than 0 when set" -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.oauth2" -}}
  {{- if and .Values.oauth2.enabled (not .Values.oauth2.realm) -}}
    {{- fail "values.oauth2.realm is required when oauth2.enabled=true" -}}
  {{- end -}}
  {{- if and .Values.oauth2.enabled (not .Values.oauth2.issuerUrl) -}}
    {{- fail "values.oauth2.issuerUrl is required when oauth2.enabled=true" -}}
  {{- end -}}
  {{- if and .Values.oauth2.enabled (not .Values.oauth2.existingSecret) -}}
    {{- fail "values.oauth2.existingSecret is required when oauth2.enabled=true" -}}
  {{- end -}}
  {{- if and .Values.oauth2.enabled .Values.oauth2.provisionClient (not (.Capabilities.APIVersions.Has "keycloak.hostzero.com/v1beta1")) -}}
    {{- fail "oauth2.provisionClient=true requires the KeycloakClient CRD (keycloak.hostzero.com/v1beta1) - install the Hostzero Keycloak operator or set provisionClient=false" -}}
  {{- end -}}
  {{- /* The operator rejects this at reconcile time (v0.11+), which ArgoCD reports as Synced but never Ready. Fail at render instead. */ -}}
  {{- if and .Values.oauth2.enabled .Values.oauth2.provisionClient .Values.oauth2.clientDefinition.protocolMappers -}}
    {{- fail "oauth2.clientDefinition.protocolMappers is not supported by the Keycloak operator (v0.11+) - declare each mapper as a KeycloakProtocolMapper resource instead" -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.envNames" -}}
  {{- $envNames := dict -}}
  {{- range .Values.env }}
    {{- if not .name -}}
      {{- fail "each entry in values.env requires a name" -}}
    {{- end -}}
    {{- if hasKey $envNames .name -}}
      {{- fail (printf "duplicate env name detected: %s" .name) -}}
    {{- end -}}
    {{- $_ := set $envNames .name true -}}
  {{- end -}}
  {{- range .Values.extraEnvs }}
    {{- if not .name -}}
      {{- fail "each entry in values.extraEnvs requires a name" -}}
    {{- end -}}
    {{- if hasKey $envNames .name -}}
      {{- fail (printf "duplicate env name detected across env/extraEnvs: %s" .name) -}}
    {{- end -}}
    {{- $_ := set $envNames .name true -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.volumes" -}}
  {{- $allVolumes := concat (.Values.volumes | default (list)) (.Values.extraVolumes | default (list)) -}}
  {{- $volumeNames := dict -}}
  {{- range $idx, $volume := $allVolumes }}
    {{- if not $volume.name -}}
      {{- fail (printf "merged volumes[%d].name is required (volumes + extraVolumes)" $idx) -}}
    {{- end -}}
    {{- if hasKey $volumeNames $volume.name -}}
      {{- fail (printf "duplicate volume name detected across volumes/extraVolumes: %s" $volume.name) -}}
    {{- end -}}
    {{- $_ := set $volumeNames $volume.name true -}}
    {{- if not $volume.mountPath -}}
      {{- fail (printf "merged volumes[%d].mountPath is required (volumes + extraVolumes)" $idx) -}}
    {{- end -}}
    {{- if not $volume.volumeSpec -}}
      {{- fail (printf "merged volumes[%d].volumeSpec is required (volumes + extraVolumes)" $idx) -}}
    {{- end -}}
    {{- if $volume.volumeSpec.persistentVolumeClaim -}}
      {{- $pvc := $volume.volumeSpec.persistentVolumeClaim -}}
      {{- if and (not $pvc.existingClaim) (ne (default true $pvc.create) false) (not $pvc.size) -}}
        {{- fail (printf "merged volumes[%d].volumeSpec.persistentVolumeClaim.size is required when creating a PVC (volumes + extraVolumes)" $idx) -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.oauth2RawConfig" -}}
  {{- if and .Values.oauth2.enabled .Values.oauth2.rawConfig -}}
    {{- if hasKey .Values.oauth2.rawConfig "cookie_secret" -}}
      {{- fail "oauth2.rawConfig must not contain 'cookie_secret' - use oauth2.existingSecret or provisionClient to manage credentials" -}}
    {{- end -}}
    {{- if hasKey .Values.oauth2.rawConfig "client_secret" -}}
      {{- fail "oauth2.rawConfig must not contain 'client_secret' - use oauth2.existingSecret or provisionClient to manage credentials" -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- define "kitapp.validate.envFromRefs" -}}
{{- $allEnvFrom := concat (.Values.envFrom | default (list)) (.Values.extraEnvFrom | default (list)) -}}
{{- $seen := dict -}}
{{- range $idx, $entry := $allEnvFrom }}
  {{- /* Allow only one ref type per envFrom entry and require a name. */ -}}
  {{- $hasConfigMapRef := not (empty $entry.configMapRef) -}}
  {{- $hasSecretRef := not (empty $entry.secretRef) -}}
  {{- if and $hasConfigMapRef $hasSecretRef -}}
    {{- fail (printf "merged envFrom[%d] must not contain both configMapRef and secretRef (envFrom + extraEnvFrom)" $idx) -}}
  {{- end -}}
  {{- if and (not $hasConfigMapRef) (not $hasSecretRef) -}}
    {{- fail (printf "merged envFrom[%d] must contain either configMapRef or secretRef (envFrom + extraEnvFrom)" $idx) -}}
  {{- end -}}

  {{- /* Build canonical key for duplicate detection across merged lists. */ -}}
  {{- $kind := "configMapRef" -}}
  {{- $name := "" -}}
  {{- if $hasConfigMapRef -}}
    {{- $name = $entry.configMapRef.name -}}
  {{- else -}}
    {{- $kind = "secretRef" -}}
    {{- $name = $entry.secretRef.name -}}
  {{- end -}}
  {{- if empty $name -}}
    {{- fail (printf "merged envFrom[%d].%s.name is required (envFrom + extraEnvFrom)" $idx $kind) -}}
  {{- end -}}

  {{- $key := printf "%s:%s" $kind $name -}}
  {{- if hasKey $seen $key -}}
    {{- fail (printf "duplicate envFrom reference detected across envFrom/extraEnvFrom: %s" $key) -}}
  {{- end -}}
  {{- $_ := set $seen $key true -}}
{{- end -}}
{{- end -}}
