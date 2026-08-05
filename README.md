# Hegemonia // Heterogeneous Realtime Inference Platform

> **"Why do crowds surrender autonomous thought and voluntarily submit to a single authority?"**

`Hegemonia` is an ultra-low latency inference platform engineered to detect, predict, and prove the emergence of **Hegemony (Phase Transitions)** and voluntary servitude in crowd dynamics using non-linear physics, geometry, and real-time streaming data.

---

## 📐 Mathematical Framework

The core engine links individual cognition to macro social transitions via a 3-tier mathematical model:

### 1. Micro Level: Free Energy Principle (FEP)
Minimizes variational free energy $F = \text{Complexity} - \text{Accuracy}$. Under high social uncertainty, agents relinquish autonomous processing and duplicate authoritative nodes to minimize predictive error.

### 2. Meso Level: Bianconi–Barabási Model (Bose–Einstein Condensation)
Models fitness-driven attention allocation. When network fluidity reaches critical temperature, attention non-linearly condenses onto a dominant node.

### 3. Macro Level: Cusp Catastrophe Theory & Critical Slowing Down (CSD)
Models obedience state $x$ on a potential surface governed by anxiety $\alpha$ and peer pressure $\beta$:

$$V(x) = \frac{1}{4}x^4 - \frac{1}{2}\beta x^2 - \alpha x$$

The dynamics evolve via an ensemble Stochastic Differential Equation (SDE):

$$dx_i = \left(\alpha + \beta x_i - x_i^3\right)dt + \sigma dW_t$$

Detects irreversible phase shifts in real time by monitoring CSD precursor signals: variance expansion ($\sigma^2$) and autocorrelation lag-1 ($AR(1) \to 1$).

---

## 🏗️ Polyglot Architecture (Python-Free Stack)

`Hegemonia` utilizes an in-memory autopoietic loop where Julia and R continuously constrain each other, completely bypassing Python runtime overhead.

```text
       [ Bluesky Firehose (AT Protocol) ]
                       │
                       ▼
            [ Stream Harvester (Go) ]
                       │ (32-byte Binary Packets via UDS: /tmp/hegemonia.sock)
                       ▼
          [ State Engine (C# .NET 10) ]
                       │ ──► [ Realtime CSD Engine ]
                       │     (Inter-event Variance & AR(1))
                       ▼ (POSIX Shared Memory: /dev/shm/hegemonia_csd.dat)
          [ Core Math Engine (Julia ✕ R) ]
                       │ ──► [ Autopoietic Loop ]
          ┌────────────┴────────────┐
          ▼                         ▼
   [ MariaDB ]               [ WebGL Dashboard ]
   (Temporal Tables)         (TS / Rspack / Three.js @ ws://0.0.0.0:8081/ws)
```

---

## 🛠️ Technology Stack & IPC Specifications

| Layer | Technology | Key Responsibility | IPC / Interface |
|---|---|---|---|
| **Harvester** | Go 1.26 | Firehose stream parsing & zero-alloc binary encoding | Unix Domain Socket (`/tmp/hegemonia.sock`) |
| **State Buffer**| C# (.NET 10) | Unsafe binary unpack & online CSD calculations | POSIX Shared Memory (`/dev/shm/hegemonia_csd.dat`) |
| **Math Engine** | Julia 1.12 ✕ R 4.x | SDE ensemble solving & Cusp MLE via `RCall.jl` | WebSockets (`ws://0.0.0.0:8081/ws`) |
| **Persistence** | MariaDB | Temporal tables for panel data & state audit logs | MariaDB Native Protocol |
| **Frontend** | TS / Rspack / Three.js | WebGL 3D dynamic potential surface rendering | Client WebSocket Connection |

---

## ⚡ Quick Start

### Prerequisites
* Docker & Docker Compose
* Linux environment (or WSL2 on Windows) for `/dev/shm` shared memory support

### Running via Docker Compose
```bash
# Clone repository
git clone [https://github.com/your-org/hegemonia.git](https://github.com/your-org/hegemonia.git)
cd hegemonia

# Start all polyglot microservices
docker-compose up --build
```
Access the WebGL Dashboard at `http://localhost:3000`.

### Local Development Setup

1. **State Engine (C#)**:
   ```bash
   cd src/state-buffer-csharp/src/Hegemonia.StateEngine
   dotnet run -c Release
   ```
2. **Stream Harvester (Go)**:
   ```bash
   cd src/stream-harvester-go
   go run cmd/main.go
   ```
3. **Math Engine (Julia ✕ R)**:
   ```bash
   cd src/math-engine-juliar/src
   julia --project=. HegemoniaCore.jl
   ```
4. **Web Frontend (TypeScript)**:
   ```bash
   cd src/web-frontend-ts
   npm install
   npm run dev
   ```

---

## 📁 Repository Structure

```text
hegemonia/
├── .github/workflows/    # CI/CD Workflows
├── docs/                 # Mathematical Specifications
├── docker/               # Container Manifests
├── src/
│   ├── stream-harvester-go/# Go Firehose Ingestion & Binary Encoding
│   ├── state-buffer-csharp/# C# Zero-Alloc CSD Ring Buffer
│   ├── math-engine-juliar/ # Julia ✕ R Autopoietic SDE Engine
│   ├── web-frontend-ts/    # TypeScript / Rspack / Three.js WebGL App
│   └── db/                 # MariaDB DDL & Migrations
├── docker-compose.yml
├── LICENSE
└── README.md
```

---

## 📜 License

This project is open-sourced under the [MIT License](LICENSE).
