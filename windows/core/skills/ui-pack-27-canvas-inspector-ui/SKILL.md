---
name: canvas-inspector-ui
description: Creates Figma and CAD-inspired desktop design workspaces with a central 2D/3D canvas, left layers tree, right context-sensitive properties inspector, and floating tool dock. Use for vector editors, diagramming, whiteboards, and layout builders. / Ortada sonsuz tuval, solda katman ağacı, sağda bağlama duyarlı Inspector ile tasarım aracı arayüzleri üretir.
---

# Skill 27 - Infinite Canvas + Inspector

## Amaç
Bu skill, **Infinite Canvas + Inspector** stilinde ortadaki yaratıcı tuvali merkeze alan, solda hiyerarşik katman/nesne ağacı ve sağda seçili öğenin geometrik/stil özelliklerini düzenleyen profesyonel tasarım ve diyagram araçları üretmek için kullanılır.

Bu stil HTML oyun alanındaki `Infinite Canvas + Inspector` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Vektör tasarım araçları, UI/UX wireframe editörleri, diyagram ve akış çizim uygulamaları (Figma, Miro, Excalidraw).
- Harita, kat planı, 3D sahne düzenleyici veya görsel rapor/sunum tasarım yazılımları.
- Kullanıcının tuvalde nesne seçip sağ panelden X/Y/W/H, dolgu, kenarlık ve katman sırasını değiştireceği uygulamalar.
- Tuval alanının maksimumda tutulup araçların kompakt panellere yerleştiği senaryolarda.

## Görsel kimlik
- **Atmosfer:** Temiz, hassas, araç odaklı, dengeli ve yaratıcı.
- **Kompozisyon:** Üst ince araç şeridi (44px) + Sol Katman Ağacı (240px) + Merkez Tuval (cetvel + seçim kutusu) + Sağ Properties Inspector (260px).
- **Renk:** İçeriği bozmayan nötr gri-koyu veya açık stüdyo kabuğu, canlı seçim mavisi (`#0D99FF`) bounding box ve tutamaçlar.
- **Köşe:** Panel girdilerinde 6px, yüzen araç çubuğunda 12px, tuval seçim tutamaçlarında keskin 2px kare.
- **Gölge:** Yalnızca tuvaldeki artboard ve yüzen araç çubuğunda yumuşak derinlik gölgesi.
- **Tipografi:** Inter (11-12px kompakt panel etiketleri) + koordinat/boyut girdilerinde `tabular-nums`.

## Renk paleti
- `#1E1E1E` - canvas backdrop (dark) / `#E5E7EB` (light)
- `#2C2C2C` - inspector & layers panel surface
- `#383838` - input & hover fill
- `#444444` - hairline panel border
- `#0D99FF` - selection bounding box & primary accent
- `#A259FF` - component / instance highlight
- `#FFFFFF` - primary text
- `#B3B3B3` - muted label
- `#F24822` - smart guide / snap line

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Inter, system-ui
- **Sayısal girdiler (X/Y/W/H):** Inter veya monospace, `tabular-nums`
- **Panel bölüm başlığı:** 11px, 700
- **Alan etiketi / katman adı:** 12px, 500
- **Koordinat / Zoom rozeti:** 11px, 600

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Üst şerit (44px): dosya adı, araç seçici (Select `V`, Frame `F`, Shape `R`, Text `T`, Hand `H`), Zoom yüzdesi ve Share/Export CTA.
2. Sol Katman Paneli (230-250px): Sayfalar bölümü + iç içe katman ağacı (görünürlük gözü ve kilit ikonu).
3. Merkez Sonsuz Tuval: üst/sol cetveller, ortada artboard/çalışma yüzeyi, seçili nesne etrafında mavi bounding box ve 8 boyutlandırma tutamacı.
4. Sağ Properties Inspector (250-270px): Alignment bar, Position/Size (X, Y, W, H, Rotation), Fill (renk örneği + HEX + Opacity), Stroke, Effects ve Export.
5. Alt orta yüzen mini araç çubuğu (opsiyonel hızlı mod değiştirici).

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Tool palette bar with shortcut tooltips (`V`, `F`, `R`, `T`)
- Nested Layer Tree item (expand, eye toggle, lock toggle)
- Canvas selection bounding box with 8 resize handles
- Scrubbable numeric input (`X`, `Y`, `W`, `H`, `°`)
- Color swatch + HEX + Opacity compact row
- Alignment 6-button icon strip
- Collapsible Inspector section accordion
- Zoom & Snap-to-Grid dropdown
- Multi-selection mixed-value state (`Mixed`)
- Floating contextual action bar

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --ci-backdrop: #1e1e1e;
  --ci-panel: #2c2c2c;
  --ci-input: #383838;
  --ci-border: #3f3f46;
  --ci-text: #ffffff;
  --ci-muted: #a1a1aa;
  --ci-select: #0d99ff;
  --ci-guide: #f24822;
  --ci-component: #a259ff;
  --ci-radius: 6px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Tuvalde bir nesneye tıklandığında sol Katman Ağacı'nda ilgili satır vurgulanmalı ve sağ Inspector o nesnenin özelliklerini yüklemeli.
- Hiçbir nesne seçili değilken sağ Inspector sayfa/tuval arka plan ayarlarını göstermeli (boş bırakma).
- Sayısal etiketlerin (`X`, `W`) üzerinde yatay sürükleme (scrub) ile değer değiştirilebilmeli.
- Araç kısayolları (`V`, `R`, `T`, `H`, `Ctrl/Cmd + Z`) anında aktif aracı değiştirmeli.
- Paneller klavye kısayoluyla (`Ctrl/Cmd + \`) gizlenip tam ekran tuval moduna geçilebilmeli.

## Yap
- Tuval alanına pencerenin en az %60-65'ini ayır.
- Inspector girdilerini 2 sütunlu kompakt satırlar (`X | Y`, `W | H`) halinde grupla.
- Seçim çerçevesi ve akıllı hizalama kılavuzlarını (smart guides) net ve kontrastlı yap.
- Katman ağacında görünürlük ve kilit ikonlarını hover/aktif durumda göster.
- Araç ikonlarının hepsinde kısayol içeren tooltip kullan.

## Yapma
- Sağ ve sol panelleri gereksiz padding ile genişletip tuvali daraltma.
- Kabuk arayüzünü parlak renklerle boyayıp kullanıcının kendi tasarımının renk algısını bozma.
- Seçim yokken Inspector'ı kırık veya bomboş bırakma.
- Kısayolsuz karmaşık alt menülere temel araçları saklama.
- Çoklu seçimde farklı değerleri sıfırlama; `Mixed` durumunu göster.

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
Infinite Canvas + Inspector stilinde Figma benzeri bir masaüstü tasarım aracı arayüzü tasarla. Üstte araç paleti (Select V, Frame F, Rect R, Text T) ve Zoom/Export, solda iç içe katman ağacı (göz/kilit ikonlu), ortada cetvelli tuval ve mavi bounding-box'lı seçili kart, sağda X/Y/W/H, Fill (renk+HEX+opacity), Stroke ve Alignment kontrollerini içeren kompakt Properties Inspector olsun.
```

## Kabul kriterleri
- Tuval alanı baskın; sol katmanlar ve sağ Inspector dengeli ve kompakt.
- Tuval seçimi, katman ağacı ve sağ Inspector birbiriyle tutarlı bağlı.
- X/Y/W/H ve renk kontrolleri `tabular-nums` ve kompakt satırlarda düzenli.
- Kabuk rengi nötr; seçim mavisi ve hizalama kılavuzları net.
- Araçlar kısayol ipuçları ve aktif durum göstergesiyle çalışıyor.
