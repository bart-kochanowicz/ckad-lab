# kubectl cheat sheet for CKAD

Speed in the exam = imperative commands + `$do` + quick YAML edits. Learn these by heart.

## Setup (first minute)

```bash
alias k=kubectl                                  # already present in the exam
export do="--dry-run=client -o yaml"
export now="--force --grace-period 0"
k config use-context CONTEXT                     # ALWAYS at the start of a task
k config set-context --current --namespace=NS    # optional: a default namespace
```

## Generators (imperative)

```bash
k run nginx --image=nginx:1.27-alpine --port=80 --labels=app=web,tier=fe $do
k run tmp --rm -it --image=busybox:1.36 --restart=Never -- sh          # throwaway debug Pod
k run cmd --image=busybox:1.36 $do --command -- sh -c 'sleep 3600'     # command
k run args --image=busybox:1.36 $do -- sleep 3600                      # args
k create deploy web --image=nginx:1.27-alpine --replicas=3 --port=80 $do
k create job j --image=busybox:1.36 $do -- sh -c 'echo hi'
k create cronjob cj --image=busybox:1.36 --schedule='*/5 * * * *' $do -- date
k create job from-cj --from=cronjob/cj
k create cm cfg --from-literal=K=V --from-file=app.conf --from-env-file=.env
k create secret generic s --from-literal=pass=x
k create secret tls t --cert=c.crt --key=k.key
k create secret docker-registry r --docker-server=S --docker-username=U --docker-password=P
k create sa bot
k create role r --verb=get,list --resource=pods,configmaps
k create rolebinding rb --role=r --serviceaccount=NS:bot
k create clusterrole cr --verb=get --resource=nodes
k create quota q --hard=pods=5,requests.cpu=1
k create ingress ing --class=CLASS --rule="host/path*=svc:80"
k create token bot --duration=1h
```

## Changing existing resources

```bash
k expose deploy web --port=80 --target-port=8080 [--type=NodePort]
k set image deploy/web CONTAINER=IMAGE
k set env deploy/web KEY=VAL            # --from=configmap/cfg ; KEY- removes it
k set resources deploy/web --requests=cpu=100m,memory=64Mi --limits=memory=128Mi
k set serviceaccount deploy/web bot
k scale deploy/web --replicas=5
k label pod p tier=be [--overwrite] ; k label pod p tier-          # add / remove
k annotate deploy/web kubernetes.io/change-cause="..." --overwrite
k patch svc web -p '{"spec":{"selector":{"version":"green"}}}'
k patch deploy web --type=json -p '[{"op":"replace","path":"/spec/replicas","value":2}]'
k edit deploy web
k replace --force -f pod.yaml          # recreate a Pod after changing immutable fields
k rollout status|history|undo|restart deploy/web
```

## Reading and searching

```bash
k get all -n NS
k get pods -A -o wide --show-labels
k get pods -l app=web,tier!=db --field-selector=status.phase=Running
k get pods --sort-by=.metadata.creationTimestamp
k get pod p -o yaml | less
k get pod p -o jsonpath='{.spec.containers[*].image}'
k get pods -o jsonpath='{range .items[*]}{.metadata.name}{"\t"}{.status.phase}{"\n"}{end}'
k get pods -o custom-columns=NAME:.metadata.name,NODE:.spec.nodeName
k describe pod p | grep -A10 Events
k explain deploy.spec.strategy.rollingUpdate
k explain pod.spec --recursive | grep -i -A3 security
k api-resources --namespaced=true -o wide
k auth can-i create deploy --as=system:serviceaccount:NS:SA -n NS
```

## Diagnostics

```bash
k logs p [-c c] [-p] [-f] [--tail=20] [--since=5m]
k exec -it p [-c c] -- sh
k debug -it p --image=busybox:1.36 --target=c
k top pod --sort-by=cpu ; k top node
k get events --sort-by=.metadata.creationTimestamp
k port-forward svc/web 8080:80
```

## vim (YAML)

| | |
|---|---|
| `:set paste` | paste without auto-indent (if the indentation goes wrong) |
| `V` + `>` / `<` | indent / unindent the selected lines |
| `dd`, `5dd`, `yy`, `p` | delete line(s), copy, paste |
| `u`, `Ctrl+r` | undo, redo |
| `/text`, `n` | search, next match |
| `:%s/blue/green/g` | replace everywhere |
| `gg`, `G`, `:42` | start, end, line 42 |
