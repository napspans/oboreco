import { type ClassValue, clsx } from 'clsx'
import { twMerge } from 'tailwind-merge'

// TailwindCSSのクラス名をマージするユーティリティ
export function cn(...inputs: ClassValue[]) {
  return twMerge(clsx(inputs))
}
