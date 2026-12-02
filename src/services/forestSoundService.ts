import { contentService } from './contentService';

type Listener = (isEnabled: boolean, isActuallyPlaying: boolean, trackIndex: number) => void;

export interface BgTrack {
  id: string;
  titleVi: string;
  titleEn: string;
  src: string;
}

const DEFAULT_BOOTSTRAP_TRACKS: BgTrack[] = [
  {
    id: 'main-bg-music',
    titleVi: 'Nhạc nền chủ đạo',
    titleEn: 'Main Background Theme',
    src: '/audio/bg-music.mp3'
  }
];

function parseTracksFromContent(raw?: string | null): BgTrack[] {
  if (!raw) return [];
  try {
    const parsed = JSON.parse(raw);
    if (Array.isArray(parsed)) {
      return parsed.filter(
        (t) => t && typeof t.src === 'string' && typeof t.titleVi === 'string'
      );
    }
  } catch {
    // ignore invalid JSON
  }
  return [];
}

function loadInitialTracks(): BgTrack[] {
  const cached = contentService.getCachedByKey('bg_music_tracks');
  const parsed = parseTracksFromContent(cached?.content_vi);
  return parsed.length > 0 ? parsed : [...DEFAULT_BOOTSTRAP_TRACKS];
}

export const BG_MUSIC_TRACKS: BgTrack[] = loadInitialTracks();

class ForestSoundService {
  private audio: HTMLAudioElement | null = null;
  private isEnabled: boolean = true;
  private isActuallyPlaying: boolean = false;
  private currentTrackIndex: number = 0;
  private listeners: Set<Listener> = new Set();
  private unlockBound: ((e: Event) => void) | null = null;

  constructor() {
    if (typeof window !== 'undefined') {
      this.setupAudio();
      this.initAutoPlay();
      this.syncTracksFromSupabase();
    }
  }

  private async syncTracksFromSupabase(): Promise<void> {
    try {
      const record = await contentService.getByKey('bg_music_tracks');
      const parsed = parseTracksFromContent(record?.content_vi);
      if (parsed.length > 0) {
        const previousSrc = BG_MUSIC_TRACKS[this.currentTrackIndex]?.src;
        BG_MUSIC_TRACKS.splice(0, BG_MUSIC_TRACKS.length, ...parsed);
        if (this.currentTrackIndex >= BG_MUSIC_TRACKS.length) {
          this.currentTrackIndex = 0;
        }
        const nextSrc = BG_MUSIC_TRACKS[this.currentTrackIndex]?.src;
        if (this.audio && nextSrc && previousSrc !== nextSrc) {
          this.audio.src = nextSrc;
          this.audio.load();
          if (this.isEnabled) {
            this.tryPlay();
          }
        }
        this.notify();
      }
    } catch {
      // ignore
    }
  }

  private setupAudio(): void {
    if (this.audio) return;
    const track = BG_MUSIC_TRACKS[this.currentTrackIndex] || DEFAULT_BOOTSTRAP_TRACKS[0];
    this.audio = new Audio(track.src);
    this.audio.loop = true;
    this.audio.volume = 0.48;
    this.audio.preload = 'auto';
    this.audio.autoplay = true;

    this.audio.addEventListener('play', () => {
      this.isActuallyPlaying = true;
      this.notify();
    });

    this.audio.addEventListener('playing', () => {
      this.isActuallyPlaying = true;
      this.notify();
    });

    this.audio.addEventListener('pause', () => {
      this.isActuallyPlaying = false;
      this.notify();
    });

    this.audio.addEventListener('canplay', () => {
      if (this.isEnabled && this.audio && this.audio.paused) {
        this.tryPlay();
      }
    });
  }

  private tryPlay(): void {
    if (!this.audio || !this.isEnabled) return;
    const playPromise = this.audio.play();
    if (playPromise !== undefined) {
      playPromise
        .then(() => {
          this.isActuallyPlaying = true;
          this.notify();
          this.removeUnlockListeners();
        })
        .catch(() => {
          this.isActuallyPlaying = false;
          this.notify();
        });
    }
  }

  private initAutoPlay(): void {
    this.tryPlay();
    setTimeout(() => this.tryPlay(), 250);
    setTimeout(() => this.tryPlay(), 800);

    this.unlockBound = (e: Event) => {
      if (!this.isEnabled) {
        this.removeUnlockListeners();
        return;
      }
      const target = e.target as HTMLElement | null;
      if (target && target.closest && target.closest('[data-music-control="true"]')) {
        return;
      }
      if (this.audio && this.audio.paused) {
        this.tryPlay();
      } else if (this.audio && !this.audio.paused) {
        this.removeUnlockListeners();
      }
    };

    const events = ['pointerdown', 'mousedown', 'touchstart', 'keydown', 'wheel', 'scroll', 'mousemove'];
    events.forEach((ev) => {
      window.addEventListener(ev, this.unlockBound!, { passive: true });
    });
  }

  private removeUnlockListeners(): void {
    if (!this.unlockBound) return;
    const events = ['pointerdown', 'mousedown', 'touchstart', 'keydown', 'wheel', 'scroll', 'mousemove'];
    events.forEach((ev) => {
      window.removeEventListener(ev, this.unlockBound!);
    });
    this.unlockBound = null;
  }

  public subscribe(listener: Listener): () => void {
    this.listeners.add(listener);
    listener(this.isEnabled, this.isActuallyPlaying, this.currentTrackIndex);
    return () => {
      this.listeners.delete(listener);
    };
  }

  private notify(): void {
    this.listeners.forEach((fn) =>
      fn(this.isEnabled, this.isActuallyPlaying, this.currentTrackIndex)
    );
  }

  public toggle(): boolean {
    this.setupAudio();
    if (this.isEnabled && this.audio && this.audio.paused) {
      this.tryPlay();
      return true;
    }

    if (this.isEnabled) {
      this.isEnabled = false;
      this.stop();
    } else {
      this.isEnabled = true;
      this.tryPlay();
      this.notify();
    }
    return this.isEnabled;
  }

  public nextTrack(): void {
    if (BG_MUSIC_TRACKS.length === 0) return;
    this.currentTrackIndex = (this.currentTrackIndex + 1) % BG_MUSIC_TRACKS.length;
    this.isEnabled = true;
    this.setupAudio();
    if (this.audio) {
      this.audio.src = BG_MUSIC_TRACKS[this.currentTrackIndex].src;
      this.audio.load();
      this.tryPlay();
    }
    this.notify();
  }

  public stop(): void {
    if (this.audio) {
      this.audio.pause();
    }
    this.isActuallyPlaying = false;
    this.notify();
  }
}

export const forestSoundService = new ForestSoundService();
