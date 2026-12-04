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
Vue 3 / TypeScript / Vite / Cloudflare Workers / D1 / Workers AI（任意）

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
再利用条件は未確定です。LICENSE ファイルが追加されるまでは、MIT 等のオープンソースライセンスが適用されると解釈しないでください。問題データや外部コーパスには、コードとは別の利用条件が適用される場合があります。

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
Vue 3, TypeScript, Vite, Cloudflare Workers, D1, and optional Workers AI.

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
Reuse terms have not yet been selected. Do not assume an MIT or other open-source license applies until a LICENSE file is added. Question banks and third-party corpora may have separate usage terms from the source code.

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
Vue 3、TypeScript、Vite、Cloudflare Workers、D1，以及可选的 Workers AI。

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

本ソフトウェアは MIT License の下で公開されています。詳細はリポジトリの LICENSE を参照してください。第三者の素材・データには別途ライセンスが適用される場合があります。

This software is released under the MIT License. See LICENSE for details. Third-party assets and datasets may be subject to separate terms.

本项目采用 MIT License，详情请查看仓库中的 LICENSE 文件。第三方素材和数据可能适用独立的授权条件。
