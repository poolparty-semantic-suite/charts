# Migration Guide

## Upgrading Semantic Workbench 2.5.x -> 2.6 (Helm chart 1.x -> 2.0.0)

> [!IMPORTANT]
> Semantic Workbench **2.6** requires `poolparty-keycloak` **2.7.0** or newer. Update Keycloak first, see the
> [Graph Modeling migration guide](../poolparty/UPGRADE.md).
>
> After the migration, only `superadmin` can use Semantic Workbench by default. Existing users may still sign in, but
> they cannot access protected endpoints until they have the `user` role of the `semantic-workbench` client.
> Plan the role assignment before you migrate, see [User Authorization](#user-authorization).

Semantic Workbench **2.6** no longer uses the shared `ppt` Keycloak client. It authenticates with its own
`semantic-workbench` client, which the Keycloak **2.7.0** migration creates in the existing realm. Upgrading requires a
new client secret, a change of the Semantic Workbench values and a licence with the `TAGGING_PLUS` feature.

### Before you start

- Your PoolParty licence includes the `TAGGING_PLUS` feature. Semantic Workbench **2.6** requires it for startup and
  recommendation execution, instead of `BASIC_FEATURES`.
- Keycloak is upgraded to **2.7.0** and the migration has completed. The migration cannot complete unless the three
  addon client secrets, including `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET`, are configured in Keycloak.
- You know the value of `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET`. Semantic Workbench must use the same value.
- The users of Semantic Workbench have the `user` role of the `semantic-workbench` client, by default through the
  `/SemanticWorkbench_Users` group.

### Steps

1. Provide the client secret of the `semantic-workbench` client as `WORKBENCH_OAUTH2_CLIENT_SECRET`:
    - If the release references a Secret in `configuration.propertiesOverrides.existingSecret` that only Semantic
      Workbench uses, add the key to that Secret and keep its other keys.
    - Otherwise, create a Secret for Semantic Workbench. If the existing Secret is shared with other applications, keep
      it referenced and add the new Secret through `extraEnvFrom`, so that the client secret is not exposed to them.

      Write the value of `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET` to a file that only you can read, so that it
      does not end up in the shell history, and create the Secret from the file:

      ```bash
      (umask 077; tr -d '\n' < ./client-secret > ./client-secret.tmp && mv ./client-secret.tmp ./client-secret)
      kubectl create secret generic semantic-workbench-keycloak-client --namespace semantic-workbench \
        --from-file=WORKBENCH_OAUTH2_CLIENT_SECRET=./client-secret
      ```

      The `tr` command removes the line break that most editors add at the end of a file. `kubectl` would store it as
      part of the secret, and Keycloak would reject it.

2. Update your values file:
    - Remove `SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` wherever you set it for Semantic Workbench:
      `configuration.properties`, `extraEnv` (including `secretKeyRef` mappings), or a ConfigMap or Secret referenced
      through `configuration.propertiesOverrides` or `extraEnvFrom`. Do not remove keys that other applications still
      use.
    - Reference the Secret from step 1, in `configuration.propertiesOverrides.existingSecret` or `extraEnvFrom`, if it
      is not referenced already.
    - Keep your existing `POOLPARTY_URL`, `KEYCLOAK_PUBLIC_URL` and `KEYCLOAK_INTERNAL_URL` values.
    - You do not need to set the client ID. Semantic Workbench uses the `semantic-workbench` client by default.

   ```yaml
   configuration:
     properties:
       POOLPARTY_URL: https://poolparty.example.com
       KEYCLOAK_PUBLIC_URL: https://keycloak.example.com/auth
       KEYCLOAK_INTERNAL_URL: http://keycloak.<keycloak-namespace>:8080/auth
     propertiesOverrides:
       existingSecret: semantic-workbench-keycloak-client
   ```

3. Upgrade the release with the updated values file. Do not use `--reuse-values`, because it can retain the removed
   property from the previous release. The chart stops with an error if the removed property is still set in
   `configuration.properties` or `extraEnv`, either as `SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` or
   as `spring.security.oauth2.client.registration.ppt.client-secret`. It cannot detect the property inside an existing
   Secret or ConfigMap.

   ```bash
   helm upgrade semantic-workbench poolparty-semantic-suite/semantic-workbench --version 2.0.0 \
     --namespace semantic-workbench --values values.yaml
   ```

4. Verify the upgrade:

   ```bash
   kubectl rollout status statefulset/semantic-workbench --namespace semantic-workbench --timeout=10m
   ```

   If the pod does not become ready, check that `WORKBENCH_OAUTH2_CLIENT_SECRET` is set and matches
   `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET` in Keycloak, and that the licence includes `TAGGING_PLUS`.

   Then sign in to Semantic Workbench as an existing user other than `superadmin` and confirm that the user can load
   the Semantic Workbench configurations. If the browser is redirected to a wrong address during or after login, see
   [Troubleshooting](README.md#troubleshooting).

### Configuration changes

**New**

`WORKBENCH_OAUTH2_CLIENT_SECRET` - the secret of the dedicated `semantic-workbench` Keycloak client. It must match the
                                   value of `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak.

`workbench.oauth2.client-id` - (optional) the ID of the Keycloak client that Semantic Workbench uses. Default:
                               `semantic-workbench`, which is the client created by the Keycloak 2.7.0 migration.
                               Change it only if you use a different client.

`workbench.oauth2.groups-claim` - (optional) the token claim used to filter the visible PoolParty projects. Default:
                                  `groups`.

`server.servlet.session.cookie.same-site` - (optional) the `SameSite` attribute of the session cookie. Default: `lax`.

`WORKBENCH_SECURITY_BASIC_AUTH_ENABLED` - (optional) enables inbound HTTP Basic Authentication for legacy
                                          machine-to-machine integrations. Default: `false`. It requires Direct Access
                                          Grants enabled on the `semantic-workbench` Keycloak client.

**Removed**

`SPRING_SECURITY_OAUTH2_CLIENT_REGISTRATION_PPT_CLIENTSECRET` - Semantic Workbench no longer reads this property. Use
                                                                `WORKBENCH_OAUTH2_CLIENT_SECRET` instead.

`spring.security.oauth2.client.registration.ppt.*` - the whole registration of the shared `ppt` client is removed.
                                                    Remove any overrides of these properties.

### User Authorization

Access to protected Semantic Workbench endpoints requires the `user` role of the `semantic-workbench` client. API
clients that use bearer tokens also need the `semantic-workbench` audience in the token. By default, the Keycloak 2.7.0
migration creates the `/SemanticWorkbench_Users` group with this role and adds the `superadmin` user to it. Two optional
Keycloak settings change this during the migration:

- `SEMANTIC_WORKBENCH_MIGRATION_USER_GROUP_PATH` - the path of an existing group that receives the role instead of
  `/SemanticWorkbench_Users`.
- `SEMANTIC_WORKBENCH_MIGRATION_USERS` - a comma-separated list of usernames that the migration adds to the group.

After the migration, manage the group members in the Keycloak administration console.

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
