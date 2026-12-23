# Mirror App Helm Chart Changelog

## Version 1.2.1

- Updates the version of the Mirror App image to `2.7.1`.

  Fixes a compatibility issue with Graph Modeling (PoolParty) `10.4.0`, caused by the missing `openProject` field in
  the session configuration endpoint (`/PoolParty/!/javascript/config`). The issue resulted in an HTTP 500 response
  (`KeyError: 'openProject'`) and an "Access Denied" message in the UI. The new version also patches security
  vulnerabilities in the container and application dependencies.

## Version 1.2.0

- Updates the version of the Mirror App image to `2.7.0`.

  It introduces couple of new functionalities, improvements and patches for security issues and bugs.

  > [!NOTE]
  > There is a new format of the `Server-map.json`. Please check the
  > [examples/external-server-configuration](examples/external-server-configuration/) directory for more details.
- Updated the required version of the Kubernetes to `1.34+`. Now the chart corresponds with the requirements of all
  charts in the current repository.

## Version 1.1.0

- Updates the version of the Mirror App image to `2.5.0`. It contains couple of functionality improvements. Additionally
  the base image used for the container was completely replaced due to security vulnerabilities.

## Version 1.0.1

- Bumped the version of the Mirror App image to `2.4.2`. It contains couple of minor bug fixes.

## Version 1.0.0

### Breaking Changes

- Changes the type of the object used for the Sever Mapping JSON. Now instead of ConfigMap, the chart uses Secret. This
  is done, because the JSON file contains sensitive data.

  Configuration changes:

  `configuration.existingServerMap.configmap` ---> `configuration.existingServerMap.secret`
  `configuration.existingServerMap.configmapKey` ---> `configuration.existingServerMap.secretKey`

## Version 0.1.2

- Bumped the version of the Mirror App image to `2.4.1`.
- Added examples for the `server-map.json` configuration.
- Updated the default value of `configuration.externalUrl` to include the context path of the application.
- Updated couple of things in the `README` file.

## Version 0.1.1

- Fixed an issue with the provisioning of the server configuration.

## Version 0.1.0

- Added initial version of the Mirror App Helm Chart.
