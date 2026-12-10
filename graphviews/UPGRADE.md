# Migration Guide

## Upgrading GraphViews 1.0.x -> 1.1 (Helm chart 0.2.x -> 0.3.0)

> [!IMPORTANT]
> GraphViews **1.1** requires `poolparty-keycloak` **2.7.0** or newer. Update Keycloak first, see the
> [Graph Modeling migration guide](../poolparty/UPGRADE.md).

The new version of GraphViews **1.1** no longer uses static PoolParty credentials. Instead, it authenticates with its
own dedicated `graphviews` Keycloak client, which is provisioned automatically by the Keycloak **2.7.0** migration. The
client is used for the browser login, token authentication and the server-to-server communication with PoolParty.

**New**

`KEYCLOAK_PUBLIC_URL` - should provide the public address of the Keycloak and it is used when GraphViews is accessed
                        through the browser.

`KEYCLOAK_INTERNAL_URL` - should provide the internal address of the Keycloak in the Kubernetes cluster and it is used
                          for internal (M2M) calls and token validations.

`KEYCLOAK_REALM` - the Keycloak realm used by PoolParty. Default realm: `poolparty`.

`GRAPHVIEWS_OAUTH2_CLIENT_SECRET` - the secret of the dedicated `graphviews` Keycloak client. It must match the value of
                                    `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak. It is recommended
                                    to provide it through `configuration.existingSecret`.

`GRAPHVIEWS_BASIC_AUTH_ENABLED` - (optional) enables inbound HTTP Basic Authentication for legacy machine-to-machine
                                  integrations. Default: `false`.

`GRAPHVIEWS_SECURITY_FILTER_DISABLED` - (optional) controls the inbound security of GraphViews. Default: `true`.

**Deprecated**

`KEYCLOAK_URL` - alias of the internal Keycloak address, kept for backwards compatibility. When both
                 `KEYCLOAK_PUBLIC_URL` and `KEYCLOAK_INTERNAL_URL` are provided, this one can be omitted.

**Removed**

`PP_USERNAME` / `PP_PASSWORD` - replaced by the `graphviews` Keycloak client. Remove them from your properties and from
                                the secret referenced by `configuration.existingSecret`.

**User Authorization**

Access to GraphViews requires the `user` role of the `graphviews` client. The Keycloak 2.7.0 migration provisions the
`/GraphViews_Users` group with this role and assigns the `superadmin` user to it. Additional users or a custom group
can be assigned during the migration via `GRAPHVIEWS_MIGRATION_USERS` and `GRAPHVIEWS_MIGRATION_USER_GROUP_PATH`
configured in Keycloak, or afterward through the Keycloak administration console.

Example:

```yaml
configuration:
  properties:
    PP_URL: http://poolparty.example.com
    KEYCLOAK_PUBLIC_URL: http://keycloak.example.com/auth
    KEYCLOAK_INTERNAL_URL: http://keycloak-service.keycloak:8080/auth
    KEYCLOAK_REALM: poolparty
  # Secret containing the GRAPHVIEWS_OAUTH2_CLIENT_SECRET key
  existingSecret: graphviews-keycloak-client
```
