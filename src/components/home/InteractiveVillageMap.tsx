import React, { useState, useEffect, useMemo } from 'react';
import { Link } from 'react-router-dom';
import { useLanguage } from '../../contexts/LanguageContext';
import { speechService } from '../../services/speechService';
import { contentService, WebsiteContentRecord } from '../../services/contentService';
import { artifactService, getArtifactSlugAliases } from '../../services/artifactService';
import { villageZoneService, SpatialZoneRecord } from '../../services/villageZoneService';
import { Artifact } from '../../types';
import {
  Compass,
  Volume2,
  ArrowRight,
  Trees,
  Sparkles,
  Layers
} from 'lucide-react';

export const InteractiveVillageMap: React.FC = () => {
  const { t } = useLanguage();
  const [zones, setZones] = useState<SpatialZoneRecord[]>(() => villageZoneService.getCached());
  const [activeZoneId, setActiveZoneId] = useState<string>('zone-center');
  const [mapContent, setMapContent] = useState<WebsiteContentRecord | null>(() =>
    contentService.getCachedByKey('village_map_intro')
  );
  const [artifacts, setArtifacts] = useState<Artifact[]>(() => artifactService.getAll());

  useEffect(() => {
    let mounted = true;
    contentService.getByKey('village_map_intro').then((data) => {
      if (mounted && data) setMapContent(data);
    }).catch(() => {});

    villageZoneService.fetchAll().then((data) => {
      if (mounted && data.length > 0) {
        setZones(data);
        if (!data.some((z) => z.id === activeZoneId)) {
          setActiveZoneId(data[0].id);
        }
      }
    }).catch(() => {});

    artifactService.fetchAll().then((data) => {
      if (mounted && data && data.length > 0) setArtifacts(data);
    }).catch(() => {});

    const handleContentsUpdate = () => {
      if (mounted) setMapContent(contentService.getCachedByKey('village_map_intro'));
    };
    const handleArtifactsUpdate = () => {
      if (mounted) setArtifacts([...artifactService.getAll()]);
    };
    window.addEventListener('cotu_contents_updated', handleContentsUpdate);
    window.addEventListener('cotu_artifacts_updated', handleArtifactsUpdate);
    return () => {
      mounted = false;
      window.removeEventListener('cotu_contents_updated', handleContentsUpdate);
      window.removeEventListener('cotu_artifacts_updated', handleArtifactsUpdate);
    };
  }, []);

  const activeZone = zones.find((z) => z.id === activeZoneId) || zones[0] || null;

  const resolvedRelatedArtifact = useMemo(() => {
    if (!activeZone?.relatedSlug) return undefined;
    const aliases = getArtifactSlugAliases(activeZone.relatedSlug);
    return artifacts.find((a) => aliases.includes(a.slug));
  }, [artifacts, activeZone?.relatedSlug]);

  const resolvedRelatedSlug = resolvedRelatedArtifact?.slug || activeZone?.relatedSlug || '';
  const resolvedRelatedName = resolvedRelatedArtifact
    ? {
        vi: `${resolvedRelatedArtifact.name.vi} 3D`,
        en: `3D ${resolvedRelatedArtifact.name.en}`
      }
    : activeZone?.relatedArtifactName || { vi: '', en: '' };

  if (zones.length === 0 && !mapContent) {
    return null;
  }

  const zoneById = (id: string, fallbackIdx: number) =>
    zones.find((z) => z.id === id) || zones[fallbackIdx];

  const zoneForest = zoneById('zone-forest', 4);
  const zoneResidential = zoneById('zone-residential', 3);
  const zoneCourtyard = zoneById('zone-courtyard', 2);
  const zoneGuol = zoneById('zone-guol', 1);
  const zoneCenter = zoneById('zone-center', 0);

  return (
    <section className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">
      <div className="soft-glass-card rounded-2xl p-6 sm:p-10 border border-[#23352C] shadow-heritage space-y-8">
        {/* Section Header */}
        <div className="flex flex-col lg:flex-row lg:items-end justify-between gap-4 border-b border-[#23352C] pb-6">
          <div className="space-y-2 max-w-3xl">
            <div className="inline-flex items-center space-x-2 px-3 py-1 rounded-lg bg-[#14221A] border border-heritage-ochre/30 text-heritage-ochre text-xs font-mono uppercase tracking-wider">
              <Compass className="w-3.5 h-3.5" />
              <span>
                {t(
                  'Nghiên cứu Nhân học Không gian & Sinh thái Bản làng',
                  'Spatial Anthropology & Village Ecology'
                )}
              </span>
            </div>
            <h2 className="text-2xl sm:text-4xl font-serif font-bold text-heritage-wood">
              {t(mapContent?.title_vi || '', mapContent?.title_en || '')}
            </h2>
            <p className="text-xs sm:text-sm text-heritage-woodLight/80 leading-relaxed">
              {t(mapContent?.content_vi || '', mapContent?.content_en || '')}
            </p>
          </div>

          {zones.length > 0 && (
            <div className="flex items-center gap-1.5 text-xs font-mono text-heritage-ochre bg-[#14221A] px-3.5 py-1.5 rounded-lg border border-heritage-ochre/30 shrink-0 self-start lg:self-auto">
              <Sparkles className="w-3.5 h-3.5 text-heritage-ochre" />
              <span>
                {t(`${zones.length} Lớp không gian bản làng`, `${zones.length} Village Spatial Rings`)}
              </span>
            </div>
          )}
        </div>

        {zones.length > 0 && activeZone ? (
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-8 items-center">
            {/* LEFT: Interactive Concentric Village SVG Map */}
            <div className="lg:col-span-6 flex flex-col items-center">
              <div className="relative w-full max-w-[440px] aspect-square forest-stage-dark rounded-3xl p-4 sm:p-6 flex items-center justify-center shadow-xl overflow-hidden">
                <svg
                  viewBox="0 0 400 400"
                  className="w-full h-full select-none"
                  role="img"
                  aria-label="Interactive Cơ Tu Circular Village Map"
                >
                  <defs>
                    <radialGradient id="forestRingGrad" cx="50%" cy="50%" r="50%">
                      <stop offset="65%" stopColor="#13382B" stopOpacity="0.85" />
                      <stop offset="100%" stopColor="#091E16" stopOpacity="0.98" />
                    </radialGradient>
                  </defs>

                  {/* RING V: Outer Sacred Forest */}
                  {zoneForest && (
                    <g
                      onClick={() => setActiveZoneId(zoneForest.id)}
                      className="cursor-pointer transition-all duration-300"
                    >
                      <circle
                        cx="200"
                        cy="200"
                        r="186"
                        fill="url(#forestRingGrad)"
                        stroke={activeZoneId === zoneForest.id ? '#A3E635' : '#2D6A54'}
                        strokeWidth={activeZoneId === zoneForest.id ? '4' : '1.5'}
                        strokeDasharray="6 4"
                      />
                      {[0, 45, 90, 135, 180, 225, 270, 315].map((deg) => {
                        const rad = (deg * Math.PI) / 180;
                        const tx = 200 + Math.cos(rad) * 166;
                        const ty = 200 + Math.sin(rad) * 166;
                        return (
                          <circle
                            key={deg}
                            cx={tx}
                            cy={ty}
                            r="8"
                            fill={activeZoneId === zoneForest.id ? '#A3E635' : '#1F5642'}
                            opacity="0.85"
                          />
                        );
                      })}
                      <text
                        x="200"
                        y="32"
                        textAnchor="middle"
                        fill="#D9F99D"
                        fontSize="10"
                        fontWeight="bold"
                      >
                        {zoneForest.svgLabel}
                      </text>
                    </g>
                  )}

                  {/* RING IV: Residential Stilt Houses Ellipse */}
                  {zoneResidential && (
                    <g
                      onClick={() => setActiveZoneId(zoneResidential.id)}
                      className="cursor-pointer transition-all duration-300"
                    >
                      <circle
                        cx="200"
                        cy="200"
                        r="138"
                        fill={activeZoneId === zoneResidential.id ? '#245946' : '#163D30'}
                        stroke={activeZoneId === zoneResidential.id ? '#FDBA74' : '#3B7A62'}
                        strokeWidth={activeZoneId === zoneResidential.id ? '3.5' : '1.5'}
                      />
                      {[25, 65, 115, 155, 205, 245, 295, 335].map((deg) => {
                        const rad = (deg * Math.PI) / 180;
                        const hx = 200 + Math.cos(rad) * 116;
                        const hy = 200 + Math.sin(rad) * 116;
                        return (
                          <rect
                            key={deg}
                            x={hx - 9}
                            y={hy - 6}
                            width="18"
                            height="12"
                            rx="3"
                            fill={activeZoneId === zoneResidential.id ? '#FDBA74' : '#8BA89A'}
                            stroke="#0D261D"
                            strokeWidth="1.5"
                          />
                        );
                      })}
                      <text
                        x="200"
                        y="80"
                        textAnchor="middle"
                        fill="#FED7AA"
                        fontSize="9.5"
                        fontWeight="bold"
                      >
                        {zoneResidential.svgLabel}
                      </text>
                    </g>
                  )}

                  {/* RING III: Festival Courtyard & Dance Circle */}
                  {zoneCourtyard && (
                    <g
                      onClick={() => setActiveZoneId(zoneCourtyard.id)}
                      className="cursor-pointer transition-all duration-300"
                    >
                      <circle
                        cx="200"
                        cy="200"
                        r="92"
                        fill={activeZoneId === zoneCourtyard.id ? '#1E5E4A' : '#1B4939'}
                        stroke={activeZoneId === zoneCourtyard.id ? '#5EEAD4' : '#4E8E75'}
                        strokeWidth={activeZoneId === zoneCourtyard.id ? '3.5' : '1.5'}
                        strokeDasharray="4 3"
                      />
                      <text
                        x="200"
                        y="276"
                        textAnchor="middle"
                        fill="#99F6E4"
                        fontSize="9.5"
                        fontWeight="bold"
                      >
                        {zoneCourtyard.svgLabel}
                      </text>
                    </g>
                  )}

                  {/* ZONE II: Sacred Gươl Communal House */}
                  {zoneGuol && (
                    <g
                      onClick={() => setActiveZoneId(zoneGuol.id)}
                      className="cursor-pointer transition-all duration-300"
                    >
                      <polygon
                        points="200,115 162,162 238,162"
                        fill={activeZoneId === zoneGuol.id ? '#34D399' : '#10B981'}
                        stroke="#ECFDF5"
                        strokeWidth={activeZoneId === zoneGuol.id ? '3' : '1.5'}
                      />
                      <rect
                        x="172"
                        y="162"
                        width="56"
                        height="18"
                        rx="3"
                        fill={activeZoneId === zoneGuol.id ? '#059669' : '#047857'}
                        stroke="#ECFDF5"
                        strokeWidth="1"
                      />
                      <text
                        x="200"
                        y="154"
                        textAnchor="middle"
                        fill="#06281E"
                        fontSize="9.5"
                        fontWeight="bold"
                      >
                        {zoneGuol.svgLabel}
                      </text>
                    </g>
                  )}

                  {/* ZONE I: Exact Center */}
                  {zoneCenter && (
                    <g
                      onClick={() => setActiveZoneId(zoneCenter.id)}
                      className="cursor-pointer transition-all duration-300"
                    >
                      <circle
                        cx="200"
                        cy="215"
                        r="26"
                        fill={activeZoneId === zoneCenter.id ? '#FBBF24' : '#D97706'}
                        stroke="#FEF3C7"
                        strokeWidth={activeZoneId === zoneCenter.id ? '3.5' : '1.5'}
                      />
                      <line x1="184" y1="212" x2="216" y2="212" stroke="#1E293B" strokeWidth="3" />
                      <line x1="200" y1="198" x2="200" y2="232" stroke="#1E293B" strokeWidth="3.5" />
                      <text
                        x="200"
                        y="254"
                        textAnchor="middle"
                        fill="#FDE68A"
                        fontSize="9.5"
                        fontWeight="bold"
                      >
                        {zoneCenter.svgLabel}
                      </text>
                    </g>
                  )}
                </svg>
              </div>

              {/* Quick Selector Pills below SVG */}
              <div className="flex flex-wrap items-center justify-center gap-2 mt-4">
                {zones.map((z) => {
                  const isSelected = z.id === activeZoneId;
                  return (
                    <button
                      key={z.id}
                      onClick={() => setActiveZoneId(z.id)}
                      className={`px-3 py-1.5 rounded-lg text-xs font-medium transition-all flex items-center gap-1.5 ${
                        isSelected
                          ? 'bg-heritage-ochre text-slate-950 font-bold shadow-sm scale-105'
                          : 'bg-[#14221A] text-heritage-woodMuted hover:text-heritage-wood hover:bg-[#1A2C22] border border-[#23352C]'
                      }`}
                    >
                      <span className="font-mono font-bold">{z.code}.</span>
                      <span>
                        {t(z.title.vi.split(':')[0], z.title.en.split(':')[0])}
                      </span>
                    </button>
                  );
                })}
              </div>
            </div>

            {/* RIGHT: Detailed Academic & Ecological Panel */}
            <div className="lg:col-span-6 space-y-5">
              <div className="forest-stage-dark rounded-2xl p-6 sm:p-8 text-heritage-wood space-y-5 shadow-xl">
                <div className="flex items-start justify-between gap-3">
                  <div className="space-y-1.5">
                    <span
                      className={`inline-block px-3 py-0.5 rounded-lg text-xs font-mono font-bold uppercase tracking-wider ${activeZone.badgeColor}`}
                    >
                      {t(`Vùng không gian ${activeZone.code}`, `Spatial Ring ${activeZone.code}`)}
                    </span>
                    <h3 className="text-xl sm:text-2xl font-serif font-bold text-heritage-wood leading-snug">
                      {t(activeZone.title.vi, activeZone.title.en)}
                    </h3>
                    <p className="text-xs sm:text-sm text-heritage-ochre italic font-serif">
                      {t(activeZone.subtitle.vi, activeZone.subtitle.en)}
                    </p>
                  </div>
                </div>

                {activeZone.termEn && (
                  <div className="p-3.5 rounded-2xl bg-[#0D1813]/90 border border-heritage-ochre/25 flex items-center justify-between gap-3">
                    <div>
                      <span className="text-[10px] uppercase tracking-wider text-heritage-ochre font-bold block">
                        {t('Thuật ngữ Nhân học Không gian (CLIL)', 'Spatial Anthropology Term')}
                      </span>
                      <div className="text-sm sm:text-base font-serif font-semibold text-white">
                        {activeZone.termEn}{' '}
                        {activeZone.ipa && (
                          <span className="text-xs font-mono text-heritage-ochre ml-1">
                            {activeZone.ipa}
                          </span>
                        )}
                      </div>
                    </div>
                    <button
                      onClick={() => speechService.speak(activeZone.termEn, 'en')}
                      className="p-2.5 rounded-xl bg-heritage-ochre/15 hover:bg-heritage-ochre text-heritage-ochre hover:text-slate-950 transition-colors shrink-0"
                      title={t('Nghe phát âm thuật ngữ', 'Listen to term')}
                    >
                      <Volume2 className="w-4 h-4" />
                    </button>
                  </div>
                )}

                <div className="space-y-2">
                  <h4 className="text-xs font-bold uppercase tracking-wider text-heritage-ochre flex items-center gap-1.5">
                    <Layers className="w-3.5 h-3.5" />
                    <span>
                      {t(
                        'Phân tích Vũ trụ quan & Xã hội học',
                        'Cosmological & Sociological Analysis'
                      )}
                    </span>
                  </h4>
                  <p className="text-xs sm:text-sm text-heritage-wood/90 leading-relaxed">
                    {t(activeZone.academicAnalysis.vi, activeZone.academicAnalysis.en)}
                  </p>
                </div>

                <div className="p-3.5 rounded-2xl bg-[#0A130E]/80 border border-[#1E3029] space-y-1">
                  <h4 className="text-xs font-bold uppercase tracking-wider text-heritage-ochre flex items-center gap-1.5">
                    <Trees className="w-3.5 h-3.5" />
                    <span>
                      {t(
                        'Giá trị Kiến trúc Sinh thái & Thích ứng Khí hậu',
                        'Ecological Architecture & Climate Adaptation'
                      )}
                    </span>
                  </h4>
                  <p className="text-xs text-heritage-wood/85 leading-relaxed">
                    {t(activeZone.ecologicalRole.vi, activeZone.ecologicalRole.en)}
                  </p>
                </div>

                {resolvedRelatedSlug && (
                  <div className="pt-2 flex items-center justify-between border-t border-[#1E3029]">
                    <span className="text-xs text-heritage-woodMuted">
                      {t('Hiện vật tiêu biểu tại không gian này:', 'Featured artifact in this zone:')}
                    </span>
                    <Link
                      to={`/artifacts/${resolvedRelatedSlug}`}
                      className="px-4 py-2.5 rounded-xl bg-heritage-ochre hover:bg-heritage-ochreLight text-slate-950 text-xs font-bold flex items-center gap-1.5 shadow-md transition-all"
                    >
                      <span>{t(resolvedRelatedName.vi, resolvedRelatedName.en)}</span>
                      <ArrowRight className="w-3.5 h-3.5" />
                    </Link>
                  </div>
                )}
              </div>
            </div>
          </div>
        ) : (
          <div className="py-12 text-center text-xs font-mono text-heritage-woodMuted">
            {t('Đang đồng bộ dữ liệu bản đồ không gian bản làng từ Supabase...', 'Syncing spatial village map from Supabase...')}
          </div>
        )}
      </div>
    </section>
  );
};
