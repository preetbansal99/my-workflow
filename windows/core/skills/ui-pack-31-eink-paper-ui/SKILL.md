---
name: eink-paper-ui
description: Creates distraction-free E-Ink and warm paper desktop interfaces with paper-white backgrounds, crisp ink typography, zero gradients, instant transitions, and ultra-high contrast. Use for writers, PDF/book readers, journaling, and deep-focus study tools. / Kağıt beyazı zemin, mürekkep siyahı yüksek kontrast ve sıfır dikkat dağıtan animasyonla E-Ink odak arayüzleri üretir.
---

# Skill 31 - E-Ink Paper Focus UI

## Amaç
Bu skill, **E-Ink Paper Focus UI** stilinde göz yorgunluğunu en aza indiren, sıfır gradient ve sıfır dikkat dağıtan hareket içeren, kağıt-mürekkep netliğinde okuma, yazma ve derin çalışma masaüstü uygulamaları üretmek için kullanılır.

Bu stil HTML oyun alanındaki `E-Ink Paper Focus UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Uzun süreli yazarlık (kitap, makale, senaryo), günlük ve markdown odak editörleri.
- PDF/e-kitap okuyucular, akademik makale inceleme ve not alma araçları.
- Derin çalışma (deep work) zamanlayıcıları, sade görev listeleri ve dijital detoks araçları.
- Kullanıcının renkli bildirimler ve animasyonlar olmadan yalnızca içeriğe odaklanması istendiğinde.

## Görsel kimlik
- **Atmosfer:** Sakin, monokrom, analog kağıt hissi, yavaş-teknoloji ve sıfır gürültü.
- **Kompozisyon:** Merkezde ideal okuma genişliğinde (640-740px) tek sütun sayfa, kenarlarda gizlenebilir ince mürekkep çizgili araçlar.
- **Renk:** Yalnızca sıcak kağıt beyazı (`#FDFBF7`), mürekkep siyahı (`#1A1A1A`) ve iki gri tonu; renkli vurgu yok (gerekirse yalnızca tek soluk kurşun/sepya alt çizgi).
- **Köşe:** Keskin `0px-4px` köşeler.
- **Gölge:** Sıfır gölge; her sınır 1px veya 1.5px mürekkep çizgisiyle tanımlanır.
- **Tipografi:** Okuma için yüksek kaliteli serif (Newsreader, Literata, Charter, Georgia), UI kontrolleri için temiz mono veya sans.

## Renk paleti
- `#FDFBF7` - warm e-ink paper background
- `#F5F1E8` - subtle pressed / secondary paper
- `#1A1A1A` - deep carbon ink
- `#4A4A46` - secondary graphite ink
- `#8A877F` - muted pencil metadata
- `#1A1A1A` - 1.5px active border
- `#D8D3C8` - hairline divider

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Okuma / İçerik fontu:** Literata, Newsreader, Georgia, serif
- **Kontrol / İstatistik fontu:** IBM Plex Mono, Inter, sans-serif
- **Belge başlığı:** 28-34px, 700, satır aralığı `1.2`
- **Gövde metni:** 16-18px, 400, satır aralığı `1.75`
- **Alt bilgi / Sayfa numarası:** 11-12px, 500, `tabular-nums`

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Minimal üst şerit: belge adı, bölüm seçici ve tek tıkla 'Focus Mode' (üst şeridi gizle).
2. Merkez kağıt sütunu (`max-width: 720px`): geniş yan boşluklar, rahat okuma ölçüsü.
3. İsteğe bağlı katlanabilir kenar notu (margin note) veya içindekiler (TOC) paneli.
4. Alt ince durum çizgisi: kelime sayısı, okuma süresi, sayfa ilerlemesi (`Page 14 / 42`).

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Distraction-free centered paper editor
- Ink-bordered sharp button (inverted black/white on active)
- Minimalist TOC / chapter index list
- Typography comfort bar (font size, line height, margin)
- Underline-only text input
- Crisp monochrome checkbox & radio
- Page / reading progress hairline bar
- Highlight / margin annotation block (sol dikey çizgi)
- Instant monochrome modal dialog
- Focus-mode toggle pill

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --eink-paper: #fdfbf7;
  --eink-paper-alt: #f4f0e6;
  --eink-ink: #1a1a1a;
  --eink-graphite: #4a4a46;
  --eink-muted: #78756d;
  --eink-rule: #d8d3c8;
  --eink-radius: 2px;
  --eink-measure: 70ch;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Geçişler E-Ink doğasına uygun olarak anlık (0ms veya 60ms) olmalı; blur, bounce, parallax kesinlikle kullanma.
- Seçili veya aktif kontrol ters kontrastla (mürekkep siyahı zemin + kağıt beyazı metin) anında belli olmalı.
- Hata veya uyarılar parlak kırmızı yerine kalın siyah çerçeve + ikon + net metinle (veya tek koyu bordo tonla) verilmeli.
- Yazı boyutu ve satır aralığı kullanıcının rahatlığı için tek tıkla ayarlanabilmeli.
- Klavye odak halkası keskin 2px siyah kesikli/düz çizgiyle görünür olmalı.

## Yap
- Metin kontrastını WCAG AAA (7:1+) seviyesinde tut.
- Satır genişliğini 60-75 karakter ile sınırla ve cömert satır aralığı (`1.65-1.8`) ver.
- Ters kontrast (siyah zemin / beyaz yazı) ile aktif sekme ve birincil butonu vurgula.
- Tüm animasyonları ve görsel gürültüyü sıfıra indir.
- Kelime sayacı ve ilerleme bilgisini sakin bir alt şeritte tut.

## Yapma
- Renkli gradient, blur gölge, cam efekti veya titreşen bildirim rozeti ekleme.
- Düşük kontrastlı açık gri gövde metni kullanma.
- Ekranı 4-5 farklı widget paneliyle bölüp odak akışını kırma.
- Yavaş fade-in / slide animasyonları ekleme.
- Saf `#FFFFFF` + `#000000` yerine sıcak kağıt tonunu (`#FDFBF7`) unutma.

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
E-Ink Paper Focus UI stilinde dikkat dağıtmayan bir okuma ve yazma masaüstü uygulaması tasarla. Sıcak kağıt zemini (#FDFBF7), mürekkep siyahı (#1A1A1A) yüksek kontrast, sıfır gölge ve sıfır gradient, merkezde 70ch okuma/yazma alanı, katlanabilir içindekiler listesi, ters kontrastlı (siyah/beyaz) keskin butonlar, yazı boyutu/satır aralığı kontrolleri ve alt kelime/sayfa ilerleme çubuğu olsun.
```

## Kabul kriterleri
- Sıfır gradient, sıfır blur gölge ve anlık (efektsiz) geçişler korunmuş.
- Okuma genişliği, satır aralığı ve WCAG AAA seviyesinde kontrast mükemmel.
- Aktif/seçili durumlar ters mürekkep kontrastıyla net anlaşılıyor.
- Arayüz uzun okuma ve yazmada göz yormuyor.
- Klavye odağı ve boş/hata durumları aynı monokrom dille çözülmüş.
