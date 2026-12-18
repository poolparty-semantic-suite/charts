{{/*
Combined image pull secrets.
*/}}
{{- define "adf.combinedImagePullSecrets" -}}
  {{- $secrets := concat .Values.global.imagePullSecrets .Values.image.pullSecrets }}
  {{- tpl (toYaml $secrets) . -}}
{{- end -}}

{{/*
Renders the container image for ADF.
*/}}
{{- define "adf.image" -}}
  {{- $repository := .Values.image.repository -}}
  {{- $tag := .Values.image.tag | default .Chart.AppVersion | toString -}}
  {{- $image := printf "%s:%s" $repository $tag -}}
  {{/* Add registry if present */}}
  {{- $registry := .Values.global.imageRegistry | default .Values.image.registry -}}
  {{- if $registry -}}
    {{- $image = printf "%s/%s" $registry $image -}}
  {{- end -}}
  {{/* Add SHA digest if provided */}}
  {{- if .Values.image.digest -}}
    {{- $image = printf "%s@%s" $image .Values.image.digest -}}
  {{- end -}}
  {{- $image -}}
{{- end -}}

{{/*
Renders the external ADF URL.
*/}}
{{- define "adf.external-url" -}}
{{- tpl .Values.configuration.externalUrl . -}}
{{- end -}}

{{/*
Checks for potential issues and prints warning messages.
*/}}
{{- define "adf.notes.warnings" -}}
  {{- $warnings := list -}}
  {{- if not .Values.persistence.enabled -}}
    {{- $warnings = append $warnings "WARNING: Persistence is disabled! You will lose your data when ADF pods are restarted or terminated!" -}}
  {{- end -}}
  {{- if gt (len $warnings) 0 }}
    {{- print "\n" }}
    {{- range $warning, $index := $warnings }}
{{ print $index }}
    {{- end }}
  {{- end }}
{{- end -}}

{{/*
Fails the rendering when values that were removed in chart 2.0.0 are still set.
The application no longer reads them, so the upgrade would succeed while authentication is broken.
Only values passed to Helm can be checked; keys inside an existing Secret or ConfigMap are not visible here.
*/}}
{{- define "adf.validateRemovedValues" -}}
  {{- $removed := list "SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET" "spring.security.oauth2.client.registration.ppt.client-secret" -}}
  {{- $properties := .Values.configuration.properties | default dict -}}
  {{- range $key := $removed -}}
    {{- if hasKey $properties $key -}}
      {{- fail (printf "configuration.properties.%s was removed in chart 2.0.0. ADF 1.10 uses the dedicated \"adf\" Keycloak client. Set ADF_OAUTH2_CLIENT_SECRET instead. See UPGRADE.md." $key) -}}
    {{- end -}}
  {{- end -}}
  {{- /* extraEnv is rendered with tpl in the workload, so validate the rendered names. */ -}}
  {{- $extraEnv := list -}}
  {{- with .Values.extraEnv -}}
    {{- $extraEnv = tpl (toYaml .) $ | fromYamlArray -}}
  {{- end -}}
  {{- range $env := $extraEnv -}}
    {{- if and (kindIs "map" $env) (has (toString $env.name) $removed) -}}
      {{- fail (printf "extraEnv %s was removed in chart 2.0.0. ADF 1.10 uses the dedicated \"adf\" Keycloak client. Set ADF_OAUTH2_CLIENT_SECRET instead. See UPGRADE.md." $env.name) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
