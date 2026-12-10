# Migration Guide

## Upgrading ADF 1.9.x -> 1.10 (Helm chart 1.x -> 2.0.0)

> [!IMPORTANT]
> ADF **1.10** requires `poolparty-keycloak` **2.7.0** or newer. Update Keycloak first, see the
> [Graph Modeling migration guide](../poolparty/UPGRADE.md).

The new version of ADF **1.10** no longer uses the shared `ppt` Keycloak client. Instead, it authenticates with its own
dedicated `adf` client, which is provisioned automatically by the Keycloak **2.7.0** migration.

**New**

`ADF_OAUTH2_CLIENT_SECRET` - the secret of the dedicated `adf` Keycloak client. It must match the value of
                             `ADF_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak. It is recommended to provide it
                             through `configuration.propertiesOverrides.existingSecret`.

`ADF_SECURITY_BASIC_AUTH_ENABLED` - (optional) enables inbound HTTP Basic Authentication for legacy machine-to-machine
                                    integrations. Default: `false`.

**Removed**

`SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` - replaced by `ADF_OAUTH2_CLIENT_SECRET`.

**User Authorization**

Access to ADF requires the `user` role of the `adf` client. The Keycloak 2.7.0 migration provisions the `/ADF_Users` group
with this role and assigns the `superadmin` user to it. Additional users or a custom group can be assigned during the
migration via `ADF_MIGRATION_USERS` and `ADF_MIGRATION_USER_GROUP_PATH` configured in Keycloak, or afterward through the
Keycloak administration console.

Example:

```yaml
configuration:
  properties:
    POOLPARTY_URL: http://poolparty.example.com
    KEYCLOAK_PUBLIC_URL: http://keycloak.example.com/auth
    KEYCLOAK_INTERNAL_URL: http://keycloak-service.keycloak:8080/auth
  propertiesOverrides:
    # Secret containing the ADF_OAUTH2_CLIENT_SECRET key
    existingSecret: adf-keycloak-client
```

## Upgrading ADF 1.8.x -> 1.9 (Helm chart 0.1.x -> 1.0.0)

The new version of ADF **1.9** introduces new properties for communication between the application and Keycloak -
`KEYCLOAK_PUBLIC_URL` and `KEYCLOAK_INTERNAL_URL`. They are effectively replacing the deprecated `KEYCLOAK_URL`, which
is kept for backwards compatibility.

The new properties are used to separate the browser login flow and internal (backchannel) requests, making the
communication more efficient.

**New**

`KEYCLOAK_PUBLIC_URL` - should provide the public address of the Keycloak and it is used when the ADF is accessed
                        through the browser.

`KEYCLOAK_INTERNAL_URL` - should provide the internal address of the Keycloak in the Kubernetes cluster and it is used
                          for internal (M2M) calls and token validations.

**Deprecated**

`KEYCLOAK_URL` - used to provide the public address for Keycloak. When both of the new configurations are provided, this
                 one can be omitted. 
