# Graph Modeling (PoolParty) Helm Chart Changelog

## Version 2.0.0

> [!CAUTION]
> This version requires Keycloak **2.7.0**. Check the [Migration Guide](./UPGRADE.md) for more details.

- Updates Graph Modeling (PoolParty) to **10.4.0**. The dependencies are also updated, Keycloak to **2.7.0** and
  Elasticsearch to **9.6.0**.
- Added the dedicated addon client secrets (`ADF_KEYCLOAK_LOGIN_CLIENTSECRET`,
  `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET`, `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET`) to the Keycloak example.
- Documented the optional Keycloak 2.7.0 migration configurations (`*_MIGRATION_USER_GROUP_PATH`,
  `*_MIGRATION_USERS`).
- Graph Modeling 10.4 changes that affect operators and API clients:
  - The Taxonomy Advisor REST endpoints (`/taxonomyadvisor/*`, `/thesaurus/getConceptBasicData`) are removed.
  - `POST`/`GET /PoolParty/api/indexbuilder/{project}/refresh` is deprecated. Use
    `POST /extractor/api/indexbuilder/{project}/refresh` instead.
  - The GraphViews and Semantic Workbench service accounts can list projects across all project groups, still subject
    to `PROJECT_READ` and the requested filters (`poolparty.api.projects.listing.serviceAccountGroupBypass.enabled`,
    default `true`). Set it to `false` to keep the caller-group restrictions.
  - New optional settings: `poolparty.session.audit.logging.enabled` (default `false`) and
    `poolparty.tagger.asyncResultFileThreshold` (default 10 MiB).

## Version 1.1.3

- Updates Graph Modeling (PoolParty) to **10.3.4**. The dependencies are also updated, Keycloak to **2.6.3** and
  Elasticsearch to **9.5.7**.

## Version 1.1.2

> [!WARNING]
> The purpose of this patch release is to provide mitigation for the Java4Shell (CVE-2026-114938)!  
> We recommend updating as soon as possible, if your underlying infrastructure is impacted.

- Added `-XX:-UseBASE64Intrinsics` as default Java argument for the container.
- Updated the example for the Keycloak on how to pass the `-XX:-UseBASE64Intrinsics` as Java argument.
- Updated the example for the Elasticsearch on how to pass the `-XX:-UseBASE64Intrinsics` as Java argument.

## Version 1.1.1

> [!CAUTION]
> It is highly recommended to update the Keycloak to **2.6.2**, before transitioning to the new Graph Modeling. There
> are fixes for the user migration processes introduced in previous versions.

- Updates Graph Modeling (PoolParty) to **10.3.3**. The dependencies are also updated, Keycloak to **2.6.2** and
  Elasticsearch to **9.4.8**.

  The new versions are providing security patches, improvements and other changes.

## Version 1.1.0

- Added `replicas` configuration to control the number of Graph Modeling (PoolParty) pods in the StatefulSet.

## Version 1.0.1

- Avoid rendering an empty `initContainers` section in the StatefulSet manifest

## Version 1.0.0

### Migration

> [!CAUTION]
> Graph Modeling (PoolParty) 10.3 now works with a new Keycloak image, which contains automated migration.
> For more information on available configurations and migration process, consult the [UPGRADE.md](UPGRADE.md) guide and
> the official documentation at `<<todo: add reference>>`

### Changes

- Updates Graph Modeling (PoolParty) to **10.3.2**. The version contains few improvements, bug fixes and new features.
  Refer to the official Release notes for more details -
  [Graph Modeling Release Notes](https://help.graphwise.ai/en/graph-modeling/graph-modeling-release-notes.html).
    - There are new properties for configuration of the Keycloak clients for the separate services of Graph Modeling.
- Updates the [examples](examples) to use `ontotext/poolparty-elasticsearch:9.4.5`. The new version of Elasticsearch
  contains security patches.
- Updates the Keycloak dependency example to use the latest image `ontotext/poolparty-keycloak:2.6.1`. The new version
  contains:
    - Update of the base image to the latest version of Keycloak `25.x.x`, which provides additional security patches.
    - Automatic migration related to the different applications communication and authentication.
    - New configuration properties related to the migration.
    - Replacement of configuration properties related to the Keycloak service clients.

  For more information about the migration, refer to [UPGRADE.md](UPGRADE.md).
- Removed the default set of settings from the `configuration.properties` section in the `values.yaml`. In most cases
  the default properties are causing issues when merging maps that override some of them.

  We've introduced new example in the [default-properties](./examples/default-properties/) directory, providing details
  about the default set of configurations.

## Version 0.3.3

- Updates Graph Modeling (PoolParty) to **10.2.2**. The version contains couple of important security patches and
  improvements.

## Version 0.3.2

- Updates Graph Modeling (PoolParty) to **10.2.1**. It provides couple of minor bug fixes, UI improvements and security
  patches.

## Version 0.3.1

- Adds value for the license secret for convenience.
- Adds `resources` settings for the `elasticsearch` and `keycloak` manifests in the examples.
- Updates the documentation.

## Version 0.3.0

### Breaking

> [!CAUTION]
> Graph Modeling (PoolParty) 10.2 uses Elasticsearch version 9.x, so you have to migrate any existing
> Elasticsearch deployments to this major version. See the [UPGRADE.md](UPGRADE.md) guide for more information.

### Updates

- Updated Graph Modeling (PoolParty) to
  version [10.2.0](https://help.graphwise.ai/en/graph-modeling/graph-modeling-overview/release-notes/graph-modeling-10-2-release-notes.html)
- Updated the [examples/](examples) to use `ontotext/poolparty-elasticsearch:9.3.3` and
  `ontotext/poolparty-keycloak:2.3.0`

## Version 0.2.3

- Updates the version of the PoolParty to `10.1.2`.

## Version 0.2.2

- Fixes the `resources` section in the chart. We've switched the values for `request` and `limit`.

## Version 0.2.1

- Updates the version of the PoolParty to `10.1.1`.

## Version 0.2.0

- Updates the version of the PoolParty to `10.1.0`.
- Updates the `tempVolume` configuration to support creation of standard volume instead of an `emptyDir`. The default
  behavior is kept, but now the users can switch to standard persistent volume with just a flag.

## Version 0.1.2

- Bumped the required `kubeVersion` for the chart.
- Updated some parts of the documentation.

## Version 0.1.1

- Update PoolParty to version 10.0.2

## Version 0.1.0

- Added initial version of the PoolParty Helm Chart.
