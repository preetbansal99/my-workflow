---
name: retro-pixel-os-ui
description: Creates nostalgic classic Macintosh System 7 and 1-bit Pixel OS desktop interfaces with striped title bars, crisp 1px black borders, dither patterns, pixel icons, and playful retro charm. Use for indie tools, chiptune/pixel-art apps, game launchers, and nostalgic utilities. / Çizgili başlık çubukları, 1-bit dither desenler ve piksel ikonlarla klasik Macintosh / Pixel OS masaüstü arayüzleri üretir.
---

# Skill 33 - Retro Pixel OS UI

## Amaç
Bu skill, **Retro Pixel OS UI** stilinde klasik Macintosh System 7 / HyperCard ve 1-bit piksel işletim sistemi estetiğini modern erişilebilirlik ve kullanılabilirlikle birleştiren nostaljik masaüstü arayüzleri üretmek için kullanılır. Mevcut `16-classic-windows-form-ui` (Win98) stilinin Macintosh/Pixel tarafındaki tamamlayıcısıdır.

Bu stil HTML oyun alanındaki `Retro Pixel OS UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Piksel-art editörleri, chiptune/retro müzik araçları, bağımsız oyun başlatıcıları (launcher).
- Nostaljik not defteri, hesap makinesi, zamanlayıcı ve yaratıcı mini masaüstü araçları.
- Eğlenceli, samimi ve anında akılda kalan retro bilgisayar kimliği hedeflendiğinde.
- Minimal renk paletiyle çok yüksek kontrast ve keskin pikselli sadelik isteniyorsa.

## Görsel kimlik
- **Atmosfer:** Nostaljik, keskin, oyuncu, 1-bit grafiksel ve ikonografik.
- **Kompozisyon:** Üstte klasik sistem menü çubuğu, dither noktalı masaüstü zemininde çizgili başlık çubuklu pencere ve sert 2px gölge.
- **Renk:** Krem-beyaz pencere içi (`#FBFBF8`), saf siyah 2px çizgi (`#111111`), 1-bit dither gri masaüstü deseni ve tek opsiyonel retro vurgu (klasik mavi veya yeşil).
- **Köşe:** Pencere ve girdilerde `0px-2px`, klasik Mac birincil butonda çift çerçeveli 6-8px yuvarlak çerçeve.
- **Gölge:** Blur yok; keskin `3px 3px 0 #111111` piksel gölgesi.
- **Tipografi:** Piksel/retro monospace (Silkscreen / VT323 / Press Start 2P yalnızca başlıkta) + yüksek okunaklı temiz mono/sans gövde.

## Renk paleti
- `#D4D4CE` - dithered desktop backdrop
- `#FBFBF8` - crisp paper window surface
- `#111111` - 1-bit pure ink border & text
- `#FFFFFF` - highlight fill
- `#525252` - muted retro gray
- `#2563EB` - classic Mac highlight blue (opsiyonel)
- `#16A34A` - pixel status green
- `#DC2626` - alert bomb red

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Başlık / Pencere fontu:** Chicago / Silkscreen / Courier Prime / monospace
- **Gövde / Form fontu:** IBM Plex Mono, Inter, system-ui (okunabilirlik için piksel fontu uzun metinde zorlama)
- **Pencere başlığı:** 13-14px, 700
- **Menü çubuğu:** 12px, 700
- **Gövde:** 13px, 500

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Üst Klasik Menü Çubuğu (28px): logo ikonu, `File`, `Edit`, `View`, `Special` menüleri ve sağda saat.
2. Dither noktalı masaüstü arka planı: ortada 2px siyah çerçeveli ve sert piksel gölgeli ana pencere.
3. Pencere Başlık Çubuğu: sol üstte kare kapatma kutusu, ortada yatay 6 çizgili klasik başlık şeridi.
4. Pencere içi: net siyah ayırıcılarla bölünmüş form/liste alanı ve sağda klasik kare kaydırma çubuğu.
5. Alt buton şeridi: çift çerçeveli (double-ring) varsayılan Enter butonu + ikincil Cancel butonu.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Classic striped window title bar + close box
- Top OS menu bar (File, Edit, View, Clock)
- Double-bordered default primary button (Mac Return ring)
- 1-bit crisp checkbox & radio button
- Dithered progress bar
- Retro text input & recessed field
- Pixel icon list / file browser row
- Classic alert dialog box (with icon)
- Square-arrow retro scrollbar
- Status strip with item count & memory readout

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --px-desktop: #d4d4ce;
  --px-surface: #fbfbf8;
  --px-ink: #111111;
  --px-muted: #525252;
  --px-accent: #2563eb;
  --px-border: 2px solid #111111;
  --px-shadow: 3px 3px 0 #111111;
  --px-radius: 2px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Buton tıklandığında anlık ters kontrast (siyah dolgu + beyaz metin) ile klasik Mac geri bildirimi ver.
- Menü çubuğu öğeleri tıklandığında keskin siyah çerçeveli açılır menü göstersin.
- Enter tuşu çift çerçeveli varsayılan butonu tetiklemeli, Esc iptal/kapatma yapmalı.
- Dither desen yalnızca masaüstü arka planında ve progress bar'da kullanılmalı; metin arkasını bozmamalı.
- Focus durumu net kesikli siyah çerçeve (`outline: 2px dotted #111`) ile görünmeli.

## Yap
- Klasik yatay çizgili pencere başlığını ve çift halkalı birincil butonu imza detay olarak kullan.
- Uzun gövde metinlerinde okunaklı monospace/sans kullan; süslü piksel fontu yalnızca kısa başlıklarda tut.
- Siyah-beyaz yüksek kontrastı temel al; vurgu rengini çok ölçülü ekle.
- Pencere çerçevesi ve gölge yönünü (sağ-alt `3px 3px 0`) tutarlı koru.
- Klavye erişilebilirliğini ve ekran okuyucu etiketlerini eksiksiz ver.

## Yapma
- Blur gölge, cam efekti veya modern gradient karıştırma.
- Tüm paragrafları okunması zor 8px piksel fontla yazma.
- Dither arka planı metin kutularının içine koyup okunabilirliği yok etme.
- Windows 98 3D gri bevel (`16-classic-windows-form-ui`) ile Macintosh 1-bit estetiğini birbirine karıştırma.
- Renkli neo-brutalist pastel bloklara kayma; bu stilin özü 1-bit retro OS sadeliğidir.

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
Retro Pixel OS UI (Classic Macintosh System 7 / 1-bit OS) stilinde nostaljik bir masaüstü uygulaması tasarla. Üstte File/Edit/View menü çubuğu ve saat, dither noktalı masaüstü arka planı, yatay çizgili başlık çubuğuna ve 3px sert siyah gölgeye sahip ana pencere, 1-bit checkbox/radio/input kontrolleri, dither progress bar ve çift çerçeveli klasik birincil buton olsun. Ters kontrastlı active durumu ve tam klavye erişilebilirliği sağlansın.
```

## Kabul kriterleri
- Klasik çizgili başlık çubuğu, dither masaüstü ve 2px siyah sınırlar tutarlı.
- Çift çerçeveli varsayılan buton ve ters kontrastlı tıklama geri bildirimi çalışıyor.
- Uzun metinler okunaklı, piksel estetiği başlık ve kontrollerde dengeli.
- Win98 3D bevel veya Neo-Brutalism ile karışmadan özgün 1-bit OS kimliği korunmuş.
- Kontrast WCAG AAA düzeyinde ve odak/hata durumları tam.
