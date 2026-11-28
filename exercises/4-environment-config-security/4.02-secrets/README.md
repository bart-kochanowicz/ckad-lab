# 4.02 Secret: create, decode, env and a volume with defaultMode

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-02` • **Time:** ~8 min

## Task
1. Create a generic Secret **`db-credentials`** with the keys `username=admin` and `password=S3cr3tPass`.
2. Create a docker-registry Secret **`regcred`** for the server `registry.example.com`
   (user `ckad`, password `pass123`).
3. Create Pod **`db-client`** (`busybox:1.36`, command `sleep 3600`) that:
   - has a variable `DB_USER` taken from key `username` of Secret `db-credentials`,
   - mounts the whole Secret `db-credentials` at `/etc/db-creds` read-only, with file permissions `0400`,
   - has `imagePullSecrets` with `regcred`.
4. Secret `legacy-token` exists in the namespace. Save the **decoded** value of its `token` key
   to `answers/4.02/token.txt`.

## Criteria (checked by `ckad check 4.02`)
- The Secrets have the correct data and types; the Pod is Ready, `DB_USER=admin`, and `/etc/db-creds/password` contains the password.
- The volume has `defaultMode` 0400; `token.txt` contains the decoded token.

<details>
<summary>💡 Hint</summary>

`k create secret generic|docker-registry ...`, `k get secret X -o jsonpath='{.data.token}' | base64 -d`.
In YAML `defaultMode: 0400` (octal) = `256` (decimal) – that is what you will see in `-o yaml`.
Remember: base64 is an **encoding**, not encryption.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/configuration/secret/
- https://kubernetes.io/docs/tasks/inject-data-application/distribute-credentials-secure/
