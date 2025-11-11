import { createClient } from '@/lib/supabase/server'
import { redirect } from 'next/navigation'
import { LogoutButton } from '@/components/auth/LogoutButton'

export default async function DashboardPage() {
  const supabase = await createClient()

  const { data: { user }, error } = await supabase.auth.getUser()

  if (error || !user) {
    redirect('/auth/login')
  }

  return (
    <div className="min-h-screen bg-gray-50">
      <div className="mx-auto max-w-7xl px-4 py-8">
        <div className="mb-4 flex items-center justify-between">
          <h1 className="text-2xl font-bold text-gray-900">
            ダッシュボード
          </h1>
          <LogoutButton />
        </div>
        <div className="rounded-lg bg-white p-6 shadow">
          <p className="text-gray-600">
            ようこそ、{user.email} さん!
          </p>
          <div className="mt-6">
            <p className="text-sm text-green-600">
              ✅ Supabase認証が正常に動作しています
            </p>
          </div>
        </div>
      </div>
    </div>
  )
}
