# Portfolio on K3s

GitHub Pages publishes docs/index.html. Kustomize embeds that same file in a versioned ConfigMap. A content change updates the pod template on the next manual Argo CD sync. No registry credentials, cloud runners with cluster access or public router rules are needed.

## First deployment

Use the workstation with your K3s context and Argo CD access. From a fresh checkout of Capasiter/Capasiter on main, run these read-only checks. Stop if the context is wrong, the nodes lack headroom, or the names are already in use.

```sh
kubectl config current-context
kubectl get nodes -o wide
kubectl get namespace portfolio --ignore-not-found
kubectl -n argocd get application portfolio --ignore-not-found
kubectl kustomize .
kubectl apply --dry-run=server -f cluster/application.yaml
```

Expect three Ready nodes and a rendered ConfigMap, Deployment and ClusterIP Service. Review the default Argo project permissions for this repo and namespace. Register the application with the following command.

```sh
kubectl apply -f cluster/application.yaml
```

In Argo CD open portfolio, verify the commit and three resources, then Sync with pruning off. CreateNamespace creates portfolio. Automatic sync is off. Old ConfigMaps can remain after updates. Review unused versions before pruning.

```sh
kubectl -n portfolio rollout status deployment/portfolio --timeout=240s
kubectl -n portfolio get pods -o wide
kubectl -n portfolio top pods
kubectl -n portfolio port-forward service/portfolio 8080:80
```

Open http://127.0.0.1:8080 and test the diagram. Expect three Ready pods, preferably one per VM. Metrics require metrics-server. Port forwarding reaches one pod and ends when that pod exits. Use the service for rollout tests.

## Optional internal routing

Only add cluster/ingress.yaml to kustomization.yaml resources if Traefik is LAN-only. A hostname alone does not restrict access. Check firewall and WAN forwarding first. Point internal DNS for portfolio.home.arpa at the LAN ingress address. Commit and sync. Do not expose the Kubernetes API or admin dashboards.

## Verify updates and recovery

During the next manual sync, run the following from a LAN client with internal routing configured. Record results and rollout status separately.

```sh
for i in $(seq 1 300); do
  curl --max-time 2 -fsS -o /dev/null -w '%{http_code} %{time_total}\n' http://portfolio.home.arpa/
  sleep 0.25
done | tee portfolio-check.log
awk '$1!="200"{n++} END{print NR,"requests",n+0,"failures"}' portfolio-check.log
```

In Grafana with Prometheus, check kube_deployment_status_replicas_available{namespace="portfolio",deployment="portfolio"} and container_memory_working_set_bytes{namespace="portfolio",container="nginx"} if exported. Expect three available replicas and memory below 64 MiB per container. One additional pod may start during rollout, and terminating pods can overlap. All nodes share a host.

If a release fails, revert its Git commit, push the revert and manually sync the restored revision. Check rollout status and HTTP responses again. Kubernetes pauses a stalled rollout without automatically rolling back.

## Scripted first deployment

Use this alternative to the manual registration steps above from a clean Git clone with Bash, Git and kubectl. Run `bash cluster/launch.sh check` first. It checks the context, nodes, resource names and revision, renders the configuration and submits a server dry run of the Application. Check node capacity and Argo project permissions separately.

Run `bash cluster/launch.sh deploy YOUR_LAB_CONTEXT` with the exact verified context name. This creates the Application and requests a single sync of the checked commit. It leaves automatic sync, pruning and Ingress off. If the sync is delayed, inspect Argo CD and run `bash cluster/launch.sh verify YOUR_LAB_CONTEXT` from the same checkout. The check requires service proxy read access. If denied, use the port-forward procedure above instead of expanding permissions. Ten matching responses verify content at the service level. They do not establish traffic distribution or failover.
