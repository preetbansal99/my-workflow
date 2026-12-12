---
name: dense-telemetry-terminal-ui
description: Creates Bloomberg and Grafana-inspired high-density data terminals with monospaced tabular numbers, live tick color coding, compact sparklines, alert feeds, and zero-frills dark efficiency. Use for trading desks, NOC monitoring, server telemetry, and quantitative tools. / Monospace hizalı veriler, canlı değişim renkleri ve yüksek bilgi yoğunluğuyla finans/telemetri terminali arayüzleri üretir.
---

# Skill 29 - Dense Telemetry Terminal

## Amaç
Bu skill, **Dense Telemetry Terminal** stilinde saniyeler içinde onlarca canlı metriği, fiyat/performans akışını, anomali uyarılarını ve yoğun sayısal tabloları sıfır süsleme ile okutan yüksek yoğunluklu masaüstü izleme terminalleri üretmek için kullanılır.

Bu stil HTML oyun alanındaki `Dense Telemetry Terminal` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Finans/borsa terminalleri, algoritmik işlem panelleri, kripto/piyasa izleme araçları.
- Sunucu, GPU kümesi, ağ (NOC), IoT sensör ve gerçek zamanlı telemetri kontrol merkezleri.
- Veri yoğunluğunun boşluktan daha önemli olduğu uzman (power-user) ekranlarında.
- Anlık artı/eksi değişimlerin, gecikme (latency) ve eşik ihlallerinin sürekli izlendiği panellerde.

## Görsel kimlik
- **Atmosfer:** Kritik, yüksek yoğunluklu, keskin, anlık ve sıfır-gürültülü.
- **Kompozisyon:** Üstte canlı ticker/durum şeridi, gövdede 1px çizgilerle bölünmüş çoklu sıkı paneller (tablo + canlı grafik + log/alarm akışı).
- **Renk:** Derin siyah-lacivert zemin (`#05070B`), parlak amber başlık/etiket (`#F59E0B`), yeşil artış (`#10B981`), kırmızı düşüş/alarm (`#EF4444`), buz beyazı veri.
- **Köşe:** Keskin `0px-2px` köşeler (piksel israfı yok).
- **Gölge:** Sıfır gölge; yalnızca 1px keskin panel çerçeveleri.
- **Tipografi:** Tamamına yakınında monospace (`JetBrains Mono`, `IBM Plex Mono`, `tabular-nums`), kompakt 11-13px ölçek.

## Renk paleti
- `#05070B` - terminal black canvas
- `#0B1018` - panel surface
- `#121A26` - header / active row fill
- `#1E293B` - 1px crisp grid divider
- `#E2E8F0` - primary data text
- `#64748B` - column header / muted
- `#F59E0B` - terminal amber highlight
- `#10B981` - positive tick / healthy green
- `#EF4444` - negative tick / critical alert red
- `#38BDF8` - info / live stream cyan

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana veri fontu:** JetBrains Mono, IBM Plex Mono, Consolas, monospace
- **UI etiket fontu:** Inter, monospace
- **Panel başlığı:** 11px, 700, uppercase, `0.06em` tracking
- **Tablo hücresi / metrik:** 12px, 500, `tabular-nums`
- **Büyük KPI / Fiyat:** 20-24px, 700, `tabular-nums`

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Üst Ticker / Bağlantı Şeridi (32px): canlı akış durumu (`LIVE 12ms`), global saat (UTC), hızlı sembol/node arama ve alarm sayacı.
2. Çoklu panel matrisi (4px veya 1px gap): üstte 4-6 kompakt metrik bandı + sparkline.
3. Orta sol (%65): yüksek yoğunluklu sıralanabilir canlı veri tablosu (sabit başlık, sağa hizalı sayılar, satır içi mini bar/sparkline).
4. Orta sağ (%35): derinlik/dağılım grafiği + seçili öğenin detay dökümü.
5. Alt şerit: gerçek zamanlı olay/alarm akışı (severity filtresi + pause stream butonu).

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Live status ticker bar (`LIVE` dot + latency ms)
- Ultra-compact sortable telemetry table (28-32px row height)
- Inline sparkline & delta cell (`+2.41%` / `-0.84%`)
- Threshold alert feed row (INFO / WARN / CRIT)
- Command/Symbol quick jump input (`/`) 
- Stream Pause / Resume & Refresh Rate selector (1s/5s/Live)
- Segmented timeframe switcher (`1M`, `5M`, `1H`, `1D`)
- Compact key-value diagnostics block
- Horizontal utilization bar (CPU/MEM/GPU)
- Disconnected / Stale-data warning banner

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --tt-bg: #05070b;
  --tt-panel: #0b1018;
  --tt-header: #121a26;
  --tt-border: #1e293b;
  --tt-text: #e2e8f0;
  --tt-muted: #64748b;
  --tt-amber: #f59e0b;
  --tt-up: #10b981;
  --tt-down: #ef4444;
  --tt-cyan: #38bdf8;
  --tt-radius: 2px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Canlı veri güncellenirken satırda kısa süreli (300ms) hafif yeşil/kırmızı flash ile değişim yönü belirtilmeli.
- Kullanıcı satır okurken kaymayı önlemek için tek tıkla 'Pause Stream' özelliği olmalı.
- Sayısal tüm sütunlar sağa hizalı, metin sütunları sola hizalı olmalı.
- Veri akışı kesilirse üst şeritte anında 'STALE / RECONNECTING' uyarısı görünmeli; eski veri sessizce canlı gibi durmamalı.
- Klavye ile `/` basıldığında sembol/sunucu arama kutusuna odaklanmalı.

## Yap
- Tüm sayılarda `font-variant-numeric: tabular-nums` ve sağa hizalama kullan.
- Artış/düşüş ve uyarı renklerini mutlaka `+`/`-` işareti veya `CRIT`/`WARN` metniyle destekle.
- Panel başlıklarını tek satırda (28-32px) tutup veriye maksimum alan aç.
- Canlı bağlantı durumunu ve son güncelleme zamanını sürekli görünür tut.
- Yüksek kontrastı koru; koyu zeminde silik gri sayılar kullanma.

## Yapma
- Büyük 24px padding'li dekoratif kartlarla ekranın yarısını boş bırakma.
- Yavaş animasyonlu grafik geçişleriyle gerçek zamanlı veriyi geciktirme.
- Veri akışı koptuğunda sessizce eski rakamları göstermeye devam etme.
- Sadece yeşil/kırmızı renkle yön belirtme (renk körlüğü için işaret/ikon ekle).
- Neon cyberpunk süslemelerle okunabilirliği bozma.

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
Dense Telemetry Terminal stilinde Bloomberg/Grafana benzeri yüksek yoğunluklu bir izleme masaüstü ekranı tasarla. Derin koyu zemin (#05070B), 1px keskin panel sınırları, üstte canlı akış ticker + Pause Stream + zaman aralığı seçici, sağa hizalı monospace tabular-nums veri tablosu, satır içi sparkline ve değişim yüzdeleri, sağda kaynak kullanım barları ve altta filtrelenebilir WARN/CRIT alarm akışı olsun.
```

## Kabul kriterleri
- Tüm sayısal veriler monospace, `tabular-nums` ve sağa hizalı.
- Yüksek bilgi yoğunluğuna rağmen 1px çerçevelerle düzen bozulmuyor.
- Artış/düşüş ve alarm seviyeleri hem renk hem işaret/metinle kodlanmış.
- Pause Stream ve Stale/Disconnected durumları düşünülmüş.
- Sıfır gereksiz süsleme; yüksek kontrastlı ve anlık taranabilir.
