# Lee Austin

**Linux systems and infrastructure operations** · Blaine, Minnesota

I’m looking for roles in Linux support, systems administration and infrastructure operations. In my home lab, I build and troubleshoot a three-node Kubernetes cluster on Ubuntu.

[Portfolio website](https://capasiter.github.io/Capasiter/) · [Lab repository](https://github.com/Capasiter/homelab-portfolio) · [Résumé (PDF)](https://github.com/Capasiter/homelab-portfolio/blob/main/resume/Lee_Austin_Infrastructure_Support_Resume_2026.pdf) · [LinkedIn](https://www.linkedin.com/in/leeaustinmn/) · [Medium](https://medium.com/@capasiter)

I came to Linux administration through manufacturing, field service and computer repair. One habit I brought with me is to test a repair from the customer’s side. That’s how I caught a request timeout during a rollout that Kubernetes marked successful.

[![Kubernetes reported success while one HTTP request timed out. After the changes, 148 of 148 and 120 of 120 requests passed.](diagrams/profile-rollout.svg)](https://github.com/Capasiter/homelab-portfolio/blob/main/kubernetes/k8s-learning/README.md)

## Three investigations from my lab

### Why did a request time out during a successful deployment?

The original deployment could mark a container ready before it answered HTTP. I added a readiness probe, required five seconds of stable readiness and allowed ten seconds for routing updates before shutdown. I repeated the rollout twice with a request loop running through Traefik. Both runs completed without a failed request.

[Read the incident analysis](https://github.com/Capasiter/homelab-portfolio/blob/main/kubernetes/k8s-learning/README.md) · [Inspect the deployment](https://github.com/Capasiter/homelab-portfolio/blob/main/kubernetes/k8s-learning/web-demo.yaml)

### What did the backups actually recover?

I restored Kubernetes cluster state into an isolated VM and checked the API, node readiness and namespaces. Application files live outside that database. In a separate exercise, I restored the demo’s NFS archive into a fresh volume and used a read-only pod to verify file contents, ownership and permissions.

[Cluster recovery record](https://github.com/Capasiter/homelab-portfolio/blob/main/docs/etcd-restore-g2-evidence-2026-11-26.md) · [Application recovery record](https://github.com/Capasiter/homelab-portfolio/blob/main/kubernetes/storage-demo/README.md#full-volume-restore-to-a-fresh-pvc-2026-12-10-cst)

### Would my automation change a healthy system?

I provisioned three Ubuntu VMs with OpenTofu and configured K3s with Ansible. A full playbook rerun reported **zero changes on all three servers**. I also deliberately changed a deployment’s replica count and watched Argo CD detect the difference. I reviewed the change and synced the deployment back to Git.

[Ansible validation](https://github.com/Capasiter/homelab-portfolio/blob/main/ansible/docs/k3s-cluster-validation.md) · [GitOps drift exercise](https://github.com/Capasiter/homelab-portfolio/blob/main/kubernetes/argocd/README.md)

## Explore the lab

The three servers share one Proxmox host. I use this setup to practice Linux troubleshooting, Kubernetes operations and recovery within that physical limit. Prometheus and Grafana give me a view of the services, and Bash and Python let me turn a one-off investigation into a repeatable test.

## Try two projects locally

- [Kubernetes alert rules](https://github.com/Capasiter/homelab-portfolio/blob/main/labs/diagnostics/README.md) · Replay 928 synthetic cases with Python. The reviewed rules caught all 60 expected alerts with no false alarms in this test.
- [Application restore verifier](https://github.com/Capasiter/homelab-portfolio/blob/main/docs/application-restore-verifier.md) · Run eight Linux test cases, including a restore where the file contents match but the permissions have changed.

Both exercises run without a cluster. [Get in touch on LinkedIn](https://www.linkedin.com/in/leeaustinmn/).
