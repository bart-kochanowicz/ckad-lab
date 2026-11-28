# S03 – Release "store v2": canary → blue/green → rollback

**Type:** deployment strategies • **Namespace:** `s03-release` • **Time:** ~20 min • **Points:** 15

## Story
The shop `store` runs as Deployment `store-v1` (3 replicas, labels `app=store, version=v1`),
behind Service `store` (selector `app=store`) and the Ingress `store.ckad.local`. The product owner wants to
release version v2 safely. Image: `hashicorp/http-echo:1.0`, arguments `-text=<content> -listen=:5678`.

## Tasks
1. **(3 pts)** **Canary:** create Deployment `store-v2` (1 replica, `-text=store v2`, labels `app=store, version=v2`)
   that receives part of the traffic of Service `store`. Save the canary's traffic share in percent (just the number) to `answers/S03/canary-share.txt`.
2. **(5 pts)** **Blue/green promotion:** scale `store-v2` to 3 replicas, switch Service `store` so that it routes traffic
   **only** to v2, and scale `store-v1` to 0 (keep it in case you need to roll back).
3. **(4 pts)** **Hotfix:** set the strategy of `store-v2` to `maxSurge: 1`, `maxUnavailable: 0`, then update the content
   to `store v2.1` with the annotation `kubernetes.io/change-cause: "hotfix v2.1"`.
4. **(3 pts)** **Rollback:** v2.1 turned out to be broken – roll `store-v2` back to the previous revision.

<details>
<summary>💡 Hints</summary>

Test: `for i in $(seq 12); do curl -s -H "Host: store.ckad.local" localhost:8080; done | sort | uniq -c`.
Changing `args` in the template = a new revision (a new ReplicaSet), just like changing the image.
</details>
