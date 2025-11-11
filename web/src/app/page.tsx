import Link from "next/link"

export default function Home() {
  return (
    <div className="flex min-h-screen items-center justify-center bg-gradient-to-br from-blue-50 to-indigo-100">
      <main className="w-full max-w-4xl px-8 py-16 text-center">
        <h1 className="text-6xl font-bold text-gray-900">
          Oboreco
        </h1>
        <p className="mt-6 text-xl text-gray-600">
          忘却曲線で管理する資格取得学習支援サービス
        </p>

        <div className="mt-12 space-y-4">
          <div className="rounded-lg bg-white p-8 shadow-lg">
            <h2 className="text-2xl font-semibold text-gray-800">
              効率的な学習をサポート
            </h2>
            <p className="mt-4 text-gray-600">
              エビングハウスの忘却曲線理論に基づいた最適な復習タイミングで、
              効率的な資格試験対策が可能です。
            </p>
          </div>
        </div>

        <div className="mt-12 flex flex-col gap-4 sm:flex-row sm:justify-center">
          <Link
            href="/auth/login"
            className="rounded-full bg-blue-600 px-8 py-3 text-lg font-medium text-white transition-colors hover:bg-blue-700"
          >
            始める
          </Link>
          <Link
            href="/dashboard"
            className="rounded-full border border-gray-300 bg-white px-8 py-3 text-lg font-medium text-gray-700 transition-colors hover:bg-gray-50"
          >
            ダッシュボード
          </Link>
        </div>

        <div className="mt-16 text-sm text-gray-500">
          <p>開発環境セットアップ完了 ✅</p>
          <p className="mt-2">Next.js + Supabase + Stripe</p>
        </div>
      </main>
    </div>
  )
}
