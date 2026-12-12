---
name: swiss-editorial-ui
description: Creates refined Swiss International Typographic Style and modern editorial desktop interfaces with crisp 1px grid rules, serif/sans typography pairing, generous whitespace, and restrained accents. Use for writing, publishing, knowledge bases, and clean enterprise tools. / Matematiksel ızgara, serif/sans tipografi eşleşmesi ve 1px ince çizgilerle Swiss Editorial masaüstü arayüzleri üretir.
---

# Skill 22 - Swiss Editorial UI

## Amaç
Bu skill, **Swiss Editorial UI** stilinde tipografi öncelikli, yüksek okunaklılıklı, zamansız ve dergi/yayın kalitesinde masaüstü arayüzler üretmek için kullanılır. Hedef; süsleme ve efekt yerine ızgara disiplini, oran-orantı ve metin hiyerarşisiyle üst düzey netlik sağlamaktır.

Bu stil HTML oyun alanındaki `Swiss Editorial UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Yazma, yayıncılık, dokümantasyon, araştırma, hukuk/finans raporlama ve bilgi tabanı araçları.
- Kullanıcının saatlerce yorulmadan metin ve yapılandırılmış bilgi okuyacağı masaüstü uygulamaları.
- Klişe AI gradient ve parlak kart estetiğinden uzak, ciddi ve rafine bir marka kimliği istendiğinde.
- Mimari, tasarım portfolyosu, editoryal CMS ve arşiv yöneticilerinde.

## Görsel kimlik
- **Atmosfer:** Zamansız, disiplinli, sakin, entelektüel ve yüksek kontrastlı.
- **Kompozisyon:** Açıkça görünen 1px yatay/dikey kılavuz çizgileri, asimetrik tipografik başlıklar, cömert boşluk.
- **Renk:** Sıcak kağıt/taş beyazı zemin, derin mürekkep siyahı metin, tek bir kararlı İsviçre kırmızısı veya zeytin vurgusu.
- **Köşe:** Keskin `0px` veya ultra-minimal `2px-4px` köşeler.
- **Gölge:** Gölge neredeyse hiç kullanılmaz; ayrım yalnızca 1px çizgi ve boşlukla yapılır.
- **Tipografi:** Editorial serif başlık (Newsreader / Playfair Display / Georgia) + keskin neo-grotesk gövde (Inter / Helvetica Neue).

## Renk paleti
- `#FAF9F6` - warm alabaster canvas
- `#FFFFFF` - pure paper surface
- `#F2F0EB` - subtle stone secondary surface
- `#141413` - ink black primary text
- `#57534E` - stone muted text
- `#D6D3CD` - crisp 1px hairline border
- `#DC2626` - Swiss vermilion accent
- `#15803D` - editorial green status

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Başlık fontu:** Newsreader, Playfair Display, Georgia, serif
- **Gövde / UI fontu:** Inter, Helvetica Neue, system-ui, sans-serif
- **Sayfa başlığı:** 28-36px, 600-700, sıkı satır aralığı (`1.12`)
- **Bölüm başlığı:** 16-20px, 600
- **Gövde:** 14-15px, 400, satır aralığı `1.6`
- **Üst etiket (kicker):** 10-11px, 700, uppercase, `0.08em` tracking

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. İnce 1px alt çizgili masthead: yayın/uygulama adı, bölüm sekmeleri ve indeks numarası.
2. Sol dizin sütunu (220px): dikey 1px ayırıcı ile ayrılmış minimalist navigasyon.
3. Ana editoryal alan: üstte büyük serif başlık + üst kicker etiketi + metadata şeridi.
4. İçerik ızgarası: 2 veya 3 sütunlu okuma/düzenleme blokları; her blok 1px ince çizgilerle ayrılır.
5. Sağ marj notları / aksiyon şeridi: dipnot, yayın durumu ve tek vurgu CTA.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Hairline-bordered section block
- Editorial serif page header + kicker
- Underline-only minimalist input
- Sharp rectangular primary/ghost button
- Index-numbered list row (01, 02, 03)
- Metadata key-value strip
- Callout rule box (sol 3px vurgu çizgili)
- Clean tabular data grid
- Inline status tag (dot + uppercase label)
- Minimalist modal sheet

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --sw-bg: #faf9f6;
  --sw-surface: #ffffff;
  --sw-subtle: #f2f0eb;
  --sw-ink: #141413;
  --sw-muted: #57534e;
  --sw-rule: #d6d3cd;
  --sw-accent: #dc2626;
  --sw-radius: 2px;
  --sw-font-serif: "Newsreader", Georgia, serif;
  --sw-font-sans: "Inter", -apple-system, sans-serif;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Hover durumlarında yumuşak zemin değişimi (`#F2F0EB`) veya alt çizgi belirginleşmesi kullan; abartılı büyüme/zıplama yapma.
- Focus durumu net 2px mürekkep siyahı veya vurgu rengi outline ile belli olmalı.
- Uzun okuma satırları 65-75 karakter genişliğini aşmamalı.
- Form doğrulama hataları ince kırmızı çizgi + net açıklayıcı alt metinle verilmeli.
- Geçişler kısa ve temiz olmalı (`120-160ms ease`).

## Yap
- Hiyerarşiyi gölge ve renk cümbüşü yerine tipografi ölçeği ve boşlukla kur.
- Sütun ve satır çizgilerini hizalı 1px grid kurallarıyla tutarlı çek.
- Vurgu rengini (kırmızı/zeytin) yalnızca kritik CTA ve aktif işaretçiye sakla.
- Sayısal indeksler ve tarihler için `tabular-nums` kullan.
- Metin okunaklılığını (satır uzunluğu ve kontrast) her şeyin üstünde tut.

## Yapma
- Blur gölge, cam efekti veya yumuşak pastel balon kartlar karıştırma.
- 20px+ yuvarlatılmış köşelerle İsviçre ızgara sertliğini bozma.
- Üçten fazla farklı font ailesi kullanma.
- Boşlukları doldurmak için gereksiz dekoratif ikonlar ekleme.
- Düşük kontrastlı açık gri metinlerle okunabilirliği düşürme.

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
Swiss Editorial UI stilinde bir doküman ve yayın yönetim masaüstü ekranı tasarla. Sıcak kağıt zemin (#FAF9F6), 1px ince ayırıcı çizgiler, Newsreader/Georgia serif başlıklar, Inter sans gövde, tek İsviçre kırmızısı (#DC2626) vurgu rengi, keskin köşeler (0-2px), indeks numaralı liste, alt çizgili form alanları ve erişilebilir tüm etkileşim durumları olsun.
```

## Kabul kriterleri
- Ayrım gölge yerine 1px kılavuz çizgileri ve boşlukla sağlanıyor.
- Serif başlık + sans-serif gövde hiyerarşisi dengeli ve okunaklı.
- Vurgu rengi kontrollü ve seyrek kullanılmış.
- Form kontrolleri ve butonlar keskin, temiz ve tutarlı.
- WCAG AA kontrast ve klavye odak kuralları eksiksiz.
