{{/*
Combined image pull secrets.
*/}}
{{- define "graphviews.combinedImagePullSecrets" -}}
  {{- $secrets := concat .Values.global.imagePullSecrets .Values.image.pullSecrets }}
  {{- tpl (toYaml $secrets) . -}}
{{- end -}}

{{/*
Renders the container image for GraphViews.
*/}}
{{- define "graphviews.image" -}}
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
Renders the external GraphViews URL.
*/}}
{{- define "graphviews.external-url" -}}
{{- tpl .Values.configuration.externalUrl . -}}
{{- end -}}

{{/*
Fails the rendering when values that were removed in chart 0.3.0 are still set.
The application no longer reads them, so the upgrade would succeed while authentication is broken.
Only values passed to Helm can be checked; keys inside an existing Secret or ConfigMap are not visible here.
*/}}
{{- define "graphviews.validateRemovedValues" -}}
  {{- $removed := list "PP_USERNAME" "PP_PASSWORD" "pp.username" "pp.password" -}}
  {{- $properties := .Values.configuration.properties | default dict -}}
  {{- range $key := $removed -}}
    {{- if hasKey $properties $key -}}
      {{- fail (printf "configuration.properties.%s was removed in chart 0.3.0. GraphViews 1.1 uses the dedicated \"graphviews\" Keycloak client. Set GRAPHVIEWS_OAUTH2_CLIENT_SECRET instead. See UPGRADE.md." $key) -}}
    {{- end -}}
  {{- end -}}
  {{- /* extraEnv is rendered with tpl in the workload, so validate the rendered names. */ -}}
  {{- $extraEnv := list -}}
  {{- with .Values.extraEnv -}}
    {{- $extraEnv = tpl (toYaml .) $ | fromYamlArray -}}
  {{- end -}}
  {{- range $env := $extraEnv -}}
    {{- if and (kindIs "map" $env) (has (toString $env.name) $removed) -}}
      {{- fail (printf "extraEnv %s was removed in chart 0.3.0. GraphViews 1.1 uses the dedicated \"graphviews\" Keycloak client. Set GRAPHVIEWS_OAUTH2_CLIENT_SECRET instead. See UPGRADE.md." $env.name) -}}
    {{- end -}}
  {{- end -}}
{{- end -}}
