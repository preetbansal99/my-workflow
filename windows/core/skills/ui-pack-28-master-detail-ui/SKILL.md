---
name: master-detail-ui
description: Creates classic 3-pane Master-Detail desktop layouts with folder/source navigation, scannable item list column, and rich reading/editing detail pane. Use for email clients, note apps, RSS readers, ticket queues, and document managers. / Klasör ağacı, taranabilir liste sütunu ve zengin okuma/düzenleme detay alanıyla 3 sütunlu Master-Detail masaüstü arayüzleri üretir.
---

# Skill 28 - Master-Detail 3-Pane UI

## Amaç
Bu skill, **Master-Detail 3-Pane UI** stilinde yüzlerce öğe arasında bağlam kaybetmeden hızla gezinmeyi, filtrelemeyi ve seçili öğeyi sağda anında okuyup işlem yapmayı sağlayan üç sütunlu masaüstü arayüzleri üretmek için kullanılır.

Bu stil HTML oyun alanındaki `Master-Detail 3-Pane UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- E-posta istemcileri (Apple Mail, Thunderbird, Spark), destek bileti/gelen kutusu uygulamaları.
- Not, markdown bilgi tabanı, RSS/makale okuyucu ve yerel doküman arşiv yöneticileri.
- Kullanıcının listedeki öğeler arasında ok tuşlarıyla hızla geçiş yapıp içeriği incelediği akışlar.
- Klasör/etiket hiyerarşisi + öğe akışı + detay aksiyonlarının aynı ekranda yaşadığı masaüstü yazılımları.

## Görsel kimlik
- **Atmosfer:** Düzenli, okunaklı, hızlı taranabilir, sakin ve tanıdık.
- **Kompozisyon:** 3 dikey sütun: Sol Klasör/Filtre Ağacı (200px) | Orta Liste Sütunu (300-340px) | Sağ Detay/Okuma Alanı (esnek).
- **Renk:** Hafif ton farkıyla ayrılmış 3 sütun (en koyu/hafif tint solda, en temiz okuma zemini sağda), okunmamış öğe için net mavi nokta.
- **Köşe:** Liste öğelerinde 8px, etiket ve rozetlerde 6px veya pill.
- **Gölge:** Minimum; sütunlar 1px temiz dikey ayırıcılar ve yeniden boyutlandırılabilir splitter ile ayrılır.
- **Tipografi:** Net okunaklı sans-serif; okunmamış satırlarda 700 bold, okunmuşlarda 500 regular ayrımı.

## Renk paleti
- `#F8FAFC` - left folder rail surface
- `#FFFFFF` - middle list & right detail canvas
- `#F1F5F9` - hover / secondary fill
- `#EFF6FF` - selected list item surface
- `#E2E8F0` - 1px column divider
- `#0F172A` - primary text
- `#64748B` - snippet & timestamp muted text
- `#2563EB` - unread dot & primary accent
- `#F59E0B` - star / pinned amber

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Inter, Segoe UI, -apple-system, system-ui
- **Detay başlığı:** 20-22px, 700
- **Liste öğesi başlığı:** 13px, 600-700 (okunmamışsa bold)
- **Liste önizleme özeti (2 satır):** 12px, 400, muted
- **Zaman damgası / sayaç:** 11px, 600, `tabular-nums`

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Sütun 1 - Kaynak/Klasör Ağacı (190-220px): ana CTA (Yeni İleti/Not), klasörler (Gelen, Yıldızlı, Taslak, Arşiv) ve okunmamış sayaç rozetleri.
2. Sütun 2 - Liste Akışı (300-350px): üstte anlık arama + filtre (Tümü/Okunmamış), altında kaydırılabilir öğe kartları (gönderen/başlık, saat, 2 satır özet, durum rozeti).
3. Sütun 3 - Detay Paneli (kalan alan): üstte sabit aksiyon çubuğu (Yanıtla, Arşivle, Sil, Etiketle), altında tam içerik, ekler ve hızlı yanıt/düzenleme kutusu.
4. Sütunlar arasında sürüklenebilir 1px splitter.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Folder tree row with unread count badge
- Scannable list item (unread dot, title, timestamp, 2-line preview, star)
- List search + quick filter segmented toggle (All / Unread)
- Sticky detail action toolbar
- Attachment chip with file size & download action
- Quick reply / inline edit composer
- Multi-select bulk action bar
- Empty detail placeholder ('Select an item to preview')
- Resizable column splitter
- Archive / Delete undo toast

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --md-rail: #f8fafc;
  --md-surface: #ffffff;
  --md-hover: #f1f5f9;
  --md-selected: #eff6ff;
  --md-border: #e2e8f0;
  --md-text: #0f172a;
  --md-muted: #64748b;
  --md-accent: #2563eb;
  --md-star: #f59e0b;
  --md-radius: 8px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Orta listede yukarı/aşağı ok tuşlarıyla gezinirken sağ detay paneli anında güncellenmeli.
- Liste öğesi tıklandığında okunmamış noktası kalkmalı ve sol klasör sayacı güncellenmeli.
- Arama kutusuna yazıldığında orta liste anlık filtrelenmeli; sonuç yoksa temiz boş durum + 'Filtreyi Temizle' sunulmalı.
- 1024px-1280px ekranlarda sol klasör sütunu daraltılabilmeli (ikon modu veya çekmece).
- Silme/arşivleme sonrası bir sonraki öğe otomatik seçilmeli ve alt köşede Geri Al (Undo) toast'ı çıkmalı.

## Yap
- 3 sütunun bağımsız dikey scroll'a sahip olmasını sağla.
- Okunmamış ve seçili öğe durumlarını hem renk hem kalınlık/nokta ile net ayır.
- Detay aksiyon çubuğunu içerik kayarken üstte sabit (sticky) tut.
- Liste öğelerinde metin taşmasını 1 satır başlık + 2 satır özet (`line-clamp`) ile sınırla.
- Klavye kısayollarını (`J/K`, `E` arşiv, `#` sil) destekle.

## Yapma
- Tüm sayfayı tek bir genel scrollbar ile kaydırıp sol ve orta sütunu kaybetme.
- Liste sütununa 6-7 satırlık uzun paragraflar koyup taranabilirliği bozma.
- Detay alanı boşken beyaz boş ekran bırakma; yönlendirici empty state göster.
- Sütunlar arasında aşırı kalın gölgeli kart çerçeveleri kullanma.
- Yıkıcı 'Sil' aksiyonunu onay veya Undo olmadan sessizce çalıştırma.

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
Master-Detail 3-Pane UI stilinde bir masaüstü e-posta/not istemcisi tasarla. Sol sütunda yeni kayıt CTA'sı ve sayaçlı klasör ağacı, orta sütunda arama + Tümü/Okunmamış filtresi ve 2 satır özetli taranabilir liste, sağ sütunda sabit aksiyon çubuğu, tam içerik önizlemesi, dosya ekleri ve hızlı yanıt kutusu olsun. 3 sütun bağımsız scroll, okunmamış/seçili durumları ve boş durum eksiksiz çalışsın.
```

## Kabul kriterleri
- 3 sütun (Klasör | Liste | Detay) bağımsız scroll ile temiz hizalanıyor.
- Okunmamış, seçili ve yıldızlı öğe durumları ilk bakışta ayrışıyor.
- Detay üst aksiyon çubuğu sabit ve erişilebilir.
- Liste filtreleme ve öğe seçimi anında detay panelini güncelliyor.
- Dar ekranlarda sol sütun katlanabiliyor, yatay taşma oluşmuyor.
