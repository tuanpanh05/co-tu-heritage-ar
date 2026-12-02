import { getSupabase } from '../lib/supabase';

export interface WebsiteContentRecord {
  id: string;
  content_key: string;
  title_vi?: string | null;
  title_en?: string | null;
  content_vi?: string | null;
  content_en?: string | null;
  image_path?: string | null;
  updated_at?: string;
}

const CONTENT_CACHE_KEY = 'cotu_website_contents_cache_v1';

function readLocalCache(): Record<string, WebsiteContentRecord> {
  if (typeof window === 'undefined') return {};
  try {
    const raw = window.localStorage.getItem(CONTENT_CACHE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      if (parsed && typeof parsed === 'object') {
        return parsed as Record<string, WebsiteContentRecord>;
      }
    }
  } catch {
    // Ignore cache read error
  }
  return {};
}

function writeLocalCache(map: Record<string, WebsiteContentRecord>): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(CONTENT_CACHE_KEY, JSON.stringify(map));
  } catch {
    // Ignore storage quota errors
  }
}

let memoryContentCache: Record<string, WebsiteContentRecord> = readLocalCache();

export const contentService = {
  getCachedAll(): Record<string, WebsiteContentRecord> {
    return memoryContentCache;
  },

  getCachedByKey(key: string): WebsiteContentRecord | null {
    return memoryContentCache[key] || null;
  },

  async getByKey(key: string): Promise<WebsiteContentRecord | null> {
    const supabase = getSupabase();
    if (!supabase) {
      return this.getCachedByKey(key);
    }

    try {
      const { data, error } = await supabase
        .from('website_contents')
        .select('*')
        .eq('content_key', key)
        .maybeSingle();

      if (error || !data) {
        return this.getCachedByKey(key);
      }

      const record = data as WebsiteContentRecord;
      memoryContentCache = { ...memoryContentCache, [key]: record };
      writeLocalCache(memoryContentCache);
      return record;
    } catch {
      return this.getCachedByKey(key);
    }
  },

  async getAll(): Promise<Record<string, WebsiteContentRecord>> {
    const supabase = getSupabase();
    if (!supabase) {
      return memoryContentCache;
    }

    try {
      const { data, error } = await supabase
        .from('website_contents')
        .select('*');

      if (error || !data) {
        return memoryContentCache;
      }

      const map: Record<string, WebsiteContentRecord> = {};
      data.forEach((item: WebsiteContentRecord) => {
        map[item.content_key] = item;
      });
      memoryContentCache = map;
      writeLocalCache(map);
      if (typeof window !== 'undefined') {
        window.dispatchEvent(new CustomEvent('cotu_contents_updated', { detail: map }));
      }
      return map;
    } catch {
      return memoryContentCache;
    }
  },

  async updateByKey(
    key: string,
    updates: Partial<WebsiteContentRecord>
  ): Promise<WebsiteContentRecord | null> {
    const supabase = getSupabase();
    if (!supabase) throw new Error('Supabase client not configured');

    const { data, error } = await supabase
      .from('website_contents')
      .upsert(
        {
          content_key: key,
          ...updates,
          updated_at: new Date().toISOString()
        },
        { onConflict: 'content_key' }
      )
      .select()
      .single();

    if (error) {
      console.error('[contentService] Error updating content:', error);
      throw error;
    }

    const updatedRecord = data as WebsiteContentRecord;
    memoryContentCache = { ...memoryContentCache, [key]: updatedRecord };
    writeLocalCache(memoryContentCache);
    if (typeof window !== 'undefined') {
      window.dispatchEvent(new CustomEvent('cotu_contents_updated', { detail: memoryContentCache }));
    }
    return updatedRecord;
  }
};
