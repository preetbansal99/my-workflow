---
name: blueprint-cad-ui
description: Creates engineering Blueprint and CAD wireframe desktop interfaces with architectural grid backdrops, hair-thin vector borders, coordinate annotations, crosshair cursors, and technical callouts. Use for CAD, PCB, simulation, robotics, and architecture tools. / Teknik çizim ızgarası, ince vektör çizgiler, koordinat notasyonları ve ölçü etiketleriyle mühendislik CAD/Blueprint arayüzleri üretir.
---

# Skill 32 - Technical Blueprint CAD UI

## Amaç
Bu skill, **Technical Blueprint CAD UI** stilinde mühendislik çizim paftası hassasiyeti taşıyan, koordinat/ölçü notasyonları, ince teknik çizgiler ve yüksek okunaklı teknik diyagram düzeniyle çalışan masaüstü mühendislik uygulamaları üretmek için kullanılır.

Bu stil HTML oyun alanındaki `Technical Blueprint CAD UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- CAD, PCB devre tasarımı, mimari çizim, 3D yazıcı dilimleyici (slicer) ve simülasyon yazılımları.
- Robotik, drone telemetrisi, donanım şeması ve endüstriyel konfigüratör araçları.
- Ölçü, tolerans, koordinat (`X: 124.50mm`) ve teknik katman görünürlüğünün merkezde olduğu ekranlar.
- Mühendislik kimliğini güçlü şekilde yansıtmak isteyen teknik geliştirici araçları.

## Görsel kimlik
- **Atmosfer:** Mühendislik, hassas, şematik, teknik ve ölçülü.
- **Kompozisyon:** Büyük/küçük teknik kare ızgaralı koyu blueprint zemini, köşe kılavuz işaretleri (`+`), şematik panel başlıkları ve altta koordinat/ölçek şeridi.
- **Renk:** Derin ozalit/blueprint laciverti (`#0A192F` veya `#0B2545`), ince teknik çizgi (`rgba(125,211,252,0.22)`), keskin beyaz-camgöbeği çizim çizgisi (`#E0F2FE`, `#38BDF8`), ölçü/uyarı kehribarı (`#FBBF24`).
- **Köşe:** Keskin `0px` köşeler + köşelerde 6px teknik L-işaretleri (corner ticks).
- **Gölge:** Sıfır gölge; derinlik yalnızca çizgi kalınlığı (1px vs 2px) ve kesikli kılavuz çizgilerle verilir.
- **Tipografi:** Teknik monospace (`IBM Plex Mono`, `JetBrains Mono`) + net geometrik sans.

## Renk paleti
- `#081B33` - blueprint deep prussian blue
- `#0D2442` - panel surface
- `rgba(56, 189, 248, 0.16)` - minor technical grid
- `rgba(56, 189, 248, 0.38)` - primary hairline border
- `#E0F2FE` - technical chalk white text
- `#7DD3FC` - dimension & vector cyan
- `#38BDF8` - active vector accent
- `#FBBF24` - tolerance / warning amber
- `#F87171` - constraint error red

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana teknik font:** IBM Plex Mono, JetBrains Mono, monospace
- **Başlık / Şema kodu:** 12-14px, 700, uppercase, `0.08em` tracking
- **Ölçü / Koordinat:** 11-12px, 500, `tabular-nums`
- **Gövde / Açıklama:** 12-13px, 400

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Üst teknik başlık çubuğu: çizim numarası (`DWG-042 // REV B`), birim seçici (`mm`/`in`), Snap ve Grid aç/kapa.
2. Sol araç ve katman paneli: çizim araçları + katman listesi (Outline, Dimensions, Annotations, Silkscreen).
3. Merkez Blueprint çizim alanı: çift katmanlı teknik ızgara (10px/50px), vektör nesne önizlemesi ve ölçü okları.
4. Sağ Teknik Özellikler / Tolerans Paneli: kesin sayısal girdiler, kısıt (constraint) durumu ve malzeme/parametre bloğu.
5. Alt Koordinat & Ölçek Şeridi: `X: 142.00 Y: 88.50 | SCALE 1:1 | GRID 5mm | SNAP ON`.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Corner-ticked blueprint panel frame
- Dual-density technical grid viewport
- Dimension readout badge (`120.0 ± 0.05 mm`)
- Layer visibility & color switch row
- Precision unit numeric input (`mm`, `deg`, `%`)
- Snap / Ortho / Grid toggle buttons
- Title block (pafta bilgi kutusu: DWG No, Rev, Scale)
- Constraint status indicator (Fully Constrained / Under / Error)
- Schematic toolbar button with crosshair cue
- Coordinate status footer bar

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --bp-bg: #081b33;
  --bp-panel: #0d2442;
  --bp-grid: rgba(125, 211, 252, 0.12);
  --bp-grid-major: rgba(125, 211, 252, 0.24);
  --bp-line: rgba(125, 211, 252, 0.4);
  --bp-chalk: #e0f2fe;
  --bp-cyan: #38bdf8;
  --bp-warn: #fbbf24;
  --bp-err: #f87171;
  --bp-radius: 0px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Çizim alanında imleç `crosshair` olmalı ve alt koordinat şeridi imleç konumunu anlık göstermeli.
- Ölçü veya parametre değiştiğinde şematik önizleme ve kısıt durumu anında güncellenmeli.
- Seçili çizim elemanı kesikli kılavuz çizgi + kehribar/parlak camgöbeği vurgu almalı.
- Kısıt hatası (over-constrained / collision) oluştuğunda kırmızı çizgi + net açıklayıcı kod gösterilmeli.
- Birim değişimi (`mm` <-> `in`) tüm girdi ve ölçü etiketlerini tutarlı dönüştürmeli.

## Yap
- Köşeleri keskin (`0px`) tut ve teknik çizim çizgilerini 1px tutarlılıkla kullan.
- Birimleri (`mm`, `deg`, `Hz`) her sayısal girdinin sağında açıkça göster.
- Izgara çizgilerini düşük opaklıkta tutup ana şema ve metnin okunmasını koru.
- Pafta bilgi bloğu (DWG kodu, ölçek, revizyon) ile kimliği güçlendir.
- Tüm sayısal alanlarda `tabular-nums` monospace kullan.

## Yapma
- Cyberpunk neon pembe/mor glow efektleriyle mühendislik ciddiyetini bozma.
- Yuvarlatılmış yumuşak balon butonlar ve bulanık gölgeler kullanma.
- Izgarayı ana içerikten daha parlak yapıp gözü yorma.
- Birimsiz belirsiz çıplak sayılar bırakma.
- Kontrastı düşüren koyu mavi üzerine orta mavi metin yazma.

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
Technical Blueprint CAD UI stilinde bir mühendislik şema ve parametre masaüstü uygulaması tasarla. Derin ozalit lacivert zemin (#081B33), çift katmanlı ince teknik ızgara, 0px keskin köşeli ve köşe işaretli paneller, üstte DWG numarası + birim (mm/in) + Snap/Grid kontrolleri, ortada ölçü oklarına sahip şematik önizleme, sağda birimli sayısal parametre/tolerans formu ve altta canlı X/Y koordinat ve ölçek çubuğu olsun.
```

## Kabul kriterleri
- Blueprint lacivert zemin, çift katmanlı teknik ızgara ve keskin 0px geometri tutarlı.
- Sayısal girdiler birim etiketli ve monospace `tabular-nums` ile hizalı.
- Koordinat, ölçek ve katman kontrolleri işlevsel ve okunaklı.
- Cyberpunk neon karmaşasına kaymadan mühendislik netliği korunmuş.
- Metin ve çizgi kontrastı WCAG AA gereksinimlerini karşılıyor.
