{{- define "quartz.fullname" -}}
{{- printf "%s-%s" .Release.Name .Chart.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "quartz.labels" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "quartz.selector" -}}
app.kubernetes.io/name: {{ .Chart.Name }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "quartz.secretName" -}}
{{- if .Values.vault.existingSecret -}}{{ .Values.vault.existingSecret }}{{- else -}}{{ include "quartz.fullname" . }}-vault{{- end -}}
{{- end -}}

{{- define "quartz.hasAuth" -}}
{{- if or .Values.vault.existingSecret .Values.vault.token .Values.vault.sshPrivateKey -}}true{{- end -}}
{{- end -}}

{{- define "quartz.srcSecretName" -}}
{{- if .Values.quartz.existingSecret -}}{{ .Values.quartz.existingSecret }}{{- else -}}{{ include "quartz.fullname" . }}-quartz-src{{- end -}}
{{- end -}}

{{- define "quartz.hasSrcAuth" -}}
{{- if or .Values.quartz.existingSecret .Values.quartz.token .Values.quartz.sshPrivateKey -}}true{{- end -}}
{{- end -}}

{{- define "quartz.buildEnv" -}}
env:
  - {name: QUARTZ_REPO, value: {{ .Values.quartz.repo | quote }}}
  - {name: QUARTZ_BRANCH, value: {{ .Values.quartz.branch | quote }}}
  - {name: VAULT_REPO, value: {{ required "vault.repo is required" .Values.vault.repo | quote }}}
  - {name: VAULT_BRANCH, value: {{ .Values.vault.branch | quote }}}
  - {name: VAULT_SUBPATH, value: {{ .Values.vault.subPath | quote }}}
  - {name: QUARTZ_USERNAME, value: {{ .Values.quartz.tokenUsername | quote }}}
  - {name: GIT_USERNAME, value: {{ .Values.vault.tokenUsername | quote }}}
  - {name: SYNC_INTERVAL, value: {{ .Values.sync.intervalSeconds | quote }}}
{{- end -}}

{{- define "quartz.buildMounts" -}}
volumeMounts:
  - {name: public, mountPath: /public}
  - {name: work, mountPath: /work}
  - {name: scripts, mountPath: /scripts}
  {{- if include "quartz.hasAuth" . }}
  - {name: secrets, mountPath: /secrets, readOnly: true}
  {{- end }}
  {{- if include "quartz.hasSrcAuth" . }}
  - {name: secrets-quartz, mountPath: /secrets-quartz, readOnly: true}
  {{- end }}
{{- end -}}
