{{/*
Expand the name of the chart.
*/}}
{{- define "coordinatordb.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
Truncated at 63 chars because some Kubernetes name fields are limited to this (DNS naming spec).
*/}}
{{- define "coordinatordb.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Headless Service name used for StatefulSet pod DNS and cluster peer discovery.
*/}}
{{- define "coordinatordb.headlessServiceName" -}}
{{- printf "%s-headless" (include "coordinatordb.fullname" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "coordinatordb.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels.
*/}}
{{- define "coordinatordb.labels" -}}
helm.sh/chart: {{ include "coordinatordb.chart" . }}
{{ include "coordinatordb.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- with .Values.commonLabels }}
{{ toYaml . }}
{{- end }}
{{- end -}}

{{/*
Selector labels.
*/}}
{{- define "coordinatordb.selectorLabels" -}}
app.kubernetes.io/name: {{ include "coordinatordb.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{/*
ServiceAccount name.
*/}}
{{- define "coordinatordb.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
{{- default (include "coordinatordb.fullname" .) .Values.serviceAccount.name -}}
{{- else -}}
{{- default "default" .Values.serviceAccount.name -}}
{{- end -}}
{{- end -}}

{{/*
Container image reference.
*/}}
{{- define "coordinatordb.image" -}}
{{- $tag := default .Chart.AppVersion .Values.image.tag -}}
{{- printf "%s:%s" .Values.image.repository $tag -}}
{{- end -}}

{{/*
Managed Secret name for auth users.xml and/or cluster shared secret.
*/}}
{{- define "coordinatordb.secretName" -}}
{{- printf "%s-secret" (include "coordinatordb.fullname" .) | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Whether the chart needs to create a managed Secret.
*/}}
{{- define "coordinatordb.createSecret" -}}
{{- $needAuth := and .Values.auth.enabled (empty .Values.auth.existingSecret) -}}
{{- $needCluster := and .Values.cluster.enabled (empty .Values.cluster.existingSecret) -}}
{{- if or $needAuth $needCluster -}}
true
{{- end -}}
{{- end -}}

{{/*
Secret name holding users.xml.
*/}}
{{- define "coordinatordb.authSecretName" -}}
{{- if .Values.auth.existingSecret -}}
{{- .Values.auth.existingSecret -}}
{{- else -}}
{{- include "coordinatordb.secretName" . -}}
{{- end -}}
{{- end -}}

{{/*
Secret name holding the cluster inter-node shared secret.
*/}}
{{- define "coordinatordb.clusterSecretName" -}}
{{- if .Values.cluster.existingSecret -}}
{{- .Values.cluster.existingSecret -}}
{{- else -}}
{{- include "coordinatordb.secretName" . -}}
{{- end -}}
{{- end -}}

{{/*
Loopback host formatted for URLs (brackets IPv6 ::1).
*/}}
{{- define "coordinatordb.httpLoopbackAddr" -}}
{{- if eq .Values.config.http.host "::1" -}}
[::1]
{{- else -}}
{{- .Values.config.http.host -}}
{{- end -}}
{{- end -}}

{{/*
Validate interdependent values early so misconfigurations fail cleanly at template time.
*/}}
{{- define "coordinatordb.validateValues" -}}
{{- if and .Values.ingress.enabled (not .Values.httpProxy.enabled) -}}
{{- fail "ingress.enabled requires httpProxy.enabled=true because CoordinatorDB binds HTTP to loopback (127.0.0.1) only." -}}
{{- end -}}
{{- if and .Values.httpProxy.enabled (not .Values.config.http.enabled) -}}
{{- fail "httpProxy.enabled requires config.http.enabled=true." -}}
{{- end -}}
{{- if and .Values.tls.enabled (empty .Values.tls.existingSecret) -}}
{{- fail "tls.enabled requires tls.existingSecret to reference a Kubernetes TLS Secret." -}}
{{- end -}}
{{- if and .Values.auth.enabled (empty .Values.auth.existingSecret) (empty .Values.auth.usersXml) -}}
{{- fail "auth.enabled requires either auth.existingSecret or auth.usersXml." -}}
{{- end -}}
{{- if and .Values.cluster.enabled (lt (int .Values.replicaCount) 2) -}}
{{- fail "cluster.enabled requires replicaCount >= 2 (3 or 5 recommended for Raft quorum)." -}}
{{- end -}}
{{- if and .Values.cluster.enabled (not (empty .Values.config.rawXml)) -}}
{{- fail "cluster.enabled cannot be combined with config.rawXml; configure <cluster> inside rawXml directly or use structured config.* values." -}}
{{- end -}}
{{- if and .Values.podDisruptionBudget.enabled (not (empty .Values.podDisruptionBudget.minAvailable)) (not (empty .Values.podDisruptionBudget.maxUnavailable)) -}}
{{- fail "Set either podDisruptionBudget.minAvailable or podDisruptionBudget.maxUnavailable, not both." -}}
{{- end -}}
{{- end -}}
