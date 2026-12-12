---
name: ai-chat-tool-panel-ui
description: Creates split AI assistant desktop interfaces with a chat stream on the left and a live artifact, parameter, or tool panel on the right. Use for AI copilots, code/doc generators, and agent apps. / Sol sohbet alanı ve sağ araç/parametre paneli olan AI destekli masaüstü üretim arayüzleri üretir.
---

# Skill 15 - AI Chat + Tool Panel UI

## Amaç
Bu skill, **AI Chat + Tool Panel UI** biciminde sohbet ve arac kontrolunu ayni ekranda birlestiren arayuzler uretir. Hedef; kullanicinin dogal dil ile AI'a talimat verirken, sag panelde parametreleri, export ayarlarini, kaynaklari ve calisma sonucunu yonetebilmesidir.

Bu stil HTML oyun alanindaki `AI Chat + Tool Panel UI` tasarimina karsilik gelir.

## Ne zaman kullanılmalı?
- AI kodlama asistani, smart_slayt, cheatsheet generator, prompt builder, rapor uretici.
- Sohbet + tool call + preview/export akisi gerekiyorsa.
- Kullanici hem konusma gecmisini hem de model/format/kaynak ayarlarini ayni anda gormek istiyorsa.
- Agent workflow, RAG paneli, belge/slayt uretim araci veya developer assistant tasarlanirken.

## Görsel kimlik
- **Atmosfer:** Akilli, uretken, odakli, iki panelli.
- **Kompozisyon:** Sol chat stream, alt composer, sag tool settings, source/output paneli.
- **Bosluk:** Chat mesajlari 12-16px gap; tool panel form rows 10-14px gap.
- **Kose:** Chat bubble 12-18px; tool cards 8-12px.
- **Kontrast:** AI, user, system, tool result mesajlari ayrilmali.
- **Geri bildirim:** Streaming, thinking, tool running, success, blocked ve error durumlari net olmali.

## Renk paleti
- `#F8FAFC` - app bg
- `#FFFFFF` - chat surface
- `#F1F5F9` - user bubble
- `#EEF2FF` - AI/tool highlight
- `#4F46E5` - primary
- `#0F172A` - text
- `#64748B` - muted
- `#10B981` - success
- `#F59E0B` - tool running
- `#EF4444` - error


### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Chat message:** 13-15px, 1.45 line-height
- **Tool label:** 11-12px, 600
- **Code/tool output:** monospace, 12-13px
- **Timestamp/meta:** 10-11px
- **Primary action:** 12-13px, 700


### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Chat header: conversation title, model, status, new chat.
2. Chat stream: user, assistant, system, tool result messages.
3. Composer: input, attach, voice/shortcut, send, stop.
4. Tool panel: model, temperature, format, source, export settings.
5. Preview/export: generated artifact, download/copy/open actions.
6. Activity/status: token usage, running tool, error summary.


### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Chat message bubble
- Streaming cursor
- Tool call card
- Source citation chip
- Composer input
- Attachment button
- Send/stop button
- Model selector
- Temperature slider
- Format radio group
- Export settings panel
- Preview card
- Usage meter
- Error/retry banner


### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --ai-bg: #f8fafc;
  --ai-surface: #ffffff;
  --ai-panel: #f1f5f9;
  --ai-assistant: #eef2ff;
  --ai-border: #e2e8f0;
  --ai-text: #0f172a;
  --ai-muted: #64748b;
  --ai-primary: #4f46e5;
  --ai-success: #10b981;
  --ai-warning: #f59e0b;
  --ai-danger: #ef4444;
  --ai-radius: 14px;
  --ai-gap: 14px;
}
```


### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Enter/Shift+Enter davranisi net olmali.
- Streaming sirasinda send butonu stop/cancel aksiyonuna donmeli.
- Tool call calisirken durum karti gorunmeli; tamamlaninca sonuc ozetlenmeli.
- Kullanici kaynak/format/model degistirince yeni yanita etkisi belli olmali.
- Hata durumunda retry, edit prompt veya fallback model aksiyonu sunulmali.
- Uzun chat'te composer sticky kalmali.
- Sag panel dar ekranda drawer veya tab olarak acilmali.

## Yap
- Sohbet ve tool ayarlarini birbirine bagla; panel sadece dekor olmasin.
- AI mesajlarinda kaynak, tool sonucu ve aksiyonlari ayrik goster.
- Copy/export/download aksiyonlarini gorunur tut.
- Token/limit ve privacy durumlarini sakince belirt.
- Empty state'te ornek promptlar sun.

## Yapma
- Tum ayarlari chat icine gommek.
- Tool calisirken kullaniciyi sessiz bekletmek.
- Error'u sadece kirmizi toast ile gostermek.
- Uzun yanitlarda composer'i ekran disina itmek.
- Model/format degisikligini kaydetmeden kaybolacak sekilde tasarlamak.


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
AI Chat + Tool Panel UI stilinde iki panelli bir masaustu arayuzu tasarla. Solda chat header, mesaj akisi, streaming state ve sticky composer; sagda model selector, temperature slider, kaynak secimi, output format radio group, export ayarlari, preview ve download/copy aksiyonlari olsun. Tool running, success, error, retry, empty state ve stop generating durumlarini ekle.
```

## Kabul kriterleri
- Sol chat ve sag tool paneli ayni is akisini destekliyor.
- Streaming, tool call, error ve retry durumlari var.
- Composer sticky ve klavye davranisi net.
- Export/copy/download aksiyonlari gorunur.
- Dar pencerede sag panel davranisi tanimli.


