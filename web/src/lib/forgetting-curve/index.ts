import { addDays } from '../utils/date'
import type { MasteryLevel, ForgettingCurveInterval } from '@/types'

// エビングハウスの忘却曲線に基づく復習間隔
// 習熟度が高いほど、次の復習までの間隔が長くなる
const REVIEW_INTERVALS: Record<MasteryLevel, ForgettingCurveInterval[]> = {
  1: [
    // 習熟度1: まだ覚えていない
    { reviewNumber: 0, intervalDays: 0, description: '初回学習' },
    { reviewNumber: 1, intervalDays: 1, description: '1日後' },
    { reviewNumber: 2, intervalDays: 2, description: '3日後' },
    { reviewNumber: 3, intervalDays: 3, description: '6日後' },
    { reviewNumber: 4, intervalDays: 7, description: '13日後' },
  ],
  2: [
    // 習熟度2: 少し覚えている
    { reviewNumber: 0, intervalDays: 1, description: '1日後' },
    { reviewNumber: 1, intervalDays: 3, description: '4日後' },
    { reviewNumber: 2, intervalDays: 7, description: '11日後' },
    { reviewNumber: 3, intervalDays: 14, description: '25日後' },
  ],
  3: [
    // 習熟度3: まあまあ覚えている
    { reviewNumber: 0, intervalDays: 3, description: '3日後' },
    { reviewNumber: 1, intervalDays: 7, description: '10日後' },
    { reviewNumber: 2, intervalDays: 14, description: '24日後' },
    { reviewNumber: 3, intervalDays: 30, description: '54日後' },
  ],
  4: [
    // 習熟度4: よく覚えている
    { reviewNumber: 0, intervalDays: 7, description: '7日後' },
    { reviewNumber: 1, intervalDays: 14, description: '21日後' },
    { reviewNumber: 2, intervalDays: 30, description: '51日後' },
    { reviewNumber: 3, intervalDays: 60, description: '111日後' },
  ],
  5: [
    // 習熟度5: 完全に覚えている
    { reviewNumber: 0, intervalDays: 14, description: '14日後' },
    { reviewNumber: 1, intervalDays: 30, description: '44日後' },
    { reviewNumber: 2, intervalDays: 60, description: '104日後' },
    { reviewNumber: 3, intervalDays: 120, description: '224日後' },
  ],
}

export function calculateNextReviewDate(
  masteryLevel: MasteryLevel,
  reviewCount: number,
  baseDate: Date = new Date()
): Date {
  const intervals = REVIEW_INTERVALS[masteryLevel]
  const intervalIndex = Math.min(reviewCount, intervals.length - 1)
  const interval = intervals[intervalIndex]

  return addDays(baseDate, interval.intervalDays)
}

export function getReviewIntervalDescription(
  masteryLevel: MasteryLevel,
  reviewCount: number
): string {
  const intervals = REVIEW_INTERVALS[masteryLevel]
  const intervalIndex = Math.min(reviewCount, intervals.length - 1)
  return intervals[intervalIndex].description
}

export function getMasteryLevelLabel(level: MasteryLevel): string {
  const labels: Record<MasteryLevel, string> = {
    1: '未習得',
    2: '少し理解',
    3: 'まあまあ',
    4: 'よく理解',
    5: '完全習得',
  }
  return labels[level]
}

export function getMasteryLevelColor(level: MasteryLevel): string {
  const colors: Record<MasteryLevel, string> = {
    1: 'bg-red-100 text-red-800',
    2: 'bg-orange-100 text-orange-800',
    3: 'bg-yellow-100 text-yellow-800',
    4: 'bg-blue-100 text-blue-800',
    5: 'bg-green-100 text-green-800',
  }
  return colors[level]
}
