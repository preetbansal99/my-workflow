---
name: material-expressive-ui
description: Creates Google Material 3 Expressive desktop interfaces with tonal color roles, adaptive pill/squircle shapes, navigation rails, expressive typography, and spring-inspired feedback. Use for cross-platform apps, productivity suites, and consumer tools. / Tonal renk rolleri, adaptif şekiller ve navigasyon rayıyla Material 3 Expressive masaüstü arayüzleri üretir.
---

# Skill 23 - Material 3 Expressive UI

## Amaç
Bu skill, **Material 3 Expressive UI** stilinde dinamik tonal yüzey katmanları (surface container lowest -> highest), karakterli şekil geometrisi ve yüksek erişilebilirlikli Google Material Design 3 masaüstü arayüzleri üretmek için kullanılır.

Bu stil HTML oyun alanındaki `Material 3 Expressive UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Çapraz platform (Web, Electron, Tauri, Flutter) üretkenlik ve tüketici masaüstü uygulamaları.
- Dinamik tema/tonal renk sistemi (seed color'dan türeyen yüzeyler) gerekiyorsa.
- Sıcak, enerjik ama yüksek erişilebilirlik standartlarına sahip modern bir tasarım sistemi isteniyorsa.
- Navigation rail + geniş içerik alanı + FAB (Floating Action Button) kalıbına uyan uygulamalarda.

## Görsel kimlik
- **Atmosfer:** Dinamik, tonal, insancıl, canlı ve erişilebilir.
- **Kompozisyon:** Sol tarafta dar Navigation Rail (80px) + tonal kapsayıcı kartlar + belirgin squircle FAB.
- **Renk:** Tek bir tohum (seed) renginden türeyen tonal yüzey hiyerarşisi (surface-container-low/high, primary-container, tertiary).
- **Köşe:** Büyük yuvarlatılmış kapsayıcılar (20-28px), pill butonlar (`999px`), squircle FAB (16px).
- **Gölge:** Gölgeden çok tonal yüzey farkı (tonal elevation); yalnızca FAB ve modalda hafif gölge.
- **Tipografi:** Plus Jakarta Sans / Roboto Flex; güçlü display başlıklar ve net label ölçeği.

## Renk paleti
- `#FEF7FF` - surface background
- `#F3EDF7` - surface container
- `#E8DEF8` - secondary container (active pill)
- `#6750A4` - primary expressive violet
- `#FFFFFF` - on-primary
- `#7D5260` - tertiary accent
- `#1D1B20` - on-surface primary text
- `#49454F` - on-surface variant
- `#B3261E` - error red

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Roboto Flex, Plus Jakarta Sans, Inter, system-ui
- **Display / Başlık:** 24-32px, 700
- **Headline:** 18-22px, 600
- **Gövde:** 14px, 400-500
- **Label / Pill:** 12-13px, 600

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Sol Navigation Rail (72-84px): üstte squircle FAB, altında aktif pill göstergeli ikon + etiket öğeleri.
2. Üst Top App Bar: arama kapsülü (pill search bar) ve kullanıcı/durum aksiyonları.
3. Ana çalışma alanı: tonal surface-container kartlarıyla ayrılmış 2 sütunlu (liste + detay veya form) düzen.
4. Destekleyici yan panel (supporting pane): bağlama göre açılan yardımcı bilgi kartı.
5. Alt bildirim: snackbar + geri al (Undo) aksiyonu.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Navigation Rail with active pill indicator
- Squircle FAB & Extended FAB
- Filled, Tonal, Outlined, Text pill buttons
- Filled & Outlined text fields with floating label
- Filter / Input / Assist chips
- Tonal surface container cards
- Expressive toggle switch (ikonlu thumb)
- Segmented button group
- Linear/Circular progress indicator
- Snackbar with Undo action

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --m3-surface: #fef7ff;
  --m3-surface-low: #f7f2fa;
  --m3-surface-container: #f3edf7;
  --m3-surface-high: #ece6f0;
  --m3-primary: #6750a4;
  --m3-on-primary: #ffffff;
  --m3-primary-container: #eaddff;
  --m3-on-primary-container: #21005d;
  --m3-secondary-container: #e8def8;
  --m3-on-surface: #1d1b20;
  --m3-on-surface-variant: #49454f;
  --m3-outline: #79747e;
  --m3-error: #b3261e;
  --m3-radius-card: 24px;
  --m3-radius-fab: 16px;
  --m3-radius-pill: 999px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Hover ve active durumlarında M3 state-layer (yüzey üstüne %8-%12 primary opaklık katmanı) kullan.
- Active/basılı durumda şekil morfu (ör. pill -> hafif squircle) ile dokunsal geri bildirim ver.
- Navigation rail öğesinde aktif seçim yatay pill kapsülüyle belirginleştirilmeli.
- Switch açıldığında thumb büyüyüp içinde onay ikonu göstermeli.
- Odak halkası yüksek kontrastlı 2px outline + 2px offset ile görünür olmalı.

## Yap
- Katman ayrımını ağır gölgeler yerine tonal surface renk basamaklarıyla yap.
- Primary, Primary-Container ve Secondary-Container rollerini karıştırmadan kullan.
- Buton hiyerarşisini (Filled > Tonal > Outlined > Text) tek ekranda disiplinli kur.
- Navigation rail ile masaüstü genişliğinden verimli yararlan.
- Yüksek kontrast ve erişilebilir dokunma/tıklama alanları (min 36-40px) koru.

## Yapma
- Eski Material 2 tarzı ağır siyah gölgeler ve keskin 4px kartlar kullanma.
- Tek ekranda birden fazla FAB koyma.
- Tonal renkleri birbirine çok yakın tutup kart sınırlarını kaybetme.
- Rastgele uyumsuz accent renkler karıştırma.
- State-layer ve focus durumlarını atlama.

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
Material 3 Expressive UI stilinde bir masaüstü görev/üretkenlik uygulaması tasarla. Sol Navigation Rail (üstte squircle FAB, aktif pill göstergeli öğeler), tonal surface-container kartları, pill arama çubuğu, filled/tonal/outlined buton varyantları, ikonlu M3 switch, filter chip grubu ve snackbar olsun. Tüm renkler M3 tonal tokenlarıyla, durumlar state-layer mantığıyla tanımlansın.
```

## Kabul kriterleri
- Tonal yüzey hiyerarşisi (surface -> container -> high) net seçiliyor.
- Navigation rail, aktif pill ve squircle FAB tasarım diline uygun.
- Buton hiyerarşisi (filled, tonal, outlined) tutarlı uygulanmış.
- Hover/active state-layer ve focus-visible durumları çalışıyor.
- Kontrast tüm tonal kombinasyonlarda WCAG AA üzerinde.
