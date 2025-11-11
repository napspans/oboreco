// Supabaseデータベース型定義

export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export interface Database {
  public: {
    Tables: {
      profiles: {
        Row: {
          id: string
          email: string
          display_name: string | null
          avatar_url: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id: string
          email: string
          display_name?: string | null
          avatar_url?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          email?: string
          display_name?: string | null
          avatar_url?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      qualifications: {
        Row: {
          id: string
          user_id: string
          name: string
          description: string | null
          target_date: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          user_id: string
          name: string
          description?: string | null
          target_date?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          user_id?: string
          name?: string
          description?: string | null
          target_date?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      study_materials: {
        Row: {
          id: string
          qualification_id: string
          title: string
          content: string | null
          order_index: number
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          qualification_id: string
          title: string
          content?: string | null
          order_index?: number
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          qualification_id?: string
          title?: string
          content?: string | null
          order_index?: number
          created_at?: string
          updated_at?: string
        }
      }
      study_records: {
        Row: {
          id: string
          user_id: string
          material_id: string
          studied_at: string
          mastery_level: number
          created_at: string
        }
        Insert: {
          id?: string
          user_id: string
          material_id: string
          studied_at?: string
          mastery_level?: number
          created_at?: string
        }
        Update: {
          id?: string
          user_id?: string
          material_id?: string
          studied_at?: string
          mastery_level?: number
          created_at?: string
        }
      }
      review_schedules: {
        Row: {
          id: string
          user_id: string
          material_id: string
          next_review_at: string
          review_count: number
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          user_id: string
          material_id: string
          next_review_at: string
          review_count?: number
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          user_id?: string
          material_id?: string
          next_review_at?: string
          review_count?: number
          created_at?: string
          updated_at?: string
        }
      }
    }
  }
}
