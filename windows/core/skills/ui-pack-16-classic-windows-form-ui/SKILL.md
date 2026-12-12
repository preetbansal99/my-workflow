---
name: classic-windows-form-ui
description: Creates structured classic Windows Forms / Win32 desktop interfaces with menu bars, group boxes, labeled form grids, and native status strips. Use for legacy modernization and enterprise desktop tools. / Menü çubuğu, grup kutuları ve düzenli form ızgaralarıyla klasik Windows Forms masaüstü arayüzleri üretir.
---

# Skill 16 - Classic Windows Form UI

## Amaç
Bu skill, modern WinForms standardindan farkli olarak **Classic Windows Form UI** yani retro/legacy Windows form estetigini tasarlamak icin kullanilir. Hedef; nostaljik, sistem araci hissi veren, piksel netliginde, 3D border'li ve sade form panelleri uretmektir.

Bu stil HTML oyun alanindaki `Classic Windows Form` tasarimina karsilik gelir.

## Ne zaman kullanılmalı?
- Nostaljik sistem araci, retro database paneli, Win98 simulatoru, legacy admin tool veya egitim/demo arayuzu.
- Bilincli olarak eski Windows 95/98/2000 hissi isteniyorsa.
- Modern rounded/card tasarim degil, mekanik ve tanidik masaustu kontrol dili hedefleniyorsa.
- VB.NET/C# WinForms, web retro UI, Electron veya WPF ile legacy gorunum taklit edilecekse.

## Görsel kimlik
- **Atmosfer:** Retro, sistemsel, mekanik, keskin, nostaljik.
- **Kompozisyon:** Title bar, group box, form grid, inset input, outset button, status strip.
- **Renk:** Acik gri zemin, lacivert title bar, siyah metin, beyaz/koyu gri 3D kenarlar.
- **Kose:** Radius yok veya 0-2px.
- **Golge:** Modern blur shadow yok; 1-2px sert 3D border kullan.
- **Tipografi:** MS Sans Serif, Tahoma, Segoe UI fallback; kucuk punto.

## Renk paleti
- `#D4D0C8` - klasik pencere zemini
- `#C0C0C0` - kontrol yuzeyi
- `#FFFFFF` - highlight edge
- `#808080` - shadow edge
- `#404040` - dark edge
- `#000080` - active title bar
- `#000000` - text
- `#FFFFE1` - tooltip/info
- `#FF0000` - kritik hata


### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana font:** MS Sans Serif, Tahoma, Microsoft Sans Serif, Segoe UI
- **Normal metin:** 8-9pt
- **Group label:** 8-9pt, bold
- **Button:** 8-9pt
- **Status text:** 8pt
- **Monospace alan:** Consolas veya Courier New, 8-9pt


### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Title bar: aktif lacivert, beyaz text, klasik minimize/maximize/close.
2. Menu/toolbar: File/Edit/View/Help veya icon strip.
3. GroupBox: alanlari mantikli gruplara ayirir.
4. Form grid: label solda, input sagda.
5. Data/list area: inset border ile ayrilir.
6. Button row: OK, Cancel, Apply veya Baglan/Iptal.
7. Status bar: hazir, baglanti, kayit sayisi.


### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Win98 window
- Title bar
- Inset input
- Outset button
- Group box
- Checkbox/radio
- Combo box
- Progress bar
- Status strip
- List view/table
- Dialog button row
- System message panel


### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --classic-bg: #d4d0c8;
  --classic-surface: #c0c0c0;
  --classic-highlight: #ffffff;
  --classic-shadow: #808080;
  --classic-dark: #404040;
  --classic-title: #000080;
  --classic-text: #000000;
  --classic-info: #ffffe1;
  --classic-danger: #ff0000;
  --classic-border-size: 2px;
  --classic-space: 6px;
}

.classic-inset {
  border: 2px solid;
  border-color: var(--classic-shadow) var(--classic-highlight) var(--classic-highlight) var(--classic-shadow);
}

.classic-outset {
  border: 2px solid;
  border-color: var(--classic-highlight) var(--classic-shadow) var(--classic-shadow) var(--classic-highlight);
}
```


### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Button active durumunda border yonu ters donmeli.
- Focus rectangle klasik dotted outline olarak gorunebilir.
- Dialoglarda Enter OK, Esc Cancel davranisi korunmali.
- Inputlar inset, butonlar outset olmalidir.
- Critical action varsayilan focus olmamali.
- Progress bar segmentli veya sert dolgulu olabilir.
- Modern animasyon kullanma; geri bildirim mekanik ve anlik olmali.

## Yap
- Retro stili bilincli ve tutarli uygula.
- 3D border mantigini tum kontrollerde ayni yonle kullan.
- GroupBox ve status bar ile eski masaustu hiyerarsisini kur.
- Kucuk font kullanirken okunabilirligi test et.
- Modern WinForms ile karistirmamak icin stil adini net tut.

## Yapma
- Retro pencereye modern gradient, blur veya yuvarlak kart ekleme.
- Her kontrolu farkli gri tonuyla karistirma.
- Kritik islemleri onaysiz calistirma.
- Kucuk buton hedeflerini 24px altina dusurme.
- Nostalji ugruna form hiyerarsisini bozma.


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
Classic Windows Form UI stilinde retro bir masaustu ayar/dialog penceresi tasarla. Gri #D4D0C8 zemin, lacivert title bar, inset inputlar, outset butonlar, GroupBox alanlari, klasik checkbox/radio/combo, progress bar ve status strip olsun. Radius kullanma, modern shadow/blur ekleme. Enter/Esc dialog davranisi, focus rectangle ve kritik islem onayi tasarla.
```

## Kabul kriterleri
- Stil modern WinForms degil, bilincli retro Windows 95/98 hissi veriyor.
- Inset/outset border mantigi tutarli.
- GroupBox, dialog button row ve status bar var.
- Klavye/focus davranisi klasik masaustu beklentisine uygun.
- Modern blur/gradient/dekoratif kart dili kullanilmamis.

