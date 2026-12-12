---
name: claymorphism-ui
description: Creates soft, playful 3D claymorphism desktop interfaces with inflated rounded surfaces, inner/outer shadows, and friendly pastel palettes. Use for consumer apps, onboarding, and creative utilities. / Yumuşak 3D şişkin yüzeyler, iç/dış gölgeler ve samimi pastel tonlarla claymorphism masaüstü arayüzleri üretir.
---

# Skill 19 - Claymorphism UI

## Amaç
Bu skill, **Claymorphism UI** stilinde yumusak, sevimli, pastel ve dokunsal arayuzler uretmek icin kullanilir. Hedef; kisisel asistan, yaratici workspace, egitim veya hafif araclarda sicak ve davetkar bir his olusturmaktir.

Bu stil HTML oyun alanindaki `Claymorphism` tasarimina karsilik gelir.

## Ne zaman kullanılmalı?
- Kisisel asistan, gunluk, yaratici portfolyo, egitim, cocuksu veya eglenceli mini paneller.
- Kullaniciya sert kurumsal UI yerine rahat, oyunlu ve dokunsal bir deneyim verilecekse.
- Form kontrolleri dusuk riskli, sakin ve yaratici is akisi icindeyse.
- Dashboard yogun veri ekranlarinda ana stil olarak degil, destekleyici alanlarda kullanilabilir.

## Görsel kimlik
- **Atmosfer:** Yumusak, pastel, dokunsal, dostane, hafif.
- **Kompozisyon:** Buyuk radius kartlar, ic/dis golge, yuvarlak inputlar, pill buttons.
- **Renk:** Pastel pembe, mavi, lavanta, mint, krem.
- **Kose:** 24-36px buyuk radius.
- **Golge:** Dis golge + ic golge kombinasyonu; kontrast dusmemeli.
- **Tipografi:** Yuvarlak ve modern sans fontlar.

## Renk paleti
- `#FCE7F3` - pink surface
- `#DBEAFE` - blue surface
- `#EDE9FE` - lavender
- `#DCFCE7` - mint
- `#FFFFFF` - highlight
- `#334155` - text
- `#64748B` - muted
- `#EC4899` - primary
- `#8B5CF6` - secondary


### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** Plus Jakarta Sans, Inter, Nunito, Segoe UI
- **Baslik:** 18-24px, 700-800
- **Govde:** 13-15px, 500
- **Label:** 10-12px, 700, uppercase opsiyonel
- **Button:** 12-14px, 700


### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Soft shell: pastel arka plan veya yumusak surface.
2. Main clay card: buyuk radius, ic/dis golge.
3. Form controls: rounded input, select, slider, checkbox/radio.
4. Soft progress/metric: pill bar, gentle status.
5. Action row: rounded primary/secondary buttons.
6. Friendly empty state: kisa metin ve pozitif aksiyon.


### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Clay card
- Soft input
- Rounded select
- Pill toggle
- Soft slider
- Bubble badge
- Inner shadow panel
- Rounded progress
- Friendly toast
- Empty state bubble
- Avatar chip


### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --clay-bg: #fce7f3;
  --clay-surface: #ffecf2;
  --clay-surface-2: #dbeafe;
  --clay-text: #334155;
  --clay-muted: #64748b;
  --clay-primary: #ec4899;
  --clay-secondary: #8b5cf6;
  --clay-highlight: #ffffff;
  --clay-radius: 30px;
  --clay-shadow: 10px 10px 20px rgba(0,0,0,.06), inset -8px -8px 16px rgba(0,0,0,.08), inset 8px 8px 16px rgba(255,255,255,.75);
  --clay-space: 18px;
}

.clay-card {
  background: var(--clay-surface);
  color: var(--clay-text);
  border-radius: var(--clay-radius);
  box-shadow: var(--clay-shadow);
}
```


### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Hover'da yuzey hafif yukselebilir ama shadow abartilmamali.
- Active durumda buton ic golgeye donebilir.
- Focus state pastel zeminde kaybolmamali; net outline kullan.
- Error state soft stili bozmayacak sekilde kirmizi border + metinle gelmeli.
- Disabled state opaklik dusurur ama label okunabilir kalir.
- Uzun formlarda buyuk radius ve bosluk azaltip okunabilir yogunluk korunmali.

## Yap
- Pastel renkleri dengeli kullan; metni koyu tut.
- Ic ve dis golgeleri tokenlarla yonet.
- Rounded kontrolleri tutarli radius sistemiyle kur.
- Friendly empty/loading durumlari ekle.
- Kisisel/yaratici uygulamalarda sicak mikro metin kullan.

## Yapma
- Dusuk kontrastli pastel metin kullanma.
- Her yuzeye coklu golge verip arayuzu bulaniklastirma.
- Kurumsal veri tablolarini tamamen clay yapmak.
- Radius degerlerini rastgele degistirmek.
- Focus state'i sadece shadow ile anlatmak.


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
Claymorphism UI stilinde pastel renkli, buyuk radiuslu ve ic/dis yumusak golgeli bir kisisel asistan veya yaratici arac paneli tasarla. Clay card, soft input, rounded select, pill toggle, slider, avatar chip, progress bar, friendly empty state ve rounded primary/secondary button olsun. Kontrast, focus ring, error state, disabled state ve loading state okunabilir kalsin.
```

## Kabul kriterleri
- Pastel, dokunsal ve yumusak clay hissi net.
- Ic/dis golge tokenlari tutarli.
- Metin kontrasti yeterli.
- Form kontrolleri ve butonlar ayni radius/golge diline sahip.
- Focus, error, disabled ve loading durumlari tanimli.

