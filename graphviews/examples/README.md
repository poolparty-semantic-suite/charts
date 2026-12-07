# Minimal configuration

The current example provides details about the minimal set of configurations that should be provided to the application,
for proper communication with PoolParty and Keycloak.

## Prerequisites

* PoolParty with all dependencies
* Keycloak (`poolparty-keycloak`) version `2.7.0` or newer, providing the dedicated `graphviews` client

## Installation

```shell
helm upgrade --install --values values.yaml graphviews poolparty-semantic-suite/graphviews
```
