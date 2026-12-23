# Migration Guide

## Upgrading ADF 1.9.x -> 1.10 (Helm chart 1.x -> 2.0.0)

> [!IMPORTANT]
> ADF **1.10** requires `poolparty-keycloak` **2.7.0** or newer. Update Keycloak first, see the
> [Graph Modeling migration guide](../poolparty/UPGRADE.md).
>
> After the migration, only `superadmin` can use ADF by default. Existing users can sign in, but ADF rejects their API
> requests until they have the `user` role of the `adf` client. Plan the role assignment before you migrate, see
> [User Authorization](#user-authorization).

ADF **1.10** no longer uses the shared `ppt` Keycloak client. It authenticates with its own `adf` client, which the
Keycloak **2.7.0** migration creates in the existing realm. Upgrading requires a new client secret and a change of the
ADF values.

### Before you start

- Keycloak is upgraded to **2.7.0** and the migration has completed. The migration cannot complete unless the three
  addon client secrets, including `ADF_KEYCLOAK_LOGIN_CLIENTSECRET`, are configured in Keycloak.
- You know the value of `ADF_KEYCLOAK_LOGIN_CLIENTSECRET`. ADF must use the same value.
- The users of ADF have the `user` role of the `adf` client, by default through the `/ADF_Users` group.

### Steps

1. Provide the client secret of the `adf` client as `ADF_OAUTH2_CLIENT_SECRET`:
    - If the release references a Secret in `configuration.propertiesOverrides.existingSecret` that only ADF uses, add
      the key to that Secret and keep its other keys.
    - Otherwise, create a Secret for ADF. If the existing Secret is shared with other applications, keep it referenced
      and add the new Secret through `extraEnvFrom`, so that the ADF client secret is not exposed to them.

      Write the value of `ADF_KEYCLOAK_LOGIN_CLIENTSECRET` to a file that only you can read, so that it does not end up
      in the shell history, and create the Secret from the file:

      ```bash
      (umask 077; tr -d '\n' < ./client-secret > ./client-secret.tmp && mv ./client-secret.tmp ./client-secret)
      kubectl create secret generic adf-keycloak-client --namespace adf \
        --from-file=ADF_OAUTH2_CLIENT_SECRET=./client-secret
      ```

      The `tr` command removes the line break that most editors add at the end of a file. `kubectl` would store it as
      part of the secret, and Keycloak would reject it.

2. Update your values file:
    - Remove `SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` wherever you set it for ADF:
      `configuration.properties`, `extraEnv` (including `secretKeyRef` mappings), or a ConfigMap or Secret referenced
      through `configuration.propertiesOverrides` or `extraEnvFrom`. Do not remove keys that other applications still
      use.
    - Reference the Secret from step 1, in `configuration.propertiesOverrides.existingSecret` or `extraEnvFrom`, if it
      is not referenced already.
    - Keep your existing `POOLPARTY_URL`, `KEYCLOAK_PUBLIC_URL` and `KEYCLOAK_INTERNAL_URL` values.
    - You do not need to set the client ID. ADF uses the `adf` client by default.

   ```yaml
   configuration:
     properties:
       POOLPARTY_URL: https://poolparty.example.com
       KEYCLOAK_PUBLIC_URL: https://keycloak.example.com/auth
       KEYCLOAK_INTERNAL_URL: http://keycloak.<keycloak-namespace>:8080/auth
     propertiesOverrides:
       existingSecret: adf-keycloak-client
   ```

3. Upgrade the release with the updated values file. Do not use `--reuse-values`, because it can retain the removed
   property from the previous release. The chart stops with an error if the removed property is still set in
   `configuration.properties` or `extraEnv`, either as `SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` or
   as `spring.security.oauth2.client.registration.ppt.client-secret`. It cannot detect the property inside an existing
   Secret or ConfigMap.

   ```bash
   helm upgrade adf poolparty-semantic-suite/adf --version 2.0.0 --namespace adf --values values.yaml
   ```

4. Verify the upgrade:

   ```bash
   kubectl rollout status statefulset/adf --namespace adf --timeout=10m
   ```

   If the pod does not become ready, check that `ADF_OAUTH2_CLIENT_SECRET` is set and matches
   `ADF_KEYCLOAK_LOGIN_CLIENTSECRET` in Keycloak.

   Then sign in to ADF as an existing user other than `superadmin` and open `https://<adf-host>/ADF/api/searchSpaces`.
   HTTP 403 means that the user does not have the `user` role of the `adf` client.

### Configuration changes

**New**

`ADF_OAUTH2_CLIENT_SECRET` - the secret of the dedicated `adf` Keycloak client. It must match the value of
                             `ADF_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak.

`adf.oauth2.client-id` - (optional) the ID of the Keycloak client that ADF uses. Default: `adf`, which is the client
                         created by the Keycloak 2.7.0 migration. Change it only if you use a different client.

`server.servlet.session.cookie.same-site` - (optional) the `SameSite` attribute of the session cookie. Default: `lax`.

`ADF_SECURITY_BASIC_AUTH_ENABLED` - (optional) enables inbound HTTP Basic Authentication on `/api/**` for legacy
                                    machine-to-machine integrations. Default: `false`. It requires Direct Access Grants
                                    enabled on the `adf` Keycloak client, and the calling user needs the `user` role of
                                    the `adf` client.

**Removed**

`SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` - ADF no longer reads this property. Use
                                                                `ADF_OAUTH2_CLIENT_SECRET` instead.

`spring.security.oauth2.client.registration.ppt.*` - the whole registration of the shared `ppt` client is removed.
                                                    Remove any overrides of these properties.

`poolparty.user-group` - removed. Access is controlled by the `user` role of the `adf` client.

### User Authorization

Access to protected ADF endpoints requires the `user` role of the `adf` client. By default, the Keycloak 2.7.0
migration creates the `/ADF_Users` group with this role and adds the `superadmin` user to it. Two optional Keycloak
settings change this during the migration:

- `ADF_MIGRATION_USER_GROUP_PATH` - the path of an existing group that receives the role instead of `/ADF_Users`.
- `ADF_MIGRATION_USERS` - a comma-separated list of usernames that the migration adds to the group.

After the migration, manage the group members in the Keycloak administration console.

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
