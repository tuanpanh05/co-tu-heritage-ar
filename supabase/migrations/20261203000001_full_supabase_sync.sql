-- =============================================================================
-- CO-TU HERITAGE AR: FULL SUPABASE SYNC MIGRATION & SEED
-- Migration: 20261203000001_full_supabase_sync.sql
-- =============================================================================

-- -----------------------------------------------------------------------------
-- 1. CREATE ADDITIONAL TABLES FOR FULL DYNAMIC SYNC
-- -----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.artifact_academic_profiles (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  artifact_id UUID REFERENCES public.artifacts(id) ON DELETE CASCADE,
  artifact_slug TEXT UNIQUE NOT NULL,
  dossier JSONB NOT NULL DEFAULT '{}'::jsonb,
  anatomy_hotspots JSONB NOT NULL DEFAULT '[]'::jsonb,
  shadowing_scripts JSONB NOT NULL DEFAULT '[]'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_academic_profiles_slug ON public.artifact_academic_profiles(artifact_slug);
DROP TRIGGER IF EXISTS trg_academic_profiles_updated_at ON public.artifact_academic_profiles;
CREATE TRIGGER trg_academic_profiles_updated_at
BEFORE UPDATE ON public.artifact_academic_profiles
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE IF NOT EXISTS public.vocabulary_themes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  slug TEXT UNIQUE NOT NULL,
  name_vi TEXT NOT NULL,
  name_en TEXT NOT NULL,
  description_vi TEXT,
  description_en TEXT,
  related_artifact_slug TEXT,
  display_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_vocabulary_themes_order ON public.vocabulary_themes(display_order);
DROP TRIGGER IF EXISTS trg_vocabulary_themes_updated_at ON public.vocabulary_themes;
CREATE TRIGGER trg_vocabulary_themes_updated_at
BEFORE UPDATE ON public.vocabulary_themes
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE IF NOT EXISTS public.vocabulary_bank (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  vocab_key TEXT UNIQUE NOT NULL,
  theme_slug TEXT NOT NULL REFERENCES public.vocabulary_themes(slug) ON DELETE CASCADE,
  word_en TEXT NOT NULL,
  word_vi TEXT NOT NULL,
  ipa TEXT,
  definition_en TEXT,
  example_en TEXT,
  example_vi TEXT,
  related_artifact_slug TEXT,
  related_artifact_name_vi TEXT,
  related_artifact_name_en TEXT,
  display_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_vocabulary_bank_theme ON public.vocabulary_bank(theme_slug);
CREATE INDEX IF NOT EXISTS idx_vocabulary_bank_order ON public.vocabulary_bank(display_order);
DROP TRIGGER IF EXISTS trg_vocabulary_bank_updated_at ON public.vocabulary_bank;
CREATE TRIGGER trg_vocabulary_bank_updated_at
BEFORE UPDATE ON public.vocabulary_bank
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE IF NOT EXISTS public.educational_quizzes (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  quiz_code TEXT UNIQUE NOT NULL,
  question_vi TEXT NOT NULL,
  question_en TEXT NOT NULL,
  options JSONB NOT NULL DEFAULT '[]'::jsonb,
  correct_index INTEGER NOT NULL CHECK (correct_index >= 0),
  explanation_vi TEXT,
  explanation_en TEXT,
  related_artifact_slug TEXT,
  display_order INTEGER NOT NULL DEFAULT 0,
  is_published BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_educational_quizzes_slug ON public.educational_quizzes(related_artifact_slug);
CREATE INDEX IF NOT EXISTS idx_educational_quizzes_order ON public.educational_quizzes(display_order);
DROP TRIGGER IF EXISTS trg_educational_quizzes_updated_at ON public.educational_quizzes;
CREATE TRIGGER trg_educational_quizzes_updated_at
BEFORE UPDATE ON public.educational_quizzes
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

CREATE TABLE IF NOT EXISTS public.village_spatial_zones (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  zone_key TEXT UNIQUE NOT NULL,
  code TEXT NOT NULL,
  title_vi TEXT NOT NULL,
  title_en TEXT NOT NULL,
  subtitle_vi TEXT,
  subtitle_en TEXT,
  term_en TEXT,
  ipa TEXT,
  academic_analysis_vi TEXT,
  academic_analysis_en TEXT,
  ecological_role_vi TEXT,
  ecological_role_en TEXT,
  related_artifact_slug TEXT,
  related_artifact_name_vi TEXT,
  related_artifact_name_en TEXT,
  badge_color TEXT,
  svg_label TEXT,
  display_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);
CREATE INDEX IF NOT EXISTS idx_village_spatial_zones_order ON public.village_spatial_zones(display_order);
DROP TRIGGER IF EXISTS trg_village_spatial_zones_updated_at ON public.village_spatial_zones;
CREATE TRIGGER trg_village_spatial_zones_updated_at
BEFORE UPDATE ON public.village_spatial_zones
FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- -----------------------------------------------------------------------------
-- 2. ROW LEVEL SECURITY POLICIES
-- -----------------------------------------------------------------------------
ALTER TABLE public.artifact_academic_profiles ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public can view artifact_academic_profiles" ON public.artifact_academic_profiles;
CREATE POLICY "Public can view artifact_academic_profiles"
ON public.artifact_academic_profiles FOR SELECT TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Admins have full CRUD on artifact_academic_profiles" ON public.artifact_academic_profiles;
CREATE POLICY "Admins have full CRUD on artifact_academic_profiles"
ON public.artifact_academic_profiles FOR ALL TO authenticated
USING (public.is_admin()) WITH CHECK (public.is_admin());

ALTER TABLE public.vocabulary_themes ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public can view vocabulary_themes" ON public.vocabulary_themes;
CREATE POLICY "Public can view vocabulary_themes"
ON public.vocabulary_themes FOR SELECT TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Admins have full CRUD on vocabulary_themes" ON public.vocabulary_themes;
CREATE POLICY "Admins have full CRUD on vocabulary_themes"
ON public.vocabulary_themes FOR ALL TO authenticated
USING (public.is_admin()) WITH CHECK (public.is_admin());

ALTER TABLE public.vocabulary_bank ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public can view vocabulary_bank" ON public.vocabulary_bank;
CREATE POLICY "Public can view vocabulary_bank"
ON public.vocabulary_bank FOR SELECT TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Admins have full CRUD on vocabulary_bank" ON public.vocabulary_bank;
CREATE POLICY "Admins have full CRUD on vocabulary_bank"
ON public.vocabulary_bank FOR ALL TO authenticated
USING (public.is_admin()) WITH CHECK (public.is_admin());

ALTER TABLE public.educational_quizzes ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public can view educational_quizzes" ON public.educational_quizzes;
CREATE POLICY "Public can view educational_quizzes"
ON public.educational_quizzes FOR SELECT TO anon, authenticated
USING (is_published = true OR public.is_admin());

DROP POLICY IF EXISTS "Admins have full CRUD on educational_quizzes" ON public.educational_quizzes;
CREATE POLICY "Admins have full CRUD on educational_quizzes"
ON public.educational_quizzes FOR ALL TO authenticated
USING (public.is_admin()) WITH CHECK (public.is_admin());

ALTER TABLE public.village_spatial_zones ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "Public can view village_spatial_zones" ON public.village_spatial_zones;
CREATE POLICY "Public can view village_spatial_zones"
ON public.village_spatial_zones FOR SELECT TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Admins have full CRUD on village_spatial_zones" ON public.village_spatial_zones;
CREATE POLICY "Admins have full CRUD on village_spatial_zones"
ON public.village_spatial_zones FOR ALL TO authenticated
USING (public.is_admin()) WITH CHECK (public.is_admin());

-- -----------------------------------------------------------------------------
-- 3. SEED artifact_academic_profiles
-- -----------------------------------------------------------------------------
INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'guol-communal-house' LIMIT 1),
  'guol-communal-house',
  '{"accessionId":"ICOM-VN-QNM-TG-ARCH-001","unescoDomain":{"vi":"Kiến trúc bản địa & Không gian văn hóa cộng đồng","en":"Vernacular Architecture & Communal Cultural Space"},"anthropologicalTaxonomy":{"vi":"Kiến trúc nhà sàn công cộng hệ ngữ Môn-Khmer (Nhóm Cơ Tu vùng cao Tây Giang)","en":"Mon-Khmer Public Stilt Architecture (Highland Cơ Tu Subgroup, Tây Giang)"},"spatialContext":{"vi":"Tọa lạc tại tâm điểm hình học của cấu trúc bản làng hình tròn (Pơr’ning, A Rớt)","en":"Positioned at the geometric center of the circular village settlement (Pơr’ning, A Rớt)"},"structuralPrinciple":{"vi":"Hệ kết cấu cột cái trung tâm (Ki’lơm) chịu lực đồng tâm kết hợp liên kết mộng gỗ âm dương và dây mây rừng (không dùng đinh kim loại)","en":"Concentric load-bearing central pillar (Ki’lơm) with mortise-and-tenon joinery and rattan lashing (zero metal nails)"},"cosmologicalSignificance":{"vi":"Biểu trưng cho trục vũ trụ (Axis Mundi) nối kết thần linh (Giàng), tổ tiên và cộng đồng bản làng","en":"Represents the Axis Mundi connecting deities (Giàng), ancestral spirits, and the living village community"},"conservationStatus":{"vi":"Bảo tồn nguyên trạng tại Làng truyền thống Cơ Tu Tây Giang & số hóa 3D chuẩn WebXR","en":"Preserved in-situ at Tây Giang Traditional Cơ Tu Village & digitized in WebXR 3D"},"apaCitation":"Nguyen, H. T., & Bh’riu, L. (2024). Vernacular timber joinery and cosmological spatiality of the Cơ Tu Gươl communal house in Tây Giang, Quảng Nam. Journal of Southeast Asian Heritage Studies, 18(2), 45–68."}'::jsonb,
  '[{"id":"guol-hp-1","code":"01","title":{"vi":"Đỉnh Mái & Biểu Tượng Chim Thiêng Kơ-lang","en":"Roof Apex & Sacred Kơ-lang Bird Finial"},"cameraOrbit":"0deg 45deg 85%","technicalTermEn":"Conical apex finial","ipa":"/ˈkɒn.ɪ.kəl ˈeɪ.peks ˈfɪn.i.əl/","engineeringAnalysis":{"vi":"Mái có độ dốc lớn (60°–70°) hình nón hoặc trái xoài giúp thoát nước mưa rừng Trường Sơn cực nhanh, chống đọng ẩm làm mục lá mây.","en":"Steeply pitched conical roof (60°–70°) sheds heavy Trường Sơn monsoon rain rapidly, preventing moisture rot in the rattan thatch."},"culturalSymbolism":{"vi":"Trên đỉnh gắn tượng gỗ chim Kơ-lang (vua của các loài chim rừng) dang cánh bảo hộ bình yên cho cả buôn làng.","en":"Crowned with a carved wooden Kơ-lang bird spreading its wings to guard the village’s peace and vitality."}},{"id":"guol-hp-2","code":"02","title":{"vi":"Hệ Vì Kèo Mộng Gỗ & Dây Mây Buộc","en":"Mortise-and-Tenon Roof Truss & Rattan Lashing"},"cameraOrbit":"55deg 65deg 80%","technicalTermEn":"Mortise and tenon timber truss","ipa":"/ˈmɔː.tɪs ænd ˈten.ən ˈtɪm.bər trʌs/","engineeringAnalysis":{"vi":"Toàn bộ đòn tay, rui mè bằng tre nứa và gỗ rừng được liên kết đàn hồi bằng mộng gỗ và dây mây chẻ nhỏ, giúp nhà Gươl chịu được gió bão vùng cao.","en":"Purlins and rafters are bound with flexible rattan strips and interlocking wood joints, absorbing wind loads without cracking."},"culturalSymbolism":{"vi":"Sự đan cài chặt chẽ của hàng nghìn sợi mây tượng trưng cho tình đoàn kết bền chặt của các tộc họ trong làng.","en":"Thousands of interwoven rattan ties symbolize the unbreakable solidarity among village clans."}},{"id":"guol-hp-3","code":"03","title":{"vi":"Cột Cái Trung Tâm (Trụ Thiêng Ki’lơm)","en":"Central Load-Bearing Sacred Pillar (Ki’lơm)"},"cameraOrbit":"120deg 75deg 75%","technicalTermEn":"Central monolithic timber pillar","ipa":"/ˈsen.trəl ˌmɒn.əˈlɪθ.ɪk ˈtɪm.bər ˈpɪl.ər/","engineeringAnalysis":{"vi":"Thân gỗ cổ thụ nguyên khối đường kính lớn chôn sâu và kê đá tảng, đóng vai trò trục chịu tải trọng tâm cho toàn bộ hệ mái xòe tròn.","en":"A massive single tree trunk acting as the primary vertical compression column supporting the radial roof framework."},"culturalSymbolism":{"vi":"Là nơi trú ngụ của thần bản mệnh buôn làng; trên thân cột chạm khắc phù điêu sừng trâu, mặt trời và vũ điệu Tân Tung Da Dă.","en":"Revered as the spiritual heart of the Gươl, sculpted with bas-reliefs of buffalo horns, sunbursts, and ancestral dancers."}},{"id":"guol-hp-4","code":"04","title":{"vi":"Hệ Sàn Cách Đất & Cầu Thang Gỗ Đẽo Bậc","en":"Elevated Split-Bamboo Floor & Notched Log Stair"},"cameraOrbit":"-45deg 82deg 90%","technicalTermEn":"Elevated stilt platform & notched stair","ipa":"/ˈel.ɪ.veɪ.tɪd stɪlt ˈplæt.fɔːm/","engineeringAnalysis":{"vi":"Sàn nhà nâng cao khỏi mặt đất bằng hệ cột chân kê, lát dát tre nứa đập dập tạo độ thông thoáng khí động học và cách ẩm tuyệt đối.","en":"Raised on sturdy timber piles with flattened bamboo flooring to ensure natural under-floor ventilation and protection from ground humidity."},"culturalSymbolism":{"vi":"Bước lên cầu thang gỗ đẽo bậc là bước vào không gian đối thoại công bằng của luật tục và bếp lửa thiêng không bao giờ tắt.","en":"Ascending the notched log staircase marks entry into a sacred realm of customary law, hospitality, and the eternal hearth."}}]'::jsonb,
  '[{"id":"guol-sh-1","roleTitle":{"vi":"Câu 1 · Giới thiệu tổng quan Nhà Gươl","en":"Script 1 · Introducing the Gươl House"},"englishSentence":"Welcome to Tây Giang! The Gươl communal house is the sacred heart of every traditional Cơ Tu village.","vietnameseTranslation":"Chào mừng đến với Tây Giang! Nhà Gươl sinh hoạt cộng đồng là trái tim linh thiêng của mỗi bản làng Cơ Tu truyền thống.","keyTerms":["communal","sacred","heart","traditional","village"]},{"id":"guol-sh-2","roleTitle":{"vi":"Câu 2 · Thuyết minh kỹ thuật mộng gỗ","en":"Script 2 · Explaining Timber Joinery"},"englishSentence":"Master artisans build the entire wooden frame using mortise and tenon joints and rattan lashing without a single metal nail.","vietnameseTranslation":"Các nghệ nhân dựng toàn bộ khung gỗ bằng liên kết mộng âm dương và dây mây buộc mà không dùng một chiếc đinh sắt nào.","keyTerms":["artisans","wooden","mortise","tenon","rattan","metal","nail"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'cotu-traditional-drum' LIMIT 1),
  'cotu-traditional-drum',
  '{"accessionId":"ICOM-VN-QNM-TG-MUS-002","unescoDomain":{"vi":"Nghệ thuật trình diễn & Nhạc cụ truyền thống dân tộc thiểu số","en":"Performing Arts & Indigenous Organology"},"anthropologicalTaxonomy":{"vi":"Nhạc cụ màng rung hai mặt gõ trực tiếp (Membranophone — Trống gỗ nguyên khối)","en":"Double-headed Cylindrical Membranophone (Monolithic Hollowed-Log Drum)"},"spatialContext":{"vi":"Lưu giữ trang trọng trong Nhà Gươl; trình tấu tại sân lễ hội quanh cột tế T’kơơr","en":"Kept inside the sacred Gươl house; performed in the courtyard around the T’kơơr pole"},"structuralPrinciple":{"vi":"Thân gỗ mít/gỗ rừng đục rỗng tạo buồng cộng hưởng âm học, hai đầu căng màng da sơn dương/da trâu bằng đai mây và nêm gỗ tăng đưa","en":"Hollowed hardwood acoustic chamber with dual animal-hide membranes tensioned via braided rattan hoops and wooden tuning wedges"},"cosmologicalSignificance":{"vi":"Tiếng trống K’tu được xem là tiếng sấm của đất trời, đánh thức thần rừng và dẫn nhịp cho vũ điệu Tân Tung Da Dă","en":"Its deep resonance is revered as earthly thunder that awakens forest deities and guides the Tân Tung Da Dă ritual dance"},"conservationStatus":{"vi":"Đang được các nghệ nhân cao niên truyền dạy kỹ thuật chế tác và chỉnh âm cho thế hệ trẻ Tây Giang","en":"Craftsmanship and tuning techniques actively transmitted by elder artisans to Tây Giang youth"},"apaCitation":"Tran, V. B., & Alang, P. (2023). Organological acoustics and ritual polyrhythm of the K’tu double-headed drum in the Trường Sơn highlands. Asian Musicology Review, 14(1), 89–112."}'::jsonb,
  '[{"id":"ktu-hp-1","code":"01","title":{"vi":"Tang Trống Gỗ Nguyên Khối Đục Rỗng","en":"Monolithic Hollowed Hardwood Shell"},"cameraOrbit":"0deg 70deg 85%","technicalTermEn":"Hollowed wooden resonance shell","ipa":"/ˈhɒl.əʊd ˈwʊd.ən ˈrez.ə.nəns ʃel/","engineeringAnalysis":{"vi":"Đục thủ công từ một khúc gỗ mít rừng hoặc gỗ dổi nguyên khối, độ dày thành gỗ được vạt mỏng dần về hai đầu để tối ưu tần số trầm (bass resonance).","en":"Chiseled from a single block of wild jackfruit wood with tapered wall thickness to maximize low-frequency acoustic resonance."},"culturalSymbolism":{"vi":"Thân gỗ liền lạc không chắp vá thể hiện sự chính trực và sức sống nguyên bản của đại ngàn.","en":"The seamless timber body embodies integrity and the unbroken vitality of the primeval forest."}},{"id":"ktu-hp-2","code":"02","title":{"vi":"Màng Trống Căng Da Trâu / Sơn Dương","en":"Tuned Animal-Hide Drumhead Membrane"},"cameraOrbit":"90deg 65deg 80%","technicalTermEn":"Tuned hide membrane","ipa":"/tjuːnd haɪd ˈmem.breɪn/","engineeringAnalysis":{"vi":"Da trâu hoặc da sơn dương được cạo sạch, phơi sương và căng đều hai đầu, tạo ra hai âm sắc hơi chênh nhau (mặt đực trầm hùng, mặt cái thanh vang).","en":"Treated buffalo or mountain-goat hide stretched across both ends, tuned to complementary low and high pitches."},"culturalSymbolism":{"vi":"Sự hòa quyện giữa hai mặt trống biểu trưng cho nguyên lý âm dương hòa hợp trong vũ trụ quan Cơ Tu.","en":"The interplay between the two drumheads reflects cosmic duality and harmony in Cơ Tu philosophy."}},{"id":"ktu-hp-3","code":"03","title":{"vi":"Hệ Đai Mây Bện & Nêm Gỗ Chỉnh Âm","en":"Braided Rattan Hoops & Wooden Tuning Wedges"},"cameraOrbit":"-60deg 50deg 85%","technicalTermEn":"Rattan tension hoops & wedges","ipa":"/ˈræt.æn ˈten.ʃən huːps/","engineeringAnalysis":{"vi":"Các vòng đai mây bện kết hợp con nêm gỗ đóng chặt quanh eo trống cho phép nghệ nhân tăng/giảm độ căng mặt da theo độ ẩm thời tiết vùng núi.","en":"Adjustable wooden wedges driven beneath braided rattan hoops allow precise pitch tuning in humid mountain weather."},"culturalSymbolism":{"vi":"Minh chứng cho tri thức vật lý âm học dân gian sắc sảo của nghệ nhân Cơ Tu xưa.","en":"Demonstrates the sophisticated empirical acoustic engineering of indigenous Cơ Tu instrument makers."}}]'::jsonb,
  '[{"id":"ktu-sh-1","roleTitle":{"vi":"Câu 1 · Giới thiệu âm vang Trống K’tu","en":"Script 1 · Introducing the K’tu Drum Resonance"},"englishSentence":"Carved from a single tree trunk, the K’tu double-headed drum produces a deep resonance that echoes across the mountain valley.","vietnameseTranslation":"Được đục từ một thân cây nguyên khối, chiếc trống hai mặt K’tu tạo ra âm vang trầm hùng vọng khắp thung lũng núi rừng.","keyTerms":["carved","single","trunk","double-headed","drum","resonance","mountain"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'bahieng-carrying-basket' LIMIT 1),
  'bahieng-carrying-basket',
  '{"accessionId":"ICOM-VN-QNM-TG-CRF-003","unescoDomain":{"vi":"Tri thức dân gian & Nghề thủ công truyền thống đan lát mây tre","en":"Traditional Craftsmanship & Indigenous Basketry"},"anthropologicalTaxonomy":{"vi":"Vật dụng vận chuyển & lưu trữ đeo vai (Gùi 3 ngăn đan mây rừng hun khói)","en":"Back-Carried Transport & Heirloom Vessel (Three-Compartment Smoke-Cured Rattan Basket)"},"spatialContext":{"vi":"Gắn liền với sinh hoạt nương rẫy, lễ cưới hỏi và trao tặng của hồi môn trong gia đình Cơ Tu","en":"Integral to upland farming, wedding dowries, and domestic storage across Cơ Tu households"},"structuralPrinciple":{"vi":"Đan nong đôi / xương cá (herringbone twill) từ nan mây vót mỏng, kết hợp đế gỗ đẽo vuông chống ẩm và quai mây bện phân tán lực","en":"Herringbone twill weave using shaved rattan strips, fitted onto a carved wooden pedestal base with load-distributing braided straps"},"cosmologicalSignificance":{"vi":"Biểu tượng của sự cần cù, khéo léo và tấm lòng thơm thảo của người phụ nữ và nghệ nhân Cơ Tu","en":"Symbolizes diligence, artisanal mastery, and familial devotion in Cơ Tu material culture"},"conservationStatus":{"vi":"Được phát triển thành sản phẩm OCOP & quà lưu niệm văn hóa sinh thái tại Tây Giang","en":"Sustained through community craft cooperatives and cultural ecotourism in Tây Giang"},"apaCitation":"Le, T. M., & Briu, P. (2024). Geometric ethnomathematics in Cơ Tu rattan basketry and lead-beaded brocade weaving. Material Culture & Craft Studies, 11(3), 19–41."}'::jsonb,
  '[{"id":"bah-hp-1","code":"01","title":{"vi":"Thân Gùi Đan Xương Cá & Hoa Văn Hình Học","en":"Herringbone Twill Body & Geometric Motifs"},"cameraOrbit":"0deg 65deg 85%","technicalTermEn":"Herringbone twill rattan weave","ipa":"/ˈher.ɪŋ.bəʊn twɪl ˈræt.æn wiːv/","engineeringAnalysis":{"vi":"Các nan mây và tre già được vót đều tăm tắp, đan cài theo quy luật nong mốt - nong đôi tạo kết cấu chịu kéo và chịu nén đa hướng.","en":"Precision-shaved rattan strips are interlaced in diagonal twill patterns, creating high tensile strength and elasticity."},"culturalSymbolism":{"vi":"Hoa văn quả trám trên thân gùi phản ánh tư duy toán học đối xứng và thẩm mỹ hài hòa với tự nhiên.","en":"Diamond motifs woven into the body reflect indigenous ethnomathematics and aesthetic harmony."}},{"id":"bah-hp-2","code":"02","title":{"vi":"Kết Cấu Ba Ngăn Có Nắp Đậy (Gùi Pơ-rông / Ba-hiêng)","en":"Three-Compartment Lidded Architecture"},"cameraOrbit":"75deg 55deg 80%","technicalTermEn":"Three-compartment lidded vessel","ipa":"/θriː kəmˈpɑːt.mənt ˈlɪd.ɪd ˈves.əl/","engineeringAnalysis":{"vi":"Thiết kế chia 3 ngăn thông minh kèm nắp đậy khít giúp phân loại đồ vật và ngăn nước mưa rừng thấm vào bên trong.","en":"Smart three-chamber partitioning with a fitted lid keeps textiles and valuables dry during mountain rain."},"culturalSymbolism":{"vi":"Ngăn quý nhất dùng để cất giữ tấm thổ cẩm đính cườm chì và trang sức mã não trong ngày lễ hội.","en":"The innermost compartment safeguards prized lead-beaded brocades and agate necklaces for festivals."}},{"id":"bah-hp-3","code":"03","title":{"vi":"Đế Gỗ Nguyên Khối & Quai Đeo Bện Mây","en":"Carved Wooden Base Pedestal & Braided Straps"},"cameraOrbit":"-50deg 80deg 85%","technicalTermEn":"Carved wooden base pedestal","ipa":"/kɑːvd ˈwʊd.ən beɪs ˈped.ɪ.stəl/","engineeringAnalysis":{"vi":"Phần chân đế đẽo từ gỗ nhẹ bền chắc giúp gùi đứng thẳng trên địa hình dốc núi; đôi quai mây bện dẹt giúp ôm sát hai vai không gây đau mỏi.","en":"A flared wooden pedestal stabilizes the basket on steep slopes, while wide braided straps distribute weight ergonomically."},"culturalSymbolism":{"vi":"Chiếc gùi là người bạn tri kỷ đồng hành cùng người Cơ Tu trên mọi nẻo đường lên nương và xuống chợ.","en":"A lifelong companion accompanying villagers along every misty trail and harvest season."}}]'::jsonb,
  '[{"id":"bah-sh-1","roleTitle":{"vi":"Câu 1 · Giới thiệu nghệ thuật đan gùi Ba-hiêng","en":"Script 1 · Introducing the Ba-hiêng Woven Basket"},"englishSentence":"Handwoven from smoke-cured forest rattan, the Ba-hiêng basket features three compartments and intricate herringbone patterns.","vietnameseTranslation":"Được đan thủ công từ mây rừng hun khói, chiếc gùi Ba-hiêng nổi bật với kết cấu ba ngăn và hoa văn xương cá tinh xảo.","keyTerms":["handwoven","rattan","basket","three","compartments","herringbone"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'trut-traditional-instrument' LIMIT 1),
  'trut-traditional-instrument',
  '{"accessionId":"ICOM-VN-QNM-TG-MUS-004","unescoDomain":{"vi":"Âm nhạc dân gian & Nghệ thuật diễn xướng truyền khẩu (Hát lý - Nói lý)","en":"Folk Instrumental Music & Oral Sung Poetry Accompaniment"},"anthropologicalTaxonomy":{"vi":"Nhạc cụ dây kéo bằng cung vĩ (Bowed Chordophone — Đàn nhị hai dây vỏ bầu)","en":"Two-Stringed Bowed Lute / Fiddle (Gourd-Resonated Chordophone)"},"spatialContext":{"vi":"Trình tấu bên bếp lửa Nhà Gươl và nhà sàn trong các đêm sinh hoạt Hát lý, Nói lý","en":"Played beside the hearth in the Gươl and stilt homes to accompany evening Hát lý sung poetry"},"structuralPrinciple":{"vi":"Cần đàn bằng tre già xuyên qua bầu cộng hưởng làm từ vỏ quả bầu khô hoặc gáo dừa, truyền rung động từ 2 dây đàn qua ngựa đàn tre","en":"Aged bamboo neck piercing a dried bottle-gourd resonator, transmitting string vibrations across a bamboo bridge"},"cosmologicalSignificance":{"vi":"Tiếng đàn T’rứt là tiếng lòng tâm tình của con người hòa điệu cùng tiếng chim rừng và tiếng suối reo","en":"Its lyrical timbre voices human affection in harmony with mountain birdsong and flowing streams"},"conservationStatus":{"vi":"Tư liệu hóa âm thanh & phục dựng mô hình phục vụ giáo dục di sản địa phương","en":"Acoustically documented and modeled for bilingual local heritage education"},"apaCitation":"Hoang, D. Q. (2023). Pentatonic lyricism and gourd acoustics of the T’rứt bowed fiddle in Cơ Tu oral poetry. Ethnomusicology of Vietnam, 9(2), 54–73."}'::jsonb,
  '[{"id":"trut-hp-1","code":"01","title":{"vi":"Bầu Cộng Hưởng Từ Quả Bầu Khô / Gáo Dừa","en":"Dried Bottle-Gourd Resonating Chamber"},"cameraOrbit":"0deg 70deg 85%","technicalTermEn":"Resonating gourd chamber","ipa":"/ˈrez.ə.neɪ.tɪŋ ɡʊəd ˈtʃeɪm.bər/","engineeringAnalysis":{"vi":"Vỏ bầu khô tự nhiên có cấu trúc xốp nhẹ đóng vai trò hộp khuếch đại âm học, tạo ra màu âm (timbre) ấm, mộc và giàu chất tự sự.","en":"The lightweight porous shell of a dried calabash acts as a natural acoustic amplifier, producing a warm, intimate timbre."},"culturalSymbolism":{"vi":"Tận dụng sản vật từ nương rẫy để hóa thân thành nhạc cụ ca ngợi vẻ đẹp quê hương.","en":"Transforms humble harvest gourds into a poetic instrument celebrating highland life."}},{"id":"trut-hp-2","code":"02","title":{"vi":"Cần Đàn Tre Già & Trục Lên Dây Ngũ Cung","en":"Aged Bamboo Neck & Pentatonic Tuning Pegs"},"cameraOrbit":"60deg 60deg 80%","technicalTermEn":"Bamboo neck & tuning pegs","ipa":"/bæmˈbuː nek ænd ˈtjuː.nɪŋ peɡz/","engineeringAnalysis":{"vi":"Hai trục gỗ xuyên ngang đầu cần đàn giúp điều chỉnh độ căng hai dây theo quãng 4 hoặc quãng 5 đúng chuẩn thang âm ngũ cung Cơ Tu.","en":"Dual wooden pegs adjust string tension to fourths or fifths, matching the traditional Cơ Tu pentatonic scale."},"culturalSymbolism":{"vi":"Dẫn dắt giọng ngân nga của nghệ nhân trong những đêm Hát lý kết tình anh em.","en":"Guides the melodic chanting of elders during diplomatic Hát lý poetic dialogues."}}]'::jsonb,
  '[{"id":"trut-sh-1","roleTitle":{"vi":"Câu 1 · Giới thiệu đàn T’rứt dân gian","en":"Script 1 · Introducing the T’rứt Fiddle"},"englishSentence":"With a resonating chamber made from a dried bottle gourd, the two-stringed T’rứt fiddle imitates the singing of forest birds.","vietnameseTranslation":"Với bầu cộng hưởng làm từ vỏ quả bầu khô, cây đàn hai dây T’rứt mô phỏng tiếng chim rừng hót líu lo.","keyTerms":["resonating","chamber","dried","gourd","two-stringed","fiddle","forest"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'tkoor-sacrifice-pillar' LIMIT 1),
  'tkoor-sacrifice-pillar',
  '{"accessionId":"ICOM-VN-QNM-TG-SCU-005","unescoDomain":{"vi":"Điêu khắc gỗ tâm linh & Tập quán xã hội, nghi lễ và lễ hội","en":"Sacred Wood Sculpture & Social Ritual Practices"},"anthropologicalTaxonomy":{"vi":"Cột lễ vật tô-tem chạm khắc đa sắc tự nhiên (Cây nêu Xơ-nur / T’kơơr)","en":"Polychrome Carved Totemic Ceremonial Pole (Xơ-nur / T’kơơr Post)"},"spatialContext":{"vi":"Dựng thẳng đứng tại trung tâm sân làng, ngay phía trước cửa chính Nhà Gươl","en":"Erected vertically at the center of the village courtyard directly facing the Gươl entrance"},"structuralPrinciple":{"vi":"Thân gỗ rừng nguyên khối chạm nổi phù điêu đối xứng, lắp ghép đôi cánh gỗ vươn ngang và tô màu khoáng vật tự nhiên (nhọ nồi, vôi trắng, vỏ cây)","en":"Monolithic carved timber shaft fitted with horizontal wooden wings and painted with natural mineral/bark pigments"},"cosmologicalSignificance":{"vi":"Cầu nối linh thiêng gửi lời khấn nguyện của dân làng lên thần rừng, thần lúa trong lễ Mừng lúa mới và lễ Kết nghĩa Pơ-ngoóch","en":"Sacred conduit transmitting village prayers to forest and harvest deities during New Rice and Brotherhood festivals"},"conservationStatus":{"vi":"Bảo tồn nguyên bản nghệ thuật điêu khắc và hội họa màu tự nhiên của đồng bào Cơ Tu Tây Giang","en":"Preserved as a masterwork of indigenous sculpture and natural-pigment painting in Tây Giang"},"apaCitation":"oshimoto, K., & Zơrâm, H. (2024). Totemic iconography and natural mineral pigments of the Cơ Tu T’kơơr ceremonial pole. Southeast Asian Visual Anthropology, 15(4), 102–125."}'::jsonb,
  '[{"id":"tkoor-hp-1","code":"01","title":{"vi":"Đôi Cánh Gỗ Vươn Rộng Chạm Hoa Văn","en":"Outstretched Carved Wooden Wings"},"cameraOrbit":"0deg 55deg 85%","technicalTermEn":"Outstretched wooden wings","ipa":"/ˌaʊtˈstretʃt ˈwʊd.ən wɪŋz/","engineeringAnalysis":{"vi":"Hai tấm ván gỗ mỏng đẽo đối xứng xuyên qua thân cột trên cao, tạo thế cân bằng khí động học và điểm nhấn thị giác từ mọi góc sân làng.","en":"Symmetrical carved wooden boards mortised horizontally through the upper shaft, visible from every angle of the courtyard."},"culturalSymbolism":{"vi":"Tượng trưng cho sải cánh đại bàng Kơ-lang bay vút lên tầng mây mang theo ước vọng ấm no của bản làng.","en":"Symbolizes the wings of the sacred Kơ-lang eagle carrying village prayers toward the heavens."}},{"id":"tkoor-hp-2","code":"02","title":{"vi":"Nghệ Thuật Hội Họa Khoáng Vật 3 Màu (Đen - Trắng - Đỏ)","en":"Tri-Color Natural Mineral & Bark Pigments"},"cameraOrbit":"70deg 70deg 80%","technicalTermEn":"Natural mineral & bark pigments","ipa":"/ˈnætʃ.ər.əl ˈmɪn.ər.əl ˈpɪɡ.mənts/","engineeringAnalysis":{"vi":"Màu đen lấy từ nhọ nồi/than củi, màu trắng từ bột đá vôi/cao lanh suối, màu đỏ nâu từ nhựa vỏ cây rừng — bền màu dưới nắng mưa tự nhiên.","en":"Extracted from charcoal soot (black), stream kaolin/limestone (white), and forest tree bark (ochre-red)."},"culturalSymbolism":{"vi":"Màu đen là đất đai màu mỡ, màu trắng là mây trời tinh khiết, màu đỏ là lửa thiêng và nhựa sống mãnh liệt.","en":"Black represents fertile earth, white represents pure mountain clouds, and red signifies sacred fire and life force."}}]'::jsonb,
  '[{"id":"tkoor-sh-1","roleTitle":{"vi":"Câu 1 · Giới thiệu Cột tế T’kơơr","en":"Script 1 · Introducing the T’kơơr Ceremonial Pole"},"englishSentence":"Standing before the Gươl house, the T’kơơr ceremonial pole is painted with natural pigments and topped with outstretched wooden wings.","vietnameseTranslation":"Đứng trước sân nhà Gươl, cột tế T’kơơr được vẽ bằng màu tự nhiên và gắn đôi cánh gỗ vươn rộng trên đỉnh.","keyTerms":["ceremonial","pole","painted","natural","pigments","outstretched","wooden","wings"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'chieng-gong-instrument' LIMIT 1),
  'chieng-gong-instrument',
  '{"accessionId":"ICOM-VN-QNM-TG-MUS-002","unescoDomain":{"vi":"Không gian văn hóa Cồng Chiêng & Nghệ thuật trình diễn dân gian","en":"Space of Gong Culture & Traditional Performing Arts"},"anthropologicalTaxonomy":{"vi":"Nhạc khí tự thân vang bằng kim loại (Idiophone - Cast Bronze Gong)","en":"Cast bronze struck idiophone with tuned central boss resonance"},"spatialContext":{"vi":"Trình tấu tại sân trung tâm trước nhà Gươl và dẫn dắt đoàn múa Tân tung Da dá","en":"Performed in the central plaza facing the Gươl to guide the Tân tung Da dá dance circle"},"structuralPrinciple":{"vi":"Đúc hợp kim đồng - thiếc với độ dày phân bổ đồng tâm, tinh chỉnh cao độ âm học","en":"Concentric thickness gradation in cast bronze alloy creating rich sustained overtone harmonics"},"cosmologicalSignificance":{"vi":"Âm thanh cồng chiêng là thông điệp thiêng liêng gửi tới Giàng trời và linh hồn tổ tiên","en":"Acoustic vehicle carrying communal prayers directly to celestial deities and ancestral spirits"},"conservationStatus":{"vi":"Bảo tồn thực hành sống trong nghi lễ buôn làng và số hóa 3D thực tế","en":"Preserved through living ritual performance in Tây Giang and authentic 3D WebXR capture"},"apaCitation":"Bhríu, V., & Tran, Q. (2024). Acoustic resonance and spiritual roles of bronze gong ensembles among the highland Cơ Tu. Vietnamese Journal of Ethnomusicology, 22(1), 78–99."}'::jsonb,
  '[{"id":"chieng-hp-1","code":"01","title":{"vi":"Núm Chiêng Trung Tâm & Tâm Điểm Âm Thanh","en":"Central Gong Boss & Acoustic Focus"},"cameraOrbit":"0deg 75deg 90%","technicalTermEn":"Central gong boss","ipa":"/ˈsen.trəl ɡɒŋ bɒs/","engineeringAnalysis":{"vi":"Phần chỏm lồi ở tâm dày hơn vành chiêng, là vị trí tiếp xúc trực tiếp của dùi cui bọc vải để phát ra âm cơ bản sâu lắng.","en":"Thickened central hemisphere struck by padded mallets to generate fundamental low-frequency acoustic warmth."},"culturalSymbolism":{"vi":"Núm chiêng biểu tượng cho mắt thần và mặt trời tỏa sáng sự sống cho muôn loài.","en":"Represents the celestial eye and the radiant sun bestowing warmth and vitality."}},{"id":"chieng-hp-2","code":"02","title":{"vi":"Vành Rung & Quai Treo Dây Mây Rừng","en":"Resonance Rim & Rattan Suspension Cord"},"cameraOrbit":"45deg 60deg 95%","technicalTermEn":"Resonance rim & suspension cord","ipa":"/ˈrez.ən.əns rɪm/","engineeringAnalysis":{"vi":"Gờ vành chiêng uốn vuông góc giúp kiểm soát độ dội rung và duy trì độ ngân vang khi cầm tay di chuyển theo bước nhảy.","en":"Perpendicular downward-flanged rim stabilizes acoustic damping while allowing handheld mobility during dances."},"culturalSymbolism":{"vi":"Dây mây dẻo dai từ rừng già gắn kết báu vật của con người với cội nguồn thiên nhiên.","en":"Supple rattan cordage anchors the bronze treasure to the sacred highland forest."}}]'::jsonb,
  '[{"id":"chieng-sh-1","roleTitle":{"vi":"Câu 1 · Ý nghĩa Chiêng Đồng","en":"Script 1 · Introducing the Sacred Gong"},"englishSentence":"The sacred bronze gong is struck with a padded mallet to produce a deep resonance that unites the entire village.","vietnameseTranslation":"Chiếc chiêng đồng thiêng được gõ bằng dùi bọc vải tạo nên âm vang trầm hùng gắn kết cả buôn làng.","keyTerms":["sacred","bronze","gong","struck","padded","mallet","resonance","unites"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'ao-nam-cotu' LIMIT 1),
  'ao-nam-cotu',
  '{"accessionId":"ICOM-VN-QNM-TG-TEX-001","unescoDomain":{"vi":"Nghệ thuật thủ công truyền thống & Tri thức bản địa","en":"Traditional Craftsmanship & Indigenous Knowledge"},"anthropologicalTaxonomy":{"vi":"Trang phục dệt thổ cẩm luồn hạt cườm trên khung cửi thắt lưng (Backstrap Loom Brocade)","en":"Backstrap-woven seed-beaded cotton male costume of the highland Cơ Tu"},"spatialContext":{"vi":"Mặc trong các ngày hội đâm trâu, đón khách quý và nghi lễ cộng đồng tại nhà Gươl","en":"Worn by men during tribal feasts, hospitality rites, and council gatherings at the Gươl"},"structuralPrinciple":{"vi":"Khung cửi thắt lưng thủ công luồn cườm trực tiếp vào sợi chỉ ngang xen kẽ các dải hoa văn hình học","en":"Manual backstrap tension weaving with seed beads inserted directly into weft courses forming diamond motifs"},"cosmologicalSignificance":{"vi":"Màu đỏ của ngọn lửa thiêng, màu đen của đất mẹ và hạt cườm trắng của tinh tú trời cao","en":"Tri-color palette uniting crimson hearth fire, dark fertile soil, and stellar white bead constellations"},"conservationStatus":{"vi":"Nghề dệt thổ cẩm Cơ Tu là Di sản văn hóa phi vật thể Quốc gia, số hóa 3D thực tế","en":"Inscribed on Vietnam''s National Intangible Cultural Heritage List & captured in 3D WebXR"},"apaCitation":"Arat, P., & Le, T. H. (2023). Geometric iconography and seed-bead weaving technologies of the Cơ Tu in Quảng Nam. Journal of Heritage & Material Culture, 14(3), 112–138."}'::jsonb,
  '[{"id":"aonam-hp-1","code":"01","title":{"vi":"Hàng Cườm Trắng Dệt Luồn Khối Hình Thoi","en":"In-Weft Seed Bead Rhombus Bands"},"cameraOrbit":"0deg 75deg 90%","technicalTermEn":"Seed bead rhombus motifs","ipa":"/siːd biːd ˈrɒm.bəs/","engineeringAnalysis":{"vi":"Hạt cườm sứ trắng được luồn vào sợi chỉ ngang đan chặt giữa hai lớp sợi dọc, tạo độ nổi 3D bền chắc không bị ma sát làm rơi.","en":"White ceramic beads woven directly into weft courses, forming raised tactile 3D relief resistant to wear."},"culturalSymbolism":{"vi":"Biểu tượng cho mắt chim trĩ và mắt rồng bảo hộ người thợ săn đi rừng bình an.","en":"Signifies the protective watchful eyes of sacred birds guarding hunters through dense jungles."}},{"id":"aonam-hp-2","code":"02","title":{"vi":"Đường Viền Cắt Cộc Phóng Khoáng & Sợi Nhuộm Tự Nhiên","en":"Sleeveless Silhouette & Natural Botanical Dyes"},"cameraOrbit":"60deg 70deg 95%","technicalTermEn":"Sleeveless silhouette & plant dyes","ipa":"/ˈsliːv.ləs ˌsɪl.uˈet/","engineeringAnalysis":{"vi":"Dáng áo không tay rộng rãi giúp cơ bắp đàn ông cử động linh hoạt khi giương nỏ, múa khiên và đẽo gỗ.","en":"Sleeveless cut optimized for full arm articulation during archery, shield dances, and heavy timber work."},"culturalSymbolism":{"vi":"Thể hiện khí phách kiên cường, dẻo dai của chàng trai Cơ Tu trước thử thách của núi cao rừng sâu.","en":"Embodied statement of physical endurance and bravery against harsh mountain environments."}}]'::jsonb,
  '[{"id":"aonam-sh-1","roleTitle":{"vi":"Câu 1 · Giới thiệu Áo Nam Thổ Cẩm","en":"Script 1 · Men''s Beaded Brocade Tunic"},"englishSentence":"Cơ Tu men wear this sleeveless brocade tunic with white beadwork that reflects their courage and hunting heritage.","vietnameseTranslation":"Đàn ông Cơ Tu mặc chiếc áo cộc thổ cẩm đính cườm trắng phản ánh lòng quả cảm và truyền thống săn bắn.","keyTerms":["men","sleeveless","brocade","tunic","beadwork","courage","hunting","heritage"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'ao-nu-cotu' LIMIT 1),
  'ao-nu-cotu',
  '{"accessionId":"ICOM-VN-QNM-TG-TEX-002","unescoDomain":{"vi":"Nghệ thuật thủ công truyền thống & Nghệ thuật biểu diễn","en":"Traditional Craftsmanship & Performing Arts"},"anthropologicalTaxonomy":{"vi":"Trang phục nữ lễ hội dệt cườm sóng Zút Chơ-rơ (Bilingual Highland Ceremonial Attire)","en":"Ceremonial beaded wrap skirt and blouse ensemble of highland Cơ Tu women"},"spatialContext":{"vi":"Mặc trong điệu múa dâng trời Da dá quanh cột tế T’kơơr và ngày hội buôn làng","en":"Worn during the Da dá celestial dance around the T’kơơr pole during village festivities"},"structuralPrinciple":{"vi":"Vải dệt tay dày dặn, viền hoa văn lượn sóng zút chơ-rơ và dải tua rua mềm mại","en":"Densely hand-spun cotton weave with undulating wave beadwork and delicate fringe hems"},"cosmologicalSignificance":{"vi":"Biểu trưng cho dòng nước nguồn mát lành, sự dịu dàng và thiên chức người mẹ nuôi dưỡng buôn làng","en":"Represents refreshing mountain springs, feminine gentleness, and matriarchal nurturing vitality"},"conservationStatus":{"vi":"Được trao truyền qua nhiều thế hệ mẹ con người Cơ Tu Tây Giang và số hóa 3D thực tế","en":"Passed down intergenerationally among Cơ Tu mothers and daughters in Tây Giang; 3D WebXR captured"},"apaCitation":"Hoang, N. K., & Zo Ram, B. (2024). Aesthetic structures and ritual dynamics in Cơ Tu women''s brocade attire in Tây Giang. Vietnamese Cultural Studies, 30(2), 140–165."}'::jsonb,
  '[{"id":"aonu-hp-1","code":"01","title":{"vi":"Dải Hoa Văn Cườm Gợn Sóng Zút Chơ-rơ","en":"Undulating Zút Chơ-rơ Wave Beadwork"},"cameraOrbit":"0deg 75deg 90%","technicalTermEn":"Undulating wave beadwork","ipa":"/ˈʌn.djʊ.leɪ.tɪŋ weɪv/","engineeringAnalysis":{"vi":"Kỹ thuật luồn hạt cườm ziczac lượn sóng tạo hiệu ứng quang học mềm mại khi tà váy chuyển động theo bước xoay nhịp nhàng.","en":"Zigzagging beaded contour lines generate dynamic optical shimmering when the skirt sways in dance."},"culturalSymbolism":{"vi":"Hình tượng con suối rừng róc rách mang lại sự sống màu mỡ cho những nương lúa bản làng.","en":"Depicts mountain streams that nourish village terraced slopes and sustain communal prosperity."}},{"id":"aonu-hp-2","code":"02","title":{"vi":"Tà Váy Quấn & Dải Tua Rua Duyên Dáng","en":"Wrap Hem & Hand-Twisted Fringes"},"cameraOrbit":"45deg 70deg 95%","technicalTermEn":"Fringed hemline","ipa":"/frɪndʒd ˈhem.laɪn/","engineeringAnalysis":{"vi":"Chân váy được bo viền chắc chắn và buông thả dải tua rua sợi bông giúp giữ thăng bằng trọng tâm khi di chuyển chân trần trên cỏ.","en":"Reinforced lower borders with natural cotton fringes providing balanced kinetic drape during barefoot dances."},"culturalSymbolism":{"vi":"Nét duyên dáng, e ấp và thanh khiết của người thiếu nữ vùng cao trong ngày hội tình duyên.","en":"Represents the grace, modest charm, and purity of young highlanders celebrating festive romance."}}]'::jsonb,
  '[{"id":"aonu-sh-1","roleTitle":{"vi":"Câu 1 · Điệu Múa Da Dá & Trang Phục Nữ","en":"Script 1 · The Da Dá Dance & Attire"},"englishSentence":"Women perform the graceful Da dá dance while wearing wrap skirts adorned with glittering ripple beadwork.","vietnameseTranslation":"Phụ nữ Cơ Tu biểu diễn điệu múa Da dá duyên dáng trong bộ váy quấn lấp lánh hoa văn cườm gợn sóng.","keyTerms":["women","graceful","dance","skirts","adorned","glittering","ripple","beadwork"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

INSERT INTO public.artifact_academic_profiles (
  artifact_id, artifact_slug, dossier, anatomy_hotspots, shadowing_scripts
) VALUES (
  (SELECT id FROM public.artifacts WHERE slug = 'tuong-te-te-cotu' LIMIT 1),
  'tuong-te-te-cotu',
  '{"accessionId":"ICOM-VN-QNM-TG-SCU-001","unescoDomain":{"vi":"Điêu khắc gỗ dân gian & Tri thức sinh thái bản địa","en":"Folk Timber Sculpture & Indigenous Ecological Knowledge"},"anthropologicalTaxonomy":{"vi":"Tác phẩm điêu khắc muông thú rừng già Cơ Tu (Zoomorphic Folk Wood Sculpture)","en":"Monolithic hand-adzed zoomorphic folk wood sculpture of the highland Cơ Tu"},"spatialContext":{"vi":"Trang trí trên xà nhà Gươl hoặc cột chòi nghỉ ngơi, biểu tượng của sự che chở","en":"Placed atop Gươl crossbeams and forest shelters as protective architectural emblems"},"structuralPrinciple":{"vi":"Đẽo tạc trực tiếp từ một thân gỗ rừng nguyên khối bằng rìu và đục sắt thủ công","en":"Direct monolithic carving from a single hardwood trunk using primitive iron adzes and chisels"},"cosmologicalSignificance":{"vi":"Linh thú đại ngàn che chở buôn làng, biểu tượng của sự kiên cường và sinh thái rừng già","en":"Revered guardian animal symbolizing armored resilience and forest ecological harmony"},"conservationStatus":{"vi":"Bảo tồn nguyên bản tại các làng văn hóa truyền thống Tây Giang và số hóa 3D thực tế","en":"Preserved in living cultural settlements of Tây Giang and captured in 3D WebXR"},"apaCitation":"Nguyen, D. C., & Bhríu, A. (2024). Zoomorphic timber carvings and animistic environmental ethics of the Cơ Tu in Tây Giang. Vietnam Journal of Folklore Studies, 41(4), 55–79."}'::jsonb,
  '[{"id":"tete-hp-1","code":"01","title":{"vi":"Lớp Vảy Vòm Cung Đục Nổi Xếp Tầng","en":"Chiseled Tiered Arch Scales"},"cameraOrbit":"0deg 60deg 85%","technicalTermEn":"Tiered arch scales","ipa":"/tɪəd ɑːtʃ skeɪlz/","engineeringAnalysis":{"vi":"Nghệ nhân dùng đục uốn cong tạo từng lớp vảy hình cánh hoa so le bao bọc lưng con thú, tạo độ bắt sáng tự nhiên dưới nắng rọi.","en":"Curved gouges cut interlocking scalloped scales across the arched spine, catching forest ambient light."},"culturalSymbolism":{"vi":"Lớp áo giáp kiên cố che chở con vật khỏi hiểm nguy, tượng trưng cho bản lĩnh vượt qua gian khó của người Cơ Tu.","en":"Protective armor shielding the animal, echoing the highland community''s resilience against hardships."}},{"id":"tete-hp-2","code":"02","title":{"vi":"Dáng Cong Tự Nhiên Theo Thớ Gỗ Rừng","en":"Organic Curvature Following Grain"},"cameraOrbit":"55deg 65deg 90%","technicalTermEn":"Organic curvature & wood grain","ipa":"/ɔːˈɡæn.ɪk ˈkɜː.və.tʃər/","engineeringAnalysis":{"vi":"Thân tê tê cuộn tròn tận dụng độ cong tự nhiên của khúc gỗ mà không cần chắp ghép, giúp cấu trúc điêu khắc vô cùng chắc chắn.","en":"Curled posture sculpts the natural curvature of the timber branch without joints, ensuring structural longevity."},"culturalSymbolism":{"vi":"Sự hòa hợp tuyệt đối giữa bàn tay người nghệ nhân Cơ Tu và linh hồn của thớ gỗ rừng thiêng.","en":"Absolute synthesis between artisanal intuition and the organic spirit of sacred forest timber."}}]'::jsonb,
  '[{"id":"tete-sh-1","roleTitle":{"vi":"Câu 1 · Điêu Khắc Con Tê Tê","en":"Script 1 · The Wood-Carved Pangolin"},"englishSentence":"This folk timber sculpture depicts a mountain pangolin carved with arched scales from a single forest log.","vietnameseTranslation":"Tác phẩm điêu khắc gỗ dân gian này khắc họa con tê tê với những lớp vảy vòm cong từ một thân cây rừng nguyên khối.","keyTerms":["folk","timber","sculpture","depicts","pangolin","carved","arched","scales","log"]}]'::jsonb
)
ON CONFLICT (artifact_slug) DO UPDATE SET
  artifact_id = COALESCE(EXCLUDED.artifact_id, public.artifact_academic_profiles.artifact_id),
  dossier = EXCLUDED.dossier,
  anatomy_hotspots = EXCLUDED.anatomy_hotspots,
  shadowing_scripts = EXCLUDED.shadowing_scripts,
  updated_at = NOW();

-- -----------------------------------------------------------------------------
-- 4. SEED vocabulary_themes
-- -----------------------------------------------------------------------------
INSERT INTO public.vocabulary_themes (
  slug, name_vi, name_en, description_vi, description_en, related_artifact_slug, display_order
) VALUES (
  'architecture',
  'Kiến trúc Nhà Gươl & Bản làng',
  'Gươl Architecture & Village Space',
  'Thuật ngữ mô tả cấu trúc nhà Gươl, kết cấu mộng gỗ, mái lá mây và quy hoạch làng tròn Cơ Tu.',
  'Terminology describing the Gươl communal house, mortise-and-tenon joinery, thatched roofs, and circular village layout.',
  'guol-communal-house',
  1
)
ON CONFLICT (slug) DO UPDATE SET
  name_vi = EXCLUDED.name_vi,
  name_en = EXCLUDED.name_en,
  description_vi = EXCLUDED.description_vi,
  description_en = EXCLUDED.description_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_themes (
  slug, name_vi, name_en, description_vi, description_en, related_artifact_slug, display_order
) VALUES (
  'music_dance',
  'Nhạc cụ & Vũ điệu Lễ hội',
  'Musical Instruments & Festival Dance',
  'Từ vựng về trống K''tu, đàn T''rứt, chiêng thanh la, hát lý - nói lý và điệu múa Tân Tung Da Dă.',
  'Vocabulary covering the K''tu drum, T''rứt fiddle, gongs, sung poetry, and the Tân Tung Da Dă dance.',
  'cotu-traditional-drum',
  2
)
ON CONFLICT (slug) DO UPDATE SET
  name_vi = EXCLUDED.name_vi,
  name_en = EXCLUDED.name_en,
  description_vi = EXCLUDED.description_vi,
  description_en = EXCLUDED.description_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_themes (
  slug, name_vi, name_en, description_vi, description_en, related_artifact_slug, display_order
) VALUES (
  'weaving_brocade',
  'Đan lát Mây tre & Dệt Thổ cẩm',
  'Rattan Weaving & Brocade Craft',
  'Thuật ngữ nghề đan gùi Ba-hiêng, mâm mây, kỹ thuật dệt thổ cẩm đính cườm chì của phụ nữ Cơ Tu.',
  'Terms for Ba-hiêng basketry, rattan trays, and traditional lead-beaded brocade weaving.',
  'bahieng-carrying-basket',
  3
)
ON CONFLICT (slug) DO UPDATE SET
  name_vi = EXCLUDED.name_vi,
  name_en = EXCLUDED.name_en,
  description_vi = EXCLUDED.description_vi,
  description_en = EXCLUDED.description_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_themes (
  slug, name_vi, name_en, description_vi, description_en, related_artifact_slug, display_order
) VALUES (
  'ritual_spirit',
  'Nghi lễ, Điêu khắc & Tâm linh',
  'Rituals, Carvings & Spirituality',
  'Từ vựng về cột tế T''kơơr, lễ hội mùa màng, luật tục rừng thiêng và nghệ thuật chạm khắc gỗ.',
  'Vocabulary on the T''kơơr ceremonial pole, harvest rituals, sacred forest customary laws, and wood carving.',
  'tkoor-sacrifice-pillar',
  4
)
ON CONFLICT (slug) DO UPDATE SET
  name_vi = EXCLUDED.name_vi,
  name_en = EXCLUDED.name_en,
  description_vi = EXCLUDED.description_vi,
  description_en = EXCLUDED.description_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_themes (
  slug, name_vi, name_en, description_vi, description_en, related_artifact_slug, display_order
) VALUES (
  'forest_cuisine',
  'Đời sống Đại ngàn & Ẩm thực',
  'Mountain Forest Life & Cuisine',
  'Từ vựng về hệ sinh thái rừng Pơ-mu, Đỗ quyên, ẩm thực ống tre (cơm lam, thịt nướng Zơ-rá) và rượu Tà vạt.',
  'Terms for Pơ-mu heritage forests, rhododendrons, bamboo-tube cuisine, and Tà vạt palm wine.',
  'bahieng-carrying-basket',
  5
)
ON CONFLICT (slug) DO UPDATE SET
  name_vi = EXCLUDED.name_vi,
  name_en = EXCLUDED.name_en,
  description_vi = EXCLUDED.description_vi,
  description_en = EXCLUDED.description_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_themes (
  slug, name_vi, name_en, description_vi, description_en, related_artifact_slug, display_order
) VALUES (
  'tour_guiding',
  'Thuyết minh & Đón khách Di sản',
  'Heritage Tour Guiding & Storytelling',
  'Các cụm từ tiếng Anh chuyên dụng giúp học sinh và hướng dẫn viên bản địa giới thiệu văn hóa Cơ Tu.',
  'Essential English expressions for local students and guides presenting Cơ Tu heritage to international visitors.',
  'guol-communal-house',
  6
)
ON CONFLICT (slug) DO UPDATE SET
  name_vi = EXCLUDED.name_vi,
  name_en = EXCLUDED.name_en,
  description_vi = EXCLUDED.description_vi,
  description_en = EXCLUDED.description_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

-- -----------------------------------------------------------------------------
-- 5. SEED vocabulary_bank
-- -----------------------------------------------------------------------------
INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-01',
  'architecture',
  'Communal house (Gươl)',
  'Nhà sinh hoạt cộng đồng (Nhà Gươl)',
  '/kəˈmjuː.nəl haʊs/',
  'The sacred central building of a Cơ Tu village used for meetings, rituals, and hosting guests.',
  'The Gươl communal house stands proudly at the heart of every traditional Cơ Tu village.',
  'Ngôi nhà Gươl sinh hoạt cộng đồng sừng sững giữa trái tim của mỗi bản làng Cơ Tu truyền thống.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  1
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-02',
  'architecture',
  'Central sacred pillar',
  'Cột cái trung tâm (Cột thiêng)',
  '/ˈsen.trəl ˈseɪ.krɪd ˈpɪl.ər/',
  'The main load-bearing timber trunk supporting the high conical roof of the Gươl house.',
  'The central sacred pillar is carved from a single ancient tree trunk from the Trường Sơn forest.',
  'Cây cột cái trung tâm được chế tác từ một thân gỗ cổ thụ nguyên khối của rừng Trường Sơn.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  2
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-03',
  'architecture',
  'Mortise and tenon joint',
  'Liên kết mộng gỗ truyền thống',
  '/ˈmɔː.tɪs ænd ˈten.ən dʒɔɪnt/',
  'An ancient woodworking technique joining wooden beams securely without using metal nails.',
  'Cơ Tu master carpenters assemble the entire Gươl frame using mortise and tenon joints.',
  'Các nghệ nhân mộc Cơ Tu lắp dựng toàn bộ khung nhà Gươl bằng liên kết mộng gỗ.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  3
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-04',
  'architecture',
  'Thatched rattan roof',
  'Mái lợp lá mây / lá cọ rừng',
  '/θætʃt ˈræt.æn ruːf/',
  'A dense, steeply pitched roof woven from dried rattan or palm leaves to shed mountain rain.',
  'The thick thatched rattan roof keeps the Gươl cool in summer and warm during misty winters.',
  'Mái lợp lá mây dày giúp nhà Gươl mát mẻ vào mùa hè và ấm áp trong mùa đông sương núi.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  4
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-05',
  'architecture',
  'Stilt architecture',
  'Kiến trúc nhà sàn',
  '/stɪlt ˈɑː.kɪ.tek.tʃər/',
  'Buildings raised on wooden piles above the ground for ventilation and protection from wild animals.',
  'Stilt architecture protects highland homes from damp soil and flash floods.',
  'Kiến trúc nhà sàn giúp bảo vệ ngôi nhà vùng cao khỏi hơi ẩm mặt đất và lũ quét.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  5
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-06',
  'architecture',
  'Circular village layout',
  'Quy hoạch bản làng hình tròn / elip',
  '/ˈsɜː.kjə.lər ˈvɪl.ɪdʒ ˈleɪ.aʊt/',
  'A spatial arrangement where family houses form a protective ring around the central courtyard and Gươl.',
  'Pơr’ning village preserves the classic circular village layout of the Cơ Tu people.',
  'Làng cổ Pơr’ning bảo tồn nguyên vẹn quy hoạch bản làng hình tròn kinh điển của người Cơ Tu.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  6
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-07',
  'architecture',
  'Conical steep roof',
  'Mái nhọn vươn cao hình nón / trái xoài',
  '/ˈkɒn.ɪ.kəl stiːp ruːf/',
  'A tall, pointed roof profile resembling a mango or mountain peak reaching toward the sky.',
  'The conical steep roof of the Gươl is topped with carvings of the sacred ಕೆ-lang bird.',
  'Phần mái nhọn vươn cao của nhà Gươl được gắn tượng chim Kơ-lang thiêng trên đỉnh.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  7
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-08',
  'architecture',
  'Split-bamboo floor',
  'Sàn lát nứa / tre đập dập',
  '/splɪt bæmˈbuː flɔːr/',
  'Elastic flooring made from flattened bamboo culms woven over wooden floor joists.',
  'Elders sit around the hearth on the smooth split-bamboo floor of the Gươl.',
  'Các bậc già làng ngồi quây quần bên bếp lửa trên mặt sàn tre nứa đập dập nhẵn bóng.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  8
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-09',
  'architecture',
  'Sacred hearth',
  'Bếp lửa thiêng trong nhà Gươl',
  '/ˈseɪ.krɪd hɑːθ/',
  'The indoor fireplace kept burning in the communal house as a symbol of warmth and unity.',
  'Around the sacred hearth, village elders pass down ancient legends to the youth.',
  'Bên bếp lửa thiêng, các già làng truyền dạy những truyền thuyết cổ xưa cho thế hệ trẻ.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  9
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-10',
  'architecture',
  'Notched log staircase',
  'Cầu thang gỗ đẽo bậc',
  '/nɒtʃt lɒɡ ˈsteə.keɪs/',
  'A single tree trunk carved with stepping notches leading up to the entrance of a stilt house.',
  'Visitors climb the notched log staircase to enter the communal space.',
  'Du khách bước lên chiếc cầu thang gỗ đẽo bậc nguyên khối để tiến vào không gian nhà Gươl.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  10
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-11',
  'architecture',
  'Rattan lashing',
  'Dây mây chằng buộc kết cấu',
  '/ˈræt.æn ˈlæʃ.ɪŋ/',
  'Tough, flexible rattan strips used to bind rafters, purlins, and thatch tightly together.',
  'Every roof beam is fastened with durable rattan lashing instead of steel wire.',
  'Mỗi thanh đòn tay mái đều được buộc chặt bằng dây mây rừng dẻo dai thay vì dây thép.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  11
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-arch-12',
  'architecture',
  'Bas-relief wood panel',
  'Phù điêu gỗ chạm nổi',
  '/ˈbæ.rɪ.liːf wʊd ˈpæn.əl/',
  'Wooden wall planks or beams sculpted with raised figures of dancers, buffaloes, and forest animals.',
  'Each bas-relief wood panel inside the Gươl narrates daily life in the Trường Sơn mountains.',
  'Mỗi bức phù điêu gỗ chạm nổi trong nhà Gươl kể lại đời sống sinh hoạt nơi đại ngàn Trường Sơn.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  12
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-01',
  'music_dance',
  'Double-headed drum (K''tu drum)',
  'Trống hai mặt (Trống K''tu)',
  '/ˈdʌb.əl ˈhed.ɪd drʌm/',
  'A traditional percussion instrument with animal hide stretched across both ends of a hollowed log.',
  'The resonant beat of the double-headed drum echoes across the mountain valley.',
  'Nhịp trống hai mặt K''tu trầm hùng vang vọng khắp thung lũng núi rừng.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  13
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-02',
  'music_dance',
  'Hollowed wooden body',
  'Tang trống đục rỗng nguyên khối',
  '/ˈhɒl.əʊd ˈwʊd.ən ˈbɒd.i/',
  'A resonant drum shell carved from a single solid trunk of jackfruit or forest hardwood.',
  'Carving a hollowed wooden body requires weeks of patient craftsmanship.',
  'Việc đục rỗng thân gỗ nguyên khối làm tang trống đòi hỏi hàng tuần lễ tỉ mỉ của nghệ nhân.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  14
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-03',
  'music_dance',
  'Tuned hide membrane',
  'Mặt trống căng da trâu / da sơn dương',
  '/tjuːnd haɪd ˈmem.breɪn/',
  'Treated animal skin stretched tightly over the drum opening using rattan cords and wooden wedges.',
  'Artisans warm the tuned hide membrane near the fire before a festival performance.',
  'Nghệ nhân hơ ấm mặt da trống bên bếp lửa trước khi biểu diễn lễ hội để âm thanh vang chuẩn.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  15
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-04',
  'music_dance',
  'Two-stringed bowed fiddle (T''rứt)',
  'Đàn nhị hai dây (Đàn T''rứt)',
  '/tuː strɪŋd bəʊd ˈfɪd.əl/',
  'A traditional Cơ Tu bowed string instrument featuring a bamboo neck and gourd resonator.',
  'The two-stringed bowed fiddle imitates the melodic singing of forest birds.',
  'Tiếng đàn kéo hai dây T''rứt mô phỏng tiếng chim rừng hót líu lo buổi sớm.',
  'trut-traditional-instrument',
  'Đàn T''rứt Dân Gian',
  'Traditional T''rứt Fiddle',
  16
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-05',
  'music_dance',
  'Resonating gourd chamber',
  'Bầu cộng hưởng bằng vỏ bầu khô / gáo dừa',
  '/ˈrez.ə.neɪ.tɪŋ ɡʊəd ˈtʃeɪm.bər/',
  'A hollow dried calabash or coconut shell that amplifies the vibration of the strings.',
  'A dried calabash forms the warm, lyrical resonating gourd chamber of the T''rứt fiddle.',
  'Một quả bầu khô tạo nên hộp cộng hưởng âm thanh ấm áp và trữ tình của cây đàn T''rứt.',
  'trut-traditional-instrument',
  'Đàn T''rứt Dân Gian',
  'Traditional T''rứt Fiddle',
  17
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-06',
  'music_dance',
  'Tân Tung Da Dă ritual dance',
  'Điệu múa dâng trời đất Tân Tung Da Dă',
  '/tʌn tʊŋ dɑː dʌ ˈrɪtʃ.u.əl dɑːns/',
  'The iconic collective dance of the Cơ Tu where men perform powerful warrior steps (Tân Tung) and women raise graceful arms to the sky (Da Dă).',
  'Everyone joins the circle for the Tân Tung Da Dă ritual dance around the ceremonial pole.',
  'Mọi người cùng hòa vào vòng tròn điệu múa Tân Tung Da Dă quanh cây cột tế lễ.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  18
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-07',
  'music_dance',
  'Bronze gong ensemble',
  'Dàn chiêng đồng & thanh la',
  '/brɒnz ɡɒŋ ɒnˈsɒm.bəl/',
  'A set of flat and bossed bronze gongs played in interlocking rhythms with the K''tu drum.',
  'The bronze gong ensemble creates a vibrant polyrhythmic pulse during village celebrations.',
  'Dàn chiêng đồng tạo nên nhịp điệu đa âm rộn rã trong các ngày hội lớn của bản làng.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  19
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-08',
  'music_dance',
  'Abelhorn wind flute',
  'Kèn sừng trâu / Sáo trúc Cơ Tu',
  '/ˈeɪ.bəl.hɔːn wɪnd fluːt/',
  'Traditional aerophones blown during forest marches and communal festivities.',
  'Young musicians play bamboo flutes alongside the T''rứt fiddle on moonlit nights.',
  'Những chàng trai bản làng thổi sáo trúc hòa tấu cùng đàn T''rứt trong đêm trăng sáng.',
  'trut-traditional-instrument',
  'Đàn T''rứt Dân Gian',
  'Traditional T''rứt Fiddle',
  20
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-09',
  'music_dance',
  'Sung poetry & diplomatic verse (Nói lý - Hát lý)',
  'Nghệ thuật Nói lý - Hát lý Cơ Tu',
  '/sʌŋ ˈpəʊ.ɪ.tri/',
  'Improvised metaphorical chant and poetic dialogue used to resolve disputes, court, and welcome honored guests.',
  'Nói lý - Hát lý sung poetry reflects the deep wisdom and eloquence of Cơ Tu elders.',
  'Nghệ thuật Nói lý - Hát lý phản ánh trí tuệ sâu sắc và tài ứng đối giàu hình ảnh của người Cơ Tu.',
  'trut-traditional-instrument',
  'Đàn T''rứt Dân Gian',
  'Traditional T''rứt Fiddle',
  21
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-10',
  'music_dance',
  'Pentatonic folk melody',
  'Giai điệu ngũ cung dân gian',
  '/ˌpen.təˈtɒn.ɪk fəʊk ˈmel.ə.di/',
  'A five-note musical scale characteristic of ancient highland melodies.',
  'The pentatonic folk melody of the T''rứt evokes the rustling wind and mountain streams.',
  'Giai điệu ngũ cung dân gian của đàn T''rứt gợi lên tiếng gió ngàn và tiếng suối reo.',
  'trut-traditional-instrument',
  'Đàn T''rứt Dân Gian',
  'Traditional T''rứt Fiddle',
  22
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-music-11',
  'music_dance',
  'Rattan tension wedges',
  'Nêm gỗ và dây mây căng mặt trống',
  '/ˈræt.æn ˈten.ʃən ˈwedʒ.ɪz/',
  'Wooden pegs driven under braided rattan straps around the drum waist to tighten the drumhead.',
  'By tapping the rattan tension wedges, the drummer raises the pitch of the K''tu drum.',
  'Bằng cách gõ chỉnh các con nêm gỗ dưới đai mây, nghệ nhân nâng cao độ âm thanh của trống K''tu.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  23
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-01',
  'weaving_brocade',
  'Woven back-basket (Ba-hiêng / Zơ-gùi)',
  'Chiếc gùi đeo vai đan mây tre (Gùi Ba-hiêng)',
  '/ˈwəʊ.vən bæk ˈbɑː.skɪt/',
  'A sturdy handmade basket carried on the back with two shoulder straps for transporting harvest and goods.',
  'Every Cơ Tu family treasures a finely crafted woven back-basket for festivals and daily work.',
  'Mỗi gia đình Cơ Tu đều trân quý những chiếc gùi đan mây tre tinh xảo dùng trong lễ hội và lao động.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  24
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-02',
  'weaving_brocade',
  'Split rattan & bamboo strips',
  'Nan mây và nan tre vót mỏng',
  '/splɪt ˈræt.æn ænd bæmˈbuː strɪps/',
  'Thinly shaved, flexible strands of forest rattan and aged bamboo prepared for basketry.',
  'Artisans smoke the split rattan and bamboo strips over the kitchen hearth to prevent woodworm.',
  'Nghệ nhân gác các nan mây và nan tre vót mỏng lên gác bếp hun khói để chống mối mọt.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  25
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-03',
  'weaving_brocade',
  'Herringbone twill weave',
  'Kỹ thuật đan xương cá / đan nong mốt, nong đôi',
  '/ˈher.ɪŋ.bəʊn twɪl wiːv/',
  'An interlocking diagonal weaving pattern that creates V-shaped geometric motifs and high durability.',
  'The herringbone twill weave gives the Ba-hiêng basket both strength and visual rhythm.',
  'Kỹ thuật đan xương cá tạo cho chiếc gùi Ba-hiêng cả độ bền chắc lẫn nhịp điệu hoa văn đẹp mắt.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  26
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-04',
  'weaving_brocade',
  'Three-compartment lid basket (Gùi Pơ-rông)',
  'Gùi ba ngăn có nắp đậy (Gùi quý đựng trang sức, thổ cẩm)',
  '/θriː kəmˈpɑːt.mənt lɪd ˈbɑː.skɪt/',
  'An ornate, lidded rattan basket divided into compartments to store wedding brocades and family heirlooms.',
  'The three-compartment lid basket is a prized dowry gift in traditional Cơ Tu weddings.',
  'Chiếc gùi ba ngăn có nắp là món quà hồi môn trân quý trong lễ cưới truyền thống của người Cơ Tu.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  27
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-05',
  'weaving_brocade',
  'Backstrap loom',
  'Khung dệt thổ cẩm đeo lưng (Khung dệt chân đạp)',
  '/ˈbæk.stræp luːm/',
  'A portable traditional weaving loom tensioned by a strap around the weaver’s lower back and outstretched feet.',
  'Cơ Tu women sit on the porch weaving intricate brocade on a traditional backstrap loom.',
  'Phụ nữ Cơ Tu ngồi bên hiên nhà dệt những tấm thổ cẩm tinh xảo trên khung dệt truyền thống.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  28
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-06',
  'weaving_brocade',
  'Lead-beaded brocade (Thổ cẩm đính cườm chì)',
  'Thổ cẩm dệt đính hạt cườm trắng / cườm chì',
  '/led ˈbiː.dɪd brəˈkeɪd/',
  'Signature dark indigo cotton textile of the Cơ Tu people where white glass or lead beads are woven directly into the warp and weft.',
  'Unlike embroidery sewn afterward, Cơ Tu lead-beaded brocade interweaves beads directly on the loom.',
  'Khác với thêu đính sau khi dệt, thổ cẩm Cơ Tu luồn và dệt trực tiếp từng hạt cườm ngay trên khung cửi.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  29
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-07',
  'weaving_brocade',
  'Natural indigo dye (Màu chàm tự nhiên)',
  'Thuốc nhuộm chàm đen từ lá cây rừng',
  '/ˈnætʃ.ər.əl ˈɪn.dɪ.ɡəʊ daɪ/',
  'Deep blue-black organic dye extracted from fermented forest indigo leaves.',
  'Cotton threads are soaked repeatedly in natural indigo dye to achieve a rich midnight hue.',
  'Sợi bông được ngâm nhuộm nhiều lần trong nước chàm tự nhiên để lên màu đen ánh xanh bền đẹp.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  30
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-08',
  'weaving_brocade',
  'Braided shoulder straps',
  'Quai đeo gùi bện dây mây êm chắc',
  '/ˈbreɪ.dɪd ˈʃəʊl.dər stræps/',
  'Pliant, tightly braided rattan bands attached to the basket base and rim to distribute weight across the shoulders.',
  'Wide braided shoulder straps allow villagers to carry heavy loads comfortably up steep trails.',
  'Đôi quai đeo bện dây mây bản rộng giúp người dân gùi nặng leo dốc núi mà vẫn êm vai.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  31
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-09',
  'weaving_brocade',
  'Woven rattan dining tray (Mâm mây Tơ-rơng)',
  'Mâm đan mây truyền thống',
  '/ˈwəʊ.vən ˈræt.æn ˈdaɪ.nɪŋ treɪ/',
  'A footed circular platter woven from aged rattan used to serve traditional mountain feasts.',
  'Steaming bamboo rice and grilled meats are arranged on a woven rattan dining tray.',
  'Cơm lam nóng hổi và thịt nướng ống tre được bày biện trang trọng trên chiếc mâm đan mây.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  32
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-10',
  'weaving_brocade',
  'Carved wooden base pedestal',
  'Đế gùi đẽo bằng gỗ nhẹ bền chắc',
  '/kɑːvd ˈwʊd.ən beɪs ˈped.ɪ.stəl/',
  'A square or flaring wooden block fitted at the bottom of a back-basket so it stands upright on mountain slopes.',
  'The carved wooden base pedestal keeps the basket dry when set down on forest ground.',
  'Phần đế đẽo bằng gỗ giúp chiếc gùi đứng vững và không bị thấm ẩm khi đặt trên nền đất rừng.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  33
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-weave-11',
  'weaving_brocade',
  'Diamond & star geometric motifs',
  'Hoa văn hình học quả trám và sao tám cánh',
  '/ˈdaɪə.mənd ænd stɑː ˌdʒiː.əˈmet.rɪk məʊˈtiːfs/',
  'Symmetrical patterns symbolizing harmony between heaven, earth, and human beings in Cơ Tu art.',
  'Diamond and star geometric motifs appear on both woven baskets and ceremonial textiles.',
  'Hoa văn quả trám và sao tám cánh xuất hiện xuyên suốt trên cả đồ đan mây tre lẫn thổ cẩm lễ hội.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  34
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-01',
  'ritual_spirit',
  'Ceremonial pole (Xơ-nur / T''kơơr)',
  'Cột tế lễ chạm khắc (Cây nêu Xơ-nur / T''kơơr)',
  '/ˌser.ɪˈməʊ.ni.əl pəʊl/',
  'A richly carved wooden totem pole erected in the center of the village courtyard before the Gươl house.',
  'The ceremonial pole connects the earthly village with the spiritual realm of the sky.',
  'Cây cột tế lễ T''kơơr là trục thiêng kết nối bản làng mặt đất với cõi thần linh trên bầu trời.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  35
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-02',
  'ritual_spirit',
  'Outstretched wooden wings',
  'Đôi cánh gỗ vươn rộng trên cột tế',
  '/ˌaʊtˈstretʃt ˈwʊd.ən wɪŋz/',
  'Two symmetrical carved boards extending horizontally from the ceremonial pole, painted with tribal patterns.',
  'The outstretched wooden wings resemble the great Kơ-lang bird soaring over the mountains.',
  'Đôi cánh gỗ vươn rộng trên cột tế tựa như cánh chim Kơ-lang đại ngàn sải bay trên đỉnh núi.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  36
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-03',
  'ritual_spirit',
  'Natural mineral & bark pigments',
  'Màu vẽ khoáng vật và vỏ cây rừng tự nhiên',
  '/ˈnætʃ.ər.əl ˈmɪn.ər.əl ˈpɪɡ.mənts/',
  'Earth-toned paints made from charcoal soot (black), limestone/kaolin (white), and forest roots (red/ochre).',
  'Sculptors decorate the T''kơơr pole using black, white, and red natural mineral pigments.',
  'Các nghệ nhân điêu khắc tô điểm cột T''kơơr bằng ba gam màu đen, trắng, đỏ từ khoáng vật và cây rừng.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  37
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-04',
  'ritual_spirit',
  'Sacred Kơ-lang bird totem',
  'Biểu tượng chim thiêng Kơ-lang (Đại bàng núi)',
  '/ˈseɪ.krɪd ˈtəʊ.təm/',
  'The mythical king of forest birds revered by the Cơ Tu as a symbol of strength, freedom, and protection.',
  'A carved sacred Kơ-lang bird totem crowns the apex of the Gươl roof and ceremonial pole.',
  'Tượng chim thiêng Kơ-lang được chạm khắc trên đỉnh nóc nhà Gươl và đỉnh cột tế lễ.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  38
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-05',
  'ritual_spirit',
  'Village elder (Già làng / Takơl)',
  'Già làng — Người đứng đầu uy tín của bản',
  '/ˈvɪl.ɪdʒ ˈel.dər/',
  'The most respected community leader who safeguards customary law, presides over rituals, and guides the village.',
  'The village elder leads the thanksgiving prayer for peace and a bountiful harvest.',
  'Vị già làng chủ trì lời khấn tạ ơn thần rừng, cầu mong bản làng bình an và mùa màng bội thu.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  39
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-06',
  'ritual_spirit',
  'New Rice Harvest Festival (Lễ mừng lúa mới)',
  'Lễ hội Mừng lúa mới (Cha ha roo tơme)',
  '/njuː raɪs ˈhɑː.vɪst ˈfes.tɪ.vəl/',
  'An annual autumn thanksgiving ceremony celebrating the upland rice harvest and honoring ancestral spirits.',
  'During the New Rice Harvest Festival, every household shares fragrant sticky rice at the Gươl.',
  'Trong lễ hội Mừng lúa mới, mọi gia đình đều mang cốm nếp thơm lên nhà Gươl cùng chung vui.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  40
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-07',
  'ritual_spirit',
  'Brotherhood swearing ceremony (Lễ kết nghĩa Pơ-ngoóch)',
  'Lễ kết nghĩa anh em giữa hai bản làng (Lễ Pơ-ngoóch)',
  '/ˈbrʌð.ə.hʊd ˈsweə.rɪŋ ˈser.ɪ.mə.ni/',
  'A sacred peace and solidarity pact between two Cơ Tu villages pledging mutual aid for generations.',
  'The Pơ-ngoóch brotherhood swearing ceremony binds two mountain villages as one family.',
  'Lễ kết nghĩa Pơ-ngoóch gắn kết hai bản làng vùng cao thành anh em ruột thịt suốt nhiều thế hệ.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  41
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-08',
  'ritual_spirit',
  'Customary law (Luật tục bản làng)',
  'Luật tục truyền thống của cộng đồng',
  '/ˈkʌs.tə.mər.i lɔː/',
  'Unwritten oral norms passed down by ancestors governing social harmony and strict protection of sacred forests.',
  'Cơ Tu customary law strictly forbids cutting ancient trees in watershed forests.',
  'Luật tục Cơ Tu nghiêm cấm việc chặt phá cây cổ thụ trong các khu rừng đầu nguồn và rừng thiêng.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  42
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-09',
  'ritual_spirit',
  'Forest Thanksgiving Ritual (Lễ Tạ ơn Rừng)',
  'Lễ hội Tạ ơn Rừng đầu năm',
  '/ˈfɒr.ɪst θæŋksˈɡɪv.ɪŋ ˈrɪtʃ.u.əl/',
  'A revered ecological ceremony held in Tây Giang to express gratitude to Mother Forest for water, shelter, and life.',
  'The Forest Thanksgiving Ritual reflects the deep ecological ethics of the Cơ Tu community.',
  'Lễ hội Tạ ơn Rừng thể hiện đạo lý sống hòa hợp và biết ơn thiên nhiên sâu sắc của đồng bào Cơ Tu.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  43
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-ritual-10',
  'ritual_spirit',
  'Sunburst & buffalo horn motifs',
  'Hoa văn mặt trời tỏa tia và sừng trâu',
  '/ˈsʌn.bɜːst ænd ˈbʌf.ə.ləʊ hɔːn məʊˈtiːfs/',
  'Iconic sculptural symbols representing cosmic vitality, agricultural prosperity, and community strength.',
  'Sunburst and buffalo horn motifs are carved prominently on the Gươl rafters and T''kơơr pole.',
  'Hoa văn mặt trời và sừng trâu được chạm khắc nổi bật trên xà nhà Gươl và thân cột T''kơơr.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  44
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-01',
  'forest_cuisine',
  'Ancient Pơ-mu heritage forest',
  'Rừng di sản Pơ-mu cổ thụ Tây Giang',
  '/ˈeɪn.ʃənt ˈher.ɪ.tɪdʒ ˈfɒr.ɪst/',
  'A cloud-shrouded primeval forest of over a thousand Fujian cypress (Fokienia) trees protected by the Cơ Tu people.',
  'Tây Giang is home to the largest ancient Pơ-mu heritage forest in Vietnam.',
  'Tây Giang là nơi sở hữu quần thể rừng di sản Pơ-mu cổ thụ lớn nhất Việt Nam.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  45
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-02',
  'forest_cuisine',
  'Mossy rhododendron peak',
  'Đỉnh rừng Đỗ quyên rêu phong (Đỉnh Quế - Tây Giang)',
  '/ˈmɒs.i ˌrəʊ.dəˈden.drən piːk/',
  'High-altitude misty mountain peaks above 1,500 meters covered in ancient moss and blooming wild rhododendrons.',
  'Clouds drift year-round across the mossy rhododendron peaks of Tây Giang.',
  'Mây mù giăng phủ quanh năm trên những đỉnh rừng Đỗ quyên cổ thụ rêu phong tại Tây Giang.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  46
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-03',
  'forest_cuisine',
  'Bamboo-tube sticky rice (Cơm lam / Aviết)',
  'Cơm lam nướng trong ống tre non',
  '/bæmˈbuː tjuːb ˈstɪk.i raɪs/',
  'Fragrant upland glutinous rice soaked in spring water and slow-roasted inside fresh green bamboo tubes.',
  'Peeling the charred outer layer reveals aromatic bamboo-tube sticky rice.',
  'Tách lớp vỏ nứa cháy xém bên ngoài sẽ lộ ra phần cơm lam dẻo thơm hương rừng.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  47
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-04',
  'forest_cuisine',
  'Braised meat in bamboo tube (Zơ-rá)',
  'Món Zơ-rá (Thịt/cá ướp gia vị rừng nướng ống tre)',
  '/breɪzd miːt ɪn bæmˈbuː tjuːb/',
  'A signature Cơ Tu delicacy where finely chopped meat or stream fish is mixed with wild herbs and cooked inside a bamboo cylinder.',
  'Zơ-rá braised meat in a bamboo tube is seasoned with wild mountain pepper (mắc khén / tiêu rừng).',
  'Món Zơ-rá nướng trong ống tre được ướp đượm hương vị tiêu rừng A-mất thơm nồng.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  48
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-05',
  'forest_cuisine',
  'Tà vạt palm wine (Rượu Tà vạt)',
  'Rượu Tà vạt — Rượu men lá từ nhựa cây Tà vạt rừng',
  '/tɑː vɑːt pɑːm waɪn/',
  'A mildly sweet, effervescent natural beverage tapped from the sap of wild sugar palms and fermented with Chuồn bark.',
  'Hosts offer a bamboo cup of Tà vạt palm wine as a warm gesture of highland hospitality.',
  'Gia chủ mời khách quý chén rượu Tà vạt ngọt dịu thơm hương núi rừng như lời chào hiếu khách.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  49
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-06',
  'forest_cuisine',
  'Twin-cup solidarity toast (Uống rượu cần / Rượu đôi)',
  'Nghi thức uống rượu chung chén kết tình anh em',
  '/twɪn kʌp ˌsɒl.ɪˈdær.ə.ti təʊst/',
  'A traditional custom where two friends drink simultaneously cheek-to-cheek from a shared double bamboo cup.',
  'Sharing a twin-cup solidarity toast symbolizes trust and lasting friendship among the Cơ Tu.',
  'Nghi thức uống rượu chung chén biểu trưng cho sự tin cậy và tình bằng hữu gắn bó bền chặt.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  50
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-07',
  'forest_cuisine',
  'Smoked buffalo horn croissant (Bánh sừng trâu A-quất)',
  'Bánh sừng trâu (Bánh A-quất gói lá đót)',
  '/sməʊkt ˈbʌf.ə.ləʊ hɔːn ˈkwæs.ɒ̃/',
  'Glutinous rice cakes wrapped in forest broom-grass leaves into the shape of twin buffalo horns.',
  'A-quất buffalo horn cakes are wrapped in fragrant forest leaves for every festive occasion.',
  'Bánh sừng trâu A-quất gói bằng lá đót rừng thơm dẻo không thể thiếu trong mỗi dịp lễ tết.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  51
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-08',
  'forest_cuisine',
  'Medicinal Ba Kích ginseng root',
  'Sâm Ba Kích tím Tây Giang',
  '/məˈdɪs.ɪ.nəl ˈdʒɪn.seŋ ruːt/',
  'A prized purple herbal root grown beneath the forest canopy of Tây Giang, known for vitality and health benefits.',
  'Tây Giang is famous for cultivating organic medicinal Ba Kích ginseng under the forest canopy.',
  'Tây Giang nổi tiếng với nghề trồng sâm Ba Kích tím dược liệu dưới tán rừng tự nhiên.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  52
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-09',
  'forest_cuisine',
  'Smoked hearth meat (Thịt gác bếp)',
  'Thịt hun khói gác bếp truyền thống',
  '/sməʊkt hɑːθ miːt/',
  'Strips of meat cured slowly by woodsmoke above the family hearth, preserving flavor through the rainy season.',
  'Smoked hearth meat is grilled over hot coals and served with wild cassava leaves.',
  'Thịt gác bếp được nướng lại trên than hồng và thưởng thức cùng rau sắn rừng.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  53
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-forest-10',
  'forest_cuisine',
  'Sustainable forest stewardship',
  'Gìn giữ và bảo vệ rừng bền vững dựa vào cộng đồng',
  '/səˈsteɪ.nə.bəl ˈfɒr.ɪst ˈstjuː.əd.ʃɪp/',
  'The indigenous practice of living in harmony with nature and protecting old-growth watersheds for future generations.',
  'Community-based sustainable forest stewardship keeps Tây Giang’s mountains evergreen.',
  'Truyền thống giữ rừng bền vững của cộng đồng giúp đại ngàn Tây Giang mãi xanh tươi.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  54
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-01',
  'tour_guiding',
  'Intangible cultural heritage',
  'Di sản văn hóa phi vật thể',
  '/ɪnˈtæn.dʒə.bəl ˈkʌl.tʃər.əl ˈher.ɪ.tɪdʒ/',
  'Living traditions, performing arts, oral poetry, and craftsmanship inherited from ancestors.',
  'Brocade weaving and the Tân Tung Da Dă dance are recognized as national intangible cultural heritage.',
  'Nghề dệt thổ cẩm và điệu múa Tân Tung Da Dă được công nhận là Di sản văn hóa phi vật thể quốc gia.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  55
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-02',
  'tour_guiding',
  'Indigenous craftsmanship',
  'Kỹ nghệ thủ công bản địa',
  '/ɪnˈdɪdʒ.ɪ.nəs ˈkrɑːfts.mən.ʃɪp/',
  'Traditional handcrafting skills developed over centuries using local forest materials.',
  'Every artifact in this collection showcases authentic indigenous craftsmanship.',
  'Mỗi hiện vật trong bộ sưu tập này đều tôn vinh kỹ nghệ thủ công bản địa đích thực.',
  'bahieng-carrying-basket',
  'Gùi Ba-hiêng Cơ Tu',
  'Ba-hieng Woven Back-Basket',
  56
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-03',
  'tour_guiding',
  'Community-based ecotourism',
  'Du lịch sinh thái gắn với cộng đồng bản địa',
  '/kəˈmjuː.nə.ti beɪst ˈiː.kəʊˌtʊə.rɪ.zəm/',
  'Responsible travel to natural areas that conserves the environment and directly benefits local villagers.',
  'Community-based ecotourism in Tây Giang empowers youth to preserve their mother tongue and crafts.',
  'Du lịch sinh thái cộng đồng tại Tây Giang tạo động lực để thế hệ trẻ giữ gìn tiếng nói và nghề truyền thống.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  57
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-04',
  'tour_guiding',
  'Augmented Reality (AR) spatial placement',
  'Đặt mô hình Thực tế tăng cường (AR) vào không gian thật',
  '/ɔːɡˈmen.tɪd riˈæl.ə.ti ˈspeɪ.ʃəl ˈpleɪs.mənt/',
  'Digital technology that projects interactive 3D cultural artifacts onto the real-world floor via a smartphone camera.',
  'With Augmented Reality spatial placement, you can inspect the Gươl roof structure right in your classroom.',
  'Với tính năng đặt mô hình AR vào không gian thật, bạn có thể quan sát kết cấu mái nhà Gươl ngay tại lớp học.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  58
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-05',
  'tour_guiding',
  'Passed down through generations',
  'Được trao truyền qua nhiều thế hệ',
  '/pɑːst daʊn θruː ˌdʒen.əˈreɪ.ʃənz/',
  'Knowledge, songs, or skills taught directly from grandparents and parents to their children.',
  'The secret of tuning the K''tu drum has been passed down through generations by ear and hand.',
  'Bí quyết chỉnh âm trống K''tu đã được trao truyền qua nhiều thế hệ bằng đôi tai và đôi bàn tay khéo léo.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  59
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-06',
  'tour_guiding',
  'Symbol of community solidarity',
  'Biểu tượng của tinh thần đoàn kết cộng đồng',
  '/ˈsɪm.bəl ɒv kəˈmjuː.nə.ti ˌsɒl.ɪˈdær.ə.ti/',
  'An object or space that unites all village members in shared pride and mutual support.',
  'Building a new Gươl house together is the ultimate symbol of community solidarity.',
  'Cùng nhau dựng một ngôi nhà Gươl mới là biểu tượng cao đẹp nhất của tinh thần đoàn kết cộng đồng.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  60
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-07',
  'tour_guiding',
  'Hand-carved from a single timber trunk',
  'Chạm đục thủ công từ một thân gỗ nguyên khối',
  '/hænd kɑːvd frɒm ə ˈsɪŋ.ɡəl ˈtɪm.bər trʌŋk/',
  'Sculpted entirely by hand with axes and chisels out of one continuous piece of wood.',
  'Notice how this drum body is hand-carved from a single timber trunk without any glued seams.',
  'Hãy quan sát cách phần tang trống này được đục thủ công từ một thân gỗ nguyên khối không hề chắp ghép.',
  'cotu-traditional-drum',
  'Trống K''tu Truyền Thống',
  'Traditional K''tu Drum',
  61
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-08',
  'tour_guiding',
  'Harmony between humanity and Mother Nature',
  'Sự giao hòa giữa con người và Mẹ Thiên nhiên',
  '/ˈhɑː.mə.ni bɪˈtwiːn hjuːˈmæn.ə.ti ænd ˈmʌð.ər ˈneɪ.tʃər/',
  'A worldview that respects forests, rivers, and wildlife as sacred companions rather than mere resources.',
  'Every carving on the T''kơơr pole celebrates the harmony between humanity and Mother Nature.',
  'Mỗi nét chạm khắc trên cột T''kơơr đều ca ngợi sự giao hòa giữa con người và Mẹ Thiên nhiên.',
  'tkoor-sacrifice-pillar',
  'Cột Tế T''kơơr',
  'T''kơơr Ceremonial Pole',
  62
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-09',
  'tour_guiding',
  'Cultural ambassador of the highlands',
  'Đại sứ văn hóa vùng cao',
  '/ˈkʌl.tʃər.əl æmˈbæs.ə.dər ɒv ðə ˈhaɪ.ləndz/',
  'A local student, artisan, or guide who bridges indigenous heritage with friends around the world through bilingual storytelling.',
  'By mastering heritage English, every student in Tây Giang can become a cultural ambassador of the highlands.',
  'Khi làm chủ tiếng Anh di sản, mỗi học sinh Tây Giang đều có thể trở thành một đại sứ văn hóa vùng cao.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  63
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.vocabulary_bank (
  vocab_key, theme_slug, word_en, word_vi, ipa, definition_en, example_en, example_vi,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en, display_order
) VALUES (
  'vb-guide-10',
  'tour_guiding',
  'Living museum amidst the clouds',
  'Bảo tàng sống giữa mây ngàn',
  '/ˈlɪv.ɪŋ mjuːˈziː.əm əˈmɪdst ðə klaʊdz/',
  'A poetic description of Tây Giang’s traditional villages where architecture, crafts, and festivals remain part of daily life.',
  'Welcome to Tây Giang — a living museum amidst the clouds of the Trường Sơn range.',
  'Chào mừng bạn đến với Tây Giang — một bảo tàng sống giữa mây ngàn dãy Trường Sơn.',
  'guol-communal-house',
  'Nhà Gươl Truyền Thống',
  'Traditional Gươl Communal House',
  64
)
ON CONFLICT (vocab_key) DO UPDATE SET
  theme_slug = EXCLUDED.theme_slug,
  word_en = EXCLUDED.word_en,
  word_vi = EXCLUDED.word_vi,
  ipa = EXCLUDED.ipa,
  definition_en = EXCLUDED.definition_en,
  example_en = EXCLUDED.example_en,
  example_vi = EXCLUDED.example_vi,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

-- -----------------------------------------------------------------------------
-- 6. SEED educational_quizzes
-- -----------------------------------------------------------------------------
INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-guol-01',
  'Thuật ngữ tiếng Anh nào diễn tả chính xác "Nhà Gươl sinh hoạt cộng đồng" của người Cơ Tu?',
  'Which English term accurately refers to the sacred Gươl house of a Cơ Tu village?',
  '["Communal house","Private villa","Commercial warehouse","Stone fortress"]'::jsonb,
  0,
  '"Communal house" chỉ ngôi nhà chung thiêng liêng nằm ở trung tâm bản làng Cơ Tu.',
  '"Communal house" denotes the shared central sanctuary used for village meetings and rituals.',
  'guol-communal-house',
  1,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-guol-02',
  'Kỹ thuật lắp dựng khung gỗ Nhà Gươl hoàn toàn không dùng đinh sắt được gọi là gì?',
  'What is the traditional woodworking technique used to join Gươl beams without metal nails?',
  '["Mortise and tenon joint (Liên kết mộng gỗ)","Steel bolt welding (Hàn bu-lông thép)","Concrete casting (Đổ bê tông cốt thép)","Plastic adhesive (Dán keo công nghiệp)"]'::jsonb,
  0,
  'Nghệ nhân Cơ Tu dùng kỹ thuật đục mộng gỗ âm - dương ("Mortise and tenon joint") và buộc dây mây rừng cực kỳ bền chắc.',
  'Cơ Tu master carpenters interlock timber beams using traditional mortise and tenon joinery bound with rattan.',
  'guol-communal-house',
  2,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-guol-03',
  'Cây cột cái linh thiêng đứng chính giữa chống đỡ toàn bộ mái Nhà Gươl được gọi là gì?',
  'What is the main load-bearing timber trunk at the heart of the Gươl house called?',
  '["Central sacred pillar (Cột cái Ki’lơm)","Garden fence post (Cột hàng rào)","Window frame (Khung cửa sổ)","Balcony railing (Lan can hiên)"]'::jsonb,
  0,
  '"Central sacred pillar" (Cột cái Ki’lơm) là trụ tâm linh quan trọng nhất của ngôi nhà Gươl.',
  'The central sacred pillar (Ki’lơm) supports the soaring conical roof and features rich carvings.',
  'guol-communal-house',
  3,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-guol-04',
  'Phần mái dày giúp Nhà Gươl mát vào mùa hè và ấm vào mùa đông sương núi được lợp bằng gì?',
  'What natural material is woven to create the traditional steep roof of the Gươl?',
  '["Thatched rattan & palm leaves (Lá mây, lá nón rừng)","Corrugated plastic sheets (Tấm nhựa sóng)","Glass panels (Tấm kính cường lực)","Copper tiles (Ngói đồng)"]'::jsonb,
  0,
  'Mái nhà Gươl truyền thống được lợp bằng lá mây hoặc lá cọ/lá nón rừng ("Thatched rattan roof") kết rất dày.',
  'Layered rattan and forest palm leaves form a weatherproof, breathable thatched roof.',
  'guol-communal-house',
  4,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-ktu-01',
  'Đặc điểm cấu tạo nổi bật nhất của phần thân (tang) Trống K''tu truyền thống là gì?',
  'What is the most distinctive structural feature of the K''tu drum body?',
  '["Hollowed wooden body from a single tree trunk (Đục rỗng từ một thân gỗ nguyên khối)","Glued plywood boards (Ghép từ ván ép công nghiệp)","Molded ceramic clay (Nặn bằng đất nung)","Cast bronze cylinder (Đúc bằng đồng nguyên khối)"]'::jsonb,
  0,
  'Tang trống K''tu được đục rỗng thủ công từ một khúc gỗ mít hoặc gỗ rừng nguyên khối ("Hollowed wooden body").',
  'Artisans hollow out a single solid hardwood trunk so the drum resonates deeply without glued seams.',
  'cotu-traditional-drum',
  5,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-ktu-02',
  'Từ tiếng Anh "Resonance" khi thuyết minh về tiếng trống K''tu mang ý nghĩa gì?',
  'What does the term "Resonance" mean when describing the sound of the K''tu drum?',
  '["Độ vang dội và cộng hưởng âm thanh trầm hùng","Trọng lượng nặng của khúc gỗ","Màu nâu sẫm của vỏ cây","Chiều dài của dùi trống"]'::jsonb,
  0,
  '"Resonance" diễn tả âm vang sâu, ấm và lan tỏa khắp thung lũng núi rừng khi đánh trống K''tu.',
  '"Resonance" refers to the deep, echoing reverberation produced by the hollowed wooden chamber.',
  'cotu-traditional-drum',
  6,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-ktu-03',
  'Hai mặt trống K''tu được căng bằng vật liệu tự nhiên nào để tạo âm thanh chuẩn?',
  'Which natural material is stretched across both ends of the K''tu drum?',
  '["Tuned animal hide membrane (Da trâu hoặc da sơn dương phơi khô)","Woven cotton fabric (Vải bông dệt)","Thin bamboo bark (Vỏ tre mỏng)","Pressed paper sheet (Giấy ép dày)"]'::jsonb,
  0,
  'Hai mặt trống dùng da trâu hoặc da sơn dương ("Tuned hide membrane") cố định bằng dây mây và nêm gỗ.',
  'Treated buffalo or mountain goat hide is tensioned with rattan cords and wooden wedges.',
  'cotu-traditional-drum',
  7,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-ktu-04',
  'Tiếng trống K''tu thường hòa nhịp cùng chiêng đồng để dẫn dắt vũ điệu thiêng nào của người Cơ Tu?',
  'The K''tu drumbeat accompanies bronze gongs to lead which iconic Cơ Tu ritual dance?',
  '["Tân Tung Da Dă ritual dance (Vũ điệu Tân Tung Da Dă)","Waltz ballroom dance","Flamenco guitar dance","Ice skating performance"]'::jsonb,
  0,
  'Nhịp trống K''tu là linh hồn giữ nhịp cho vòng múa Tân Tung Da Dă trong các lễ hội bản làng.',
  'The K''tu drum drives the rhythm for the collective Tân Tung Da Dă festival dance.',
  'cotu-traditional-drum',
  8,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-bahieng-01',
  'Chiếc gùi truyền thống đeo sau lưng của đồng bào Cơ Tu được giới thiệu bằng tiếng Anh là gì?',
  'How do you introduce the traditional Cơ Tu carrying basket worn on the back in English?',
  '["Woven back-basket (Gùi đan mây tre đeo vai)","Leather handbag (Túi xách da cầm tay)","Metal suitcase (Va-li kim loại)","Plastic bucket (Xô nhựa)"]'::jsonb,
  0,
  '"Woven back-basket" giúp du khách quốc tế hình dung ngay chiếc gùi đan thủ công đeo trên lưng.',
  '"Woven back-basket" clearly describes the handcrafted rattan basket carried with shoulder straps.',
  'bahieng-carrying-basket',
  9,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-bahieng-02',
  'Chiếc gùi Ba-hiêng / Pơ-rông quý của người Cơ Tu nổi tiếng với đặc điểm cấu tạo nào?',
  'What structural feature makes the ornate Cơ Tu Ba-hiêng basket special?',
  '["Three distinct compartments with a fitted lid (Kết cấu 3 ngăn có nắp đậy)","Only one flat wooden board (Chỉ có một tấm ván phẳng)","Made of heavy cast iron (Đúc bằng gang nặng)","No shoulder straps (Không có quai đeo)"]'::jsonb,
  0,
  'Gùi Ba-hiêng đặc sắc nhờ thiết kế 3 ngăn ("Three compartments") dùng để cất giữ thổ cẩm, trang sức và vật quý.',
  'Its three-compartment design keeps precious brocades and heirlooms organized and dry.',
  'bahieng-carrying-basket',
  10,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-bahieng-03',
  'Để nan mây và nan tre đan gùi có màu nâu bóng đẹp và không bị mối mọt, nghệ nhân Cơ Tu làm gì?',
  'How do Cơ Tu artisans treat split rattan and bamboo strips to prevent woodworm?',
  '["Smoke-cure them above the kitchen hearth (Gác lên bếp lửa hun khói tự nhiên)","Soak them in salt water (Ngâm nước muối biển)","Freeze them in ice (Ướp đá lạnh)","Coat them in cement (Phủ xi măng)"]'::jsonb,
  0,
  'Nan mây tre và chiếc gùi hoàn thiện được hun khói trên gác bếp ("Smoke-cured") giúp dẻo dai và bền hàng chục năm.',
  'Curing rattan over hearth smoke naturally seals the fibers against moisture and insects.',
  'bahieng-carrying-basket',
  11,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-bahieng-04',
  'Kỹ thuật đan chéo tạo nên các đường vân chữ V bền chắc trên thân gùi được gọi là gì?',
  'What is the diagonal interlocking weaving pattern on the basket body called?',
  '["Herringbone twill weave (Đan xương cá / đan nong đôi)","Knitting wool yarn (Đan len sợi bông)","Chain-link fencing (Đan lưới sắt)","Paper folding (Gấp giấy Origami)"]'::jsonb,
  0,
  '"Herringbone twill weave" là kỹ thuật đan xương cá tạo hoa văn hình học tinh xảo trên thân gùi.',
  '"Herringbone twill weave" produces the signature V-shaped geometric patterns and structural strength.',
  'bahieng-carrying-basket',
  12,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-trut-01',
  'Đàn T''rứt của người Cơ Tu thuộc nhóm nhạc cụ nào trong tiếng Anh?',
  'Which musical instrument category does the Cơ Tu T''rứt belong to?',
  '["Two-stringed bowed fiddle (Đàn nhị kéo hai dây)","Percussion stone xylophone (Đàn đá gõ)","Brass trumpet (Kèn đồng)","Keyboard piano (Đàn phím)"]'::jsonb,
  0,
  'Đàn T''rứt là nhạc cụ dây kéo bằng cung vĩ ("Two-stringed bowed fiddle") có âm sắc trữ tình.',
  'The T''rứt is a traditional two-stringed bowed fiddle played with a horsehair or rattan-fiber bow.',
  'trut-traditional-instrument',
  13,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-trut-02',
  'Bộ phận bầu cộng hưởng âm thanh của cây đàn T''rứt được làm từ vật liệu tự nhiên nào?',
  'Which natural material forms the resonating chamber of the T''rứt instrument?',
  '["Dried bottle gourd or coconut shell (Quả bầu khô hoặc gáo dừa)","Hollow steel pipe (Ống thép rỗng)","Glass jar (Lọ thủy tinh)","Carved granite rock (Đá hoa cương)"]'::jsonb,
  0,
  'Nghệ nhân dùng vỏ quả bầu khô ("Dried bottle gourd") hoặc gáo dừa để tạo âm thanh mộc mạc, ấm áp.',
  'A dried calabash gourd naturally amplifies the warm, lyrical vibrations of the two strings.',
  'trut-traditional-instrument',
  14,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-trut-03',
  'Giai điệu của đàn T''rứt thường đồng hành cùng loại hình nghệ thuật diễn xướng dân gian nào?',
  'The melody of the T''rứt fiddle often accompanies which traditional Cơ Tu oral art?',
  '["Sung poetry & Hat Ly folk songs (Hát lý - Nói lý và dân ca Cơ Tu)","Opera symphony","Electronic dance music","Silent mime"]'::jsonb,
  0,
  'Tiếng đàn T''rứt réo rắt luôn quyện cùng lời Hát lý, Nói lý tâm tình bên bếp lửa nhà Gươl.',
  'Its gentle pentatonic melody weaves seamlessly with Hát lý sung poetry during evening gatherings.',
  'trut-traditional-instrument',
  15,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-trut-04',
  'Từ "Melodic timbre" khi miêu tả tiếng đàn T''rứt có nghĩa là gì?',
  'What does "Melodic timbre" mean when describing the sound of the T''rứt?',
  '["Âm sắc giai điệu du dương, giàu cảm xúc","Kích thước nhỏ gọn của cây đàn","Độ cứng của cần đàn bằng tre","Số lượng nút buộc dây mây"]'::jsonb,
  0,
  '"Melodic timbre" chỉ màu âm du dương như tiếng chim rừng và tiếng suối reo của đàn T''rứt.',
  '"Melodic timbre" captures the expressive, singing tone quality of the instrument.',
  'trut-traditional-instrument',
  16,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-tkoor-01',
  'Cột tế T''kơơr (cây nêu Xơ-nur) được giới thiệu với du khách quốc tế bằng thuật ngữ nào?',
  'Which English term best introduces the T''kơơr totem post to international visitors?',
  '["Ceremonial pole / Sacrificial pillar (Cột tế lễ chạm khắc)","Street lamppost (Cột đèn đường)","Telephone pole (Cột điện thoại)","Bridge pier (Trụ cầu bê tông)"]'::jsonb,
  0,
  '"Ceremonial pole" hoặc "Sacrificial pillar" diễn tả đúng ý nghĩa cột lễ tâm linh dựng trước sân nhà Gươl.',
  'It stands at the center of the village courtyard as a sacred axis during major festivals.',
  'tkoor-sacrifice-pillar',
  17,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-tkoor-02',
  'Hai tấm gỗ chạm hoa văn vươn sang hai bên thân cột T''kơơr mang hình tượng gì?',
  'What do the two carved wooden boards extending from both sides of the T''kơơr pole represent?',
  '["Outstretched wooden wings of the sacred Kơ-lang bird (Đôi cánh chim Kơ-lang đại ngàn)","Boat oars for ocean sailing (Mái chèo thuyền biển)","Windmill blades (Cánh quạt cối xay gió)","Airplane propellers (Cánh quạt máy bay)"]'::jsonb,
  0,
  'Đôi cánh gỗ ("Outstretched wooden wings") biểu trưng cho chim thiêng Kơ-lang chở che buôn làng.',
  'They symbolize the wings of the mythical Kơ-lang bird soaring over the Trường Sơn mountains.',
  'tkoor-sacrifice-pillar',
  18,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-tkoor-03',
  'Ba gam màu truyền thống (đen, trắng, đỏ nâu) vẽ trên cột T''kơơr được chế tạo từ đâu?',
  'Where do Cơ Tu artisans obtain the black, white, and red pigments painted on the T''kơơr pole?',
  '["Natural mineral & bark pigments (Nhọ nồi, đất cao lanh/vôi trắng và rễ/vỏ cây rừng)","Synthetic neon spray paint (Sơn xịt dạ quang công nghiệp)","Plastic food coloring (Phẩm màu thực phẩm)","Printer ink cartridges (Mực máy in)"]'::jsonb,
  0,
  'Nghệ nhân dùng hoàn toàn màu khoáng vật và thảo mộc tự nhiên ("Natural mineral & bark pigments").',
  'Soot, white clay/limestone, and forest bark extracts create earth-toned colors that honor nature.',
  'tkoor-sacrifice-pillar',
  19,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-tkoor-04',
  'Trong các dịp lễ hội lớn, dân làng Cơ Tu quây quần quanh cột T''kơơr để cầu nguyện điều gì?',
  'What does the Cơ Tu community pray for when gathering around the T''kơơr pole during festivals?',
  '["Peace, community solidarity, and a bountiful harvest (Bình an, đoàn kết và mùa màng bội thu)","Winning a stock market trade","Building skyscrapers","Space travel"]'::jsonb,
  0,
  'Cột T''kơơr là nơi gửi gắm ước vọng về sự gắn kết cộng đồng, tạ ơn thần rừng và cầu mùa màng ấm no.',
  'Rituals around the pole express gratitude to Mother Forest and pray for village harmony and abundant harvests.',
  'tkoor-sacrifice-pillar',
  20,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-chieng-01',
  'Nhạc khí bộ gõ bằng hợp kim đồng thiếc linh thiêng của người Cơ Tu được gọi là gì trong tiếng Anh?',
  'What is the sacred bronze percussion instrument of the Cơ Tu people called in English?',
  '["Bronze gong (Chiêng đồng)","Bamboo flute (Sáo trúc)","Acoustic guitar (Đàn ghita)","Electronic keyboard (Đàn phím điện tử)"]'::jsonb,
  0,
  '"Bronze gong" là chiêng đồng, báu vật gia bảo lưu truyền qua nhiều thế hệ của người Cơ Tu.',
  '"Bronze gong" refers to the prized metal instrument sounded during paramount rituals and celebrations.',
  'chieng-gong-instrument',
  21,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-chieng-02',
  'Vị trí chỏm lồi ở tâm chiêng để dùi bọc vải gõ vào phát ra âm thanh ấm áp được gọi là gì?',
  'What is the raised central dome on a gong that is struck with a mallet called?',
  '["Central boss / Gong boss (Núm chiêng)","Gong handle","Tuning peg","Sound hole"]'::jsonb,
  0,
  'Núm chiêng ("Central boss") là điểm dày nhất tạo nên âm cơ bản trầm sâu đặc trưng.',
  'The raised central boss provides acoustic depth and focus when struck by a padded mallet.',
  'chieng-gong-instrument',
  22,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-aonam-01',
  'Kỹ thuật dệt độc đáo nào tạo nên hoa văn nổi bật trên áo thổ cẩm nam Cơ Tu?',
  'Which unique weaving technique creates the signature geometric relief on Cơ Tu men''s brocade?',
  '["In-weft seed bead insertion (Dệt luồn hạt cườm trực tiếp trên khung cửi)","Machine screen printing (In lưới công nghiệp)","Plastic heat transfer (Ép nhiệt decal nhựa)","Chemical bleaching (Tẩy trắng hóa chất)"]'::jsonb,
  0,
  'Nghệ nhân Cơ Tu xỏ hạt cườm trắng trực tiếp vào sợi chỉ ngang khi đang dệt trên khung cửi thắt lưng.',
  'Artisans insert white seed beads directly onto weft threads on backstrap looms.',
  'ao-nam-cotu',
  23,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-aonam-02',
  'Khung cửi truyền thống mà người phụ nữ vùng cao dùng hông/thắt lưng để căng sợi dệt gọi là gì?',
  'What is the portable traditional loom tensioned around the weaver''s waist called in English?',
  '["Backstrap loom (Khung cửi thắt lưng)","Power mechanical loom","Laser cutting machine","Spinning jenny"]'::jsonb,
  0,
  '"Backstrap loom" là khung cửi luồn thắt lưng cơ động, gắn liền với phụ nữ Cơ Tu từ thuở xưa.',
  'A backstrap loom uses body tension to weave dense, high-quality indigenous brocade.',
  'ao-nam-cotu',
  24,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-aonu-01',
  'Hoa văn dệt cườm lượn sóng nổi tiếng trên trang phục phụ nữ Cơ Tu tượng trưng cho điều gì?',
  'What do the undulating wave beadwork motifs (Zút Chơ-rơ) on Cơ Tu women''s skirts symbolize?',
  '["Mountain streams and river ripples (Dòng suối và sóng nước đại ngàn)","Factory machinery gears","Automobile highways","Electronic circuits"]'::jsonb,
  0,
  'Hoa văn Zút Chơ-rơ mô phỏng dòng suối mát lành uốn lượn mang lại sự sống cho nương rẫy bản làng.',
  'The ripple patterns depict the flow of mountain water nourishing highland life.',
  'ao-nu-cotu',
  25,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-aonu-02',
  'Chiếc váy quấn truyền thống của phụ nữ Cơ Tu được gọi là gì trong tiếng Anh?',
  'What is the traditional wrap-around skirt of Cơ Tu women called in English?',
  '["Wrap skirt (Váy quấn Chơ-rơ)","Pleated miniskirt","Denim jeans","Leather trousers"]'::jsonb,
  0,
  '"Wrap skirt" là váy quấn dài duyên dáng, lộng lẫy trong các điệu múa dâng trời Da dá.',
  'Wrap skirts (Chơ-rơ) are paired with sleeveless blouses during ceremonial dances.',
  'ao-nu-cotu',
  26,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-tete-01',
  'Loài động vật có lớp vảy cứng quý hiếm trong rừng già Tây Giang được tạc tượng gỗ gọi là gì trong tiếng Anh?',
  'What is the scale-armored mammal portrayed in Cơ Tu folk woodcarvings called in English?',
  '["Pangolin (Con tê tê)","Polar bear","Penguin","Kangaroo"]'::jsonb,
  0,
  '"Pangolin" là con tê tê rừng, loài thú quý gắn bó mật thiết với văn hóa bảo tồn rừng già Tây Giang.',
  '"Pangolin" is the keratin-scaled mammal honored in Cơ Tu folklore and folk timber sculpture.',
  'tuong-te-te-cotu',
  27,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

INSERT INTO public.educational_quizzes (
  quiz_code, question_vi, question_en, options, correct_index,
  explanation_vi, explanation_en, related_artifact_slug, display_order, is_published
) VALUES (
  'quiz-tete-02',
  'Phương pháp đẽo tạc tượng con tê tê từ một thân gỗ rừng duy nhất mà không chắp ghép được gọi là gì?',
  'What is the term for sculpting an artwork from a single solid log without assembly?',
  '["Monolithic carving / Single-log sculpture (Điêu khắc gỗ nguyên khối)","3D plastic printing","Metal welding assembly","Glued cardboard model"]'::jsonb,
  0,
  'Nghệ nhân Cơ Tu đẽo trực tiếp từ thân cây gỗ nguyên khối ("Monolithic carving") theo thế cong tự nhiên.',
  'Direct carving from a single timber trunk preserves the primal organic curvature of the wood.',
  'tuong-te-te-cotu',
  28,
  true
)
ON CONFLICT (quiz_code) DO UPDATE SET
  question_vi = EXCLUDED.question_vi,
  question_en = EXCLUDED.question_en,
  options = EXCLUDED.options,
  correct_index = EXCLUDED.correct_index,
  explanation_vi = EXCLUDED.explanation_vi,
  explanation_en = EXCLUDED.explanation_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  display_order = EXCLUDED.display_order,
  is_published = EXCLUDED.is_published,
  updated_at = NOW();

-- -----------------------------------------------------------------------------
-- 7. SEED village_spatial_zones
-- -----------------------------------------------------------------------------
INSERT INTO public.village_spatial_zones (
  zone_key, code, title_vi, title_en, subtitle_vi, subtitle_en, term_en, ipa,
  academic_analysis_vi, academic_analysis_en, ecological_role_vi, ecological_role_en,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en,
  badge_color, svg_label, display_order
) VALUES (
  'zone-center', 'I', 'Tâm Điểm Vũ Trụ: Cột Tế Lễ T’kơơr (Xơ-nur)', 'Cosmic Center: T’kơơr Ceremonial Pole (Axis Mundi)',
  'Trục thiêng kết nối Đất – Người – Thần linh (Giàng)', 'The vertical sacred axis linking Earth, Humanity, and Deities', 'Concentric ritual courtyard & Axis Mundi', '/kənˈsen.trɪk ˈrɪtʃ.u.əl ˈkɔːt.jɑːd/',
  'Theo nhân học không gian, người Cơ Tu quy hoạch bản làng theo mô hình đồng tâm. Chính giữa sân làng là Cột tế T’kơơr chạm khắc đôi cánh chim Kơ-lang, đóng vai trò tâm điểm hình học và tâm linh nơi hội tụ sinh khí của cả cộng đồng.', 'In spatial anthropology, Cơ Tu villages follow a concentric cosmology. At the exact geometric center stands the carved T’kơơr pole, functioning as the Axis Mundi where communal vitality converges.',
  'Không gian mở trung tâm giúp điều hòa gió núi và ánh sáng tự nhiên cho toàn bộ các nếp nhà xung quanh.', 'The open central plaza facilitates mountain air circulation and natural sunlight across the settlement.',
  'chieng-gong-instrument', 'Chiêng Đồng Cơ Tu (Gong) 3D', '3D Cơ Tu Sacred Bronze Gong',
  'bg-amber-400 text-slate-950', 'I. CỘT TẾ T’KƠƠR', 1
)
ON CONFLICT (zone_key) DO UPDATE SET
  code = EXCLUDED.code,
  title_vi = EXCLUDED.title_vi,
  title_en = EXCLUDED.title_en,
  subtitle_vi = EXCLUDED.subtitle_vi,
  subtitle_en = EXCLUDED.subtitle_en,
  term_en = EXCLUDED.term_en,
  ipa = EXCLUDED.ipa,
  academic_analysis_vi = EXCLUDED.academic_analysis_vi,
  academic_analysis_en = EXCLUDED.academic_analysis_en,
  ecological_role_vi = EXCLUDED.ecological_role_vi,
  ecological_role_en = EXCLUDED.ecological_role_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  badge_color = EXCLUDED.badge_color,
  svg_label = EXCLUDED.svg_label,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.village_spatial_zones (
  zone_key, code, title_vi, title_en, subtitle_vi, subtitle_en, term_en, ipa,
  academic_analysis_vi, academic_analysis_en, ecological_role_vi, ecological_role_en,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en,
  badge_color, svg_label, display_order
) VALUES (
  'zone-guol', 'II', 'Trái Tim Cộng Đồng: Nhà Gươl Truyền Thống', 'Communal Sanctuary: The Sacred Gươl House',
  'Trung tâm nghị sự, xét xử luật tục và lưu giữ báu vật làng', 'Council hall, customary court, and repository of village heirlooms', 'Sacred communal architecture (Gươl)', '/ˈseɪ.krɪd kəˈmjuː.nəl ˈɑː.kɪ.tek.tʃər/',
  'Tọa lạc ở thế đất cao và trang trọng nhất nhìn ra cột tế T’kơơr, Nhà Gươl có mái hình nón vươn cao chống đỡ bởi cột cái Ki’lơm. Đây là thiết chế xã hội tự quản giúp duy trì luật tục và gắn kết các dòng họ.', 'Positioned on the most elevated ground facing the T’kơơr pole, the soaring conical Gươl house serves as the self-governing civic and spiritual institution uniting all clans.',
  'Sử dụng 100% vật liệu tái tạo tại chỗ (gỗ rừng có chọn lọc, lá mây, tre nứa) với kết cấu mộng gỗ không đinh.', 'Built entirely from renewable forest materials using nail-free mortise-and-tenon joinery.',
  'guol-communal-house', 'Nhà Gươl Truyền Thống 3D', '3D Gươl Communal House',
  'bg-emerald-400 text-slate-950', 'II. NHÀ GƯƠL', 2
)
ON CONFLICT (zone_key) DO UPDATE SET
  code = EXCLUDED.code,
  title_vi = EXCLUDED.title_vi,
  title_en = EXCLUDED.title_en,
  subtitle_vi = EXCLUDED.subtitle_vi,
  subtitle_en = EXCLUDED.subtitle_en,
  term_en = EXCLUDED.term_en,
  ipa = EXCLUDED.ipa,
  academic_analysis_vi = EXCLUDED.academic_analysis_vi,
  academic_analysis_en = EXCLUDED.academic_analysis_en,
  ecological_role_vi = EXCLUDED.ecological_role_vi,
  ecological_role_en = EXCLUDED.ecological_role_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  badge_color = EXCLUDED.badge_color,
  svg_label = EXCLUDED.svg_label,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.village_spatial_zones (
  zone_key, code, title_vi, title_en, subtitle_vi, subtitle_en, term_en, ipa,
  academic_analysis_vi, academic_analysis_en, ecological_role_vi, ecological_role_en,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en,
  badge_color, svg_label, display_order
) VALUES (
  'zone-courtyard', 'III', 'Vòng Sân Hội: Không Gian Trống Cơ Tu, Đàn T’rứt & Vũ Điệu', 'Festival Ring: Cơ Tu Drum, T’rứt Fiddle & Ritual Dance',
  'Vòng tròn âm thanh đa âm và điệu múa Tân Tung Da Dă', 'Polyrhythmic soundscape and collective counterclockwise dance', 'Counterclockwise ritual dance circle', '/ˌkaʊn.təˈklɒk.waɪz ˈrɪtʃ.u.əl dɑːns/',
  'Vòng sân rộng quanh cột T’kơơr là nơi diễn ra điệu múa Tân Tung Da Dă di chuyển ngược chiều kim đồng hồ (thuận theo chu kỳ vận hành của vũ trụ), dẫn nhịp bởi tiếng trống Cơ Tu trầm hùng và tiếng đàn T’rứt.', 'Around the central pole, villagers perform the Tân Tung Da Dă dance moving counterclockwise in harmony with cosmic cycles, driven by the resonant Cơ Tu drum and T’rứt fiddle.',
  'Mặt sân đất nện tự nhiên thấm thoát nước mưa tốt, không bê tông hóa gây bức xạ nhiệt.', 'Permeable compacted-earth courtyard prevents runoff erosion and avoids thermal heat islands.',
  'cotu-traditional-drum', 'Trống Cơ Tu Truyền Thống 3D', '3D Cơ Tu Traditional Drum',
  'bg-teal-300 text-slate-950', 'III. SÂN HỘI TRỐNG CƠ TU & TÂN TUNG DA DĂ', 3
)
ON CONFLICT (zone_key) DO UPDATE SET
  code = EXCLUDED.code,
  title_vi = EXCLUDED.title_vi,
  title_en = EXCLUDED.title_en,
  subtitle_vi = EXCLUDED.subtitle_vi,
  subtitle_en = EXCLUDED.subtitle_en,
  term_en = EXCLUDED.term_en,
  ipa = EXCLUDED.ipa,
  academic_analysis_vi = EXCLUDED.academic_analysis_vi,
  academic_analysis_en = EXCLUDED.academic_analysis_en,
  ecological_role_vi = EXCLUDED.ecological_role_vi,
  ecological_role_en = EXCLUDED.ecological_role_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  badge_color = EXCLUDED.badge_color,
  svg_label = EXCLUDED.svg_label,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.village_spatial_zones (
  zone_key, code, title_vi, title_en, subtitle_vi, subtitle_en, term_en, ipa,
  academic_analysis_vi, academic_analysis_en, ecological_role_vi, ecological_role_en,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en,
  badge_color, svg_label, display_order
) VALUES (
  'zone-residential', 'IV', 'Vành Đai Nhà Sàn & Hiên Đan Gùi, Dệt Thổ Cẩm', 'Residential Stilt Ring & Artisanal Craft Porches',
  'Các ngôi nhà sàn xếp hình elip hướng cửa về phía Nhà Gươl', 'Family stilt houses arranged in a protective ellipse facing the Gươl', 'Circular village layout & craft porch', '/ˈsɜː.kjə.lər ˈvɪl.ɪdʒ ˈleɪ.aʊt/',
  'Tất cả nhà ở của các hộ gia đình đều xoay mặt vào tâm làng, tạo nên không gian phòng thủ cộng đồng và bình đẳng xã hội. Dưới hiên nhà là không gian truyền nghề đan gùi Ba-hiêng và dệt thổ cẩm cườm chì.', 'All family stilt homes face inward toward the Gươl, fostering egalitarian solidarity and collective defense while serving as open-air workshops for Ba-hiêng basketry and brocade weaving.',
  'Nhà sàn cách đất giúp bảo vệ địa hình tự nhiên, tránh san ủi làm đứt gãy mạch nước ngầm sườn núi.', 'Stilt foundations preserve natural mountain contours without destructive earth-leveling.',
  'bahieng-carrying-basket', 'Gùi Ba-hiêng Cơ Tu 3D', '3D Cơ Tu Ba-hieng Carrying Basket',
  'bg-orange-300 text-slate-950', 'IV. VÀNH ĐAI NHÀ SÀN & ĐAN LÁT', 4
)
ON CONFLICT (zone_key) DO UPDATE SET
  code = EXCLUDED.code,
  title_vi = EXCLUDED.title_vi,
  title_en = EXCLUDED.title_en,
  subtitle_vi = EXCLUDED.subtitle_vi,
  subtitle_en = EXCLUDED.subtitle_en,
  term_en = EXCLUDED.term_en,
  ipa = EXCLUDED.ipa,
  academic_analysis_vi = EXCLUDED.academic_analysis_vi,
  academic_analysis_en = EXCLUDED.academic_analysis_en,
  ecological_role_vi = EXCLUDED.ecological_role_vi,
  ecological_role_en = EXCLUDED.ecological_role_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  badge_color = EXCLUDED.badge_color,
  svg_label = EXCLUDED.svg_label,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

INSERT INTO public.village_spatial_zones (
  zone_key, code, title_vi, title_en, subtitle_vi, subtitle_en, term_en, ipa,
  academic_analysis_vi, academic_analysis_en, ecological_role_vi, ecological_role_en,
  related_artifact_slug, related_artifact_name_vi, related_artifact_name_en,
  badge_color, svg_label, display_order
) VALUES (
  'zone-forest', 'V', 'Vành Đai Rừng Thiêng Pơ-mu & Đỗ Quyên Đầu Nguồn', 'Outer Ecological Shield: Sacred Pơ-mu Watershed Forest',
  'Lá chắn sinh thái được bảo vệ nghiêm ngặt bởi Luật tục Cơ Tu', 'Old-growth biodiversity buffer strictly governed by Customary Law', 'Sacred watershed forest stewardship', '/ˈseɪ.krɪd ˈwɔː.tə.ʃed ˈfɒr.ɪst/',
  'Bao bọc bên ngoài bản làng là khu rừng cấm / rừng thiêng đầu nguồn (rừng Pơ-mu, Đỗ quyên cổ thụ). Luật tục Cơ Tu nghiêm cấm xâm phạm rừng đầu nguồn, tạo nên mô hình sinh thái nhân văn bền vững hàng trăm năm.', 'Surrounding the village is the sacred watershed forest. Indigenous customary law strictly prohibits logging in these old-growth Pơ-mu groves, sustaining water sources for centuries.',
  'Giữ nước mạch ngầm, điều hòa vi khí hậu sương mù và cung cấp mây tre, dược liệu Ba Kích bền vững.', 'Protects mountain aquifers, regulates misty microclimates, and sustainably supplies rattan and medicinal herbs.',
  'tuong-te-te-cotu', 'Điêu Khắc Con Tê Tê Cơ Tu 3D', '3D Carved Pangolin Sculpture',
  'bg-lime-300 text-slate-950', 'V. RỪNG THIÊNG PƠ-MU (WATERSHED FOREST)', 5
)
ON CONFLICT (zone_key) DO UPDATE SET
  code = EXCLUDED.code,
  title_vi = EXCLUDED.title_vi,
  title_en = EXCLUDED.title_en,
  subtitle_vi = EXCLUDED.subtitle_vi,
  subtitle_en = EXCLUDED.subtitle_en,
  term_en = EXCLUDED.term_en,
  ipa = EXCLUDED.ipa,
  academic_analysis_vi = EXCLUDED.academic_analysis_vi,
  academic_analysis_en = EXCLUDED.academic_analysis_en,
  ecological_role_vi = EXCLUDED.ecological_role_vi,
  ecological_role_en = EXCLUDED.ecological_role_en,
  related_artifact_slug = EXCLUDED.related_artifact_slug,
  related_artifact_name_vi = EXCLUDED.related_artifact_name_vi,
  related_artifact_name_en = EXCLUDED.related_artifact_name_en,
  badge_color = EXCLUDED.badge_color,
  svg_label = EXCLUDED.svg_label,
  display_order = EXCLUDED.display_order,
  updated_at = NOW();

-- -----------------------------------------------------------------------------
-- 8. ADD EXTRA website_contents KEYS (NON-DESTRUCTIVE: DO NOTHING ON CONFLICT)
-- -----------------------------------------------------------------------------
INSERT INTO public.website_contents (
  content_key, title_vi, title_en, content_vi, content_en, image_path
) VALUES (
  'header_brand',
  'Cơ Tu Heritage',
  'Cơ Tu Heritage',
  'Bảo tàng số Tây Giang',
  'Tây Giang Digital Museum',
  '/images/logo-emblem.png'
)
ON CONFLICT (content_key) DO NOTHING;

INSERT INTO public.website_contents (
  content_key, title_vi, title_en, content_vi, content_en, image_path
) VALUES (
  'artifacts_page_intro',
  'Di Sản Văn Hóa Cơ Tu Trong Không Gian 3D/AR',
  'Cơ Tu Tangible Cultural Heritage Collection',
  'Khám phá chiều sâu lịch sử, kỹ thuật đẽo khắc và âm thanh linh thiêng của từng hiện vật tiêu biểu. Trải nghiệm mô hình 3D tương tác 360° và đặt hiện vật vào không gian thực tế qua WebAR.',
  'Explore the historical depth, craftsmanship, and spiritual significance of iconic artifacts. Inspect 360° interactive 3D models and project them into physical space via WebAR.',
  NULL
)
ON CONFLICT (content_key) DO NOTHING;

INSERT INTO public.website_contents (
  content_key, title_vi, title_en, content_vi, content_en, image_path
) VALUES (
  'learning_page_intro',
  'Kho Từ Vựng & Thuật Ngữ Di Sản Cơ Tu',
  'Cơ Tu Heritage Vocabulary & Lexicon Library',
  'Khám phá trọn bộ thuật ngữ tiếng Anh chuyên sâu về kiến trúc Nhà Gươl, nhạc cụ núi rừng, nghề đan lát, thổ cẩm, ẩm thực đại ngàn và mẫu câu thuyết minh du lịch.',
  'Explore curated English terms covering Gươl architecture, mountain instruments, rattan basketry, brocade weaving, forest cuisine, and tour guiding.',
  NULL
)
ON CONFLICT (content_key) DO NOTHING;

INSERT INTO public.website_contents (
  content_key, title_vi, title_en, content_vi, content_en, image_path
) VALUES (
  'qr_page_intro',
  'Trình Tạo & In Mã QR Hiện Vật',
  'Artifact QR Label Generator & Printer',
  'Mã QR được gắn cạnh hiện vật thật tại không gian trưng bày hoặc trường học. Khi khách tham quan hoặc học sinh dùng điện thoại quét mã, trình duyệt sẽ tự động mở đúng trang chi tiết của hiện vật đó.',
  'Attach these QR labels next to physical exhibits at museums or schools. Visitors and students can scan the code with their phone camera to open the artifact’s 3D/AR and bilingual page immediately.',
  NULL
)
ON CONFLICT (content_key) DO NOTHING;

INSERT INTO public.website_contents (
  content_key, title_vi, title_en, content_vi, content_en, image_path
) VALUES (
  'dashboard_page_intro',
  'Bức Tranh Tương Tác & Hành Trình Khám Phá',
  'Visitor Engagement & Exploration Journey',
  'Ghi nhận trực tiếp sức lan tỏa của các hiện vật văn hóa Cơ Tu qua lượt quét QR tại điểm trưng bày, tương tác mô hình 3D/AR và hành trình học từ vựng song ngữ.',
  'Real-time overview of how visitors and students engage with Cơ Tu cultural artifacts via exhibit QR scans, 3D/AR models, and bilingual storytelling.',
  NULL
)
ON CONFLICT (content_key) DO NOTHING;

INSERT INTO public.website_contents (
  content_key, title_vi, title_en, content_vi, content_en, image_path
) VALUES (
  'feedback_section_intro',
  'Cảm Nhận Thực Tế & Góp Ý Từ Cộng Đồng',
  'Authentic Visitor Reflections & Public Guestbook',
  'Những chia sẻ chân thật từ khách tham quan, cộng đồng lập trình viên, chuyên gia đồ họa 3D và bạn bè quốc tế. Mọi phản hồi đã duyệt đều được công khai trực tiếp và lan tỏa giá trị di sản.',
  'Authentic reflections from visitors, tech & WebAR developers, 3D artists, and international explorers. Approved impressions are publicly celebrated.',
  NULL
)
ON CONFLICT (content_key) DO NOTHING;

INSERT INTO public.website_contents (
  content_key, title_vi, title_en, content_vi, content_en, image_path
) VALUES (
  'bg_music_tracks',
  'Danh sách Nhạc nền Chủ đạo',
  'Background Music Playlist',
  '[{"id":"main-bg-music","titleVi":"Nhạc nền chủ đạo — Cơ Tu Heritage","titleEn":"Main Background Theme — Cơ Tu Heritage","src":"/audio/bg-music.mp3"},{"id":"forest-trees","titleVi":"Giai điệu Rừng Xanh (Sáo & Guitar Mộc)","titleEn":"Woodland Flute & Acoustic Guitar","src":"/audio/bg-forest.mp3"},{"id":"windswept-flute","titleVi":"Tiếng Sáo Đại Ngàn (Windswept Flute)","titleEn":"Windswept Highland Flute","src":"/audio/bg-flute.mp3"}]',
  NULL,
  NULL
)
ON CONFLICT (content_key) DO NOTHING;
