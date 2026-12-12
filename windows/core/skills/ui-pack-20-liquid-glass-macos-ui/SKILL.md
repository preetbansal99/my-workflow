---
name: liquid-glass-macos-ui
description: Creates Apple-inspired Liquid Glass and native macOS desktop interfaces with optical refraction, floating capsule toolbars, translucent vibrancy sidebars, and crisp inner specular borders. Use for macOS-style apps, creative suites, and modern desktop shells. / Optik kırılmalı cam, yüzen kapsül araç çubukları ve macOS yerel pencere hissiyle Liquid Glass masaüstü arayüzleri üretir.
---

# Skill 20 - Liquid Glass macOS UI

## Amaç
Bu skill, **Liquid Glass macOS UI** stilinde optik derinlik, dinamik ışık kırılması ve macOS yerel pencere zarafeti sunan masaüstü arayüzler üretmek için kullanılır. Hedef; klasik statik glassmorphism'in ötesine geçip içerik üzerinde süzülen, okunaklı ve rafine bir platform-native kontrol katmanı kurmaktır.

Bu stil HTML oyun alanındaki `Liquid Glass macOS UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- macOS ve çapraz platform masaüstü uygulamalarında native, premium bir kabuk hedefleniyorsa.
- Medya düzenleyici, not uygulaması, sistem yardımcısı veya AI masaüstü istemcisi geliştiriliyorsa.
- Yüzen üst araç çubuğu (floating capsule toolbar) ve yarı saydam sol kenar çubuğu (vibrancy sidebar) gerekiyorsa.
- İçerik tuvalinin önde, kontrol katmanlarının ise ince cam katmanında süzülmesi isteniyorsa.

## Görsel kimlik
- **Atmosfer:** Akışkan, optik, zarif, native ve nefes alan.
- **Kompozisyon:** Trafik ışığı pencere kontrolleri, yarı saydam sol sidebar, yüzen kapsül toolbar, net içerik tuvali.
- **Renk:** Yüksek saflıkta nötr yüzeyler, yumuşak mavi/gök mavisi sistem vurgusu, ince beyaz iç parıltı (specular rim).
- **Köşe:** Pencerede 16-20px, kapsül toolbar'da 999px (pill), kartlarda 12-16px.
- **Gölge:** Çok katmanlı yumuşak ortam gölgesi + 1px iç ışık kenarlığı (`inset 0 1px 0 rgba(255,255,255,0.45)`).
- **Tipografi:** SF Pro Display / Inter / system-ui; sıkı başlık tracking'i ve net ağırlık ayrımı.

## Renk paleti
- `#0B1220` - deep wallpaper backdrop (dark)
- `#F5F7FA` - clean canvas surface (light)
- `rgba(255, 255, 255, 0.58)` - liquid glass surface (light)
- `rgba(28, 34, 48, 0.62)` - liquid glass surface (dark)
- `rgba(255, 255, 255, 0.48)` - specular inner border
- `#0A84FF` - system blue primary accent
- `#30D158` - success green
- `#FF9F0A` - warning amber
- `#FF453A` - destructive red

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** -apple-system, BlinkMacSystemFont, SF Pro Display, Inter, system-ui
- **Pencere başlığı:** 13-14px, 600
- **Bölüm başlığı:** 20-24px, 700, `-0.02em` tracking
- **Gövde:** 13-14px, 400-500
- **Toolbar / Pill:** 12px, 600

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Unified titlebar: sol üstte pencere kontrolleri, ortada yüzen kapsül navigasyon veya arama alanı.
2. Translucent vibrancy sidebar (220-260px): gruplu kaynak listesi, seçili öğede yumuşak vurgulu hap (pill).
3. Main content canvas: yüksek okunaklılık sağlayan temiz zemin üzerinde içerik.
4. Floating bottom/top control capsule: sık kullanılan aksiyonlar için cam kapsül.
5. Inspector sheet veya popover: bağlama duyarlı detay paneli.
6. Subtle status footer: senkronizasyon, kayıt ve kısayol ipuçları.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Floating capsule toolbar
- Vibrancy sidebar list item
- Specular glass card
- Segmented pill control
- Native-style search field (Cmd+K)
- Toggle switch & macOS slider
- Sheet modal & popover
- Traffic-light window header
- Context menu with keyboard hints
- Status toast pill

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --lg-canvas: #f5f7fb;
  --lg-glass: rgba(255, 255, 255, 0.62);
  --lg-glass-strong: rgba(255, 255, 255, 0.78);
  --lg-rim: rgba(255, 255, 255, 0.72);
  --lg-border: rgba(15, 23, 42, 0.1);
  --lg-text: #0f172a;
  --lg-muted: #475569;
  --lg-accent: #0a84ff;
  --lg-blur: blur(22px) saturate(180%);
  --lg-shadow: 0 18px 42px -16px rgba(15, 23, 42, 0.18), inset 0 1px 0 rgba(255, 255, 255, 0.75);
  --lg-radius: 16px;
  --lg-pill: 999px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Yüzen kapsül öğelerinde hover anında iç parıltı hafifçe güçlenmeli, keskin zıplama olmamalı.
- Segmented control geçişlerinde kayan aktif pill animasyonu (180-220ms cubic-bezier) kullan.
- Klavye kısayolları (`Cmd/Ctrl + K`, `Cmd/Ctrl + ,`) her zaman görünür ipucuyla desteklenmeli.
- Arka plan karmaşık olduğunda metin arkasındaki cam opaklığı otomatik artırılarak kontrast korunmalı.
- Reduce transparency / düşük GPU modunda düz yarı opak yüzeye zarifçe düşmeli.

## Yap
- Cam efektini yalnızca kontrol katmanlarında (sidebar, toolbar, popover) kullan.
- Üst kenarda 1px specular highlight ile gerçek optik derinlik ver.
- Kapsül toolbar'ları sade tut; 4-6 ana aksiyonu aşma.
- Açık ve koyu temada kontrastı ayrı ayrı doğrula.
- Native kısayol ve odak halkalarını eksiksiz uygula.

## Yapma
- Tüm veri tablolarını ve uzun metin bloklarını aşırı saydam camın üstüne koyma.
- Neon cyberpunk renkleri veya sert siyah gölgelerle optik zarafeti bozma.
- GPU'yu yoran iç içe 3+ backdrop-filter katmanı üst üste bindirme.
- Kontrastı düşüren gri-üstüne-gri metin kullanma.
- Toolbar'ı 15+ ikonla kalabalıklaştırma.

## Derinleştirme kontrol listesi
- [ ] Renk kontrastı tüm tema ve durumlarda WCAG AA standardını karşılıyor mu?
- [ ] Klavye ile gezinme (Tab, Enter, Esc, kısayollar) ve görünür focus halkası çalışıyor mu?
- [ ] Boş, yükleniyor ve hata durumları tasarım diline uygun şekilde ele alındı mı?
- [ ] Pencere yeniden boyutlandırıldığında metin kesilmesi veya taşma oluşuyor mu?
- [ ] Tüm tokenlar tek merkezden (CSS variables / tema dosyası) yönetiliyor mu?

## Uygulama iskeleti önerisi
- `src/theme/tokens.css` (veya platform tema sözlüğü): renk, tipografi, radius, gölge ve spacing sabitleri.
- `src/layout/AppShell.*`: ana pencere iskeleti, başlık çubuğu, yan panel ve içerik yerleşimi.
- `src/components/*`: tekrar kullanılabilir buton, kart, girdi, durum rozeti ve modal/drawer bileşenleri.
- `src/views/*`: bu stilin ana kullanım senaryosuna uygun ekranlar ve etkileşimli durum örnekleri.

## AI üretim promptu

```text
Liquid Glass macOS UI stilinde çapraz platform bir masaüstü uygulama penceresi tasarla. Yarı saydam vibrancy sol sidebar, üstte yüzen kapsül segmented toolbar, 1px iç specular parıltılı cam kartlar, Cmd/Ctrl+K arama alanı, native toggle/slider kontrolleri ve temiz ana içerik tuvali olsun. Açık/koyu tema uyumlu, erişilebilir kontrastlı ve tüm etkileşim durumları (hover, focus, active, disabled, error) tanımlı olsun.
```

## Kabul kriterleri
- Cam katmanları yalnızca navigasyon ve kontrol yüzeylerinde, yüksek okunaklılıkla kullanılıyor.
- Specular iç kenarlık ve yumuşak derinlik gölgesi tutarlı.
- Yüzen kapsül toolbar ve segmented control akıcı çalışıyor.
- Metin kontrastı hem açık hem koyu temada WCAG AA standardını karşılıyor.
- Reduce-transparency yedek stili tanımlı.
