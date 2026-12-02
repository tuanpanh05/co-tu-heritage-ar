import { getSupabase } from '../lib/supabase';
import { BilingualText, QuizQuestion, VocabularyItem } from '../types';

export type VocabularyThemeId = string;

export interface VocabularyThemeMeta {
  id: VocabularyThemeId;
  name: BilingualText;
  description: BilingualText;
  relatedArtifactSlug: string;
}

export interface ExtendedVocabularyItem extends VocabularyItem {
  themeId: VocabularyThemeId;
  themeName: BilingualText;
  relatedArtifactSlug: string;
  relatedArtifactName: BilingualText;
}

const THEMES_CACHE_KEY = 'cotu_vocab_themes_cache_v1';
const VOCAB_CACHE_KEY = 'cotu_vocab_bank_cache_v1';
const QUIZZES_CACHE_KEY = 'cotu_quizzes_cache_v1';

function readJsonCache<T>(key: string, fallback: T): T {
  if (typeof window === 'undefined') return fallback;
  try {
    const raw = window.localStorage.getItem(key);
    if (raw) return JSON.parse(raw) as T;
  } catch {
    // ignore
  }
  return fallback;
}

function writeJsonCache<T>(key: string, val: T): void {
  if (typeof window === 'undefined') return;
  try {
    window.localStorage.setItem(key, JSON.stringify(val));
  } catch {
    // ignore
  }
}

let themesCache: VocabularyThemeMeta[] = readJsonCache<VocabularyThemeMeta[]>(THEMES_CACHE_KEY, []);
let vocabCache: ExtendedVocabularyItem[] = readJsonCache<ExtendedVocabularyItem[]>(VOCAB_CACHE_KEY, []);
let quizzesCache: QuizQuestion[] = readJsonCache<QuizQuestion[]>(QUIZZES_CACHE_KEY, []);

export const learningService = {
  getCachedThemes(): VocabularyThemeMeta[] {
    return themesCache;
  },

  getCachedVocabularyBank(): ExtendedVocabularyItem[] {
    return vocabCache;
  },

  getCachedQuizzes(): QuizQuestion[] {
    return quizzesCache;
  },

  async fetchThemes(): Promise<VocabularyThemeMeta[]> {
    const supabase = getSupabase();
    if (!supabase) return themesCache;

    try {
      const { data, error } = await supabase
        .from('vocabulary_themes')
        .select('*')
        .order('display_order', { ascending: true });

      if (error || !data) return themesCache;

      const mapped: VocabularyThemeMeta[] = data.map((row: any) => ({
        id: row.slug,
        name: { vi: row.name_vi, en: row.name_en },
        description: { vi: row.description_vi || '', en: row.description_en || '' },
        relatedArtifactSlug: row.related_artifact_slug || ''
      }));

      themesCache = mapped;
      writeJsonCache(THEMES_CACHE_KEY, mapped);
      return mapped;
    } catch {
      return themesCache;
    }
  },

  async fetchVocabularyBank(themes?: VocabularyThemeMeta[]): Promise<ExtendedVocabularyItem[]> {
    const supabase = getSupabase();
    if (!supabase) return vocabCache;

    try {
      const resolvedThemes = themes && themes.length > 0 ? themes : await this.fetchThemes();
      const themeMap = new Map<string, VocabularyThemeMeta>();
      resolvedThemes.forEach((th) => themeMap.set(th.id, th));

      const { data, error } = await supabase
        .from('vocabulary_bank')
        .select('*')
        .order('display_order', { ascending: true });

      if (error || !data) return vocabCache;

      const mapped: ExtendedVocabularyItem[] = data.map((row: any) => {
        const themeMeta = themeMap.get(row.theme_slug);
        return {
          id: row.vocab_key || row.id,
          term: row.word_en,
          ipa: row.ipa || undefined,
          vietnameseMeaning: row.word_vi,
          englishDefinition: row.definition_en || undefined,
          exampleSentence:
            row.example_en || row.example_vi
              ? { en: row.example_en || '', vi: row.example_vi || '' }
              : undefined,
          themeId: row.theme_slug,
          themeName: themeMeta?.name || { vi: row.theme_slug, en: row.theme_slug },
          relatedArtifactSlug: row.related_artifact_slug || '',
          relatedArtifactName: {
            vi: row.related_artifact_name_vi || '',
            en: row.related_artifact_name_en || ''
          }
        };
      });

      vocabCache = mapped;
      writeJsonCache(VOCAB_CACHE_KEY, mapped);
      return mapped;
    } catch {
      return vocabCache;
    }
  },

  async fetchQuizzes(): Promise<QuizQuestion[]> {
    const supabase = getSupabase();
    if (!supabase) return quizzesCache;

    try {
      const { data, error } = await supabase
        .from('educational_quizzes')
        .select('*')
        .eq('is_published', true)
        .order('display_order', { ascending: true });

      if (error || !data) return quizzesCache;

      const mapped: QuizQuestion[] = data.map((row: any) => ({
        id: row.quiz_code || row.id,
        question: { vi: row.question_vi, en: row.question_en },
        options: Array.isArray(row.options) ? row.options : [],
        correctIndex: row.correct_index ?? 0,
        explanation: { vi: row.explanation_vi || '', en: row.explanation_en || '' },
        relatedArtifactSlug: row.related_artifact_slug || undefined
      }));

      quizzesCache = mapped;
      writeJsonCache(QUIZZES_CACHE_KEY, mapped);
      return mapped;
    } catch {
      return quizzesCache;
    }
  }
};
