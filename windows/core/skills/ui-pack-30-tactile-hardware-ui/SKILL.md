---
name: tactile-hardware-ui
description: Creates Teenage Engineering and Braun-inspired industrial tactile desktop interfaces with matte machined surfaces, recessed physical buttons, rotary knobs, safety orange accents, and crisp technical typography. Use for audio tools, hardware controllers, creative utilities, and signature indie apps. / Mat endüstriyel yüzeyler, fiziksel düğmeler, döner knob'lar ve güvenlik turuncusu vurgularla Teenage Engineering tarzı dokunsal arayüzler üretir.
---

# Skill 30 - Tactile Hardware UI

## Amaç
Bu skill, **Tactile Hardware UI** stilinde Braun ve Teenage Engineering endüstriyel tasarım geleneğinden esinlenen, fiziksel cihaz hissi veren, karakterli ve dokunsal masaüstü araçları üretmek için kullanılır. Hedef; yazılıma gerçek bir donanım konsolu hassasiyeti ve unutulmaz bir kimlik kazandırmaktır.

Bu stil HTML oyun alanındaki `Tactile Hardware UI` tasarımına karşılık gelir.

## Ne zaman kullanılmalı?
- Ses sentezi, MIDI/donanım kontrol paneli, kamera/ışık/mikrofon yönetim araçları.
- Bağımsız (indie) geliştirici araçları, zamanlayıcı, hesap makinesi, renk/font yardımcıları.
- Sıradan SaaS görüntüsünden tamamen ayrışan, imza niteliğinde bir ürün kimliği hedefleniyorsa.
- Fiziksel anahtar, döner düğme (knob), LED gösterge ve kademeli seçicilerin doğal oturduğu kontrollerde.

## Görsel kimlik
- **Atmosfer:** Endüstriyel, dokunsal, mat, hassas, oyunbaz ama ciddi mühendislik.
- **Kompozisyon:** Delikli hoparlör/havalandırma ızgarası detayları, gömülü LCD/OLED mini ekran bloğu, ızgara hizalı fiziksel tuş takımı ve döner knob'lar.
- **Renk:** Mat sıcak açık gri kasa (`#E6E5E0`) veya anodize koyu grafit (`#1C1D1F`), siyah/beyaz keskin etiketler, tek imza güvenlik turuncusu (`#FF5500`) + durum LED yeşili.
- **Köşe:** Kasa 12-16px, tuşlarda 6-8px, döner knob ve LED'lerde tam daire (`50%`).
- **Gölge:** Fiziksel derinlik: tuş altında kısa sert kabartma gölgesi (`0 3px 0 #b8b6ae`), basılı durumda `translateY(2px)` ve gölge küçülmesi.
- **Tipografi:** Keskin teknik grotesk (Space Grotesk / Inter) + LCD/etiketlerde monospace (`IBM Plex Mono`, uppercase mikro-etiketler).

## Renk paleti
- `#E6E5E0` - matte warm aluminum chassis
- `#D6D4CC` - recessed deck / border
- `#F4F3EF` - physical keycap surface
- `#1A1B1E` - OLED screen & deep ink
- `#FF5500` - safety orange primary actuator
- `#22C55E` - hardware LED active green
- `#EAB308` - standby LED amber
- `#EF4444` - peak / power red
- `#52525B` - silkscreen technical label

### Renk kullanım kuralları
- Ana yüzey ve ikincil yüzey arasında en az bir ton farkı koru; kart ve panel sınırları net okunsun.
- Vurgu rengini yalnızca birincil CTA, aktif sekme/seçim ve odak halkası için kullan.
- Başarı, uyarı ve hata renklerini metin + ikon birlikte kullanarak yalnızca renge bağımlı bırakma.
- Tüm gövde metinlerinde en az WCAG AA (4.5:1), büyük başlıklarda en az 3:1 kontrast sağla.

## Tipografi
- **Ana / Etiket fontu:** Space Grotesk, Inter, Helvetica Neue
- **OLED / Değer fontu:** JetBrains Mono, IBM Plex Mono, monospace (`tabular-nums`)
- **Silkscreen mikro-etiket:** 9-10px, 700, uppercase, `0.08em` tracking
- **OLED ana okuma:** 20-26px, 700
- **Tuş etiketi:** 11-12px, 700

### Hiyerarşi
- Sayfa/pencere başlığı tek bakışta bağlamı vermeli; alt başlık veya açıklama ikincil renkte kalmalı.
- Sayısal veriler ve hizalanmış değerler için `font-variant-numeric: tabular-nums` kullan.
- Etiketler kısa (1-3 kelime), buton metinleri eylem fiiliyle başlamalı ("Kaydet", "Dışa Aktar", "Uygula").

## Yerleşim sistemi
1. Cihaz kasası çerçevesi: üstte model kodu (`OP-UI // REV 02`), güç LED'i ve mod seçici.
2. Gömülü yüksek kontrastlı OLED bilgi ekranı: aktif parametre, dalga/grafik ve sayısal değer.
3. Kontrol güvertesi (control deck): 4 sütunlu hizalı döner knob'lar veya kademeli sürgüler.
4. Fiziksel tuş matrisi: basılabilir tuş başlıkları (keycaps) + güvenlik turuncusu ana yürütme tuşu.
5. Alt teknik şerit: port/bağlantı durumu ve kısayol baskı etiketleri.

### Responsive masaüstü davranışı
- 1440px+ geniş ekranlarda tüm yardımcı paneller açık ve rahat nefes alan boşluklarla görünmeli.
- 1024px-1366px dizüstü ekranlarda yan paneller daraltılabilir veya katlanabilir olmalı; yatay taşma oluşmamalı.
- Minimum pencere boyutunda (ör. 900x600 veya kompakt araçlarda 280x220) birincil aksiyonlar erişilebilir kalmalı.

## Bileşenler
- Recessed OLED display screen
- Physical keycap button (3D bottom bevel + press travel)
- Rotary knob control with indicator notch
- Tactile notched slider / fader
- Hardware toggle switch with LED dot
- Segmented mechanical mode selector
- Silkscreen micro-label & grid divider
- LED level / status meter strip
- Safety-orange primary trigger key
- Compact hardware readout badge

### Bileşen üretim kuralları
- Her etkileşimli bileşen için `default`, `hover`, `active`, `focus-visible` ve `disabled` durumlarını tanımla.
- Uzun işlemlerde anlık geri bildirim (loading spinner, progress veya skeleton) göster; arayüz donmuş gibi görünmesin.
- Boş durum (empty state) ve hata durumu için kullanıcıyı yönlendiren kısa metin + kurtarma aksiyonu ekle.

## CSS / Tasarım tokenları

```css
:root {
  --hw-chassis: #e6e5e0;
  --hw-recess: #d6d4cc;
  --hw-key: #f4f3ef;
  --hw-key-shadow: #b5b3aa;
  --hw-oled: #141518;
  --hw-oled-text: #f8fafc;
  --hw-ink: #1a1b1e;
  --hw-label: #52525b;
  --hw-orange: #ff5500;
  --hw-led-on: #22c55e;
  --hw-radius: 10px;
}
```

### Spacing standardı
- 4px temel ızgara (4 / 8 / 12 / 16 / 24 / 32px) dışına çıkma.
- İlişkili elemanlar arasında 6-8px, bileşen grupları arasında 12-16px, ana bölümler arasında 20-24px boşluk bırak.
- Tıklanabilir kontrollerde minimum 28-32px yükseklik ve rahat iç dolgu (padding) kullan.

## Etkileşim kuralları
- Her tuş basıldığında fiziksel çökme (`translateY(2px)`) ve alt gölgenin kısalmasıyla gerçek mekanik tepki vermeli.
- Knob veya fader değiştiğinde gömülü OLED ekran anında ilgili parametreyi ve değeri göstermeli.
- Aktif mod tuşlarının üstündeki minik LED noktası yanmalı (renk + parlaklık + metin durumu).
- Klavye kısayolları tuş başlıklarının köşesinde silkscreen baskı gibi gösterilebilir.
- Odak halkası yüksek kontrastlı siyah veya güvenlik turuncusu çerçeve ile net görünmeli.

## Yap
- Tüm tuş, knob ve etiketleri katı bir donanım ızgarasına hizala.
- Güvenlik turuncusunu yalnızca 1-2 kritik tetikleyici (Play, Record, Apply) için kullan.
- Gömülü OLED ekran ile mat kasa arasında net görsel kontrast oluştur.
- Teknik etiketleri kısa, net ve tutarlı tut (`GAIN`, `FREQ`, `MODE`).
- Mekanik basma geri bildirimini hızlı (`60-90ms`) yap.

## Yapma
- Eski tarz parlak deri/ahşap skeuomorphism dokuları kullanma; mat modern endüstriyel kal.
- Uzun metinli CRUD formlarını veya 20 sütunlu tabloları donanım kasasına zorla sığdırma.
- Gerçekçi olmayan rastgele gölge yönleri karıştırma.
- Turuncu rengi her arka plana döküp vurguyu öldürme.
- Etiketleri okunmayacak kadar küçük (8px altı) yapma.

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
Tactile Hardware UI (Teenage Engineering / Braun) stilinde bir masaüstü ses/parametre kontrol konsolu tasarla. Mat sıcak gri alüminyum kasa (#E6E5E0), üstte model kodu ve LED göstergesi, gömülü koyu OLED bilgi ekranı, 3D basılma hissili fiziksel keycap butonlar, güvenlik turuncusu (#FF5500) ana aksiyon tuşu, kademeli fader/slider ve silkscreen teknik etiketler olsun. Tüm aktif/basılı/odak/devre dışı durumları eksiksiz uygulansın.
```

## Kabul kriterleri
- Mat endüstriyel kasa + gömülü OLED ekran kontrastı net ve özgün.
- Fiziksel tuşlar basıldığında gerçekçi mekanik çökme geri bildirimi veriyor.
- Güvenlik turuncusu ve LED göstergeleri kontrollü ve anlamlı kullanılmış.
- Tüm kontroller sıkı bir endüstriyel ızgaraya hizalı.
- Teknik etiketler okunaklı ve erişilebilir.
