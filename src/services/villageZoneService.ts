import { getSupabase } from '../lib/supabase';
import { BilingualText } from '../types';

export interface SpatialZoneRecord {
  id: string;
  code: string;
  title: BilingualText;
  subtitle: BilingualText;
  termEn: string;
  ipa: string;
  academicAnalysis: BilingualText;
  ecologicalRole: BilingualText;
  relatedSlug: string;
  relatedArtifactName: BilingualText;
  badgeColor: string;
  svgLabel: string;
}

const CACHE_KEY = 'cotu_village_zones_cache_v1';

function readCache(): SpatialZoneRecord[] {
  if (typeof window === 'undefined') return [];
  try {
    const raw = window.localStorage.getItem(CACHE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      if (Array.isArray(parsed)) return parsed;
    }
  } catch {
    // ignore
  }
  return [];
}

function writeCache(zones: SpatialZoneRecord[]): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(CACHE_KEY, JSON.stringify(zones));
  } catch {
    // ignore
  }
}

let memoryCache: SpatialZoneRecord[] = readCache();

export const villageZoneService = {
  getCached(): SpatialZoneRecord[] {
    return memoryCache;
  },

  async fetchAll(): Promise<SpatialZoneRecord[]> {
    const supabase = getSupabase();
    if (!supabase) return memoryCache;

    try {
      const { data, error } = await supabase
        .from('village_spatial_zones')
        .select('*')
        .order('display_order', { ascending: true });

      if (error || !data) return memoryCache;

      const mapped: SpatialZoneRecord[] = data.map((row: any) => ({
        id: row.zone_key,
        code: row.code,
        title: { vi: row.title_vi, en: row.title_en },
        subtitle: { vi: row.subtitle_vi || '', en: row.subtitle_en || '' },
        termEn: row.term_en || '',
        ipa: row.ipa || '',
        academicAnalysis: {
          vi: row.academic_analysis_vi || '',
          en: row.academic_analysis_en || ''
        },
        ecologicalRole: {
          vi: row.ecological_role_vi || '',
          en: row.ecological_role_en || ''
        },
        relatedSlug: row.related_artifact_slug || '',
        relatedArtifactName: {
          vi: row.related_artifact_name_vi || '',
          en: row.related_artifact_name_en || ''
        },
        badgeColor: row.badge_color || 'bg-amber-400 text-slate-950',
        svgLabel: row.svg_label || ''
      }));

      memoryCache = mapped;
      writeCache(mapped);
      return mapped;
    } catch {
      return memoryCache;
    }
  }
};
