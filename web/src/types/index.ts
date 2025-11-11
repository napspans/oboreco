// アプリケーション全体の型定義

export interface User {
  id: string
  email: string
  displayName: string | null
  avatarUrl: string | null
}

export interface Qualification {
  id: string
  userId: string
  name: string
  description: string | null
  targetDate: string | null
  createdAt: string
  updatedAt: string
}

export interface StudyMaterial {
  id: string
  qualificationId: string
  title: string
  content: string | null
  orderIndex: number
  createdAt: string
  updatedAt: string
}

export interface StudyRecord {
  id: string
  userId: string
  materialId: string
  studiedAt: string
  masteryLevel: number
  createdAt: string
}

export interface ReviewSchedule {
  id: string
  userId: string
  materialId: string
  nextReviewAt: string
  reviewCount: number
  createdAt: string
  updatedAt: string
}

// 忘却曲線関連の型
export interface ForgettingCurveInterval {
  reviewNumber: number
  intervalDays: number
  description: string
}

export type MasteryLevel = 1 | 2 | 3 | 4 | 5

export interface ReviewResult {
  materialId: string
  masteryLevel: MasteryLevel
  nextReviewDate: Date
}
