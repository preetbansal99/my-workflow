---
name: bento-grid-ui
description: Creates modular asymmetric Bento Grid desktop dashboards combining hero KPIs, sparklines, status widgets, and quick action tiles with strict visual hierarchy. Use for product overviews, executive hubs, and modern SaaS apps. / Asimetrik modüler kart mozaikleriyle yüksek taranabilirlik sunan Bento Grid masaüstü dashboard arayüzleri üretir.
---

# Skill 21 - Bento Grid Dashboard

## Amaç
Bu skill, **Bento Grid Dashboard** stilinde farklı boyutlardaki modüler kartların (2x1, 1x2, 2x2) kusursuz hizalandığı, yüksek taranabilirlikli masaüstü özet ve kontrol panelleri üretmek için kullanılır. Hedef; tek bakışta metrik, grafik, durum ve hızlı aksiyonları karmakarışık olmadan sunmaktır.

Bu stil HTML oyun alanındaki `Bento Grid Dashboard` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- SaaS genel bakış ekranları, kişisel komuta merkezleri, sistem özet panelleri.
- Farklı türdeki içerikler (büyük metrik + grafik + liste + hızlı aksiyon) aynı ekranda dengelenecekse.
- Eşit boyutlu monoton kart dizilimi yerine net görsel odak (hero tile) gerekiyorsa.
- Modern ürün tanıtımı, portfolyo veya masaüstü başlangıç (Home) ekranlarında.

## Görsel kimlik
- **Atmosfer:** Modüler, modern, dengeli, taranabilir ve düzenli.
- **Kompozisyon:** 12 sütunlu asimetrik CSS Grid mozaiği; tek bir baskın hero kutusu + tamamlayıcı ikincil kutular.
- **Renk:** Temiz koyu veya sıcak açık tuval üzerinde ince kenarlıklı kartlar ve tek ana vurgu rengi.
- **Köşe:** Tüm hücrelerde tutarlı 16-20px köşe yuvarlaklığı; iç öğelerde 10-12px.
- **Gölge:** Minimal sınır vurgusu (`1px solid`), hover'da hafif yükselme veya sınır aydınlanması.
- **Tipografi:** Büyük tabular-nums KPI rakamları (28-40px), kısa kart başlıkları (13-14px).

## Renk paleti
- `#090D16` - dark canvas (veya `#F6F7FB` light)
- `#111827` - bento tile surface
- `#1F2937` - elevated inner block
- `rgba(255, 255, 255, 0.08)` - subtle tile border
- `#F8FAFC` - primary text
- `#94A3B8` - muted metadata
- `#6366F1` - primary indigo accent
- `#10B981` - positive delta green
- `#F59E0B` - warning amber

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Plus Jakarta Sans, Inter, system-ui
- **Hero KPI:** 32-42px, 800, `tabular-nums`
- **Kart başlığı:** 13-15px, 700
- **Alt etiket / delta:** 11-12px, 600
- **Gövde:** 13-14px, 400-500

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Kompakt üst şerit: çalışma alanı başlığı, tarih aralığı seçici ve tek bir birincil CTA.
2. 12 sütunlu Bento Grid (`gap: 16px`): üst satırda 1 hero kart (`col-span-7` veya `8`) + 1 odak kartı (`col-span-5` veya `4`).
3. Orta satır: 3 veya 4 kompakt metrik/durum hücresi (`col-span-4` veya `3`).
4. Alt satır: aktivite akışı (`col-span-6`) + hızlı aksiyon / konfigürasyon kutusu (`col-span-6`).
5. Her hücre kendi içinde en fazla 1 ana fikir veya 1 görev taşır.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Hero KPI + sparkline tile
- Compact metric tile with trend pill
- Quick action launcher grid
- Activity feed bento card
- Progress ring / quota tile
- Date range segmented switcher
- Interactive filter chip bar
- Empty / skeleton bento tile
- Expand-to-detail drawer trigger
- Status health pulse badge

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --bento-bg: #090d16;
  --bento-tile: #111827;
  --bento-tile-hover: #161f33;
  --bento-border: rgba(255, 255, 255, 0.09);
  --bento-text: #f8fafc;
  --bento-muted: #94a3b8;
  --bento-accent: #6366f1;
  --bento-positive: #10b981;
  --bento-gap: 16px;
  --bento-radius: 18px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Kartlar yalnızca tıklanabilir/genişletilebilir ise hover efekti almalı; pasif bilgi kartları sahte buton gibi davranmamalı.
- Tarih aralığı veya filtre değiştiğinde tüm ilgili Bento hücreleri senkronize güncellenmeli.
- Hücre içi mini grafiklerde hover tooltip ile kesin sayısal değer gösterilmeli.
- Daralan pencere genişliğinde 12 sütun -> 6 sütun -> tek sütun düzenine kırılmadan geçmeli.
- Yüklenme sırasında hücre boyutlarını koruyan skeleton shimmer gösterilmeli (layout shift yok).

## Yap
- Tüm Bento hücrelerinde aynı `gap` (16px) ve aynı `border-radius` (18px) değerini koru.
- Ekranda en fazla 1-2 baskın vurgu kartı seç; her kartı parlak gradient yapma.
- Sayısal verilerde mutlaka `tabular-nums` kullan.
- Her kutunun iç hiyerarşisini (etiket -> değer -> bağlam) tutarlı kur.
- Kartlara tıklanınca detay çekmecesi veya ilgili görünüme geçiş sağla.

## Yapma
- Tek bir Bento hücresine 4 farklı grafik ve 3 form sıkıştırma.
- Farklı köşe yuvarlaklıkları ve düzensiz boşluklarla ızgarayı bozma.
- Her kartı farklı rastgele neon renge boyama.
- Boş kalan grid delikleri (orphan gaps) bırakma.
- Yatay taşmaya sebep olan sabit piksel genişlikler verme.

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
Bento Grid Dashboard stilinde 12 sütunlu asimetrik bir masaüstü özet ekranı tasarla. Üstte tarih seçici ve hızlı aksiyon çubuğu, grid içinde büyük bir Hero KPI + grafik kartı, 3 kompakt trend kartı, aktivite akışı hücresi ve hızlı kontrol kartı olsun. Eşit gap/radius, tabular-nums, hover/focus/loading/empty durumları ve responsive 12->6->1 sütun kırılımı eksiksiz tanımlansın.
```

## Kabul kriterleri
- 12 sütunlu asimetrik grid boşluk (orphan gap) bırakmadan hizalanıyor.
- Tüm kartlarda köşe yuvarlaklığı, boşluk ve sınır kalınlığı tutarlı.
- Hero kart ile ikincil kartlar arasında net görsel hiyerarşi var.
- Sayısal metrikler `tabular-nums` ile hizalanmış.
- Küçük ekranlarda taşma olmadan akıcı şekilde yeniden diziliyor.
