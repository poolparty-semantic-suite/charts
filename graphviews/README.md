# Helm Chart for GraphViews

[![CI - Pull Request](https://github.com/poolparty-semantic-suite/charts/actions/workflows/pull-request.yml/badge.svg)](https://github.com/poolparty-semantic-suite/charts/actions/workflows/pull-request.yml)
![Version: 0.3.0](https://img.shields.io/badge/Version-0.3.0-informational?style=flat-square)
![AppVersion: 1.1.0](https://img.shields.io/badge/AppVersion-1.1.0-informational?style=flat-square)

Welcome to the official [Helm](https://helm.sh/) chart repository for [GraphViews](https://help.poolparty.biz/pp2024r1/en/user-guide-for-knowledge-engineers/add-on/poolparty-graphviews.html)!
This Helm chart makes it easy to deploy and manage GraphViews on your [Kubernetes](https://kubernetes.io/) cluster.

# About GraphViews

PoolParty GraphViews makes it easy to gain an overview of knowledge graphs. It allows users to explore, visualize, and
interact with linked data to uncover connections, identify trends, exceptions, and patterns, and gain new insights. Graph
visualizations support informed decision-making and can be downloaded or shared to integrate seamlessly into analysts’ workflows.

# Versioning

The Helm chart follows [Semantic Versioning v2](https://semver.org/). While the chart is in the initial `0.x`
development phase, breaking changes can be rolled out in MINOR versions (for example `0.2.x` -> `0.3.0`). From version
`1.0.0` onwards, breaking changes will be rolled out only in MAJOR versions of the chart.

Please, always check out the migration guides in [UPGRADE.md](UPGRADE.md), before switching to another major version (or
minor version while in `0.x`) of the Helm chart.

The chart has its own version, and it's not the same as the version of GraphViews.
The table bellow highlights the version mapping between the Helm chart and GraphViews.

| Helm chart version | GraphViews version | Notes |
|--------------------|--------------------|-------|
| 0.1.x              | 1.0.0              |       |
| 0.2.x              | 1.0.x              |       |
| 0.3.x              | 1.1.x              | ⚠️ Keycloak 2.7.0 and configuration changes |

# Prerequisites

* Kubernetes v1.34+
* Helm v3.18+
* kubectl

# Installation

1. Update/Install GraphViews

```shell
  helm upgrade --install --create-namespace --namespace graphviews graphviews ./
```

See [Configuration](#configuration) and [values.yaml](values.yaml) on how to customize your GraphViews deployment.

### Uninstall

To remove the deployed GraphViews, use:

```shell
helm uninstall graphviews
```

## Configuration

The configurations are provided as environment variables to the application, when it is started.
You must have the Poolparty and Keycloak connection configuration in order to start up GraphViews.

```yaml
configuration:
  properties:
    PP_URL: http://poolparty.example.com
    KEYCLOAK_PUBLIC_URL: https://keycloak.example.com/auth
    KEYCLOAK_INTERNAL_URL: http://keycloak-service.keycloak:8080/auth
    KEYCLOAK_REALM: poolparty
```

Starting with GraphViews `1.1` (chart `0.3.0`), GraphViews authenticates with its own dedicated `graphviews` Keycloak
client, provisioned by `poolparty-keycloak` `2.7.0`. The client is used for the browser login, token authentication and
the server-to-server communication with PoolParty. The static PoolParty credentials (`PP_USERNAME` and `PP_PASSWORD`)
are no longer used.

The client secret must match the `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak and should be provided
via a secret:

```yaml
apiVersion: v1
kind: Secret
metadata:
  name: graphviews-keycloak-client
stringData:
  GRAPHVIEWS_OAUTH2_CLIENT_SECRET: "<graphviews-client-secret>"
```

The secret can be referenced like so:

```yaml
configuration:
  existingSecret: graphviews-keycloak-client
```

By default, GraphViews runs in open mode: it does not require a login, and anonymous visitors can list and query the
projects assigned to the Public group. To require a login and the `user` role of the `graphviews` client, set
`GRAPHVIEWS_SECURITY_FILTER_DISABLED: "false"`. See [Access modes](UPGRADE.md#access-modes) for details.

GraphViews marks its session cookie as `Secure` by default, so the login works only over HTTPS. For plain-HTTP test
environments, set `GRAPHVIEWS_SESSION_COOKIE_SECURE: "false"`.
### Provisioning Additional Properties and Settings

Most of GraphViews's properties can be passed through `configuration.properties`.

The `configuration.existingSecret` is the recommended way to provide sensitive values to GraphViews.

### Networking

By default, GraphViews's Helm chart comes with a default Ingress.
The Ingress can be disabled by switching `ingress.enabled` to false.

### Deployment

Some important properties to update according to your deployment are:

* `configuration.externalUrl` - Configures the address at which the Ingress controller and GraphViews are accessible.

### Resources

Default resource limits that are sufficient to deploy the chart and use it with small
sets of data. However, for production deployments it is obligatory to revise these resource limits and tune them for
your environment. You should consider common requirements like amount of data, users, expected traffic.

See the Kubernetes documentation
[Resource Management for Pods and Containers](https://kubernetes.io/docs/concepts/configuration/manage-compute-resources-container/)
about defining resource limits.

## Examples

Checkout the [examples/](examples) folder in this repository.

## Values

<!--
IMPORTANT: This is generated by helm-docs, do not attempt modifying it by hand as it will be automatically generated.
-->

| Key | Type | Default | Description |
|-----|------|---------|-------------|
| affinity | object | `{}` |  |
| annotations | object | `{}` |  |
| args | list | `[]` |  |
| automountServiceAccountToken | bool | `false` |  |
| command | list | `[]` |  |
| configuration.defaultJavaArguments | string | `"-XX:MaxRAMPercentage=85 -XX:-UseBASE64Intrinsics"` |  |
| configuration.existingSecret | string | `""` |  |
| configuration.externalUrl | string | `"http://graphviews.127.0.0.1.nip.io/GraphViews"` |  |
| configuration.javaArguments | string | `""` |  |
| configuration.properties.PP_URL | string | `"http://poolparty.127.0.0.1.nip.io"` |  |
| configuration.propertiesOverrides.existingConfigmap | string | `""` |  |
| dnsConfig | object | `{}` |  |
| dnsPolicy | string | `""` |  |
| extraContainerPorts | object | `{}` |  |
| extraContainers | list | `[]` |  |
| extraEnv | list | `[]` |  |
| extraEnvFrom | list | `[]` |  |
| extraInitContainers | list | `[]` |  |
| extraObjects | list | `[]` |  |
| extraVolumeClaimTemplates | list | `[]` |  |
| extraVolumeMounts | list | `[]` |  |
| extraVolumes | list | `[]` |  |
| fullnameOverride | string | `""` |  |
| global.clusterDomain | string | `"cluster.local"` |  |
| global.imagePullSecrets | list | `[]` |  |
| global.imageRegistry | string | `""` |  |
| image.digest | string | `""` |  |
| image.pullPolicy | string | `"IfNotPresent"` |  |
| image.pullSecrets | list | `[]` |  |
| image.registry | string | `"docker.io"` |  |
| image.repository | string | `"ontotext/graphviews"` |  |
| image.tag | string | `""` |  |
| ingress.annotations | object | `{}` |  |
| ingress.className | string | `""` |  |
| ingress.enabled | bool | `true` |  |
| ingress.extraHosts | list | `[]` |  |
| ingress.extraTLS | list | `[]` |  |
| ingress.host | string | `""` |  |
| ingress.labels | object | `{}` |  |
| ingress.path | string | `""` |  |
| ingress.pathType | string | `"Prefix"` |  |
| ingress.tls.enabled | bool | `false` |  |
| ingress.tls.secretName | string | `""` |  |
| initContainerSecurityContext.allowPrivilegeEscalation | bool | `false` |  |
| initContainerSecurityContext.capabilities.drop[0] | string | `"ALL"` |  |
| initContainerSecurityContext.readOnlyRootFilesystem | bool | `true` |  |
| initContainerSecurityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| labels | object | `{}` |  |
| livenessProbe.httpGet.path | string | `"/GraphViews"` |  |
| livenessProbe.httpGet.port | string | `"http"` |  |
| livenessProbe.initialDelaySeconds | int | `60` |  |
| livenessProbe.periodSeconds | int | `10` |  |
| livenessProbe.timeoutSeconds | int | `5` |  |
| nameOverride | string | `""` |  |
| namespaceOverride | string | `""` |  |
| nodeSelector | object | `{}` |  |
| podAnnotations | object | `{}` |  |
| podAntiAffinity.enabled | bool | `true` |  |
| podAntiAffinity.preset | string | `"soft"` |  |
| podAntiAffinity.topology | string | `"kubernetes.io/hostname"` |  |
| podDisruptionBudget.enabled | bool | `true` |  |
| podDisruptionBudget.maxUnavailable | int | `1` |  |
| podDisruptionBudget.minAvailable | string | `""` |  |
| podLabels | object | `{}` |  |
| podSecurityContext.fsGroup | int | `1001` |  |
| podSecurityContext.fsGroupChangePolicy | string | `"OnRootMismatch"` |  |
| podSecurityContext.runAsGroup | int | `1001` |  |
| podSecurityContext.runAsNonRoot | bool | `true` |  |
| podSecurityContext.runAsUser | int | `1001` |  |
| podSecurityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| priorityClassName | string | `""` |  |
| progressDeadlineSeconds | int | `600` |  |
| readinessProbe.httpGet.path | string | `"/GraphViews"` |  |
| readinessProbe.httpGet.port | string | `"http"` |  |
| readinessProbe.periodSeconds | int | `10` |  |
| readinessProbe.timeoutSeconds | int | `5` |  |
| replicas | int | `1` |  |
| resources.limits.memory | string | `"256Mi"` |  |
| resources.requests.memory | string | `"128Mi"` |  |
| revisionHistoryLimit | int | `10` |  |
| schedulerName | string | `""` |  |
| securityContext.allowPrivilegeEscalation | bool | `false` |  |
| securityContext.capabilities.drop[0] | string | `"ALL"` |  |
| securityContext.readOnlyRootFilesystem | bool | `true` |  |
| securityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| service.annotations | object | `{}` |  |
| service.enabled | bool | `true` |  |
| service.externalIPs | list | `[]` |  |
| service.externalTrafficPolicy | string | `""` |  |
| service.extraPorts | list | `[]` |  |
| service.healthCheckNodePort | string | `""` |  |
| service.labels | object | `{}` |  |
| service.loadBalancerClass | string | `""` |  |
| service.loadBalancerSourceRanges | list | `[]` |  |
| service.nodePort | string | `""` |  |
| service.ports.http | int | `8080` |  |
| service.type | string | `"ClusterIP"` |  |
| serviceAccount.annotations | object | `{}` |  |
| serviceAccount.create | bool | `false` |  |
| serviceAccount.name | string | `""` |  |
| startupProbe.failureThreshold | int | `300` |  |
| startupProbe.httpGet.path | string | `"/GraphViews"` |  |
| startupProbe.httpGet.port | string | `"http"` |  |
| startupProbe.periodSeconds | int | `3` |  |
| startupProbe.timeoutSeconds | int | `1` |  |
| strategy.type | string | `"RollingUpdate"` |  |
| tempVolume.emptyDir.sizeLimit | string | `"128Mi"` |  |
| terminationGracePeriodSeconds | int | `120` |  |
| tolerations | list | `[]` |  |
| topologySpreadConstraints | list | `[]` |  |

## Troubleshooting

**Connection issues**

If connections time out or the pods cannot resolve each other, it is likely that the Kubernetes DNS is broken. This is a
common issue with Minikube between system restarts or when inappropriate Minikube driver is used. Please refer to
[Debugging DNS Resolution](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/).

**Redirect to a wrong port after login**

If GraphViews redirects to `<host>:<port>` with an unexpected port after a successful login, the reverse proxy or
Ingress controller in front of it is likely forwarding its internal listening port via the `X-Forwarded-Port` header.
Make sure that the header contains the public port at which GraphViews is accessible, or that it is not forwarded at
all. The Docker Compose deployment, for example, omits this header in its nginx configuration for GraphViews.

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| Graphwise | <dnd@graphwise.ai> |  |

## Contributing

If you have any suggestions, bug reports, or feature requests, please open an issue or submit a pull request.

## License

This code is released under the Apache 2.0 License. See [LICENSE](LICENSE) for more details.
