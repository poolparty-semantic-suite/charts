# Minimal configuration

The current example provides details about the minimal set of configurations that should be provided to the application,
for proper communication with PoolParty and Keycloak.

## Prerequisites

* PoolParty with all dependencies

## Installation

1. Create the Secret with the client secret. Write the value of `SEMANTIC_WORKBENCH_KEYCLOAK_LOGIN_CLIENTSECRET`
   configured in Keycloak to a file that only you can read, then run:

   ```shell
   (umask 077; tr -d '\n' < ./client-secret > ./client-secret.tmp && mv ./client-secret.tmp ./client-secret)
   kubectl create secret generic semantic-workbench-keycloak-client --from-file=WORKBENCH_OAUTH2_CLIENT_SECRET=./client-secret
   ```

   The `tr` command removes the line break that most editors add at the end of a file. `kubectl` would store it as
   part of the secret, and Keycloak would reject it.

2. Install the chart:

   ```shell
   helm upgrade --install --values values.yaml semantic-workbench poolparty-semantic-suite/semantic-workbench
   ```
