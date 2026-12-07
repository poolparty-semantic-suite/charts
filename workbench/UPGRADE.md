# Migration Guide

## Upgrading Semantic Workbench 2.5.x -> 2.6 (Helm chart 1.x -> 2.0.0)

> [!IMPORTANT]
> Semantic Workbench **2.6** requires `poolparty-keycloak` **2.7.0** or newer. Update Keycloak first, see the
> [Graph Modeling migration guide](../poolparty/UPGRADE.md).

The new version of Semantic Workbench **2.6** no longer uses the shared `ppt` Keycloak client. Instead, it authenticates
with its own dedicated `semantic-workbench` client, which is provisioned automatically by the Keycloak **2.7.0**
migration.

**New**

`WORKBENCH_OAUTH2_CLIENT_SECRET` - the secret of the dedicated `semantic-workbench` Keycloak client. It must match the
                                   value of `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak. It
                                   is recommended to provide it through
                                   `configuration.propertiesOverrides.existingSecret`.

`WORKBENCH_SECURITY_BASIC_AUTH_ENABLED` - (optional) enables inbound HTTP Basic Authentication for legacy
                                          machine-to-machine integrations. Default: `false`.

**Removed**

`SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` - replaced by `WORKBENCH_OAUTH2_CLIENT_SECRET`.

**Troubleshooting: redirect issues after login**

If the browser is redirected to an incorrect Keycloak address during or after login, set the authorization and issuer
URIs explicitly to the public Keycloak address:

```yaml
configuration:
  properties:
    spring.security.oauth2.client.provider.keycloak.authorization-uri: http://keycloak.example.com/auth/realms/poolparty/protocol/openid-connect/auth
    spring.security.oauth2.resourceserver.jwt.issuer-uri: http://keycloak.example.com/auth/realms/poolparty
```

The Docker Compose deployment keeps these overrides for Semantic Workbench `2.6`.

**User Authorization**

Access to Semantic Workbench requires the `user` role of the `semantic-workbench` client. The Keycloak 2.7.0 migration
provisions the `/SemanticWorkbench_Users` group with this role and assigns the `superadmin` user to it. Additional users
or a custom group can be assigned during the migration via `SEMANTIC_WORKBENCH_MIGRATION_USERS` and
`SEMANTIC_WORKBENCH_MIGRATION_USER_GROUP_PATH` configured in Keycloak, or afterward through the Keycloak administration
console.

## Upgrading Semantic Workbench 2.4.x -> 2.5 (Helm chart 0.1.x -> 1.0.0)

The new version of Semantic Workbench **2.5** introduces new properties for communication between the application and
Keycloak - `KEYCLOAK_PUBLIC_URL` and `KEYCLOAK_INTERNAL_URL`. They are effectively replacing the deprecated
`KEYCLOAK_URL`, which is kept for backwards compatibility.

The new properties are used to separate the browser login flow and internal requests, thus making the communication more
efficient.

**New**

`KEYCLOAK_PUBLIC_URL` - should provide the public address of the Keycloak and it is used when the Semantic Workbench is
                        accessed through the browser.

`KEYCLOAK_INTERNAL_URL` - should provide the internal address of the Keycloak in the Kubernetes cluster and it is used
                          for internal (M2M) calls and token validations.

**Deprecated**

`KEYCLOAK_URL` - used to provide the public address for Keycloak. When both of the new configurations are provided, this
                 one can be omitted.
