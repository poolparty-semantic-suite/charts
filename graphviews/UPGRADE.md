# Migration Guide

## Upgrading GraphViews 1.0.x -> 1.1 (Helm chart 0.2.x -> 0.3.0)

> [!IMPORTANT]
> GraphViews **1.1** requires `poolparty-keycloak` **2.7.0** or newer. Update Keycloak first, see the
> [Graph Modeling migration guide](../poolparty/UPGRADE.md).
>
> If you enable secured mode, only `superadmin` can use GraphViews by default after the migration. Existing users need
> the `user` role of the `graphviews` client. Plan the role assignment before you migrate, see
> [Access modes](#access-modes).

GraphViews **1.1** no longer uses static PoolParty credentials. It authenticates with its own `graphviews` client, which
the Keycloak **2.7.0** migration creates in the existing realm. The client is used for the browser login, token
authentication and the server-to-server communication with PoolParty. Upgrading requires a new client secret and a
change of the GraphViews values.

### Before you start

- Keycloak is upgraded to **2.7.0** and the migration has completed. The migration cannot complete unless the three
  addon client secrets, including `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET`, are configured in Keycloak.
- You know the value of `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET`. GraphViews must use the same value.
- You have decided which access mode to use, see [Access modes](#access-modes).

### Steps

1. Provide the client secret of the `graphviews` client as `GRAPHVIEWS_OAUTH2_CLIENT_SECRET`:
    - If the release references a Secret in `configuration.existingSecret` that only GraphViews uses, add the key to
      that Secret, remove `PP_USERNAME` and `PP_PASSWORD` from it, and keep its other keys.
    - Otherwise, create a Secret for GraphViews. If the existing Secret is shared with other applications, keep it
      referenced and add the new Secret through `extraEnvFrom`, so that the client secret is not exposed to them.

      Write the value of `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET` to a file that only you can read, so that it does not
      end up in the shell history, and create the Secret from the file:

      ```bash
      (umask 077; tr -d '\n' < ./client-secret > ./client-secret.tmp && mv ./client-secret.tmp ./client-secret)
      kubectl create secret generic graphviews-keycloak-client --namespace graphviews \
        --from-file=GRAPHVIEWS_OAUTH2_CLIENT_SECRET=./client-secret
      ```

      The `tr` command removes the line break that most editors add at the end of a file. `kubectl` would store it as
      part of the secret, and Keycloak would reject it.

2. Update your values file:
    - Remove `PP_USERNAME` and `PP_PASSWORD` wherever you set them for GraphViews: `configuration.properties`,
      `extraEnv` (including `secretKeyRef` mappings), or a ConfigMap or Secret referenced through
      `configuration.existingSecret` or `extraEnvFrom`. Do not remove keys that other applications still use.
    - Add `KEYCLOAK_PUBLIC_URL`, `KEYCLOAK_INTERNAL_URL` and `KEYCLOAK_REALM`. If you use
      `configuration.propertiesOverrides.existingConfigmap`, the pod does not use `configuration.properties`. Make these
      changes in the referenced ConfigMap instead.
    - Reference the Secret from step 1, in `configuration.existingSecret` or `extraEnvFrom`, if it is not referenced
      already.
    - You do not need to set the client ID. GraphViews uses the `graphviews` client by default.

   ```yaml
   configuration:
     properties:
       PP_URL: https://poolparty.example.com
       KEYCLOAK_PUBLIC_URL: https://keycloak.example.com/auth
       KEYCLOAK_INTERNAL_URL: http://keycloak.<keycloak-namespace>:8080/auth
       KEYCLOAK_REALM: poolparty
     existingSecret: graphviews-keycloak-client
   ```

3. Upgrade the release with the updated values file. Do not use `--reuse-values`, because it can retain the removed
   properties from the previous release. The chart stops with an error if `PP_USERNAME`, `PP_PASSWORD`, `pp.username`
   or `pp.password` is still set in `configuration.properties` or `extraEnv`. It cannot detect them inside an existing
   Secret or ConfigMap.

   ```bash
   helm upgrade graphviews poolparty-semantic-suite/graphviews --version 0.3.0 --namespace graphviews \
     --values values.yaml
   ```

4. Verify the upgrade:

   ```bash
   kubectl rollout status deployment/graphviews --namespace graphviews --timeout=10m
   ```

   If the pod does not become ready, check that `GRAPHVIEWS_OAUTH2_CLIENT_SECRET` is set and matches
   `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET` in Keycloak. Then open GraphViews and check that the projects you expect
   are visible.

### Access modes

GraphViews **1.1** has two access modes, controlled by `GRAPHVIEWS_SECURITY_FILTER_DISABLED`:

- **Open mode** (default, `true`). GraphViews does not require a login. Anonymous visitors can list and query the
  projects that are assigned to the Public group in Graph Modeling; queries to other projects are rejected.
- **Secured mode** (`false`). Protected endpoints require the `user` role of the `graphviews` client. Browser users
  without a session are redirected to Keycloak.

To require a login, set the following. If you use `configuration.propertiesOverrides.existingConfigmap`, add the
property to the referenced ConfigMap instead and restart the pod.

```yaml
configuration:
  properties:
    GRAPHVIEWS_SECURITY_FILTER_DISABLED: "false"
```

In secured mode, the users of GraphViews need the `user` role of the `graphviews` client. By default, the Keycloak
2.7.0 migration creates the `/GraphViews_Users` group with this role and adds the `superadmin` user to it. Two optional
Keycloak settings change this during the migration:

- `GRAPHVIEWS_MIGRATION_USER_GROUP_PATH` - the path of an existing group that receives the role instead of
  `/GraphViews_Users`.
- `GRAPHVIEWS_MIGRATION_USERS` - a comma-separated list of usernames that the migration adds to the group.

After the migration, manage the group members in the Keycloak administration console.

### Configuration changes

**New**

`KEYCLOAK_PUBLIC_URL` - the public address of Keycloak, used when GraphViews is accessed through the browser.

`KEYCLOAK_INTERNAL_URL` - the internal address of Keycloak in the Kubernetes cluster, used for server-to-server calls
                          and token validation.

`KEYCLOAK_REALM` - the Keycloak realm used by PoolParty. Default realm: `poolparty`.

`GRAPHVIEWS_OAUTH2_CLIENT_SECRET` - the secret of the dedicated `graphviews` Keycloak client. It must match the value of
                                    `GRAPHVIEWS_KEYCLOAK_LOGIN_CLIENTSECRET` configured in Keycloak.

`graphviews.oauth2.client-id` - (optional) the ID of the Keycloak client that GraphViews uses. Default: `graphviews`.

`graphviews.oauth2.groups-claim` - (optional) the token claim that contains the user's groups. Default: `groups`.

`GRAPHVIEWS_HTTP_CONNECT_TIMEOUT` / `GRAPHVIEWS_HTTP_READ_TIMEOUT` - (optional) connect and read timeouts of the
                                                                    outbound HTTP calls. Defaults: `5s` / `60s`.

`GRAPHVIEWS_SECURITY_FILTER_DISABLED` - (optional) selects the access mode, see [Access modes](#access-modes). Default:
                                        `true`.

`GRAPHVIEWS_BASIC_AUTH_ENABLED` - (optional) enables inbound HTTP Basic Authentication for legacy machine-to-machine
                                  integrations. Default: `false`. It works only in secured mode and requires Direct
                                  Access Grants enabled on the `graphviews` Keycloak client.

`GRAPHVIEWS_SESSION_COOKIE_SECURE` - (optional) marks the session cookie as `Secure`. Default: `true`. Browsers do not
                                     send a `Secure` cookie over plain HTTP, so the login fails on HTTP-only setups. Set
                                     it to `false` only for plain-HTTP test environments.

**Deprecated**

`KEYCLOAK_URL` - a deprecated fallback. `KEYCLOAK_PUBLIC_URL` and `KEYCLOAK_INTERNAL_URL` both fall back to it when
                 they are not set.

**Removed**

`PP_USERNAME` / `PP_PASSWORD` - GraphViews no longer reads these properties. It uses the `graphviews` Keycloak client
                                instead.
