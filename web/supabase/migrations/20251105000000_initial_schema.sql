-- Oboreco 初期データベーススキーマ
-- 忘却曲線で管理する資格取得学習支援サービス

-- pgcrypto拡張を有効化 (gen_random_uuid用)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- =====================================
-- 1. プロフィールテーブル
-- =====================================
CREATE TABLE IF NOT EXISTS public.profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT NOT NULL,
  display_name TEXT,
  avatar_url TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- プロフィールのインデックス
CREATE INDEX IF NOT EXISTS profiles_email_idx ON public.profiles(email);

-- プロフィール更新時のトリガー
CREATE OR REPLACE FUNCTION public.handle_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER profiles_updated_at
  BEFORE UPDATE ON public.profiles
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- =====================================
-- 2. 資格テーブル
-- =====================================
CREATE TABLE IF NOT EXISTS public.qualifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  description TEXT,
  target_date DATE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 資格のインデックス
CREATE INDEX IF NOT EXISTS qualifications_user_id_idx ON public.qualifications(user_id);
CREATE INDEX IF NOT EXISTS qualifications_target_date_idx ON public.qualifications(target_date);

-- 資格更新時のトリガー
CREATE TRIGGER qualifications_updated_at
  BEFORE UPDATE ON public.qualifications
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- =====================================
-- 3. 学習教材テーブル
-- =====================================
CREATE TABLE IF NOT EXISTS public.study_materials (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  qualification_id UUID NOT NULL REFERENCES public.qualifications(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  content TEXT,
  order_index INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 学習教材のインデックス
CREATE INDEX IF NOT EXISTS study_materials_qualification_id_idx ON public.study_materials(qualification_id);
CREATE INDEX IF NOT EXISTS study_materials_order_idx ON public.study_materials(qualification_id, order_index);

-- 学習教材更新時のトリガー
CREATE TRIGGER study_materials_updated_at
  BEFORE UPDATE ON public.study_materials
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- =====================================
-- 4. 学習記録テーブル
-- =====================================
CREATE TABLE IF NOT EXISTS public.study_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  material_id UUID NOT NULL REFERENCES public.study_materials(id) ON DELETE CASCADE,
  studied_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  mastery_level INTEGER NOT NULL CHECK (mastery_level >= 1 AND mastery_level <= 5),
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- 学習記録のインデックス
CREATE INDEX IF NOT EXISTS study_records_user_id_idx ON public.study_records(user_id);
CREATE INDEX IF NOT EXISTS study_records_material_id_idx ON public.study_records(material_id);
CREATE INDEX IF NOT EXISTS study_records_studied_at_idx ON public.study_records(studied_at DESC);

-- =====================================
-- 5. 復習スケジュールテーブル
-- =====================================
CREATE TABLE IF NOT EXISTS public.review_schedules (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
  material_id UUID NOT NULL REFERENCES public.study_materials(id) ON DELETE CASCADE,
  next_review_at TIMESTAMPTZ NOT NULL,
  review_count INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, material_id)
);

-- 復習スケジュールのインデックス
CREATE INDEX IF NOT EXISTS review_schedules_user_id_idx ON public.review_schedules(user_id);
CREATE INDEX IF NOT EXISTS review_schedules_material_id_idx ON public.review_schedules(material_id);
CREATE INDEX IF NOT EXISTS review_schedules_next_review_at_idx ON public.review_schedules(next_review_at);
CREATE INDEX IF NOT EXISTS review_schedules_user_next_review_idx ON public.review_schedules(user_id, next_review_at);

-- 復習スケジュール更新時のトリガー
CREATE TRIGGER review_schedules_updated_at
  BEFORE UPDATE ON public.review_schedules
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_updated_at();

-- =====================================
-- Row Level Security (RLS) ポリシー
-- =====================================

-- RLSを有効化
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.qualifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.study_materials ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.study_records ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.review_schedules ENABLE ROW LEVEL SECURITY;

-- =====================================
-- プロフィールのRLSポリシー
-- =====================================

-- 自分のプロフィールは参照可能
CREATE POLICY "Users can view own profile"
  ON public.profiles
  FOR SELECT
  USING (auth.uid() = id);

-- 自分のプロフィールは更新可能
CREATE POLICY "Users can update own profile"
  ON public.profiles
  FOR UPDATE
  USING (auth.uid() = id);

-- 新規ユーザーのプロフィールを自動作成
CREATE POLICY "Users can insert own profile"
  ON public.profiles
  FOR INSERT
  WITH CHECK (auth.uid() = id);

-- =====================================
-- 資格のRLSポリシー
-- =====================================

-- 自分の資格のみ参照可能
CREATE POLICY "Users can view own qualifications"
  ON public.qualifications
  FOR SELECT
  USING (auth.uid() = user_id);

-- 自分の資格を作成可能
CREATE POLICY "Users can create own qualifications"
  ON public.qualifications
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- 自分の資格を更新可能
CREATE POLICY "Users can update own qualifications"
  ON public.qualifications
  FOR UPDATE
  USING (auth.uid() = user_id);

-- 自分の資格を削除可能
CREATE POLICY "Users can delete own qualifications"
  ON public.qualifications
  FOR DELETE
  USING (auth.uid() = user_id);

-- =====================================
-- 学習教材のRLSポリシー
-- =====================================

-- 自分の資格に紐づく教材のみ参照可能
CREATE POLICY "Users can view own study materials"
  ON public.study_materials
  FOR SELECT
  USING (
    EXISTS (
      SELECT 1 FROM public.qualifications
      WHERE qualifications.id = study_materials.qualification_id
      AND qualifications.user_id = auth.uid()
    )
  );

-- 自分の資格に紐づく教材を作成可能
CREATE POLICY "Users can create own study materials"
  ON public.study_materials
  FOR INSERT
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.qualifications
      WHERE qualifications.id = study_materials.qualification_id
      AND qualifications.user_id = auth.uid()
    )
  );

-- 自分の資格に紐づく教材を更新可能
CREATE POLICY "Users can update own study materials"
  ON public.study_materials
  FOR UPDATE
  USING (
    EXISTS (
      SELECT 1 FROM public.qualifications
      WHERE qualifications.id = study_materials.qualification_id
      AND qualifications.user_id = auth.uid()
    )
  );

-- 自分の資格に紐づく教材を削除可能
CREATE POLICY "Users can delete own study materials"
  ON public.study_materials
  FOR DELETE
  USING (
    EXISTS (
      SELECT 1 FROM public.qualifications
      WHERE qualifications.id = study_materials.qualification_id
      AND qualifications.user_id = auth.uid()
    )
  );

-- =====================================
-- 学習記録のRLSポリシー
-- =====================================

-- 自分の学習記録のみ参照可能
CREATE POLICY "Users can view own study records"
  ON public.study_records
  FOR SELECT
  USING (auth.uid() = user_id);

-- 自分の学習記録を作成可能
CREATE POLICY "Users can create own study records"
  ON public.study_records
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- 自分の学習記録を更新可能
CREATE POLICY "Users can update own study records"
  ON public.study_records
  FOR UPDATE
  USING (auth.uid() = user_id);

-- 自分の学習記録を削除可能
CREATE POLICY "Users can delete own study records"
  ON public.study_records
  FOR DELETE
  USING (auth.uid() = user_id);

-- =====================================
-- 復習スケジュールのRLSポリシー
-- =====================================

-- 自分の復習スケジュールのみ参照可能
CREATE POLICY "Users can view own review schedules"
  ON public.review_schedules
  FOR SELECT
  USING (auth.uid() = user_id);

-- 自分の復習スケジュールを作成可能
CREATE POLICY "Users can create own review schedules"
  ON public.review_schedules
  FOR INSERT
  WITH CHECK (auth.uid() = user_id);

-- 自分の復習スケジュールを更新可能
CREATE POLICY "Users can update own review schedules"
  ON public.review_schedules
  FOR UPDATE
  USING (auth.uid() = user_id);

-- 自分の復習スケジュールを削除可能
CREATE POLICY "Users can delete own review schedules"
  ON public.review_schedules
  FOR DELETE
  USING (auth.uid() = user_id);

-- =====================================
-- 新規ユーザー登録時のトリガー
-- =====================================

-- 認証ユーザー作成時に自動的にプロフィールを作成
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.profiles (id, email, display_name)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'display_name', split_part(NEW.email, '@', 1))
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- auth.usersテーブルへのトリガー設定
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();
