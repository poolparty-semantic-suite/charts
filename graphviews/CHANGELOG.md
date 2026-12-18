# GraphViews Helm Chart Changelog

## Version 0.3.0

> [!CAUTION]
> This version requires configuration changes and `poolparty-keycloak` **2.7.0**.

- Updates the GraphViews application version to `1.1.0`.
- GraphViews now uses its own dedicated `graphviews` Keycloak client. The static PoolParty credentials (`PP_USERNAME`,
  `PP_PASSWORD`) were removed and are no longer read. Configure Keycloak instead (`KEYCLOAK_PUBLIC_URL`,
  `KEYCLOAK_INTERNAL_URL`, `KEYCLOAK_REALM`, `GRAPHVIEWS_OAUTH2_CLIENT_SECRET`). Check the
  [Migration Guide](./UPGRADE.md) or the [examples](./examples) for more details.
- Documented the optional `GRAPHVIEWS_BASIC_AUTH_ENABLED` and `GRAPHVIEWS_SECURITY_FILTER_DISABLED` configurations.
- Added [examples](./examples) with the minimal set of configurations.
- The chart fails with an error when the removed `PP_USERNAME` or `PP_PASSWORD` is set in `configuration.properties` or
  `extraEnv`.

## Version 0.2.2

- Updates the GraphViews application version to `1.0.2`.

## Version 0.2.1

> [!WARNING]
> The purpose of this patch release is to provide mitigation for the Java4Shell (CVE-2026-114938)!  
> We recommend updating as soon as possible, if your underlying infrastructure is impacted.

- Added `-XX:-UseBASE64Intrinsics` as default Java argument for the container.

## Version 0.2.0

- Updates the GraphViews application version to `1.0.1`. The new version mainly contains security patches.
- Updates the required Kubernetes version from `1.32` to `1.34+`.

## Version 0.1.1

- Updates the default value of the `PP_URL` configuration property for consistency with the rest of the charts.

## Version 0.1.0

- Added initial version of the GraphViews Helm Chart.
