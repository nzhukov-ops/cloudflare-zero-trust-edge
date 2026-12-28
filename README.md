<div align="right">
  🌍 <b>English</b> &nbsp;|&nbsp; <a href="README.ru.md"><b>Русский</b></a>
</div>

<div align="left">
  ⬅️ Back to <a href="https://github.com/devops-uz-support#track-a"><b>DevOps Portfolio</b></a> &nbsp;·&nbsp; <b>Topic:</b> cloud &nbsp;·&nbsp; <a href="https://github.com/devops-uz-support/terraform-aws-iac"><b>terraform-aws-iac</b></a> &nbsp;·&nbsp; <a href="https://github.com/devops-uz-support/aws-eks-platform"><b>aws-eks-platform</b></a>
</div>

<div align="center">

# Cloudflare Zero Trust Edge &amp; DNS-01 TLS

### Zero Open Ports. Edge WAF &amp; Rate Limits. SSO-Gated Ops UIs.

**Terraform-managed Cloudflare Tunnel, WAF, Access SSO, HA cloudflared pods, and wildcard DNS-01 TLS.**

<br />

[![Ports](https://img.shields.io/badge/OPEN%20PORTS-0%20INBOUND-10B981?style=for-the-badge&logo=cloudflare&logoColor=white)](#overview)
[![Rate Limit](https://img.shields.io/badge/API%20LIMIT-120%20REQ%2FMIN-F38020?style=for-the-badge)](#features)
[![HA](https://img.shields.io/badge/TUNNEL%20HA-2X%20SPREAD%20%2B%20PDB-2563EB?style=for-the-badge)](#security)
[![IaC](https://img.shields.io/badge/EDGE%20IAC-100%25%20TERRAFORM-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](#files)

<p>
  <a href="https://github.com/devops-uz-support/cloudflare-zero-trust-edge/actions/workflows/ci.yml"><img src="https://github.com/devops-uz-support/cloudflare-zero-trust-edge/actions/workflows/ci.yml/badge.svg" alt="Terraform &amp; Manifest CI" /></a>
  &nbsp;·&nbsp;
  <img src="https://img.shields.io/badge/CHECKS-TFLINT%20%7C%20VALIDATE%20%7C%20KUBECONFORM-10B981?style=flat-square" alt="Checks: tflint, validate, kubeconform" />
</p>

<p>
  <a href="#overview">💎 <b>Overview</b></a> &nbsp;·&nbsp;
  <a href="#features">✨ <b>Features</b></a> &nbsp;·&nbsp;
  <a href="#how-it-works">⚡ <b>How It Works</b></a> &nbsp;·&nbsp;
  <a href="#security">🛡️ <b>Security</b></a> &nbsp;·&nbsp;
  <a href="#deploy">🚀 <b>Quick Start</b></a> &nbsp;·&nbsp;
  <a href="#files">📚 <b>Files</b></a> &nbsp;·&nbsp;
  <a href="#faq">❓ <b>FAQ</b></a>
</p>

<p>
  <a href="#deploy"><img src="https://img.shields.io/badge/%F0%9F%9A%80%20QUICK%20START-0066FF?style=for-the-badge" alt="Quick Start" /></a>
  <a href="terraform/main.tf"><img src="https://img.shields.io/badge/INSPECT%20TERRAFORM-181717?style=for-the-badge&logo=cloudflare&logoColor=white" alt="Inspect Terraform" /></a>
  <a href="https://github.com/devops-uz-support#projects"><img src="https://img.shields.io/badge/%E2%AC%85%20ALL%20REPOS-10B981?style=for-the-badge" alt="All Repos" /></a>
</p>

</div>

---

<a id="overview"></a>
## 💎 Overview &amp; Measured Impact

Publishes public apps and internal dashboards through **Cloudflare's global edge** with **zero open inbound firewall ports**. Everything — Tunnel, DNS, WAF, rate limiting, and Access SSO — is codified in Terraform.

| Area | Result |
| :--- | :--- |
| **Exposed Origin IP** | **0 open inbound ports** — outbound-only QUIC/HTTP2 tunnel |
| **API Abuse** | **120 req/min rate limit** + automated WAF scanner blocking |
| **Unprotected Ops UIs** | **100% SSO-gated** at the edge via Cloudflare Access |
| **Single Tunnel SPOF** | **2x HA spread replicas** + PodDisruptionBudget (min 1) |

> ☁️ Topic: **cloud** — works cleanly in front of **either** AWS EKS or On-Premises Kubernetes.

---

<a id="features"></a>
## ✨ Key Features

### 🛡️ Terraform-Managed Edge
* **Tunnel &amp; proxied DNS** mapping app, Grafana, and metrics hostnames automatically
* **Custom WAF rules** blocking sensitive path scanners (.env, .git, wp-admin)
* **Access SSO policy** gating internal observability UIs by corporate email domain

### ☸️ Hardened Kubernetes Edge
* **2x HA cloudflared pods** running non-root with read-only root filesystem
* **Strict NetworkPolicy** allowing egress only to approved ingress &amp; monitoring ports
* **Wildcard DNS-01 TLS** automated by cert-manager with ESO-synced API token

---

<a id="how-it-works"></a>
## ⚡ How It Works

1. **Apply Terraform** to create the Tunnel, DNS CNAMEs, WAF, rate limits, and Access SSO rules.
2. **Deploy HA cloudflared pods** opening outbound encrypted links to Cloudflare.
3. **Apply NetworkPolicy** restricting forwarding to approved internal services only.
4. **Automate wildcard TLS** via cert-manager DNS-01 without opening port 80.

```mermaid
flowchart TD
    USER["Users"] --> EDGE["Cloudflare Edge\nWAF · 120 req/min"]
    ENG["Engineers"] --> SSO["Access SSO\n(*.ops.example.com)"]
    EDGE & SSO --> TUN["Outbound Tunnel\n(0 Open Ports)"] --> CFD["2x cloudflared\n(Non-Root · PDB)"]
    CFD -->|NetworkPolicy| K8S["K8s Gateway & Ops UIs"]
```

---

<a id="security"></a>
## 🛡️ Security &amp; Reliability

* **🚪 Zero Open Inbound Ports** — Firewalls drop all unsolicited inbound 80/443 traffic — origin IP stays hidden.
* **🪪 Edge SSO Enforcement** — Unauthenticated requests stop at Cloudflare before touching cluster pods.
* **🔒 Scoped Egress Policy** — NetworkPolicy blocks lateral scanning outside exact approved target ports.
* **⚖️ High Availability** — Two spread replicas + PDB ensure zero tunnel downtime during upgrades.

---

<a id="deploy"></a>
## 🚀 Quick Start

| Step | Details |
| :--- | :--- |
| **1 · terraform/** | Tunnel, DNS, WAF, Rate Limit &amp; Access SSO live |
| **2 · manifests/cloudflared-deployment.yaml** | 2/2 HA pods Running + PDB active |
| **3 · manifests/network-policy.yaml &amp; issuer** | Egress locked down + DNS-01 ClusterIssuer ready |

<details>
<summary>📋 <b>View Deployment Commands</b></summary>

```console
cd terraform
cp terraform.tfvars.example terraform.tfvars
export CLOUDFLARE_API_TOKEN="<least-privilege-token>"
terraform init && terraform plan && terraform apply
kubectl apply -f ../manifests/cloudflared-deployment.yaml
kubectl apply -f ../manifests/network-policy.yaml
kubectl apply -f ../manifests/cert-manager-cloudflare-issuer.yaml
```

</details>

---

<a id="files"></a>
## 🏗️ Tech Stack &amp; Key Files

<div align="center">
  <img src="https://skillicons.dev/icons?i=cloudflare,terraform,kubernetes" alt="Cloudflare, Terraform, Kubernetes" />
</div>

<br />

| File | Purpose |
| :--- | :--- |
| **[terraform/main.tf](terraform/main.tf)** | Tunnel, DNS, WAF, rate limit &amp; Access SSO |
| **[manifests/cloudflared-deployment.yaml](manifests/cloudflared-deployment.yaml)** | Hardened 2x HA cloudflared + PDB + ESO |
| **[manifests/cert-manager-cloudflare-issuer.yaml](manifests/cert-manager-cloudflare-issuer.yaml)** | Let's Encrypt DNS-01 ClusterIssuer |
| **[manifests/network-policy.yaml](manifests/network-policy.yaml)** | Strict ingress/egress NetworkPolicy |

<details>
<summary>📂 <b>View Directory Tree</b></summary>

```text
cloudflare-zero-trust-edge/
├── terraform/  # versions.tf, variables.tf, main.tf, outputs.tf
├── manifests/  # cloudflared-deployment, cert-manager-issuer, network-policy
├── .gitignore
├── LICENSE
├── README.md
└── README.ru.md
```

</details>

---

<a id="faq"></a>
## ❓ Quick FAQ

<details>
<summary><b>Does this work behind strict NAT or firewalls?</b></summary>

Yes — cloudflared uses outbound QUIC/HTTP2 connections only, requiring zero inbound port forwarding.

</details>

<details>
<summary><b>How is the tunnel token rotated?</b></summary>

Update it in Vault; ExternalSecret syncs the rotated token automatically without touching Git.

</details>

---

<div align="center">

<p>
  <a href="https://github.com/devops-uz-support#track-a">🏠 <b>Back to Portfolio</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-uz-support/terraform-aws-iac"><b>terraform-aws-iac</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-uz-support/aws-eks-platform"><b>aws-eks-platform</b></a> &nbsp;·&nbsp;
  <a href="#deploy">quick start</a> &nbsp;·&nbsp;
  <a href="#security">security</a> &nbsp;·&nbsp;
  <a href="#faq">faq</a>
</p>

<p><b>Maintained by <a href="https://devops-uz-support.github.io">Nick Zhukov</a> (<a href="https://github.com/devops-uz-support">devops-uz-support</a>) — Senior DevOps Engineer &amp; Infrastructure Architect · Topic: cloud.</b></p>

<p><sub>#Cloudflare &nbsp;·&nbsp; #ZeroTrust &nbsp;·&nbsp; #WAF &nbsp;·&nbsp; #Tunnel &nbsp;·&nbsp; #Terraform</sub></p>

</div>
