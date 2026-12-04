# 知学 | IT Study & Language Learning Platform

<p align="center">
  <strong>IT 資格試験と日本語・英語学習を、ひとつの場所で。</strong><br>
  <em>One platform for IT certification practice and language learning.</em>
</p>

<p align="center">
  <a href="#日本語">日本語</a> · <a href="#english">English</a> · <a href="#简体中文">简体中文</a>
</p>

---

## 日本語

知学は、IT 資格試験の学習と日本語・英語の語学学習をまとめた、モバイルファーストの学習 PWA です。

### 主な機能
- 情報セキュリティマネジメント（SG）試験の学習
- 基本情報技術者（FE）試験の学習
- 公式公開問題・サンプル問題・独自作成問題の出典区分
- 練習、解説、苦手問題、習熟度、時間制限付き模擬試験
- 日本語・英語の例文カード、語彙・文法学習、復習計画
- 日本語・英語・中国語の辞書機能
- 発音、ブックマーク、学習進捗の同期（設定時）

### 技術スタック
- **フロントエンド：** Vue 3、TypeScript、Vite。
- **静的ファイル配信：Cloudflare Workers Static Assets。** `dist/` の HTML / CSS / JavaScript などを配信します。Static Assets は API を実行するバックエンドではありません。
- **バックエンド：Cloudflare Workers。** `worker/index.ts` が API、認証、学習データ処理を実行します。API リクエスト（`/api/*`）は Worker に渡し、それ以外の静的ファイルは Assets binding から配信します。
- **データ：** Cloudflare D1（学習履歴、問題、語彙など）。現在の Wrangler 設定では、このアプリに R2 binding はありません。
- **AI：** Cloudflare Workers AI binding。モデル名と翻訳プロバイダーは下記を参照してください。
- **アプリ間通信：** HomeFlow と文書助手への Cloudflare Service Bindings。
- **ビルド・型検査：** Vite、TypeScript、Vue TypeScript Checker、Wrangler。

### AI モデル・翻訳・外部データ
- **Cloudflare Workers AI：** `@cf/meta/llama-3.1-8b-instruct-fp8` はユーザーが明示的に要求した辞書 AI 解説に使用します（アプリ側で日本時間 1 日 20 回に制限）。
- **Cloudflare Workers AI：** `@cf/meta/m2m100-1.2b` は辞書の三言語翻訳と解説翻訳のフォールバックに使用します。
- **翻訳サービス：** 設定済みの場合は Google Apps Script `LanguageApp.translate` を優先し、利用できない場合は MyMemory / Google の公開翻訳エンドポイントを順に試し、最後に M2M100 を利用します。外部翻訳へ送信される文章の範囲と各サービスの規約を確認してください。
- **辞書・学習データ：** 萌典（中国語の読み・品詞メタデータ）、Tatoeba（例文）、Kanjium（日本語アクセント情報）などを利用します。各データのライセンスはソースコードの MIT と別です。

### 認証・シングルサインオン（SSO）
- HomeFlow を中央 ID として OAuth 2.0 Authorization Code + PKCE（S256）で連携します。サーバー側 Service Binding を通じて HomeFlow のユーザー ID・家庭 ID・role を検証します。
- 既存の単一ユーザー用パスワードログインも残っています。SSO は個人の学習履歴や保存データを無条件に共有する仕組みではなく、エンドポイントごとに actor と権限を検証します。
- HomeFlow の SSO status API は identity-only の状態を返します。**SSO だけで全学習データへの包括的アクセスが付与されるわけではありません。**

### ローカル開発
必要環境: Node.js 22.x、Python 3.8 以上

```bash
nvm use 22
npm ci
npm run check:local
npm run dev
```

### セルフホストについて
現在の Wrangler 設定には作者の D1 と HomeFlow・文書助手との Service Binding が含まれます。**そのままデプロイしないでください。** 自分の Cloudflare アカウントで Worker と D1 を作成し、データベース ID、認証 Secret、Google Apps Script 翻訳設定、Service Binding を自分用に置き換えてください。単独利用では他サービスへの連携を無効化してください。Google Apps Script を使う場合は、自分の Google アカウントで独立したスクリプトを作成し、共有 Secret を自分で生成してください。Secret を Git に保存しないでください。

### コンテンツとデータの取り扱い
- 問題の出典（公式公開問題、サンプル、改変、独自作成）を区別してください。
- 非公開問題や第三者の著作物を、公式問題として掲載しないでください。
- 学習者の回答、成績、単語帳、認証情報を公開しないでください。
- Google 翻訳や AI などの外部サービスへ送信するデータと利用条件を確認してください。

### ライセンス
本ソフトウェアは MIT License の下で公開されています。詳細はリポジトリの LICENSE を参照してください。第三者の素材・データには別途ライセンスが適用される場合があります。

---

## English

知学 (Zhixue) is a mobile-first learning PWA that combines IT certification preparation with Japanese and English language learning.

### Features
- Information Security Management (SG) exam practice
- Fundamental Information Technology Engineer (FE) exam practice
- Clear source labels for official public questions, sample questions, adapted questions, and original content
- Practice, explanations, weak-question review, mastery tracking, and timed mock exams
- Japanese and English sentence cards, vocabulary, grammar, and review plans
- Japanese-English-Chinese dictionary features
- Pronunciation, bookmarks, and synchronized learning progress when configured

### Tech stack
- **Frontend:** Vue 3, TypeScript, and Vite.
- **Static file delivery — Cloudflare Workers Static Assets:** serves the built HTML, CSS, JavaScript, and other files from `dist/`. Static Assets is not the backend API runtime.
- **Backend — Cloudflare Workers:** `worker/index.ts` handles APIs, authentication, and study-data operations. API requests (`/api/*`) are routed to the Worker; other static files are served through the Assets binding.
- **Data:** Cloudflare D1 for learning history, questions, vocabulary, and related records. The current Wrangler configuration does not bind R2 to this app.
- **AI:** Cloudflare Workers AI binding. See the model and translation-provider section below.
- **App-to-app communication:** Cloudflare Service Bindings to HomeFlow and the document assistant.
- **Build and type checking:** Vite, TypeScript, Vue TypeScript Checker, and Wrangler.

### AI models, translation, and external data
- **Cloudflare Workers AI:** `@cf/meta/llama-3.1-8b-instruct-fp8` generates dictionary explanations only when explicitly requested by the user. The application enforces a limit of 20 requests per Japan-calendar day.
- **Cloudflare Workers AI:** `@cf/meta/m2m100-1.2b` provides multilingual dictionary translation and a fallback for explanation translation.
- **Translation services:** When configured, Google Apps Script `LanguageApp.translate` is preferred. If unavailable, the app tries MyMemory and a public Google translation endpoint, then falls back to M2M100. Review each provider's terms and the text sent to external services.
- **Dictionary and learning data:** Moedict (Chinese pronunciation/part-of-speech metadata), Tatoeba (example sentences), and Kanjium (Japanese pitch-accent data), among others. Their licenses are separate from this repository's MIT license.

### Authentication and single sign-on (SSO)
- HomeFlow is used as the central identity provider through OAuth 2.0 Authorization Code + PKCE (S256). The server verifies the HomeFlow user ID, household ID, and role through a Service Binding.
- The existing single-user password login remains available. SSO does not automatically merge or share personal learning history; each endpoint verifies the actor and its permitted scope.
- The HomeFlow SSO status endpoint describes an identity-only integration. **SSO alone does not grant blanket access to all learning data.**

### Local development
Requirements: Node.js 22.x and Python 3.8+.

```bash
nvm use 22
npm ci
npm run check:local
npm run dev
```

### Self-hosting
The current Wrangler configuration includes the author's D1 database and Service Bindings to HomeFlow and the document assistant. **Do not deploy it as-is.** Create your own Cloudflare Worker and D1 database, then replace the database ID, authentication secrets, Google Apps Script translation settings, and all Service Bindings. Disable integrations with other services for standalone use. If you enable Google Apps Script, create a separate script under your own Google account and generate your own shared secret. Never store secrets in Git.

### Content and data
- Keep source labels clear: official public questions, samples, adapted questions, and original content.
- Do not present non-public questions or third-party copyrighted material as official questions.
- Never publish learner answers, scores, vocabulary lists, or credentials.
- Review the data scope and terms before using external translation or AI services.

### License
本ソフトウェアは MIT License の下で公開されています。詳細はリポジトリの LICENSE を参照してください。第三者の素材・データには別途ライセンスが適用される場合があります。

---

## 简体中文

知学是一款移动优先的学习 PWA，将 IT 资格考试备考与日语、英语学习整合在同一个平台。

### 主要功能
- 信息安全管理考试（SG）练习
- 基本信息技术者考试（FE）练习
- 区分官方公开题、样题、改编题和原创题
- 练习、解析、错题复习、掌握度追踪和限时模拟考试
- 日语、英语例句卡片，词汇、语法和复习计划
- 日英中三语词典
- 发音、收藏和学习进度同步（完成配置后）

### 技术栈
- **前端：** Vue 3、TypeScript、Vite。
- **静态文件托管：Cloudflare Workers Static Assets。** 提供 `dist/` 中构建好的 HTML、CSS、JavaScript 等文件；Static Assets 本身不是后端 API 运行环境。
- **后端：Cloudflare Workers。** `worker/index.ts` 负责 API、身份认证和学习数据处理。请求路径为 `/api/*` 时交给 Worker，其余静态文件由 Assets binding 提供。
- **数据存储：** Cloudflare D1，用于学习记录、题库、词汇等。当前 Wrangler 配置没有为该应用绑定 R2。
- **AI：** Cloudflare Workers AI binding；具体模型和翻译服务见下方章节。
- **平台间通信：** 通过 Cloudflare Service Bindings 连接 HomeFlow 和文书助手。
- **构建与类型检查：** Vite、TypeScript、Vue TypeScript Checker、Wrangler。

### AI 模型、翻译服务与外部数据
- **Cloudflare Workers AI：** `@cf/meta/llama-3.1-8b-instruct-fp8` 用于用户主动请求的词典 AI 解释；应用层限制为日本时间每天最多 20 次。
- **Cloudflare Workers AI：** `@cf/meta/m2m100-1.2b` 用于多语言词典翻译，以及解析翻译的备用方案。
- **翻译服务：** 完成配置时优先使用 Google Apps Script 的 `LanguageApp.translate`；不可用时依次尝试 MyMemory、Google 公开翻译接口，最后回退到 M2M100。使用前应确认各服务条款及发送的文本范围。
- **词典和学习数据：** 使用萌典（中文读音/词性元数据）、Tatoeba（例句语料）、Kanjium（日语音调数据）等。它们各自的授权与本仓库 MIT 许可证相互独立。

### 身份认证与单点登录（SSO）
- 通过 OAuth 2.0 Authorization Code + PKCE（S256）将 HomeFlow 作为中央身份提供方；服务器经 Service Binding 验证 HomeFlow 用户 ID、家庭 ID 和角色。
- 原有的单用户密码登录仍然保留。SSO 不会自动合并或共享个人学习历史；每个 API 端点仍需独立验证用户身份和权限范围。
- HomeFlow SSO 状态接口描述的是身份层联动。**仅完成 SSO 不代表自动获得全部学习数据的访问权限。**

### 本地开发
需要 Node.js 22.x 和 Python 3.8 以上。

```bash
nvm use 22
npm ci
npm run check:local
npm run dev
```

### 独立部署
当前 Wrangler 配置包含作者自己的 D1，以及连接 HomeFlow 和文书助手的 Service Binding。**不能直接使用当前配置部署。** 请使用自己的 Cloudflare 账号创建 Worker 和 D1，替换数据库 ID、认证 Secret、Google Apps Script 翻译配置和全部 Service Binding。独立使用时关闭其他服务的联动。如果启用 Google Apps Script，请用自己的 Google 账号创建独立脚本，并自行生成共享 Secret。不要把 Secret 提交到 Git。

### 内容与数据
- 明确标注官方公开题、样题、改编题和原创题的来源。
- 不要将未公开试题或第三方版权内容冒充官方真题。
- 不要公开学习者的答题、成绩、生词本或登录凭证。
- 使用外部翻译或 AI 服务前，确认发送的数据范围和服务条款。

### 许可证

本项目采用 MIT License，详情请查看仓库中的 LICENSE 文件。第三方素材和数据可能适用独立的授权条件。


## 四つのアプリの構成と連携

知学は学習記録・問題集・語彙・復習状態を独立管理します。HomeFlow SSO は本人確認用であり、文書助手からの語彙同期は署名検証・重複防止などの条件を満たした場合に限られます。

```mermaid
flowchart TD
  HF["HomeFlow<br/>中央 ID・家庭・タスク"]
  KB["家計簿<br/>取引・カード・資産"]
  DA["日本生活文書アシスタント<br/>文書・OCR・翻訳・Google"]
  ZX["知学<br/>学習・問題集・語彙"]
  HF -->|OAuth 2.0 + PKCE / SSO| KB
  HF -->|OAuth 2.0 + PKCE / SSO| DA
  HF -->|OAuth 2.0 + PKCE / SSO| ZX
  KB -->|許可された読み取り専用データ| HF
  DA -->|署名付き API / 対応機能のみ| HF
  DA -->|単語・例文同期 / 対応機能のみ| ZX
```

### データとセキュリティの境界
- 各アプリは独立した Worker / D1 / R2 と業務データを持ち、データベースを直接共有しません。連携は認証済み API、Cloudflare Service Binding、署名付きリクエストなど、個別に設定された経路を使用します。
- SSO は OAuth 2.0 Authorization Code + PKCE（S256）による独自の本人確認連携です。汎用 OIDC（ID Token / JWKS）ではありません。Google OAuth は別の認可フローです。
- SSO でログインできても、帳簿・文書・学習データへのアクセス権が自動付与されるわけではありません。各アプリが自分のセッション、ロール、データ権限を検証します。
- 家計簿の SSO 応答は `ledger_access: false` を明示します。HomeFlow での表示連携は読み取り専用で、家計簿の書き込み権限とは別です。
- 連携機能には対応する Service Binding、client 登録、環境変数 / Secret、機能フラグが必要です。コードが存在するだけで、任意のセルフホスト環境ですぐに連携するわけではありません。
- 各アプリを単独でセルフホストする場合、不要な連携を無効化し、自分の Cloudflare リソースと Secret を設定してください。

## Architecture and integration across the four apps

Zhixue independently manages study records, question banks, vocabulary, and review progress. HomeFlow SSO is for identity verification; vocabulary sync from the document assistant is conditional on signature validation and duplicate protection.

```mermaid
flowchart TD
  HF["HomeFlow<br/>Identity / household / tasks"]
  KB["Kakeibo<br/>Transactions / cards / assets"]
  DA["JP Document Assistant<br/>Documents / OCR / translation / Google"]
  ZX["Zhixue<br/>Study / questions / vocabulary"]
  HF -->|OAuth 2.0 + PKCE / SSO| KB
  HF -->|OAuth 2.0 + PKCE / SSO| DA
  HF -->|OAuth 2.0 + PKCE / SSO| ZX
  KB -->|Permitted read-only data| HF
  DA -->|Signed API / when enabled| HF
  DA -->|Vocabulary and examples / when enabled| ZX
```

### Data and security boundaries
- Each app owns its Worker, D1/R2 storage, and business data. They do not share databases directly. Integrations use separately configured authenticated APIs, Cloudflare Service Bindings, or signed requests.
- SSO is a custom identity flow based on OAuth 2.0 Authorization Code + PKCE (S256), not a general-purpose OIDC provider (no ID Token or JWKS). Google OAuth is a separate authorization flow.
- Signing in does not automatically grant access to ledger, document, or study data. Each app validates its own session, role, and data permissions.
- Kakeibo's SSO response explicitly sets `ledger_access: false`. HomeFlow's bookkeeping view is read-only and does not grant write access to Kakeibo.
- Integrations require the relevant Service Bindings, registered clients, environment variables/secrets, and feature flags. The presence of code alone does not make integrations active in an arbitrary self-hosted deployment.
- Disable unused integrations and configure your own Cloudflare resources and secrets when self-hosting an app independently.

## 四个平台的架构与联动

知学独立管理学习记录、题库、词汇和复习进度。HomeFlow SSO 仅用于身份验证；文书助手同步词汇时还必须通过签名验证和去重等检查。

```mermaid
flowchart TD
  HF["HomeFlow<br/>统一身份 / 家庭 / 任务"]
  KB["家计簿<br/>交易 / 卡片 / 资产"]
  DA["日本生活文书助手<br/>文书 / OCR / 翻译 / Google"]
  ZX["知学<br/>学习 / 题库 / 词汇"]
  HF -->|OAuth 2.0 + PKCE / SSO| KB
  HF -->|OAuth 2.0 + PKCE / SSO| DA
  HF -->|OAuth 2.0 + PKCE / SSO| ZX
  KB -->|获准的只读数据| HF
  DA -->|签名 API / 启用后| HF
  DA -->|单词和例句同步 / 启用后| ZX
```

### 数据与安全边界
- 每个平台拥有独立的 Worker、D1/R2 和业务数据，不直接共用数据库。平台间通过单独配置的认证 API、Cloudflare Service Binding 或签名请求通信。
- SSO 使用 OAuth 2.0 Authorization Code + PKCE（S256）实现定制身份验证，并非通用 OIDC（不提供 ID Token / JWKS）。Google OAuth 是另一套独立授权流程。
- SSO 登录成功不代表自动获得账本、文书或学习数据权限；每个平台仍需验证自己的会话、角色和数据访问权限。
- 家计簿的 SSO 响应明确返回 `ledger_access: false`。HomeFlow 中的家计簿数据联动是只读的，不会授予家计簿写入权限。
- 联动需要正确配置 Service Binding、客户端登记、环境变量 / Secret 和功能开关。代码中存在接口，不代表任意自部署环境已自动启用。
- 单独自部署某个平台时，应关闭不需要的联动，并替换为自己的 Cloudflare 资源和 Secret。
