# Hegemonia // Heterogeneous Realtime Inference Platform

> **"Why do crowds surrender autonomous thought and voluntarily submit to a single authority?"**

`Hegemonia` is an ultra-low latency inference platform engineered to detect, predict, and prove the emergence of **Hegemony (Phase Transitions)** and voluntary servitude in crowd dynamics using non-linear physics, geometry, and real-time streaming data.

---

## 📐 Mathematical Framework

The core engine links individual cognition to macro social transitions via a 3-tier mathematical model:

* **Micro**: **Free Energy Principle (FEP)**
  Minimizes variational free energy F = Complexity - Accuracy. Under high social uncertainty, agents relinquish autonomous processing and duplicate authoritative nodes to minimize predictive error.
* **Meso**: **Bianconi-Barabási Model (Bose-Einstein Condensation)**
  Models fitness-driven attention allocation. When network fluidity reaches critical temperature, attention non-linearly condenses onto a dominant node.
* **Macro**: **Cusp Catastrophe Theory & Critical Slowing Down (CSD)**
  Models obedience state x on a potential surface governed by anxiety alpha and peer pressure beta:
  V(x) = (1/4)x^4 - (1/2)beta*x^2 - alpha*x
  Detects irreversible phase shifts in real time by monitoring CSD precursor signals: variance expansion (sigma^2) and autocorrelation (AR(1) -> 1).

---

## 🏗️ Polyglot Architecture (Python-Free Stack)

`Hegemonia` utilizes an in-memory autopoietic loop where Julia and R continuously constrain each other, completely bypassing Python runtime overhead.

```text
       [ Bluesky Firehose (AT Protocol) ]
                       │
                       ▼
           [ Stream Harvester (Go) ]
                       │ (Binary Packets / UDS)
                       ▼
         [ State Engine (C# .NET 10) ]
                       │ ──► [ Realtime CSD Engine ]
                       │     (Variance & AR(1))
                       ▼ (Zero-Copy Pointers)
         [ Core Math Engine (Julia ✕ R) ]
                       │ ──► [ Autopoietic Loop ]
          ┌────────────┴────────────┐
          ▼                         ▼
   [ MariaDB ]             [ WebGL Dashboard ]
   (Temporal Tables)       (TS / Rspack / 3D)
```

---

## 🛠️ Technology Stack

| Layer | Technology | Key Responsibility |
|---|---|---|
| **Harvester** | Go 1.22+ | Firehose stream parsing & binary packet encoding |
| **State Buffer**| C# (.NET 10) | Zero-alloc ring buffer & CSD online calculations |
| **Math Engine** | Julia ✕ R | Ensemble SDE solving & Cusp MLE via RCall.jl |
| **Persistence** | MariaDB | Temporal tables for panel data & state audit logs |
| **Frontend** | TS / Rspack | WebGL 3D dynamic potential surface rendering |

---

## 📁 Repository Structure

```text
hegemonia/
├── .github/ workflows/     # CI/CD Workflows
├── docs/                   # Mathematical Specifications
├── docker/                 # Container Manifests
├── src/
│   ├── stream-harvester-go/# Go Firehose Ingestion
│   ├── state-buffer-csharp/# C# Zero-Alloc CSD Engine
│   ├── math-engine-juliar/ # Julia ✕ R Autopoietic Engine
│   ├── web-frontend-ts/   # TS / Rspack / WebGL App
│   └── db/                 # MariaDB DDL & Migrations
├── docker-compose.yml
└── README.md
```
