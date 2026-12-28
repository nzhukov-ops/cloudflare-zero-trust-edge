<div align="right">
  🌍 <a href="README.md"><b>English</b></a> &nbsp;|&nbsp; <b>Русский</b>
</div>

<div align="left">
  ⬅️ Назад к <a href="https://github.com/devops-uz-support/devops-uz-support/blob/main/README.ru.md#track-a"><b>DevOps-портфолио</b></a> &nbsp;·&nbsp; <b>Тег:</b> cloud &nbsp;·&nbsp; <a href="https://github.com/devops-uz-support/terraform-aws-iac/blob/main/README.ru.md"><b>terraform-aws-iac</b></a> &nbsp;·&nbsp; <a href="https://github.com/devops-uz-support/aws-eks-platform/blob/main/README.ru.md"><b>aws-eks-platform</b></a>
</div>

<div align="center">

# Cloudflare Zero Trust Edge и DNS-01 TLS

### Ноль открытых портов. WAF и лимиты на краю. SSO для админок.

**Cloudflare Tunnel, WAF, Access SSO, HA-поды cloudflared и wildcard DNS-01 TLS полностью в Terraform.**

<br />

[![Ports](https://img.shields.io/badge/ВХОДЯЩИЕ%20ПОРТЫ-0%20ОТКРЫТЫХ-10B981?style=for-the-badge&logo=cloudflare&logoColor=white)](#overview)
[![Rate Limit](https://img.shields.io/badge/ЛИМИТ%20API-120%20REQ%2FMIN-F38020?style=for-the-badge)](#features)
[![HA](https://img.shields.io/badge/ТУННЕЛЬ%20HA-2X%20SPREAD%20%2B%20PDB-2563EB?style=for-the-badge)](#security)
[![IaC](https://img.shields.io/badge/EDGE%20IAC-100%25%20TERRAFORM-7B42BC?style=for-the-badge&logo=terraform&logoColor=white)](#files)

<p>
  <a href="https://github.com/devops-uz-support/cloudflare-zero-trust-edge/actions/workflows/ci.yml"><img src="https://github.com/devops-uz-support/cloudflare-zero-trust-edge/actions/workflows/ci.yml/badge.svg" alt="Terraform &amp; Manifest CI" /></a>
  &nbsp;·&nbsp;
  <img src="https://img.shields.io/badge/CHECKS-TFLINT%20%7C%20VALIDATE%20%7C%20KUBECONFORM-10B981?style=flat-square" alt="Проверки: tflint, validate, kubeconform" />
</p>

<p>
  <a href="#overview">💎 <b>Обзор</b></a> &nbsp;·&nbsp;
  <a href="#features">✨ <b>Возможности</b></a> &nbsp;·&nbsp;
  <a href="#how-it-works">⚡ <b>Как работает</b></a> &nbsp;·&nbsp;
  <a href="#security">🛡️ <b>Безопасность</b></a> &nbsp;·&nbsp;
  <a href="#deploy">🚀 <b>Запуск</b></a> &nbsp;·&nbsp;
  <a href="#files">📚 <b>Файлы</b></a> &nbsp;·&nbsp;
  <a href="#faq">❓ <b>FAQ</b></a>
</p>

<p>
  <a href="#deploy"><img src="https://img.shields.io/badge/%F0%9F%9A%80%20БЫСТРЫЙ%20СТАРТ-0066FF?style=for-the-badge" alt="Быстрый старт" /></a>
  <a href="terraform/main.tf"><img src="https://img.shields.io/badge/СМОТРЕТЬ%20TERRAFORM-181717?style=for-the-badge&logo=cloudflare&logoColor=white" alt="Смотреть Terraform" /></a>
  <a href="https://github.com/devops-uz-support/devops-uz-support/blob/main/README.ru.md#projects"><img src="https://img.shields.io/badge/%E2%AC%85%20ВСЕ%20РЕПО-10B981?style=for-the-badge" alt="Все репо" /></a>
</p>

</div>

---

<a id="overview"></a>
## 💎 Обзор и измеримый эффект

Публикует приложения и внутренние панели через **глобальную сеть Cloudflare** с **нулём открытых входящих портов**. Туннель, DNS, WAF, лимиты запросов и Access SSO полностью описаны в Terraform.

| Направление | Результат |
| :--- | :--- |
| **Открытый origin IP** | **0 открытых входящих портов** — исходящий QUIC/HTTP2 туннель |
| **Абуз API** | **Лимит 120 req/min** + автоматическая блокировка WAF |
| **Незащищённые UI** | **100% за Access SSO** на периметре Cloudflare |
| **Единая точка отказа** | **2x HA реплики** + PodDisruptionBudget (min 1) |

> ☁️ Тег: **cloud** — подходит одинаково для **AWS EKS** и **On-Premises Kubernetes**.

---

<a id="features"></a>
## ✨ Ключевые возможности

### 🛡️ Периметр в Terraform
* **Туннель и proxied DNS** автоматически связывают app, Grafana и метрики
* **Кастомные правила WAF** блокируют сканеры (.env, .git, wp-admin)
* **Политика Access SSO** закрывает внутренние панели корпоративным доменом

### ☸️ Защищённый Edge в Kubernetes
* **2x HA пода cloudflared** под non-root и с read-only файловой системой
* **Строгий NetworkPolicy** разрешает egress только в согласованные порты
* **Wildcard DNS-01 TLS** через cert-manager и токен из ESO

---

<a id="how-it-works"></a>
## ⚡ Как это работает

1. **Применить Terraform** — создаёт Tunnel, CNAME, WAF, rate limit и Access SSO.
2. **Развернуть HA-поды cloudflared** — открывают исходящие шифрованные каналы в Cloudflare.
3. **Включить NetworkPolicy** — ограничивает маршрутизацию только нужными сервисами.
4. **Автоматизировать wildcard TLS** — cert-manager DNS-01 работает без открытия порта 80.

```mermaid
flowchart TD
    USER["Пользователи"] --> EDGE["Cloudflare Edge\nWAF · 120 req/min"]
    ENG["Инженеры"] --> SSO["Access SSO\n(*.ops.example.com)"]
    EDGE & SSO --> TUN["Исходящий туннель\n(0 открытых портов)"] --> CFD["2x cloudflared\n(Non-Root · PDB)"]
    CFD -->|NetworkPolicy| K8S["K8s Gateway и Ops UI"]
```

---

<a id="security"></a>
## 🛡️ Безопасность и надёжность

* **🚪 Ноль открытых портов** — Фаервол сбрасывает весь входящий трафик 80/443 — реальный IP сервера скрыт.
* **🪪 Проверка SSO на краю** — Неавторизованные запросы останавливаются в Cloudflare до входа в кластер.
* **🔒 Ограниченный egress** — NetworkPolicy запрещает сканирование сети вне строго разрешённых портов.
* **⚖️ Высокая доступность** — Две разнесённые реплики + PDB сохраняют связь при обновлениях нод.

---

<a id="deploy"></a>
## 🚀 Быстрый старт

| Шаг | Описание |
| :--- | :--- |
| **1 · terraform/** | Туннель, DNS, WAF, лимиты и Access SSO активны |
| **2 · manifests/cloudflared-deployment.yaml** | 2/2 HA пода Running + PDB |
| **3 · manifests/network-policy.yaml и issuer** | Изоляция egress + DNS-01 ClusterIssuer |

<details>
<summary>📋 <b>Показать команды развёртывания</b></summary>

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
## 🏗️ Стек и ключевые файлы

<div align="center">
  <img src="https://skillicons.dev/icons?i=cloudflare,terraform,kubernetes" alt="Cloudflare, Terraform, Kubernetes" />
</div>

<br />

| Файл | Назначение |
| :--- | :--- |
| **[terraform/main.tf](terraform/main.tf)** | Туннель, DNS, WAF, rate limit и Access SSO |
| **[manifests/cloudflared-deployment.yaml](manifests/cloudflared-deployment.yaml)** | Защищённые 2x HA cloudflared + PDB + ESO |
| **[manifests/cert-manager-cloudflare-issuer.yaml](manifests/cert-manager-cloudflare-issuer.yaml)** | ClusterIssuer Let's Encrypt DNS-01 |
| **[manifests/network-policy.yaml](manifests/network-policy.yaml)** | Строгий ingress/egress NetworkPolicy |

<details>
<summary>📂 <b>Показать дерево файлов</b></summary>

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
## ❓ Частые вопросы

<details>
<summary><b>Работает ли решение за строгим NAT или фаерволом?</b></summary>

Да — cloudflared использует только исходящие QUIC/HTTP2 соединения без проброса портов.

</details>

<details>
<summary><b>Как ротировать токен туннеля?</b></summary>

Обновите значение в Vault — ExternalSecret автоматически подтянет новый токен без правок в Git.

</details>

---

<div align="center">

<p>
  <a href="https://github.com/devops-uz-support/devops-uz-support/blob/main/README.ru.md#track-a">🏠 <b>Назад к портфолио</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-uz-support/terraform-aws-iac/blob/main/README.ru.md"><b>terraform-aws-iac</b></a> &nbsp;·&nbsp;
  <a href="https://github.com/devops-uz-support/aws-eks-platform/blob/main/README.ru.md"><b>aws-eks-platform</b></a> &nbsp;·&nbsp;
  <a href="#deploy">запуск</a> &nbsp;·&nbsp;
  <a href="#security">безопасность</a> &nbsp;·&nbsp;
  <a href="#faq">faq</a>
</p>

<p><b>Автор и архитектор: <a href="https://devops-uz-support.github.io/ru/">Николай Жуков</a> (<a href="https://github.com/devops-uz-support">devops-uz-support</a>) — Senior DevOps Engineer &amp; Infrastructure Architect · Тема: cloud.</b></p>

<p><sub>#Cloudflare &nbsp;·&nbsp; #ZeroTrust &nbsp;·&nbsp; #WAF &nbsp;·&nbsp; #Tunnel &nbsp;·&nbsp; #Terraform</sub></p>

</div>
