# Dependencies

This directory contains the minimal YAML manifests to deploy Keycloak and Elasticsearch in a way to be suitable for use
by PoolParty.

Both examples use Graphwise provided images that have all dependencies pre-installed.

## Elasticsearch

PoolParty needs an Elasticsearch instance at version `9.x` with the
[MAT](https://www.elastic.co/docs/reference/elasticsearch/plugins/mapper-annotated-text) plugin installed. The
[ontotext/poolparty-elasticsearch](https://hub.docker.com/r/ontotext/poolparty-elasticsearch) can be used.

## Keycloak

PoolParty requires a Keycloak at version `25.0.x` The
[ontotext/poolparty-keycloak](https://hub.docker.com/r/ontotext/poolparty-keycloak) image must be used, because it also
installs extension needed by PoolParty, as well as a custom login theme and a realm JSON file used to provision the
PoolParty realm.

### Import Realm

If the image is started with the `--import-realm` flag, and the master realm hasn't been provisioned yet, Keycloak will
import the PoolParty realm.

The JSON file has environment variable placeholders that are used to provide different values, various secrets and names.
Check the example YAML file for the available variables.

### Migration

If you are migrating from lower version to `ontotext/poolparty-keycloak:2.6.0` or `ontotext/poolparty-keycloak:2.7.0`,
please refer to [poolparty/UPGRADE.md](../../UPGRADE.md) for more details and available configurations.

Starting with `2.7.0`, the image provisions dedicated clients for the addons (`adf`, `semantic-workbench` and
`graphviews`), together with their audience scopes and default user groups. The secrets for these clients are provided
via `ADF_KEYCLOAK_LOGIN_CLIENTSECRET`, `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET` and
`GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET` and must match the secrets configured in the respective addon charts.

The example reads these three secrets from the `keycloak-addon-clients` Secret. Create it before you apply the
example. Generate a random value for each client and keep the values in files that only you can read:

```shell
(
  umask 077
  for client in adf semantic-workbench graphviews; do
    openssl rand -hex 16 | tr -d '\n' > "./${client}-client-secret"
  done
)

kubectl create secret generic keycloak-addon-clients \
  --from-file=ADF_KEYCLOAK_LOGIN_CLIENTSECRET=./adf-client-secret \
  --from-file=SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET=./semantic-workbench-client-secret \
  --from-file=GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET=./graphviews-client-secret
```

> [!IMPORTANT]
> The files must not end with a line break, which is why the example removes it with `tr -d '\n'`. `kubectl` stores a
> line break as part of the secret, and Keycloak then fails to import the realm and does not start.

Use the same files when you create the client Secrets of ADF, Semantic Workbench and GraphViews.
