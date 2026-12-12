---
name: node-editor-ui
description: Creates visual node-based graph and workflow editor desktop UIs with draggable nodes, typed input/output ports, bezier wire connections, minimap, and property inspector. Use for AI agent pipelines, automation tools, shader graphs, and ETL builders. / Sürüklenebilir düğümler, tipli giriş/çıkış portları, bezier kablolar ve minimap ile görsel node tabanlı akış editörü arayüzleri üretir.
---

# Skill 25 - Node-Based Graph Editor

## Amaç
Bu skill, **Node-Based Graph Editor** stilinde veri akışı, AI ajan zinciri, shader grafiği veya görsel otomasyon akışları tasarlanan masaüstü uygulamalar için düğüm-kablonet çalışma alanı üretmek için kullanılır.

Bu stil HTML oyun alanındaki `Node-Based Graph Editor` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- AI ajan workflow editörleri, LLM zincir oluşturucular (ComfyUI, LangFlow, n8n benzeri).
- Oyun motoru shader/blueprint editörleri, video kompozisyon (Nuke/Blender) veya ETL veri hattı araçları.
- Kullanıcının adımları görsel olarak bağlayıp her düğümün parametrelerini anlık düzenleyeceği durumlarda.
- Dallanma, paralel akış ve veri tipi eşleştirmenin görsel olarak anlaşılması gereken araçlarda.

## Görsel kimlik
- **Atmosfer:** Teknik, mekansal, hassas, mühendislik odaklı ve etkileşimli.
- **Kompozisyon:** Noktalı/ızgaralı sonsuz koyu tuval + üst yüzen yürütme çubuğu + sol düğüm kütüphanesi + sağ seçili düğüm Inspector'ı + sağ altta minimap.
- **Renk:** Koyu nötr tuval (`#0E1117`), düğüm başlıklarında kategori rengi (Trigger, AI Model, Transform, Output), portlarda veri tipi rengi.
- **Köşe:** Düğüm kartlarında 10-12px, port soketlerinde tam daire (`50%`).
- **Gölge:** Seçili düğümde belirgin 2px vurgu halkası + derinlik gölgesi; pasif düğümlerde ince sınır.
- **Tipografi:** Inter (etiketler) + monospace (port tipi, JSON değer, yürütme süresi `142ms`).

## Renk paleti
- `#0D1017` - dot-grid graph canvas
- `#161B26` - node body surface
- `#1F2636` - node header / inspector panel
- `#2E374D` - default border
- `#8B5CF6` - AI / LLM node category
- `#10B981` - trigger / data output port
- `#38BDF8` - string / JSON port
- `#F59E0B` - condition / warning node
- `#EF4444` - error state / broken wire
- `#F1F5F9` - primary text

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Inter, system-ui
- **Teknik / Port / Süre:** JetBrains Mono, Fira Code, monospace
- **Düğüm başlığı:** 12-13px, 700
- **Port etiketi:** 11px, 500
- **Inspector alan başlığı:** 11px, 600, uppercase

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Üst yüzen araç çubuğu: Akış adı, Run / Step / Stop kontrolleri, Zoom (%100), Fit-to-View ve Auto-Layout.
2. Sol düğüm paleti (220px, katlanabilir): aranabilir düğüm kategorileri (Triggers, Models, Logic, Tools).
3. Merkez sonsuz noktalı tuval: düğümler, renkli giriş/çıkış portları ve yumuşak cubic-bezier bağlantılar.
4. Sağ Inspector paneli (280px): seçili düğümün parametre formu, son çıktı önizlemesi ve çalışma süresi.
5. Sağ alt Minimap + yürütme log çekmecesi (alt kenarda açılır).

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Draggable typed Node Card (header + status LED + body)
- Typed Input/Output Port socket (renk kodlu)
- Cubic-bezier SVG wire connection (active/animated flow)
- Floating Run/Zoom/Auto-Layout toolbar
- Searchable Node Palette drawer
- Context-sensitive Node Inspector form
- Canvas Minimap widget
- Group Frame / Subgraph container
- Execution status badge (Idle / Running / Success / Error)
- Quick-Add Node context menu (Shift+A / sağ tık)

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --ne-canvas: #0d1017;
  --ne-grid-dot: rgba(148, 163, 184, 0.16);
  --ne-node-bg: #161b26;
  --ne-node-border: #2e374d;
  --ne-node-selected: #8b5cf6;
  --ne-wire: #64748b;
  --ne-wire-active: #38bdf8;
  --ne-port-data: #10b981;
  --ne-port-ai: #8b5cf6;
  --ne-port-warn: #f59e0b;
  --ne-text: #f1f5f9;
  --ne-muted: #94a3b8;
  --ne-radius: 10px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Düğüm seçildiğinde sağ Inspector anında güncellenmeli; seçili düğüm belirgin outline almalı.
- Uyumsuz port tipleri bağlanmaya çalışıldığında görsel uyarı (kırmızı halka + tooltip) gösterilmeli.
- Akış çalışırken aktif düğümün kenarı ve kabloları akan veri animasyonuyla durum bildirmeli.
- Space + sürükle ile pan, scroll ile zoom, `Fit` ile tüm düğümleri kadraja alma desteklenmeli.
- Düğüm daraltma (collapse) ve gruplama ile karmaşık grafiklerde 'spagetti kablo' önlenmeli.

## Yap
- Giriş portlarını daima solda, çıkış portlarını daima sağda tut (soldan sağa akış).
- Port renklerini veri tiplerine göre standartlaştır ve lejant/tooltip ile açıkla.
- Seçili düğümün tüm parametrelerini tuvali şişirmeden sağ Inspector'da düzenlet.
- Her düğümde yürütme durumu (başarı, hata, süre) göstergesi bulundur.
- Auto-Layout ve Fit-to-View aksiyonlarını her zaman tek tıkla erişilebilir yap.

## Yapma
- Düğüm kartının içine 10+ form alanı doldurup okunmaz hale getirme.
- Arka plan ızgarasını kablolarla yarışacak kadar parlak yapma.
- Yönü belirsiz düz kırık çizgilerle bağlantı karışıklığı yaratma.
- Hata veren düğümü sadece küçük bir log satırında gizleme; tuvalde de işaretle.
- Zoom/pan kontrollerini yalnızca fare tekerleğine mahkum bırakma.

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
Node-Based Graph Editor stilinde bir AI iş akışı masaüstü editörü tasarla. Noktalı koyu tuval (#0D1017), üstte Run/Zoom/Auto-Layout yüzen çubuğu, solda düğüm paleti, tuvalde renkli portlara sahip ve cubic-bezier SVG kablolarla bağlı 3-4 düğüm, sağda seçili düğümün parametre Inspector'ı ve sağ altta minimap olsun. Port tipleri, yürütme durumu (Running/Success/Error) ve seçim odakları eksiksiz tanımlansın.
```

## Kabul kriterleri
- Soldan sağa giriş/çıkış port düzeni ve bezier bağlantılar net okunuyor.
- Düğüm seçimi ile sağ Inspector paneli senkronize çalışıyor.
- Yürütme durumu (idle, running, success, error) düğüm üzerinde görsel olarak anlaşılıyor.
- Noktalı tuval, yüzen toolbar ve minimap dengeli yerleşmiş.
- Tuvalde taşma ve karmaşa olmadan düğümler okunaklı.
