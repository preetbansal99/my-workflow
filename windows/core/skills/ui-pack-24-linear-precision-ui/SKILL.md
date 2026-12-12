---
name: linear-precision-ui
description: Creates ultra-refined Linear-inspired dark SaaS desktop workspaces with 1px hairline borders, keyboard-first lists, subtle metallic gradients, crisp status icons, and zero visual noise. Use for issue trackers, product roadmaps, and high-speed team apps. / 1px ince sınırlar, klavye öncelikli listeler ve sıfır görsel gürültüyle Linear tarzı rafine koyu SaaS arayüzleri üretir.
---

# Skill 24 - Linear Precision Dark UI

## Amaç
Bu skill, **Linear Precision Dark UI** stilinde hız, klavye akıcılığı ve mikro-tipografik kusursuzluk sunan modern SaaS masaüstü çalışma alanları üretmek için kullanılır. Hedef; IDE karmaşasına girmeden son derece hızlı, keskin ve dingin bir iş takip deneyimi sunmaktır.

Bu stil HTML oyun alanındaki `Linear Precision Dark UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Issue tracker, ürün yol haritası, sprint yönetimi, müşteri destek veya B2B SaaS masaüstü uygulamaları.
- Klavye kısayolları (`C`, `Cmd+K`, ok tuşları) ile saniyeler içinde işlem yapılan hız odaklı ekranlar.
- Mevcut `02-dark-developer-ui`'dan daha rafine, modern ürün tasarımı hissi isteniyorsa.
- Yüksek listeleme yoğunluğunda göz yormayan koyu arayüzler.

## Görsel kimlik
- **Atmosfer:** Keskin, ultra-rafine, hızlı, sinematik koyu ve gürültüsüz.
- **Kompozisyon:** İnce sol navigasyon, filtre/görünüm şeridi, mikro-hizalı satır listesi ve sağda slayt/sabit özellik inceleyici.
- **Renk:** Derin karbon siyahları (`#08090A`, `#101114`), %8 beyaz hairline çizgiler, tek soğuk indigo-mor (`#5E6AD2`) vurgu.
- **Köşe:** Kontrollü 6-8px (buton ve girdi), 10-12px (panel/modal).
- **Gölge:** Neredeyse sıfır dış gölge; üst kenarda ince 1px iç ışık (`rgba(255,255,255,0.06)`).
- **Tipografi:** Inter (sıkı tracking) + kısa kod/ID etiketleri için monospace (`ENG-204`).

## Renk paleti
- `#08090A` - deep obsidian canvas
- `#101114` - primary surface
- `#17181C` - elevated hover/card surface
- `rgba(255, 255, 255, 0.08)` - 1px precision border
- `#F7F8F8` - primary crisp white text
- `#8A8F98` - secondary muted gray
- `#5E6AD2` - Linear indigo accent
- `#26B5CE` - in-progress cyan
- `#4CB782` - done green
- `#F2994A` - urgent orange

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Inter, -apple-system, system-ui
- **ID / Kısayol fontu:** JetBrains Mono, Fira Code, monospace
- **Görünüm başlığı:** 15-16px, 600
- **Liste satırı başlığı:** 13px, 500
- **ID / Metadata / Kbd:** 11-12px, 500, `tabular-nums`

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Sol sidebar (220px): çalışma alanı seçici, gelen kutusu, aktif görünümler ve takım klasörleri.
2. Üst ince şerit (44px): breadcrumb, filtre pill'leri, görünüm seçici (List/Board) ve `C` yeni kayıt kısayolu.
3. Ana liste alanı: gruplu satırlar (In Progress, Todo, Done); her satırda durum ikonu, `ENG-104` kodu, başlık, etiket pill'i, atanan kişi ve tarih.
4. Sağ özellik paneli (260px, opsiyonel): durum, öncelik, atanan, etiketler ve proje seçicileri.
5. Klavye kısayol ipucu (`kbd` rozetleri) ve anında açılan komut paleti.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Precision list row with inline status icon
- Monospace issue/record ID chip (`ENG-204`)
- Priority bars indicator (Low/Med/High/Urgent)
- Inline property dropdown (Status/Assignee/Label)
- Hairline filter pill & view switcher
- Keyboard shortcut badge (`<kbd>`)
- Quick-create modal (`C`)
- Subtle metallic primary button
- Activity timeline entry
- Minimalist toast with undo link

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --lin-bg: #08090a;
  --lin-surface: #101114;
  --lin-elevated: #17181c;
  --lin-border: rgba(255, 255, 255, 0.08);
  --lin-border-strong: rgba(255, 255, 255, 0.15);
  --lin-text: #f7f8f8;
  --lin-muted: #8a8f98;
  --lin-accent: #5e6ad2;
  --lin-accent-hover: #6c77e0;
  --lin-radius: 8px;
  --lin-row-h: 40px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Liste satırları yukarı/aşağı ok tuşlarıyla (`J`/`K`) seçilebilmeli; aktif satır ince sol vurgu veya yüzey tonuyla ayrışmalı.
- Tüm satır içi özellikler (Durum, Öncelik, Etiket) tek tıkla veya tek tuşla (`S`, `P`, `L`) popover açarak değişmeli.
- Geçişler 100-150ms civarında anlık hissettirmeli; yavaş veya yaylı animasyon kullanma.
- Arama ve filtreleme gecikmesiz (instant filter) çalışmalı.
- Focus durumu ince indigo halka (`0 0 0 2px rgba(94,106,210,0.45)`) ile net görünmeli.

## Yap
- Her satırda dikey hizalamayı ve sabit yüksekliği (38-44px) koru.
- Kayıt ID'leri ve tarihler için monospace + `tabular-nums` kullan.
- Buton ve kartlarda üstten ince 1px iç ışıkla derinlik ver.
- Kısayol rozetlerini (`C`, `⌘K`, `Esc`) sessiz ama görünür tut.
- Görsel gürültüyü azalt; yalnızca aktif elemanı öne çıkar.

## Yapma
- Büyük renkli kart arka planları veya kalın 3px çerçeveler kullanma.
- Neon cyberpunk glow efektleriyle sakin profesyonelliği bozma.
- Liste satırlarını gereksiz 3-4 satır açıklamayla şişirme.
- Yavaş animasyonlarla hız hissini öldürme.
- Klavye navigasyonunu ve odak göstergesini ihmal etme.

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
Linear Precision Dark UI stilinde klavye öncelikli bir masaüstü görev/issue çalışma alanı tasarla. Derin karbon zemin (#08090A), 1px ince sınırlar, sol navigasyon, filtre şeridi, durum ikonlu ve monospace ID'li (ENG-204) kompakt liste satırları, sağda satır içi özellik seçicileri ve kbd kısayol rozetleri olsun. Tüm etkileşim durumları (hover, focus, selected, disabled, empty) eksiksiz uygulansın.
```

## Kabul kriterleri
- 1px hairline border ve koyu ton basamakları kusursuz ayrışıyor.
- Liste satırları tek satırda hizalı, temiz ve yüksek taranabilirlikli.
- Kayıt ID'leri ve kısayol rozetleri monospace ile tutarlı.
- Vurgu rengi yalnızca birincil aksiyon ve odak durumunda öne çıkıyor.
- Klavye ve fare etkileşimleri anlık ve tutarlı.
