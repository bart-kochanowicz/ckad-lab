# 4.07 Admission control: Pod Security Admission (restricted)

**Domain:** Application Environment, Configuration and Security • **Namespace:** `ex-4-07` • **Time:** ~10 min

## Context
Deployment **`legacy`** (`nginxinc/nginx-unprivileged:1.27-alpine`) runs in `ex-4-07` with no security
settings. The security team requires the **restricted** Pod Security Standards profile.

## Task
1. Enable **enforce** and **warn** for the `restricted` profile in namespace `ex-4-07`.
2. Try to run `kubectl -n ex-4-07 run test --image=nginx:1.27-alpine` and save the **error message**
   to `answers/4.07/rejected.txt`.
3. Notice that the existing `legacy` Pods keep running (PSA acts when Pods are created). Fix Deployment `legacy`
   so that new Pods comply with the `restricted` profile, and make sure the rollout succeeded.

## Criteria (checked by `ckad check 4.07`)
- The namespace has the labels `pod-security.kubernetes.io/enforce=restricted` and `.../warn=restricted`.
- `rejected.txt` contains the message `violates PodSecurity`.
- Deployment `legacy` has ready replicas created **after** the profile was enabled.

<details>
<summary>💡 Hint</summary>

`k label ns ex-4-07 pod-security.kubernetes.io/enforce=restricted`. The restricted profile requires, among others:
`runAsNonRoot: true`, `allowPrivilegeEscalation: false`, `capabilities.drop: ["ALL"]`,
`seccompProfile.type: RuntimeDefault`. If a Deployment creates no Pods: `k describe rs` / `k get events`.
`kubectl label --dry-run=server` shows which existing Pods would violate the profile.
</details>

## Documentation
- https://kubernetes.io/docs/concepts/security/pod-security-admission/
- https://kubernetes.io/docs/concepts/security/pod-security-standards/
