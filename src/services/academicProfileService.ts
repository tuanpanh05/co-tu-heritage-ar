import { getSupabase } from '../lib/supabase';
import { BilingualText } from '../types';

export interface AnatomyHotspot {
  id: string;
  code: string;
  title: BilingualText;
  cameraOrbit: string;
  technicalTermEn: string;
  ipa: string;
  engineeringAnalysis: BilingualText;
  culturalSymbolism: BilingualText;
}

export interface EthnographicDossier {
  accessionId: string;
  unescoDomain: BilingualText;
  anthropologicalTaxonomy: BilingualText;
  spatialContext: BilingualText;
  structuralPrinciple: BilingualText;
  cosmologicalSignificance: BilingualText;
  conservationStatus: BilingualText;
  apaCitation: string;
}

export interface VoiceShadowingScript {
  id: string;
  roleTitle: BilingualText;
  englishSentence: string;
  vietnameseTranslation: string;
  keyTerms: string[];
}

export interface ArtifactAcademicProfile {
  slug: string;
  dossier: EthnographicDossier;
  anatomyHotspots: AnatomyHotspot[];
  shadowingScripts: VoiceShadowingScript[];
}

const CACHE_KEY = 'cotu_academic_profiles_cache_v1';

function readCache(): Record<string, ArtifactAcademicProfile> {
  if (typeof window === 'undefined') return {};
  try {
    const raw = window.localStorage.getItem(CACHE_KEY);
    if (raw) {
      const parsed = JSON.parse(raw);
      if (parsed && typeof parsed === 'object') return parsed;
    }
  } catch {
    // ignore
  }
  return {};
}

function writeCache(map: Record<string, ArtifactAcademicProfile>): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(CACHE_KEY, JSON.stringify(map));
  } catch {
    // ignore
  }
}

function mapRow(row: any): ArtifactAcademicProfile {
  return {
    slug: row.artifact_slug,
    dossier: row.dossier || {},
    anatomyHotspots: Array.isArray(row.anatomy_hotspots) ? row.anatomy_hotspots : [],
    shadowingScripts: Array.isArray(row.shadowing_scripts) ? row.shadowing_scripts : []
  };
}

let memoryCache: Record<string, ArtifactAcademicProfile> = readCache();

export const academicProfileService = {
  getCachedBySlug(slug: string): ArtifactAcademicProfile | null {
    return memoryCache[slug] || null;
  },

  async fetchBySlug(slug: string): Promise<ArtifactAcademicProfile | null> {
    const supabase = getSupabase();
    if (!supabase) return memoryCache[slug] || null;

    try {
      const { data, error } = await supabase
        .from('artifact_academic_profiles')
        .select('*')
        .eq('artifact_slug', slug)
        .maybeSingle();

      if (error || !data) {
        return memoryCache[slug] || null;
      }

      const mapped = mapRow(data);
      memoryCache = { ...memoryCache, [slug]: mapped };
      writeCache(memoryCache);
      return mapped;
    } catch {
      return memoryCache[slug] || null;
    }
  },

  async fetchAll(): Promise<Record<string, ArtifactAcademicProfile>> {
    const supabase = getSupabase();
    if (!supabase) return memoryCache;

    try {
      const { data, error } = await supabase
        .from('artifact_academic_profiles')
        .select('*');

      if (error || !data) return memoryCache;

      const map: Record<string, ArtifactAcademicProfile> = {};
      data.forEach((row: any) => {
        const mapped = mapRow(row);
        map[mapped.slug] = mapped;
      });
      memoryCache = map;
      writeCache(map);
      return map;
    } catch {
      return memoryCache;
    }
  }
};
