# Helm Chart for Semantic Workbench

[![CI - Pull Request](https://github.com/poolparty-semantic-suite/charts/actions/workflows/pull-request.yml/badge.svg)](https://github.com/poolparty-semantic-suite/charts/actions/workflows/pull-request.yml)
![Version: 2.0.0](https://img.shields.io/badge/Version-2.0.0-informational?style=flat-square)
![AppVersion: 2.6.1](https://img.shields.io/badge/AppVersion-2.6.1-informational?style=flat-square)

Welcome to the official [Helm](https://helm.sh/) chart repository for [Semantic Workbench](https://www.poolparty.biz/)!
This Helm chart makes it easy to deploy and manage Semantic Workbench on your [Kubernetes](https://kubernetes.io/)
cluster.

# About Semantic Workbench

The Workbench supports subject matter experts in finding the optimal combination of parameters for inference tagging and semantic recommender features.
The Workbench is a useful tool allowing subject matter experts to define specific settings for the required
calls(which can be extraction, expansion and recommendation); these calls are stored together in a configuration in a DB and can be loaded to be edited or tested at any point using the Workbench.

[Learn more](https://help.poolparty.biz/en/poolparty-quick-start-guides/workbench-quick-start-guide.html)

# Versioning

The Helm chart follows [Semantic Versioning v2](https://semver.org/) so any breaking changes will be rolled out only in
MAJOR versions of the chart.

Please, always check out the migration guides in [UPGRADE.md](UPGRADE.md), before switching to another major version of
the Helm chart.

The chart has its own version, and it's not the same as the version of Semantic Workbench application.
The table bellow highlights the version mapping between the Helm chart and Semantic Workbench.

| Helm chart version | Semantic Workbench version  | Notes                                       |
|--------------------|-----------------------------|---------------------------------------------|
| 0.1.x              | 2.4.x                       |                                             |
| 1.0.x              | 2.5.x                       | ⚠️ Configuration changes                    |
| 2.0.x              | 2.6.x                       | ⚠️ Keycloak 2.7.0 and configuration changes |

# Prerequisites

* Kubernetes v1.34+
* Helm v3.18+
* kubectl

# Installation

## Dependencies

Semantic Workbench requires running PoolParty, to which it will connect and basically extend. For more details about
PoolParty installation, please check the `/poolparty` directory and the [README.md](../poolparty/README.md) file there.

## Semantic Workbench

With all dependencies in place, the Workbench can be installed.

> [!NOTE]
> Semantic Workbench requires a license. You need to obtain a license file before installing.

1. Create a secret for the PoolParty license

    ```shell
    kubectl create secret generic poolparty-license --from-file poolparty.key=/path/to/poolparty.key
    ```

2. Add the Semantic Workbench Helm repository

    ```shell
    helm repo add poolparty-semantic-suite https://poolparty-semantic-suite.github.io/charts
    helm repo update
    ```

3. Install Semantic Workbench

    ```shell
    helm install semantic-workbench poolparty-semantic-suite/workbench
    ```

See [Configuration](#configuration) and [values.yaml](values.yaml) on how to customize your Semantic Workbench
deployment.

### Uninstall

To remove the deployed Semantic Workbench, use:

```shell
helm uninstall semantic-workbench
```

> [!NOTE]
> It is important to note that this will not remove any data, so the next time it is installed, the data will be
> loaded by its components.

## Configuration

Most configuration properties have default values, but as shown in the example above, the URLs to the PoolParty
dependencies must be provided, along with the name of the secret containing the PoolParty license.
If you don't want to specify these on the command line, you can create a file name `values_overrides.yaml` with the
following content:

```yaml
license:
  existingSecret: ppw-license
configuration:
  properties:
    POOLPARTY_URL: http://poolparty.example.com
    POOLPARTY_LICENSE_PATH: /usr/share/semantic-workbench/licenses/
    KEYCLOAK_PUBLIC_URL: https://keycloak.example.com/auth
    KEYCLOAK_INTERNAL_URL: http://keycloak.keycloak:8080/auth
    SPRING_DATASOURCE_URL: jdbc:sqlite:/app/data/sqlite_semantic_workbench.db
  propertiesOverrides:
    existingSecret: semantic-workbench-keycloak-client
```

> [!NOTE]
> Starting with Semantic Workbench `2.6` (chart `2.0.0`), the application authenticates with its own dedicated
> `semantic-workbench` Keycloak client, provisioned by `poolparty-keycloak` `2.7.0`. Provide the client secret as
> `WORKBENCH_OAUTH2_CLIENT_SECRET` in a Secret, not in `configuration.properties`, which the chart renders into a
> ConfigMap. The value must match the `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak. Write it
> to a file that only you can read, then create the Secret from the file:
>
> ```shell
> (umask 077; tr -d '\n' < ./semantic-workbench-client-secret > ./semantic-workbench-client-secret.tmp \
>   && mv ./semantic-workbench-client-secret.tmp ./semantic-workbench-client-secret)
> kubectl create secret generic semantic-workbench-keycloak-client \
>   --from-file=WORKBENCH_OAUTH2_CLIENT_SECRET=./semantic-workbench-client-secret
> ```
>
> The `tr` command removes the line break that most editors add at the end of a file. `kubectl` would store it as
> part of the secret, and Keycloak would reject it.
>
> Users need the `user` role of the `semantic-workbench` client in order to access the application. See the
> [Migration Guide](UPGRADE.md).

Then install with:

```shell
helm install semantic-workbench poolparty-semantic-suite/semantic-workbench -f values_overrides.yaml
```

### Provisioning Additional Properties and Settings

Most of Semantic Workbench's properties can be passed through `configuration.properties` or
`configuration.javaArguments`.
The `configuration` section holds subsections for some of the specific and external components, required by the
application.

### Using a custom Logback configuration

Semantic Workbench allows you to override its default logging configuration by supplying your own `logback.xml` file.

To do this:

1. Create a ConfigMap containing your `logback.xml`
2. Reference that ConfigMap in your Helm values
3. Provide the JVM logging configuration argument

Example values:

```yaml
configuration:
  logback:
    existingConfigMap: workbench-logback
  javaArguments: "-Dlogging.config=/var/lib/semantic-workbench/config/logback.xml"
```

### Networking

By default, Semantic Workbench's Helm chart comes with a default Ingress.
The Ingress can be disabled by switching `ingress.enabled` to false.

### Deployment

Some important properties to update according to your deployment are:

* `configuration.externalUrl` - Configures the address at which the Ingress controller and Semantic Workbench are
  accessible.

### Resources

Default resource limits that are sufficient to deploy the chart and use it with small sets of data. However, for
production deployments it is obligatory to revise these resource limits and tune them for your environment. You should
consider common requirements like amount of data, users, expected traffic.

See the Kubernetes documentation
[Resource Management for Pods and Containers](https://kubernetes.io/docs/concepts/configuration/manage-compute-resources-container/)
about defining resource limits.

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
| configuration.externalUrl | string | `"http://semantic-workbench.127.0.0.1.nip.io/SemanticWorkbench"` |  |
| configuration.javaArguments | string | `""` |  |
| configuration.logback.configmapKey | string | `"logback.xml"` |  |
| configuration.logback.existingConfigmap | string | `""` |  |
| configuration.properties | object | `{}` |  |
| configuration.propertiesOverrides.existingConfigmap | string | `""` |  |
| configuration.propertiesOverrides.existingSecret | string | `""` |  |
| containerPorts.http | int | `8080` |  |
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
| image.repository | string | `"ontotext/semantic-workbench"` |  |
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
| license.existingSecret | string | `"poolparty-license"` |  |
| license.licenseFilename | string | `"poolparty.key"` |  |
| license.mountPath | string | `"/usr/share/semantic-workbench/licenses"` |  |
| license.optional | bool | `false` |  |
| license.readOnly | bool | `true` |  |
| livenessProbe.httpGet.path | string | `"/SemanticWorkbench/actuator/health/liveness"` |  |
| livenessProbe.httpGet.port | string | `"http"` |  |
| livenessProbe.initialDelaySeconds | int | `60` |  |
| livenessProbe.periodSeconds | int | `10` |  |
| livenessProbe.timeoutSeconds | int | `5` |  |
| nameOverride | string | `""` |  |
| namespaceOverride | string | `""` |  |
| nodeSelector | object | `{}` |  |
| persistence.db.path | string | `"/var/lib/semantic-workbench"` |  |
| persistence.emptyDir.sizeLimit | string | `"1Gi"` |  |
| persistence.enabled | bool | `true` |  |
| persistence.volumeClaimRetentionPolicy | object | `{}` |  |
| persistence.volumeClaimTemplate.annotations | object | `{}` |  |
| persistence.volumeClaimTemplate.labels | object | `{}` |  |
| persistence.volumeClaimTemplate.name | string | `"storage"` |  |
| persistence.volumeClaimTemplate.spec.accessModes[0] | string | `"ReadWriteOnce"` |  |
| persistence.volumeClaimTemplate.spec.resources.requests.storage | string | `"5Gi"` |  |
| podAnnotations | object | `{}` |  |
| podAntiAffinity.enabled | bool | `true` |  |
| podAntiAffinity.preset | string | `"soft"` |  |
| podAntiAffinity.topology | string | `"kubernetes.io/hostname"` |  |
| podLabels | object | `{}` |  |
| podManagementPolicy | string | `"Parallel"` |  |
| podSecurityContext.fsGroup | int | `1001` |  |
| podSecurityContext.fsGroupChangePolicy | string | `"OnRootMismatch"` |  |
| podSecurityContext.runAsGroup | int | `1001` |  |
| podSecurityContext.runAsNonRoot | bool | `true` |  |
| podSecurityContext.runAsUser | int | `1001` |  |
| podSecurityContext.seccompProfile.type | string | `"RuntimeDefault"` |  |
| priorityClassName | string | `""` |  |
| readinessProbe.httpGet.path | string | `"/SemanticWorkbench/actuator/health/readiness"` |  |
| readinessProbe.httpGet.port | string | `"http"` |  |
| readinessProbe.periodSeconds | int | `10` |  |
| readinessProbe.timeoutSeconds | int | `5` |  |
| replicas | int | `1` |  |
| resources.limits.memory | string | `"5Gi"` |  |
| resources.requests.cpu | string | `"500m"` |  |
| resources.requests.memory | string | `"4Gi"` |  |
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
| startupProbe.httpGet.path | string | `"/SemanticWorkbench/actuator/health/startup"` |  |
| startupProbe.httpGet.port | string | `"http"` |  |
| startupProbe.periodSeconds | int | `3` |  |
| startupProbe.timeoutSeconds | int | `1` |  |
| tempVolume.emptyDir.sizeLimit | string | `"128Mi"` |  |
| tempVolume.enabled | bool | `true` |  |
| terminationGracePeriodSeconds | int | `120` |  |
| tolerations | list | `[]` |  |
| topologySpreadConstraints | list | `[]` |  |
| updateStrategy.type | string | `"RollingUpdate"` |  |

## Troubleshooting

**Connection issues**

If connections time out or the pods cannot resolve each other, it is likely that the Kubernetes DNS is broken. This is a
common issue with Minikube between system restarts or when inappropriate Minikube driver is used. Please refer to
[Debugging DNS Resolution](https://kubernetes.io/docs/tasks/administer-cluster/dns-debugging-resolution/).

**Redirect to a wrong Keycloak address during login**

If the browser is redirected to an internal or otherwise incorrect Keycloak address during login, set the authorization
and issuer URIs explicitly to the public Keycloak address:

```yaml
configuration:
  properties:
    spring.security.oauth2.client.provider.keycloak.authorization-uri:
      https://keycloak.example.com/auth/realms/poolparty/protocol/openid-connect/auth
    spring.security.oauth2.resourceserver.jwt.issuer-uri: https://keycloak.example.com/auth/realms/poolparty
```

If you use `configuration.propertiesOverrides.existingConfigmap`, the chart does not render `configuration.properties`.
Add the two properties to the referenced ConfigMap instead and restart the pod.

**Redirect to a wrong port after login**

If Semantic Workbench redirects to an address with a wrong or missing port after a successful login, check the
`X-Forwarded-Port` header that the reverse proxy or Ingress controller in front of it sends. The header must contain the
public port at which Semantic Workbench is accessible, or it must not be sent at all.

**Filesystem provisioning errors (in Multi-Node Minikube Cluster)**

When expanding your Minikube cluster from one to two or more nodes to deploy different Semantic Workbench instances
across multiple nodes to ensure high availability, you may encounter errors when setting up persistent storage. These
issues are due to implementation problems with the storage provisioner included with Minikube. To resolve this, you need
to adjust your environment accordingly. Follow the steps outlined in the official Minikube documentation under the
["CSI Driver and Volume Snapshots"](https://minikube.sigs.k8s.io/docs/tutorials/volume_snapshots_and_csi/) section,
specifically in the "Multi-Node Clusters" chapter.

## Maintainers

| Name | Email | Url |
| ---- | ------ | --- |
| Graphwise | <dnd@graphwise.ai> |  |

## Contributing

If you have any suggestions, bug reports, or feature requests, please open an issue or submit a pull request.

## License

This code is released under the Apache 2.0 License. See [LICENSE](LICENSE) for more details.
