# Oboreco プロジェクト進捗状況

最終更新: 2025-11-05

## プロジェクト概要

- **プロジェクト名**: オボレコ(Oboreco)
- **目的**: 忘却曲線で管理する資格取得学習支援ウェブサービス
- **ドメイン**: oboreco.com
- **技術スタック**:
  - Next.js 16.0.1 (TypeScript)
  - Supabase (認証 + DB)
  - Stripe (Web課金)
  - StoreKit 2 (iOS課金 - 未実装)
  - Tailwind CSS 4
  - Vercel (ホスティング)

## 完了した作業

### 1. 環境セットアップ ✅
- [x] Next.jsプロジェクト作成 (pnpm)
- [x] Supabase CLIの初期化
- [x] 必要なパッケージのインストール
  - @supabase/supabase-js
  - @supabase/ssr
  - stripe
  - clsx, tailwind-merge

### 2. 認証機能 ✅
- [x] Supabaseクライアント設定
  - `src/lib/supabase/client.ts` (クライアント側)
  - `src/lib/supabase/server.ts` (サーバー側)
  - `src/lib/supabase/middleware.ts` (認証ミドルウェア)
- [x] Next.js middleware設定 (`src/middleware.ts`)
- [x] ログイン/新規登録ページ (`src/app/auth/login/page.tsx`)
- [x] ダッシュボードページ (`src/app/dashboard/page.tsx`)
- [x] トップページのカスタマイズ (`src/app/page.tsx`)

### 3. プロジェクト構造整備 ✅

#### ディレクトリ構造
```
web/src/
├── app/
│   ├── auth/login/          # 認証ページ
│   ├── dashboard/           # ダッシュボード
│   ├── api/auth/            # APIルート
│   ├── layout.tsx
│   └── page.tsx
├── components/
│   ├── ui/                  # 汎用UIコンポーネント
│   ├── auth/
│   ├── dashboard/
│   └── layouts/
├── lib/
│   ├── supabase/            # Supabaseクライアント
│   ├── utils/               # ユーティリティ関数
│   └── forgetting-curve/    # 忘却曲線ロジック
├── types/                   # TypeScript型定義
└── hooks/                   # カスタムフック
```

#### 型定義
- [x] `types/database.ts` - Supabaseデータベース型定義
- [x] `types/index.ts` - アプリケーション全体の型定義

**主要な型:**
- User, Qualification, StudyMaterial, StudyRecord, ReviewSchedule
- MasteryLevel (1-5の習熟度)
- ForgettingCurveInterval, ReviewResult

#### ユーティリティ関数
- [x] `lib/utils/cn.ts` - Tailwindクラス名マージ
- [x] `lib/utils/date.ts` - 日付フォーマット、相対時間計算
- [x] `lib/forgetting-curve/index.ts` - 忘却曲線アルゴリズム

**忘却曲線の仕様:**
- 5段階の習熟度レベル (1: 未習得 〜 5: 完全習得)
- 習熟度に応じた復習間隔を自動計算
  - 習熟度1: 1日後 → 3日後 → 6日後 → 13日後
  - 習熟度5: 14日後 → 44日後 → 104日後 → 224日後

#### UIコンポーネント
- [x] `components/ui/Button.tsx` - ボタンコンポーネント
- [x] `components/ui/Card.tsx` - カードコンポーネント
- [x] `components/ui/Input.tsx` - 入力フィールド
- [x] `components/ui/Badge.tsx` - バッジ
- [x] `components/ui/index.ts` - エクスポート

### 4. 環境変数設定 ✅
- [x] `.env.local` - Supabase接続情報設定済み
- [x] `.env.example` - テンプレート作成
- [x] `.supabase-token` - Supabase CLIアクセストークン設定

### 5. データベース構築 ✅
- [x] Supabaseマイグレーションファイル作成
  - `supabase/migrations/20251105000000_initial_schema.sql`
- [x] 5つのテーブル作成
  - profiles, qualifications, study_materials, study_records, review_schedules
- [x] RLSポリシー設定 (全テーブル)
- [x] 自動タイムスタンプ更新トリガー
- [x] 新規ユーザー自動プロフィール作成トリガー
- [x] リモートSupabaseプロジェクトへのマイグレーション実行

### 6. ログアウト機能 ✅
- [x] ログアウトAPIルート (`src/app/api/auth/logout/route.ts`)
- [x] ログアウトボタンコンポーネント (`src/components/auth/LogoutButton.tsx`)
- [x] ダッシュボードへの配置
- [x] 動作確認完了

## データベース設計

### テーブル構成
1. **profiles** - ユーザープロフィール
   - Supabase Authと連携
   - id (UUID, PK), email, display_name, avatar_url

2. **qualifications** - 資格情報
   - 資格名、説明、目標日
   - 用途: 複数の資格を並行管理、資格ごとの学習進捗管理

3. **study_materials** - 学習教材
   - 資格に紐づく学習項目

4. **study_records** - 学習記録
   - 学習日時、習熟度(1-5)

5. **review_schedules** - 復習スケジュール
   - 次回復習日、復習回数

## 現在の動作確認

### 動作確認済み
- ✅ 開発サーバー起動 (`pnpm dev`)
- ✅ トップページ表示 (http://localhost:3000)
- ✅ ログイン/新規登録ページ (http://localhost:3000/auth/login)
- ✅ Supabase認証機能
- ✅ ダッシュボードアクセス (認証後)
- ✅ ログアウト機能
- ✅ データベーステーブル作成完了

### URL
- トップ: http://localhost:3000
- ログイン: http://localhost:3000/auth/login
- ダッシュボード: http://localhost:3000/dashboard

## 次のステップ

### Phase 1: データベース構築
1. ✅ **Supabaseマイグレーション作成**
   - ✅ テーブル定義
   - ✅ リレーション設定
   - ✅ Row Level Security (RLS) ポリシー

2. **初期データ投入** (オプション)
   - サンプル資格データ

### Phase 2: コア機能実装
1. **資格管理機能**
   - 資格一覧表示
   - 資格登録/編集/削除
   - 資格詳細ページ

2. **学習教材管理**
   - 教材一覧表示
   - 教材登録/編集/削除

3. **学習記録機能**
   - 学習実施
   - 習熟度入力 (1-5)
   - 次回復習日の自動計算

4. **復習管理機能**
   - 今日の復習一覧
   - 復習実行
   - 復習履歴

5. ✅ **ログアウト機能**
   - ✅ ダッシュボードにログアウトボタン追加
   - ✅ APIルート実装
   - ✅ 動作確認完了

### Phase 3: 課金機能
1. **Stripe統合**
   - サブスクリプションプラン設定
   - チェックアウトフロー
   - Webhook処理

2. **iOS課金準備**
   - StoreKit 2の設計

### Phase 4: デプロイ
1. **Vercelデプロイ**
   - GitHub連携
   - 環境変数設定
   - カスタムドメイン設定 (oboreco.com)

## 技術的な注意点

### Next.js 16の警告
- middleware → proxy への移行推奨 (動作には問題なし)
- 現在のmiddleware実装は動作中

### 開発環境
- Node.js + pnpm
- Supabaseプロジェクト作成済み
- 開発サーバー: http://localhost:3000

## ファイル構成の重要なポイント

- スペースインデント: 2つ (プロジェクトルール)
- セミコロン: 不要 (JavaScriptコードスタイル)
- 言語: HTML lang="ja"
- メタデータ: 日本語対応済み

## 資格管理機能の方針

**資格登録が必要な理由:**
- 複数の資格を並行して勉強する人向け
- 資格ごとに目標日(試験日)を設定
- 資格ごとに学習進捗を分けて管理
- カテゴリやタグで整理

**使用例:**
1. 「基本情報技術者試験」を登録
2. その中で「ネットワーク基礎」「アルゴリズム」などの学習項目を管理
3. 忘却曲線に基づいて自動的に復習スケジュール管理
