# Semantic Workbench Helm Chart Changelog

## Version 2.0.0

> [!CAUTION]
> This version requires configuration changes and `poolparty-keycloak` **2.7.0**.

- Bumped the version of the Semantic Workbench application to `2.6.1`.
- Semantic Workbench now uses its own dedicated `semantic-workbench` Keycloak client.
  `SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` was removed and is no longer read. Set
  `WORKBENCH_OAUTH2_CLIENT_SECRET` instead. Check the [Migration Guide](./UPGRADE.md) or the [examples](./examples) for
  more details.
- Documented the optional `WORKBENCH_SECURITY_BASIC_AUTH_ENABLED` configuration.
- The chart fails with an error when the removed `SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` is set in
  `configuration.properties` or `extraEnv`.

## Version 1.1.2

- Bumped the version of the Semantic Workbench application to `2.5.1`.

## Version 1.1.1

> [!WARNING]
> The purpose of this patch release is to provide mitigation for the Java4Shell (CVE-2026-114938)!  
> We recommend updating as soon as possible, if your underlying infrastructure is impacted.

- Added `-XX:-UseBASE64Intrinsics` as default Java argument for the container.

## Version 1.1.0

- Added `replicas` configuration to control the number of Graph Modeling (PoolParty) pods in the StatefulSet.

## Version 1.0.1

- Avoid rendering an empty `initContainers` section in the StatefulSet manifest

## Version 1.0.0

> [!CAUTION]
> This version requires configuration changes.

- Bumped the version of the Semantic Workbench application to `2.5.0`.
- Introduced new properties for communication with Keycloak. Check the [Migration Guide](./UPGRADE.md) for more details.
- Removed the default properties from `configuration.properties` section. The configuration values were moved as an
  example. See [examples](examples/) for more details.
- Added value for the license secret for convenience. It conforms with the installation guide and the secret created
  there.

## Version 0.1.3

- Bumped the version of the Semantic Workbench application to `2.4.2`.

## Version 0.1.2

- Bumped the version of the Semantic Workbench application to `2.4.1`.

## Version 0.1.1

- Bumped the required `kubeVersion` for the chart.
- Updated the `README` template and generated content for the actual `README.md` file.
- Unified the names in the chart. There were some inconsistencies, when referring to the application/service.

## Version 0.1.0

- Added initial version of the Semantic Workbench Helm Chart.
