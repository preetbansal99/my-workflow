---
name: settings-first-ui
description: Creates structured settings and preferences desktop interfaces with category navigation, search, live previews, and safe save/reset flows. Use for config tools and system utilities. / Kategori menüsü, arama, canlı önizleme ve güvenli kaydet/sıfırla akışlarıyla ayar odaklı masaüstü arayüzleri üretir.
---

# Skill 13 - Settings-First UI

## Amaç
Bu skill, kullanicinin ana gorevinin konfigurasyon yapmak oldugu uygulamalar icin **Settings-First UI** tasarlar. Hedef; karmasik ayarlari guvenli, gruplanmis, dogrulanabilir ve geri alinabilir bicimde sunmaktir.

Bu stil HTML oyun alanindaki `Settings-First UI` tasarimina karsilik gelir.

## Ne zaman kullanılmalı?
- OpenRouter, DeepSeek, NVIDIA, GitHub, SMTP, veritabani veya SaaS entegrasyon ayarlari.
- API key, secret, token, model, quota, billing, proxy, endpoint, permission ve workspace ayarlari.
- Kullanici kaydetmeden once test, dogrulama, maskeleme ve reset ihtiyaci duyacaksa.
- Masaustu admin paneli veya agent configuration manager yapilirken.

## Görsel kimlik
- **Atmosfer:** Guven veren, sakin, kontrollu, ayar odakli.
- **Kompozisyon:** Sol kategori listesi, sag ayar gruplari, sticky save bar.
- **Bosluk:** Form gruplari arasinda 20-28px, satir icinde 8-12px.
- **Kose:** 8-12px radius; ayar satirlarinda gereksiz dekor yok.
- **Kontrast:** Label, aciklama, input ve hata metni hiyerarsisi belirgin.
- **Guvenlik:** Hassas degerler maskeli, kopyalama/gosterme/test aksiyonlari kontrollu.

## Renk paleti
- `#F8FAFC` - background
- `#FFFFFF` - surface
- `#E2E8F0` - border
- `#2563EB` - primary
- `#0F172A` - text
- `#64748B` - muted
- `#10B981` - valid
- `#F59E0B` - warning
- `#EF4444` - invalid/destructive


### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Inter, Segoe UI, system-ui
- **Sayfa basligi:** 20-24px, 700
- **Grup basligi:** 13-15px, 700
- **Label:** 12-13px, 600
- **Aciklama:** 11-12px, 400-500
- **Secret/code:** monospace, 12px


### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Sol settings nav: kategori ve durum indicator.
2. Page header: baslik, aciklama, global search.
3. Section card: baslik, aciklama, form rows.
4. Sensitive input row: masked value, reveal, copy, rotate/test.
5. Validation summary: sorunlar ve cozum aksiyonlari.
6. Sticky footer/save bar: unsaved state, reset, test, save.


### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Settings navigation item
- Form field row
- Secret input
- Reveal/copy icon button
- Endpoint input
- Model selector
- Numeric stepper
- Toggle row
- Radio card group
- Validation message
- Test connection button
- Sticky save bar


### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --settings-bg: #f8fafc;
  --settings-surface: #ffffff;
  --settings-border: #e2e8f0;
  --settings-text: #0f172a;
  --settings-muted: #64748b;
  --settings-primary: #2563eb;
  --settings-valid: #10b981;
  --settings-warning: #f59e0b;
  --settings-danger: #ef4444;
  --settings-radius: 12px;
  --settings-row: 44px;
  --settings-gap: 16px;
}
```


### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Hassas input varsayilan olarak maskeli olmali; reveal gecici olabilir.
- Copy action toast vermeli ama secret degerini ekranda kalici gostermemeli.
- Save butonu sadece degisiklik varsa belirginlesmeli.
- Test connection islemi save'den ayrilmali; sonuc inline status olarak gosterilmeli.
- Hata mesajlari ilgili input altinda ve sayfa ustu ozetinde gorunmeli.
- Destructive reset/rotate key aksiyonlari onay istemeli.
- Klavye ile label-input-yardim-hata akisi mantikli olmalidir.

## Yap
- Ayarlari kategori ve risk seviyesine gore grupla.
- Her input icin aciklama ve dogrulama kriteri ver.
- Unsaved changes durumunu net goster.
- Toggle ve radio ayarlarini satir aciklamasiyla destekle.
- Test, save, reset ve destructive aksiyonlari gorsel olarak ayir.

## Yapma
- API key gibi degerleri duz metin olarak gostermeye baslama.
- Cok fazla ayari tek uzun formda araliksiz yigma.
- Hata mesajlarini sadece toast ile gecici gostermek.
- Kaydetmeden ayrilma uyarisi olmadan sayfa degistirmek.
- Primary renkleri her ayar satirinda dekor olarak kullanmak.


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
Settings-First UI stilinde bir API/model ayar paneli tasarla. Sol kategori navigasyonu, sagda ayar bolumleri, maskeli API key inputlari, endpoint/model selector, numeric stepper, toggle row, radio card group, inline validation, test connection ve sticky save bar olsun. Hassas veriler varsayilan maskeli gelsin. Unsaved, valid, invalid, loading ve destructive confirmation durumlarini ekle.
```

## Kabul kriterleri
- Ayar kategorileri ve form bolumleri net.
- Secret alanlari maskeli ve reveal/copy/test aksiyonlari kontrollu.
- Inline validation ve sticky save bar var.
- Hata, basari, warning ve unsaved state gorunuyor.
- Klavye navigasyonu ve focus state eksik degil.


