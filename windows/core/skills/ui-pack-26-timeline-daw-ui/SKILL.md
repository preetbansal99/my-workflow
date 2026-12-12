---
name: timeline-daw-ui
description: Creates horizontal multi-track Timeline and DAW desktop interfaces with transport bar, track headers (mute/solo/arm), scrubbable playhead, clips, keyframe lanes, and timecode readout. Use for video editors, audio DAWs, animation tools, and trace profilers. / Çok kanallı zaman çizelgesi, transport çubuğu, mute/solo track başlıkları ve playhead ile video/ses/animasyon editörü arayüzleri üretir.
---

# Skill 26 - Timeline & DAW Editor

## Amaç
Bu skill, **Timeline & DAW Editor** stilinde zamana dayalı çok kanallı düzenleme (video, ses, animasyon, performans izi) yapılan profesyonel masaüstü editörleri için hassas, düşük yorgunluklu bir arayüz sistemi üretmek için kullanılır.

Bu stil HTML oyun alanındaki `Timeline & DAW Editor` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Video kurgu (Premiere, DaVinci Resolve), ses miksaj/DAW (Ableton, Logic) veya animasyon araçları.
- Zaman eksenli log, telemetri, performans profili (trace/flame timeline) inceleme yazılımları.
- Playhead sürükleme, klip kesme/hizalama ve kanal bazlı aç/kapa (Mute/Solo) gereken senaryolar.
- Hassas zaman kodu (`00:01:24:12`) ve çoklu katman senkronizasyonu gereken masaüstü uygulamaları.

## Görsel kimlik
- **Atmosfer:** Stüdyo odaklı, hassas, karanlık-nötr, ritmik ve profesyonel.
- **Kompozisyon:** Üstte transport + zaman kodu çubuğu, ortada önizleme/monitör + inspector, altta sol track başlıkları ve sağ zaman çizelgesi.
- **Renk:** Renk sapmasını önleyen nötr koyu gri zemin (`#121316`, `#1A1C21`), kanal türüne göre ayrışan klip renkleri (Video mavi, Ses yeşil, Efekt mor, Playhead turuncu/kırmızı).
- **Köşe:** Kliplerde 4-6px, panellerde 6-8px keskin-teknik köşeler.
- **Gölge:** Minimal; katman ayrımı keskin 1px panel ayırıcılarla sağlanır.
- **Tipografi:** Inter (etiket) + mutlaka monospace `tabular-nums` (zaman kodu, BPM, dB, FPS).

## Renk paleti
- `#121316` - studio dark shell
- `#1A1C21` - panel & track header surface
- `#23262E` - timeline lane & elevated control
- `#2E323D` - crisp panel divider
- `#F59E0B` - playhead & active marker amber
- `#3B82F6` - video clip blue
- `#10B981` - audio waveform green
- `#A855F7` - FX / keyframe lane purple
- `#EF4444` - record arm / mute red
- `#E5E7EB` - primary text

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Inter, system-ui
- **Timecode / Ruler / dB:** JetBrains Mono, Fira Code, monospace (`tabular-nums`)
- **Timecode ekranı:** 18-22px, 700
- **Track başlığı:** 12px, 600
- **Zaman cetveli (ruler):** 10px, 500

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Üst Transport Bar (48px): Play/Pause/Stop/Record/Loop butonları, büyük monospace Timecode ekranı, Snap-to-Grid ve Zoom sürgüsü.
2. Üst çalışma bölgesi (esnek yükseklik): solda medya havuzu, ortada önizleme monitörü/dalga ekranı, sağda seçili klip Inspector'ı.
3. Alt Timeline bölgesi (%45-55 yükseklik): solda sabit track başlıkları (isim, M/S/Lock butonları, ses seviyesi barı), sağda yatay kaydırılabilir zaman cetveli ve çoklu kanallar.
4. Dikey Playhead çizgisi: tüm kanalları kesen net turuncu/kırmızı kılavuz çizgisi.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Transport control cluster (Play, Pause, Stop, Rec, Loop)
- Monospace Timecode & BPM/FPS LED readout
- Track header (Mute `M`, Solo `S`, Lock, Arm `R`, mini fader)
- Time ruler with tick marks and draggable playhead
- Resizable media clip block (waveform / thumbnail preview)
- Keyframe diamond marker lane
- Snap-to-grid & Razor/Select tool toggle
- Horizontal timeline zoom slider
- VU / Peak level meter bar
- Clip Inspector (Start, Duration, Gain/Opacity)

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --daw-bg: #121316;
  --daw-panel: #1a1c21;
  --daw-lane: #16181d;
  --daw-border: #2e323d;
  --daw-playhead: #f59e0b;
  --daw-clip-video: #2563eb;
  --daw-clip-audio: #059669;
  --daw-clip-fx: #7c3aed;
  --daw-mute: #ef4444;
  --daw-solo: #eab308;
  --daw-text: #e5e7eb;
  --daw-muted: #9ca3af;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- `Space` tuşu Play/Pause, `J/K/L` ileri-geri sarma, `S` klip bölme gibi endüstri standardı kısayollar desteklenmeli.
- Mute (`M`) aktif olduğunda ilgili kanaldaki klipler soluklaşmalı; Solo (`S`) aktifken diğer kanallar pasif görünmeli.
- Playhead sürüklenirken Timecode ekranı titremeden (`tabular-nums`) canlı güncellenmeli.
- Seçili klip belirgin parlak çerçeve (2px beyaz/amber) almalı ve Inspector'da özellikleri açılmalı.
- Timeline yatay kaydırılırken sol track başlıkları sabit (sticky) kalmalı.

## Yap
- Zaman kodu ve ölçümlerde daima `tabular-nums` monospace kullan; rakamlar oynarken metin kaymasın.
- Arka planı nötr koyu tut ki renkli klipler ve video önizlemesi doğru algılansın.
- Playhead çizgisini tüm kanalların üzerinde yüksek kontrastla göster.
- Track başlıklarındaki M/S/R butonlarını net renk + harf ile kodla.
- Snap-to-Grid ve Zoom kontrollerini timeline'ın hemen üstünde tut.

## Yapma
- Kliplerde aşırı yuvarlatılmış balon köşeler kullanma (kesim noktası belirsizleşir).
- Arka planda dikkat dağıtan parlak gradient veya cam efekti kullanma.
- Track başlıklarıyla zaman kanallarının dikey hizasını kaybetme.
- Küçük butonları tıklanamaz 14px boyutlara sıkıştırma.
- Sadece renkle Mute/Solo ayrımı yapma; harf etiketi (M/S) mutlaka olsun.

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
Timeline & DAW Editor stilinde çok kanallı bir medya/ses zaman çizelgesi masaüstü arayüzü tasarla. Üstte Play/Pause/Rec/Loop transport çubuğu ve monospace Timecode ekranı, ortada önizleme + seçili klip Inspector'ı, altta sabit sol track başlıkları (M/S/Lock + seviye sürgüsü) ve sağda zaman cetveli, dikey playhead ve renk kodlu video/ses/FX klipleri olsun. Tüm durumlar (active, muted, solo, selected, disabled) eksiksiz tanımlansın.
```

## Kabul kriterleri
- Transport bar, monospace Timecode ve Playhead net ve hizalı.
- Track başlıkları ile zaman kanalları birebir satır hizasında.
- Mute/Solo ve klip seçimi görsel olarak anında anlaşılıyor.
- Klip türleri tutarlı renk + etiketle ayrışıyor.
- Nötr koyu stüdyo paleti uzun çalışmada göz yormuyor.
