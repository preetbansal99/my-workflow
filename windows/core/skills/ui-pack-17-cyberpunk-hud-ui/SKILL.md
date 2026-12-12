---
name: cyberpunk-hud-ui
description: Creates high-energy neon cyberpunk HUD desktop interfaces with dark carbon surfaces, glowing accents, telemetry readouts, and angled frames. Use for gaming, hardware monitors, or themed dashboards. / Koyu yüzeyler, neon vurgular ve telemetri göstergeleriyle yüksek enerjili cyberpunk HUD masaüstü arayüzleri üretir.
---

# Skill 17 - Cyberpunk HUD UI

## Amaç
Bu skill, **Cyberpunk HUD UI** stilinde futuristik, neon vurgulu, keskin ve veri yogun arayuzler uretmek icin kullanilir. Hedef; oyun/sci-fi kontrol odasi hissi verirken okunabilirligi ve islevselligi kaybetmeyen bir panel sistemi kurmaktir.

Bu stil HTML oyun alanindaki `Cyberpunk HUD UI` tasarimina karsilik gelir.

## Ne zaman kullanılmalı?
- Sci-fi oyun yonetim paneli, ajan kontrol odasi, siber guvenlik tarayicisi, telemetry dashboard.
- Veri yogun HUD, alarm paneli, network map veya otonom agent kontrol ekrani.
- Markali/tematik bir arayuzde dramatik neon atmosfer isteniyorsa.
- Utility veya kurumsal uygulamada sadece demo/tematik mod olarak kullanilmali.

## Görsel kimlik
- **Atmosfer:** Futuristik, gergin, neon, keskin, teknik.
- **Kompozisyon:** HUD frame, telemetry grid, status strips, alarm panels, command controls.
- **Renk:** Siyah zemin, cyan/teal neon, magenta/kirmizi alarm, sari warning.
- **Kose:** Keskin; gerekirse clip-path ile kirpilmis kose.
- **Golge:** Glow kontrollu olmali; metin okunabilirligini bozmamali.
- **Tipografi:** Monospace veya condensed tech font.

## Renk paleti
- `#000000` - ana zemin
- `#020617` - panel zemin
- `#0E7490` - derin cyan
- `#22D3EE` - neon cyan
- `#A855F7` - neon mor
- `#F43F5E` - alarm
- `#FACC15` - warning
- `#D1FAE5` - okunabilir acik metin


### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** JetBrains Mono, Fira Code, Rajdhani, Orbitron fallback
- **HUD label:** 9-11px, uppercase, letter spacing pozitif
- **Panel basligi:** 14-18px, 800
- **Data text:** 11-13px monospace
- **Alarm:** 10-12px, 800


### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. HUD header: sistem adi, threat/alarm status, timestamp.
2. Telemetry grid: sensor, node, load, heat, signal kartlari.
3. Command form: target, mode, shield, intensity, command textarea.
4. Log/terminal strip: anlik olaylar.
5. Alarm footer: abort, confirm, execute.
6. Decorative scan lines sadece dusuk opaklikta.


### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- HUD frame
- Neon border panel
- Clipped corner card
- Threat badge
- Telemetry metric
- Signal/progress bar
- Target input
- Mode selector
- Command textarea
- Alarm button
- Abort button
- Scanline overlay
- Event log


### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --cy-bg: #000000;
  --cy-panel: #020617;
  --cy-border: #0e7490;
  --cy-neon: #22d3ee;
  --cy-purple: #a855f7;
  --cy-danger: #f43f5e;
  --cy-warning: #facc15;
  --cy-text: #d1fae5;
  --cy-muted: #0891b2;
  --cy-glow: 0 0 18px rgba(34,211,238,.35);
  --cy-radius: 0px;
  --cy-space: 12px;
}

.cy-panel {
  background: var(--cy-panel);
  color: var(--cy-neon);
  border: 1px solid var(--cy-border);
  box-shadow: var(--cy-glow);
}
```


### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Hover glow artabilir ama metin blur olmamali.
- Alarm/critical action iki asamali onay istemeli.
- Running state scan/progress ile gosterilebilir.
- Kirmizi yalnizca alarm ve destructive islerde kullanilmali.
- Klavye focus neon outline ile belirgin olmali.
- Animasyonlar 150-300ms ve dusuk opaklikta kalmali; motion azaltma destegi dusunulmeli.
- Veri yogunlugunda grup basliklari ve divider kullan.

## Yap
- Neon efektleri tokenlastir.
- Keskin border ve clipped-corner dilini tutarli kullan.
- Veri yogunlugu ile aksiyon alanlarini ayir.
- Error/warning/success durumlarini metin ve ikonla destekle.
- Terminal/log alanini monospace tut.

## Yapma
- Her seyi glow ile okunmaz hale getirmek.
- Mor/cyan/kirmizi renkleri rastgele dekor olarak dagitmak.
- Sade is uygulamasini gereksiz cyberpunk yapmak.
- Uzun paragraflari all-caps yazmak.
- Kritik komutlari tek tikla calistirmak.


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
Cyberpunk HUD UI stilinde siyah zeminli, cyan neon border'li, keskin koseli bir kontrol paneli tasarla. Header'da sistem durumu, ortada telemetry grid, target input, mode selector, intensity slider, command textarea, signal/progress bar, event log ve abort/execute aksiyonlari olsun. Glow efektleri kontrollu, focus state belirgin, alarm ve destructive aksiyonlar onayli olsun.
```

## Kabul kriterleri
- Cyberpunk/HUD atmosferi net ama okunabilir.
- Neon border, telemetry, command form ve event log var.
- Alarm/warning/normal durumlari ayriliyor.
- Animasyon ve glow metin okunabilirligini bozmuyor.
- Kritik aksiyonlar onayli.

