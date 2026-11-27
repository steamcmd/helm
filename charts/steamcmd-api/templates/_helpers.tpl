{{/*
Expand the name of the chart.
*/}}
{{- define "steamcmd-api.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "steamcmd-api.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "steamcmd-api.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels.
*/}}
{{- define "steamcmd-api.labels" -}}
helm.sh/chart: {{ include "steamcmd-api.chart" . }}
{{ include "steamcmd-api.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- with .Values.commonLabels }}
{{ toYaml . }}
{{- end }}
{{- with .Values.extraLabels }}
{{ toYaml . }}
{{- end }}
{{- end }}

{{/*
Selector labels.
*/}}
{{- define "steamcmd-api.selectorLabels" -}}
app.kubernetes.io/name: {{ include "steamcmd-api.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Component labels.
*/}}
{{- define "steamcmd-api.componentLabels" -}}
{{ include "steamcmd-api.labels" .root }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

{{/*
Component selector labels.
*/}}
{{- define "steamcmd-api.componentSelectorLabels" -}}
{{ include "steamcmd-api.selectorLabels" .root }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

{{/*
Service account name.
*/}}
{{- define "steamcmd-api.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "steamcmd-api.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Resolve the image for a component. Component-level values override the shared image.
*/}}
{{- define "steamcmd-api.image" -}}
{{- $root := .root -}}
{{- $component := .component -}}
{{- $override := (index $root.Values $component).image | default dict -}}
{{- $image := merge (deepCopy $override) $root.Values.image -}}
{{- $tag := default $root.Chart.AppVersion $image.tag -}}
{{- printf "%s:%s" $image.repository $tag -}}
{{- end }}

{{/*
Redis service name.
*/}}
{{- define "steamcmd-api.redis.fullname" -}}
{{- printf "%s-redis" (include "steamcmd-api.fullname" .) }}
{{- end }}

{{/*
Redis secret name.
*/}}
{{- define "steamcmd-api.redis.secretName" -}}
{{- if .Values.redis.auth.existingSecret -}}
{{- .Values.redis.auth.existingSecret -}}
{{- else -}}
{{- include "steamcmd-api.redis.fullname" . -}}
{{- end -}}
{{- end }}

{{/*
Redis password. Uses an explicit value, an existing Secret, or a generated value preserved across upgrades.
*/}}
{{- define "steamcmd-api.redis.password" -}}
{{- if .Values.redis.auth.password -}}
{{- .Values.redis.auth.password -}}
{{- else -}}
{{- $secretName := include "steamcmd-api.redis.fullname" . -}}
{{- $secret := lookup "v1" "Secret" .Release.Namespace $secretName -}}
{{- if and $secret (hasKey $secret.data .Values.redis.auth.existingSecretPasswordKey) -}}
{{- index $secret.data .Values.redis.auth.existingSecretPasswordKey | b64dec -}}
{{- else -}}
{{- randAlphaNum 32 -}}
{{- end -}}
{{- end -}}
{{- end }}
