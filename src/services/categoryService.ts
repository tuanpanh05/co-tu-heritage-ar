import { getSupabase } from '../lib/supabase';

export interface CategoryRecord {
  id: string;
  slug: string;
  name_vi: string;
  name_en: string;
  description_vi?: string | null;
  description_en?: string | null;
  display_order: number;
  created_at?: string;
  updated_at?: string;
}

const CACHE_KEY = 'cotu_categories_cache_v1';

function readCache(): CategoryRecord[] {
  if (typeof window === 'undefined') return [];
  try {
    const raw = window.localStorage.getItem(CACHE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      if (Array.isArray(parsed)) return parsed as CategoryRecord[];
    }
  } catch {
    // ignore
  }
  return [];
}

function writeCache(items: CategoryRecord[]): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(CACHE_KEY, JSON.stringify(items));
  } catch {
    // ignore
  }
}

let memoryCache: CategoryRecord[] = readCache();

export const categoryService = {
  getCached(): CategoryRecord[] {
    return memoryCache;
  },

  async getAll(): Promise<CategoryRecord[]> {
    const supabase = getSupabase();
    if (!supabase) {
      return memoryCache;
    }

    try {
      const { data, error } = await supabase
        .from('artifact_categories')
        .select('*')
        .order('display_order', { ascending: true });

      if (error || !data) {
        if (error) console.warn('[categoryService] Supabase query notice:', error.message);
        return memoryCache;
      }

      const mapped = data as CategoryRecord[];
      memoryCache = mapped;
      writeCache(mapped);
      return mapped;
    } catch (err) {
      console.warn('[categoryService] Network error:', err);
      return memoryCache;
    }
  },

  async getBySlug(slug: string): Promise<CategoryRecord | null> {
    const categories = await this.getAll();
    return categories.find((c) => c.slug === slug) || null;
  },

  async create(category: Omit<CategoryRecord, 'id' | 'created_at' | 'updated_at'>): Promise<CategoryRecord | null> {
    const supabase = getSupabase();
    if (!supabase) throw new Error('Supabase client not configured');

    const { data, error } = await supabase
      .from('artifact_categories')
      .insert([category])
      .select()
      .single();

    if (error) {
      console.error('[categoryService] Error creating category:', error);
      throw error;
    }
    return data as CategoryRecord;
  },

  async update(id: string, updates: Partial<CategoryRecord>): Promise<CategoryRecord | null> {
    const supabase = getSupabase();
    if (!supabase) throw new Error('Supabase client not configured');

    const { data, error } = await supabase
      .from('artifact_categories')
      .update(updates)
      .eq('id', id)
      .select()
      .single();

    if (error) {
      console.error('[categoryService] Error updating category:', error);
      throw error;
    }
    return data as CategoryRecord;
  },

  async getCategoryWithCounts(): Promise<Array<CategoryRecord & { artifactCount: number }>> {
    const categories = await this.getAll();
    const supabase = getSupabase();
    if (!supabase) {
      return categories.map((c) => ({ ...c, artifactCount: 0 }));
    }

    try {
      const { data: artifacts } = await supabase.from('artifacts').select('category_id');
      const countMap: Record<string, number> = {};
      (artifacts || []).forEach((a: any) => {
        if (a.category_id) {
          countMap[a.category_id] = (countMap[a.category_id] || 0) + 1;
        }
      });

      return categories.map((c) => ({
        ...c,
        artifactCount: countMap[c.id] || 0
      }));
    } catch {
      return categories.map((c) => ({ ...c, artifactCount: 0 }));
    }
  },

  async delete(id: string): Promise<boolean> {
    const supabase = getSupabase();
    if (!supabase) throw new Error('Supabase client not configured');

    const { error } = await supabase
      .from('artifact_categories')
      .delete()
      .eq('id', id);

    if (error) {
      console.error('[categoryService] Error deleting category:', error);
      throw error;
    }
    return true;
  }
};
