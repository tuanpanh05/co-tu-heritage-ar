import React, { useState, useEffect } from 'react';
import { Link } from 'react-router-dom';
import { Sparkles, QrCode, Compass, Mail, MapPin } from 'lucide-react';
import { useLanguage } from '../../contexts/LanguageContext';
import { useAdminAuth } from '../../contexts/AdminAuthContext';
import { contentService, WebsiteContentRecord } from '../../services/contentService';
import { artifactService } from '../../services/artifactService';
import { storageService } from '../../services/storageService';

export const Footer: React.FC = () => {
  const { t } = useLanguage();
  const { isAuthenticated, isSuperAdmin, logout } = useAdminAuth();
  const [aboutContent, setAboutContent] = useState<WebsiteContentRecord | null>(() =>
    contentService.getCachedByKey('about_project')
  );
  const [contactContent, setContactContent] = useState<WebsiteContentRecord | null>(() =>
    contentService.getCachedByKey('contact_info')
  );
  const [artifactCount, setArtifactCount] = useState<number>(() => artifactService.getAll().length);

  useEffect(() => {
    let mounted = true;
    contentService.getAll().then((map) => {
      if (!mounted) return;
      if (map.about_project) setAboutContent(map.about_project);
      if (map.contact_info) setContactContent(map.contact_info);
    }).catch(() => { });

    artifactService.fetchAll().then((arts) => {
      if (mounted && arts.length > 0) setArtifactCount(arts.length);
    }).catch(() => { });

    const handleContentsUpdate = () => {
      if (!mounted) return;
      setAboutContent(contentService.getCachedByKey('about_project'));
      setContactContent(contentService.getCachedByKey('contact_info'));
    };
    const handleArtifactsUpdate = () => {
      if (!mounted) return;
      setArtifactCount(artifactService.getAll().length);
    };

    window.addEventListener('cotu_contents_updated', handleContentsUpdate);
    window.addEventListener('cotu_artifacts_updated', handleArtifactsUpdate);
    return () => {
      mounted = false;
      window.removeEventListener('cotu_contents_updated', handleContentsUpdate);
      window.removeEventListener('cotu_artifacts_updated', handleArtifactsUpdate);
    };
  }, []);

  const emblemSrc =
    storageService.resolveAssetUrl(aboutContent?.image_path, 'website-assets') ||
    '/images/logo-emblem.png';
  const contactEmail = contactContent?.title_vi?.trim() || '';
  const researchLocation = contactContent?.title_en?.trim() || '';
  const copyrightNote = contactContent?.content_vi?.trim() || '';

  return (
    <footer className="relative z-10 bg-[#070D0A]/95 backdrop-blur-xl text-heritage-wood pt-12 pb-8 border-t border-[#23352C] mt-16">
      <div className="max-w-7xl mx-auto px-4 sm:px-6 lg:px-8">

        {/* Traditional Brocade Accent */}
        <div className="cotu-pattern-divider mb-10" />

        <div className="grid grid-cols-1 md:grid-cols-12 gap-8 mb-10">

          {/* Col 1: Brand & Mountain Heritage Spirit */}
          <div className="md:col-span-6 space-y-4">
            <div className="flex items-center space-x-3">
              <div className="w-10 h-10 rounded-xl overflow-hidden border border-heritage-ochre/40 shadow-lg bg-[#0A1611] flex items-center justify-center shrink-0">
                <img
                  src={emblemSrc}
                  alt="Cơ Tu Heritage Emblem"
                  className="w-full h-full object-cover object-center"
                />
              </div>
              <span className="font-serif font-bold text-xl text-heritage-wood tracking-wide">
                Cơ Tu Heritage <span className="text-xs font-mono text-heritage-ochre font-normal">AR</span>
              </span>
            </div>

            <p className="text-sm text-heritage-woodLight/80 leading-relaxed max-w-lg">
              {t(aboutContent?.content_vi || '', aboutContent?.content_en || '')}
            </p>

            {(researchLocation || contactEmail) && (
              <div className="flex flex-wrap items-center gap-x-4 gap-y-1.5 text-xs text-heritage-woodMuted">
                {researchLocation && (
                  <span className="inline-flex items-center space-x-1.5">
                    <MapPin className="w-3.5 h-3.5 text-heritage-ochre shrink-0" />
                    <span>{researchLocation}</span>
                  </span>
                )}
                {contactEmail && (
                  <a
                    href={`mailto:${contactEmail}`}
                    className="inline-flex items-center space-x-1.5 hover:text-heritage-ochre transition-colors"
                  >
                    <Mail className="w-3.5 h-3.5 text-heritage-ochre shrink-0" />
                    <span>{contactEmail}</span>
                  </a>
                )}
              </div>
            )}

            <div className="inline-flex items-center space-x-2 text-xs text-heritage-ochre bg-[#101A15] px-3.5 py-1.5 rounded-lg border border-[#23352C]">
              <Compass className="w-3.5 h-3.5 shrink-0" />
              <span>
                {t(
                  'Trải nghiệm 3D & WebAR trực tiếp trên trình duyệt · Song ngữ Việt – Anh',
                  'Browser-based 3D & WebAR Experience · Bilingual Vietnamese – English'
                )}
              </span>
            </div>
          </div>

          {/* Col 2: Navigation */}
          <div className="md:col-span-3 space-y-3">
            <h4 className="font-mono text-xs font-bold text-heritage-ochre uppercase tracking-wider">
              {t('Không gian bảo tàng', 'Exhibition Spaces')}
            </h4>
            <ul className="space-y-2 text-sm text-heritage-woodLight">
              <li>
                <Link to="/" className="hover:text-heritage-ochre transition-colors">
                  {t('Trang chủ Đại ngàn', 'Home Stage')}
                </Link>
              </li>
              <li>
                <Link to="/artifacts" className="hover:text-heritage-ochre transition-colors">
                  {t(
                    `${artifactCount} Hiện vật Văn hóa Cơ Tu`,
                    `${artifactCount} Cultural Artifacts`
                  )}
                </Link>
              </li>
              <li>
                <Link to="/learn" className="hover:text-heritage-ochre transition-colors">
                  {t('Kho từ vựng & Thẻ lật 3D', 'Vocabulary Hub & 3D Cards')}
                </Link>
              </li>
              <li>
                <a
                  href="/#community-guestbook"
                  className="hover:text-heritage-ochre transition-colors flex items-center space-x-1.5 text-heritage-ochre/90"
                >
                  <Sparkles className="w-3.5 h-3.5 text-heritage-ochre" />
                  <span>{t('Sổ lưu bút & Góp ý cộng đồng', 'Guestbook & Feedback')}</span>
                </a>
              </li>
            </ul>
          </div>

          {/* Col 3: Exhibition Tools */}
          <div className="md:col-span-3 space-y-3">
            <h4 className="font-mono text-xs font-bold text-heritage-ochre uppercase tracking-wider">
              {t('Trưng bày & Dữ liệu', 'Exhibit & Insights')}
            </h4>
            <ul className="space-y-2 text-sm text-heritage-woodLight">
              <li>
                <Link
                  to="/qr-codes"
                  className="hover:text-heritage-ochre transition-colors inline-flex items-center space-x-1.5"
                >
                  <QrCode className="w-3.5 h-3.5 text-heritage-ochre" />
                  <span>{t('In nhãn mã QR hiện vật', 'Print Exhibit QR Labels')}</span>
                </Link>
              </li>
              <li>
                <Link to="/dashboard" className="hover:text-heritage-ochre transition-colors">
                  {t('Nhịp đập & Lịch sử tương tác', 'Live Engagement Pulse')}
                </Link>
              </li>
            </ul>
          </div>

        </div>

        {/* Bottom bar */}
        <div className="pt-6 border-t border-[#23352C] flex flex-col sm:flex-row items-center justify-between text-xs text-heritage-woodMuted gap-3 sm:gap-4">
          <div className="text-center sm:text-left leading-relaxed max-w-2xl">
            © {new Date().getFullYear()} CO TU HERITAGE AR ·{' '}
            {copyrightNote ||
              t(
                `Không gian Di sản Văn hóa Cơ Tu · ${researchLocation}.`,
                `Cơ Tu Cultural Heritage Space · ${researchLocation}.`
              )}
          </div>
          <div className="flex flex-wrap items-center justify-center sm:justify-end gap-x-3 gap-y-1">
            <div className="flex items-center space-x-1.5 text-heritage-ochre font-mono text-[11px]">
              <Sparkles className="w-3.5 h-3.5 text-heritage-ochre" />
              <span>WebXR 3D/AR Digital Museum</span>
            </div>
            <span className="text-heritage-woodMuted/25 select-none">·</span>
            {isAuthenticated ? (
              <div className="inline-flex items-center gap-2 font-mono text-[11px]">
                <Link
                  to="/admin/dashboard"
                  className="py-1.5 px-2 rounded-lg text-heritage-ochre/80 hover:text-heritage-ochre hover:underline transition-colors touch-manipulation"
                >
                  {t('Quản trị', 'CMS')} ({isSuperAdmin ? 'Admin' : 'Editor'})
                </Link>
                <button
                  type="button"
                  onClick={() => logout()}
                  className="py-1.5 px-1.5 rounded-lg text-heritage-woodMuted/50 hover:text-red-400 transition-colors touch-manipulation"
                >
                  {t('Thoát', 'Logout')}
                </button>
              </div>
            ) : (
              <Link
                to="/admin"
                className="py-1.5 px-2 -mx-1 rounded-lg hover:text-heritage-wood active:text-heritage-ochre text-heritage-woodMuted/40 hover:underline transition-colors text-[11px] font-mono touch-manipulation"
              >
                {t('Cổng Quản Trị', 'Admin')}
              </Link>
            )}
          </div>
        </div>

      </div>
    </footer>
  );
};
