# Rule 03: Single-Source Multi-Client Contract & Sibling Wiring

> Maintain ONE canonical OpenAPI 3.1 or ConnectRPC Protobuf contract per backend service so web, mobile, desktop, and AI agent kits stay strictly in sync without hand-coded DTO drift.

## 1. Canonical Contract Emission
Every backend must auto-emit its machine-readable contract directly from validated route schemas:
- **TypeScript:** **Hono** (`@hono/zod-openapi`), **oRPC**, or **tRPC + `trpc-openapi`** -> OpenAPI 3.1 JSON + generated SDKs
- **Python:** **FastAPI** (Pydantic v2 native OpenAPI 3.1 schema)
- **Go:** **`chi` + `Huma`** or **ConnectRPC** (`buf` Protobuf)
- **Rust:** **`axum` + `utoipa`** or **ConnectRPC / Tonic**

Never hand-edit generated client types; regenerate client artifacts from CI/build scripts whenever backend route schemas change.

## 2. Target SDK Codegen per Sibling Workflow Kit

| Sibling Workflow Folder | Client Platform Stack | Canonical Client Generation Target |
| --- | --- | --- |
| **`web/`** | React / Next.js / TypeScript | **`@hey-api/openapi-ts`** (with Zod/fetch plugin) or **oRPC** client + **TanStack Query** |
| **`apple/`** | iOS / iPadOS / macOS / watchOS (`Swift 6`) | **Swift OpenAPI Generator** (`apple/swift-openapi-generator`) or **ConnectRPC Swift** (`connect-swift`) |
| **`android-app/`** | Kotlin + Jetpack Compose | **Kotlin OpenAPI Generator** (`openapi-generator` `kotlin` / Ktor / Retrofit) or **ConnectRPC Kotlin** (`connect-kotlin`) |
| **`windows/` & `linux/`** | Tauri / Rust / .NET (`WinUI 3` / `Avalonia`) | Rust **`progenitor` / OpenAPI generator** (Tauri/Rust), C# **Kiota** (`.NET`), or **ConnectRPC** |
| **`chatbot/` & `harness/`** | AI Enterprise Bot & Agent Runtime | Shared **PostgreSQL + RLS** + **`pgvector` / `pgvectorscale`** + **ParadeDB `pg_search` (BM25 + RRF)** + durable workflows (**Trigger.dev / Inngest / DBOS / Restate**) + **OTel collector** |

## 3. Backward Compatibility Gate
- Enforce API schema diffing in CI (`oasdiff` / `buf breaking`) so breaking field removals, required-parameter additions, or response type changes require explicit API versioning (`/v1` -> `/v2`) or expand-and-contract transitions.
- Expose consistent structured problem details (`application/problem+json`, RFC 9457) across all routes for clean cross-client error handling.
