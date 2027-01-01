# Dino Dünyası · Doğanın İzinde

5–10 yaş için Türkçe, çevrimdışı bir 3B keşif oyunu. **T. rex** ile kokuları takip et, Pteranodon ile dağlardan süzül ya da Plesiosaurus ile mercanların arasına dal. Her adanın bulmacasını çözüp kristalini kazan. İlk dört kristal Dino Festivali’ni açar.

## Android için Dino Keşif 0.6.1

**[Dino61.apk dosyasını indir · ARM64 · 41,5 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/e4cd3c6f45e1271405670c86f0b61aaf1c40e6d7/Dino61.apk)**

[Keşif çantasını izle · 1 dakika](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/canta.mp4) · [10 etkinliğin rehberi](#keşif-çantası) · [Android kurulum yardımı](tools/android-check/README.md) · [Sürüm notları](https://github.com/iozcelik/DinoGame/releases/tag/v0.6.1-test)

1. Bir yetişkinin yardımıyla bağlantıyı tablette aç ve **Dino61.apk** dosyasının inmesini bekle. Tek dosya yeterli.
2. Chrome ile indirdiysen **Chrome → ⋮ → İndirilenler → Dino61.apk** yolunu izle. Dosyayı **Dosyalarım → Dahili depolama → Download** klasöründen de açabilirsin.
3. **Dino Keşif** için **Yükle** veya önceki sürüm kuruluysa **Güncelle** seçeneğine dokun. Kurulum tamamlanınca **Aç** düğmesini seç.

**Oyunu silmeden güncelle.** Uygulamayı kaldırırsan cihazdaki kayıtların silinebilir. 0.6.1, önceki 0.5.1 ve 0.6.0 ile aynı uygulama kimliğini ve imza anahtarını kullanır. Eski hikâye kayıtları okunur. Çantadaki keşifler ayrı kaydedilir.

0.3.0 kaydında adanın ilk görevini geçtiysen **Devam et** seni kaldığın aşamaya götürür. Yeni rotayı görmek için adayı bitirip **Tekrar oyna** seçeneğine dokun. İlk sürüm [Dino Dünyası 0.1.0](https://github.com/iozcelik/DinoGame/releases/tag/v0.1.0-test) ayrı bir uygulamadır ve kayıtları o uygulamada kalır.

**Dosyaya dokunduğunda hemen ayrıştırma hatası alırsan** dahili depolamadaki boş alanı kontrol et. İmzalı `Dino61.apk` tam olarak **41.545.296 bayt** (39,6 MiB). Aynı dosyayı bir kez de yukarıdaki diğer yoldan açmayı dene. Güvenlik korumalarını kapatma. [Uygulama kurmadan kontrol etme rehberi](tools/android-check/README.md) dosya erişimi, içerik ve kurulum alanıyla ilgili hataları ayırt etmene yardımcı olur.

Bu deneme sürümü Android 7 ve üzeri, OpenGL ES 3.0 destekli **64 bit ARM** cihazlar içindir. Fiziksel Galaxy Tab A9+ üzerinde 0.6.1 kurulumu henüz doğrulanmadı.

<details>
<summary>Android 16’da güncelleme ve albüm denemesi</summary>

GitHub’dan indirilen `Dino61.apk` iki Android 16 emülatöründe sınandı. İki emülatör de x86_64 üzerinde ARM64 çevirisi kullandı. Her iki güncellemede de uygulamanın kimliği ve veri dizinleri korundu.

- **Dosyalar uygulaması** üzerinden 0.4.3’ten 0.6.0’a, ardından 0.6.1’e [güncelleme tamamlandı](docs/oyun/android-kurulum-061.png). Android’in kurduğu APK ile indirilen dosya bayt bayt aynıydı.
- **İkinci emülatörde** 0.5.1’den 0.6.0’a, ardından 0.6.1’e geçildi. 0.6.0’da Yeşil Vadi’de çekilen Stegosaurus fotoğrafı, güncellemeden ve yeniden başlatmadan sonra [Keşif çantası](docs/oyun/android-canta-061.png) içindeki [albümde](docs/oyun/android-album-061.png) açıldı. Yatay ekranda (832 × 520) hem türün hem adanın adı çerçevenin üstünde okunuyor.

İkinci emülatörde bir Android sistem hizmeti zaman aşımına uğrayınca emülatör yeniden başlatıldı. Oyun açılana kadar sistem arayüzü ve oyun için “yanıt vermiyor” uyarıları görüldü. Bu deneme fiziksel tabletteki hızı veya kurulum sonucunu göstermez.

</details>

32 bit ARM cihazlar için [önceki 0.4.3 sürümü](https://github.com/iozcelik/DinoGame/releases/tag/v0.4.3-test) kullanılabilir. [Dino Kontrol](tools/android-check/README.md) yalnızca eski `Dino43.apk` dosyasını karşılaştıran isteğe bağlı bir araçtır. Oyun için gerekli değildir.

## Keşif çantası

**Oyna → T. rex → Ada seç → Yeşil Vadi → Serbest gez** yolunu izle. Sol üstteki **Keşif çantası** düğmesine dokunup resimlerden birini seç. Örneğin **Yuvam → Başla** ile yavruya bir yuva hazırlayabilirsin. Açtığın her adada altı karakterin de çantası var.

![Keşif çantasındaki on resimli etkinlik, albüm ve müze](docs/oyun/canta.jpg)

**Tablette fotoğrafı büyütmek için** çantadan **Albüm**’ü aç ve çektiğin fotoğrafa dokun. 0.6.1’de hayvanın ve adanın adı fotoğrafın üstünde ayrı bir satırda kalır. Farklı ekran oranlarında da fotoğrafın tamamını görebilirsin.

[Oynanış videosunda](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/canta.mp4) 00:19’da fotoğraf çekimini, 00:25’te fosil kazısını, 00:32’de yumurtadan çıkan yavruyu ve 00:47’de iki kişilik düelloyu görebilirsin.

| Etkinlik | Nasıl oynanır? |
| --- | --- |
| **Gece keşfi** | Karada ve havada ateş böceklerini, denizde parlayan denizanalarını takip et. Adaya göre ilerlemen kaydedilir. |
| **Hava** | Gündüzü, gün batımını veya geceyi seç. Yağmurda koşmayı ve siste yol bulmayı dene. Denizde **Akıntı** kartını seç. Akıntıyla aynı yönde yüzünce hızlanırsın. |
| **İz bırak** | **Başla** düğmesine dokun. Biraz ilerle, ardından **Geri dön** düğmesine dokun. Karada ayak izlerini, uçarken tüyleri, suda kabarcıkları takip et. En uzun dönüş mesafeni çantada görebilirsin. |
| **Seslen** | Yakındaki hayvanların yanıtlarını dinle. Daha fazla tür için yeni sürülerin yanına git. Dokuz türe ait oyun seslerini **Albüm** içindeki hoparlörlerden yeniden dinleyebilirsin. |
| **Dino gözü** | Dünyayı seçtiğin hayvanın göz hizasından gör. Ekranı kaydırarak etrafa bak. Dışarıdan bakışa dönmek için aynı karta yeniden dokun. |
| **Fotoğraf** | Oklarla hayvanı seç, parmağınla açıyı ayarla ve beyaz düğmeye dokun. Aynı türün fotoğrafını yenilemek için ikinci kez onayla. **Albüm** içindeki bir resme dokunarak büyütebilirsin. |
| **Yuvam** | Üç malzeme topla, yumurtaya üç kez dokun. Çakıl, Benek veya Boncuk adını seç. Yemek yiyip su içtikçe ve birlikte uyudukça yavru büyür. Denizde üç kabukla kumsaldaki bir Archelon yuvasını işaretlersin. |
| **Fosil kazısı** | Toprağı parmağınla temizle. **Birleştir** düğmesine bas ve yerini değiştireceğin iki parçaya sırayla dokun. Beş adanın fosillerini **Müze** içinde incele. |
| **Parkur** | Minik’te 5, Kaşif’te 7, Usta’da 9 kapı var. İlk adımla süre başlar. Sarı kapılarda **Zıpla**, **Aş**, **Yüksel** veya **Dal** düğmesini kullan. Her ada, tür ve zorluk için en iyi süre ayrı saklanır. |
| **İki kişi** | İki çocuk aynı ekranda yan yana oynayabilir. Ortadaki simgeyi kendi tarafında bulup dokun. İlk doğru hamle yıldız kazanır. Aynı anda doğru simgeye dokunursanız ikiniz de yıldız alırsınız. |

Üstteki **ok** seni bir sonraki işarete götürür. Çantayı açınca tur durur. Aynı macerayı seçip **Devam et** ile geri dönebilirsin. **Bitir** düğmesi serbest geziye döndürür. Başka bir rota seçersen devam eden tur sona erer. Bu etkinlikler hikâyedeki ilerlemeni değiştirmez.

| Yavruyla ilk buluşma | Suyun altında gece keşfi |
| --- | --- |
| ![T. rex ve yavrusu Çakıl](docs/oyun/cakil.jpg) | ![Mosasaurus ışıklı denizanasına yaklaşıyor](docs/oyun/gece-su.jpg) |
| **Fosil kazısı** | **İki kişilik düello** |
| ![Parmakla temizlenen üç parmaklı ayak izi](docs/oyun/kazi.jpg) | ![İki oyuncunun ayrı saldırı ve koruma düğmeleri](docs/oyun/iki-kisi.jpg) |

## Yıldız Düellosu

**Oyna → T. rex → Ada seç → Yeşil Vadi → Düello → Başla** yolunu izle. İlk rakibin Triceratops. Ekranın ortasındaki işareti takip et. Turuncu pençe için **Saldır**, mavi kalkan için **Koru** düğmesine dokun. İşareti zamanında yakalarsan yıldız senin, kaçırırsan rakibin. **Üç yıldızı önce toplayan kazanır.**

**Minik** seviyesinde sırayla saldırıp korunursun. **Kaşif** ve **Usta** seviyelerinde ilk iki turdan sonra işaretler karışır. Tek başına oynarken rakibin seninle aynı ortamda yaşayan bir hayvandır. **Keşfe dön** ile gezine devam edebilirsin.

İki kişi oynamak için **Serbest gez → Keşif çantası → İki kişi → Başla** yolunu izleyin. Biriniz soldaki düğmeleri, diğeriniz sağdakileri kullansın. Aynı turda ikiniz de üç yıldıza ulaşırsanız birlikte kazanırsınız.

[Yıldız Düellosu ve geziyi izle · 28 saniye](https://raw.githubusercontent.com/iozcelik/DinoGame/55d353fb70f47598384551a72c7d1d29ddc36898/docs/oyun/duello.mp4)

| Yıldız Düellosu | Serbest gezi |
| --- | --- |
| ![T. rex ve Triceratops, Yıldız Düellosu’na hazırlanıyor](docs/oyun/duello.jpg) | ![T. rex, Yeşil Vadi’de halkalı hedeflerin yanında](docs/oyun/kontroller.jpg) |

### Serbest gezide hedef kırma

**Serbest gez** seçeneğine dokun. Yakındaki halkalı hedefi **Saldır** ile kır. T. rex kükrer, Pteranodon kanatlarıyla rüzgâr oluşturur. Sonraki hedefe gitmek için bir halkaya ya da ekranın üstündeki **0/3** sayacına dokun. Üç hedef kırınca özel yeteneğin yeniden hazır olur. Hedefler bir süre sonra geri gelir.

Yakındaki bir hayvana dokunursan bilgi kartı açılır. Aynı ortamda yaşıyorsanız karttaki **Düello** düğmesiyle onu oyuna çağırabilirsin. Sadece halkalı hedefler kırılır. Hayvanlar zarar görmez.

### Beslenme, uyku ve hareket

- Sol taraftaki **Yemek** düğmesini dene. T. rex et, Brachiosaurus ve Triceratops yaprak, diğer üç tür balık yer. **Su** ile su içebilirsin.
- **Uyku** ile gece olur. Dinozorun gözlerini kapatıp dinlenir. **Uyan** ile aynı yerde güne dön. Üç gösterge doluyken yeteneğin %50 daha hızlı yenilenir. İstersen molasız da oynayabilirsin.
- **Koş** ile T. rex ve Triceratops koşar. Sol çubukla yön ver. **Yürü** ile yavaşla. Brachiosaurus **Hızlan** ile adımlarını sıklaştırır.
- **Zıpla** ile T. rex havalanır. İri otçullar **Aş** ile engelin üstünden adım atar. Pteranodon **Yüksel**, deniz sürüngenleri **Dal** düğmesini kullanır.

### T. rex’in çenesine yakından bak

[Nefes alma, kükreme, yemek ve su içme hareketlerini izle · 10 saniye · 3,2 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/cene.mp4)

Dokuz türün de alt çenesi başın arkasına yakın bir eklemden döner. Dinlenirken ve uyurken ağız hafif aralık kalır. T. rex kükrerken alt çenesini genişçe açar. Çene yukarı kalktığında kısa alt dişler üst diş sırasının hemen iç tarafına yerleşir. Triceratops’un kıvrık üst gagası yerinde kalır, alt gagası çeneyle birlikte hareket eder.

**Yemek** ve **Su** düğmelerini dene. Yiyecek ve su damlası dinozorun ağzına doğru ilerler. **Daha az hareket** açıksa yiyecek ve su ağız önünde kalır.

| T. rex nefes alırken | T. rex kükrerken |
| --- | --- |
| ![T. rex’in hafif aralık çenesi](docs/oyun/nefes.jpg) | ![Kükreme sırasında açılan alt çene](docs/oyun/kukreme.jpg) |

<details>
<summary>Android 16’da güncelleme öncesi ve sonrası T. rex’i karşılaştır</summary>

İki görüntü de aynı Android 16 emülatöründe alındı. Yeni çenenin ve dişlerin yanında, deriyi mor gösteren renk kaymasının da düzeldiğini görebilirsin.

| 0.4.5 | 0.5.1 |
| --- | --- |
| ![Eski sürümde T. rex’in kapalı ağız çizgisi](docs/oyun/android-trex-045.png) | ![Yeni sürümde T. rex’in hareketli çenesi ve görünen dişleri](docs/oyun/android-trex-051.png) |

</details>

## Sürülerin izinde

![Yeşil Vadi’de T. rex bir Stegosaurus ailesini gözlüyor](docs/oyun/suru.jpg)

**Oyna → T. rex → Ada seç → Yeşil Vadi → Serbest gez** yolunu izle. Başlangıç noktasında durup şelaleye bak. Uzun boyunlu dinozorların ve Stegosaurus’un yürüdüğünü görebilirsin. Sürüler duruyorsa **Ayarlar → Daha az hareket** seçeneğini kapat.

Otlayan dinozorlar yanlarına yaklaştığında sana bakar, sonra yürümeye devam eder. Haritada dürbünle işaretli alanlarda yetişkinlerle yavrular birlikte dolaşır. Sen mola verdiğinde sana katılan arkadaşların da çevrede gezinir.

[Sürülerin yürüyüşünü izle · 17 saniye · sessiz · 3,9 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/v0.4.5-test/docs/oyun/hareket.mp4)

**Oyna → T. rex → Ada seç → Yeşil Vadi → Göreve başla** yolunu izle. Çiçekleri açtıktan sonra vadiyi çevreleyen patikalarda üç yeni görev seni bekliyor. Diğer dört adada da ilk görevi bitirince bu yolculuğa çıkabilirsin.

1. **İzleri takip et.** Karada ayak izlerini, uçarken tüyleri, yüzerken kabarcıkları ara. Sarı oka dokunursan hayvanın bir sonraki işarete doğru ilerler. Dilediğin an sol çubukla yönünü değiştir.
2. **Canlıları gözle.** Dürbün simgesine yaklaş ve sakince dur. Bir Stegosaurus ailesini otlarken veya bir Archelon yavrusunu yüzerken görebilirsin. Yakındaki hayvana dokunup onun hakkında kısa bir bilgi dinle.
3. **Yavruya yol göster.** Küçük yol arkadaşın seni takip eder. İşaretleri izleyip ailesinin yanına ulaş ve orada dur. Ardından adanın bulmacasına doğru yola devam et.

| Yavruyla yolculuk | Deniz kaplumbağası Archelon |
| --- | --- |
| ![Yavru, T. rex’in yanında ailesine doğru yürüyor](docs/oyun/yavru.jpg) | ![Plesiosaurus, Mercan Krallığı’nda Archelon ile karşılaşıyor](docs/oyun/archelon.jpg) |

Her adanın hikâyesinde **yaklaşık beş dakika** gezebilirsin. Seyahat süresi seçtiğin türe, zorluğa ve izlediğin yola göre değişir. Süre sınırı yok. Bulmacaları çözmek ya da sürüleri izlemek için istediğin kadar vakit ayırabilirsin.

**Serbest gez** ile açık adaları kendi hızında keşfet. Ekranın üstünden haritayı aç, bir dürbün seç ve **Yola çık** düğmesine dokun. **T. rex görevi** gibi tür görevleri üç duraklı kısa rozet oyunlarıdır. Serbest gezi ve rozet görevleri hikâyedeki ilerlemeni değiştirmez.

## T. rex ile ilk rozetin

![Yeşil Vadi’de T. rex koku alarak gizli ayak izlerini buluyor](docs/oyun/koku-izi.jpg)

1. **Oyna → T. rex → Ada seç → Yeşil Vadi → T. rex görevi** yolunu izle.
2. **Koku izi** düğmesine dokun. T. rex havayı koklayıp hızlanır. Yerdeki izler ve üç parmaklı ayak simgesi görünür.
3. İzin üstündeki simgeye dokun veya sol çubuğu sürükle. Kütükleri sağdaki yukarı okuyla aş. Koku etkinken ize yaklaş.
4. Üç izi bulup o adanın T. rex rozetini kazan. İstediğin zaman durabilir ve kaldığın izden devam edebilirsin.

## Türünü tanı

Seçim ekranında hayvanı parmağınla döndür. **Özellikler** bölümünde yaşadığı dönemi, besinini ve yaklaşık boyutunu öğren. **Boyları karşılaştır** ekranında başka bir türe dokunarak onun kartına geç. Değerler yetişkin örnekleri için yaklaşık ölçülerdir. Pteranodon için kanat açıklığı, diğerlerinde burun ile kuyruk ucu arasındaki uzunluk gösterilir.

| Tür | Özel yetenek | Rozet için üç kez yap |
| --- | --- | --- |
| T. rex | Koku izi | Koklayarak gizli ayak izlerini bul. |
| Brachiosaurus | Yüksek dal | Uzun boynunla yüksekteki yapraklara uzan. |
| Triceratops | Güçlü itiş | Yolu kapatan kütükleri it. |
| Pteranodon | Süzül | Hava akımıyla yükselip tüyleri yakala. |
| Plesiosaurus | Usta dalış | Dört yüzgecinle derindeki kabuklara dal. |
| Mosasaurus | Kuyruk gücü | Akıntıya karşı hızlanıp kabarcıkların arasından geç. |

| Tür seçimi | Özellikler |
| --- | --- |
| ![Altı hayvan ve T. rex’in canlı 3B modeli](docs/oyun/secim.jpg) | ![Tyrannosaurus rex özellikleri ve ada rozetleri](docs/oyun/ozellikler.jpg) |
| **Boy karşılaştırması** | **Ada haritası** |
| ![Türlerin uzunlukları ve kanat açıklığı](docs/oyun/boylar.jpg) | ![Yeşil Vadi’nin yolları, altı doğal durağı ve 16 gözlem alanı](docs/oyun/harita.jpg) |

Altı türden birini seçerek oynayabilirsin. Stegosaurus, Parasaurolophus ve dev deniz kaplumbağası Archelon ise adalarda karşılaşabileceğin üç yeni tür. Farklı dönemlerde yaşamış canlılar bu hayalî adalarda buluşur. Pteranodon uçan bir sürüngendir. Plesiosaurus ve Mosasaurus deniz sürüngenleridir. Tür yetenekleri oyun için yorumlanmıştır. **Kaşif defteri** bölümünde hayvanların özelliklerini dinleyebilir, renklerini ve kazandığın aksesuarları seçebilirsin.

| Sürüdeki Parasaurolophus | Stegosaurus’un bilgi kartı |
| --- | --- |
| ![T. rex, ibikli Parasaurolophus ve yavrusunu izliyor](docs/oyun/ibik.jpg) | ![Bir Stegosaurus ailesini gözlemleyince sesli bilgi kartı açılıyor](docs/oyun/gozlem.jpg) |

## Beş ada

Her adada 0.3.0 sürümünün yaklaşık **4,8 katı** büyüklüğünde bir alanı gezebilirsin. Kara ve hava aynı haritayı paylaşır. Su altında ayrı bir harita bulunur. Her haritada altı doğal durak ve dürbünle işaretli 16 gözlem alanı var. Beş adada toplam **220 yer** keşfedebilir, 30 tür rozeti toplayabilirsin.

Haritadan bir yer seçip **Yönü göster** düğmesiyle yolu kendin bulabilir veya **Yola çık** ile oraya ilerleyebilirsin. Daha önce gördüğün yerlere **Hemen dön** ile ulaşabilirsin.

| Ada | Kaşif gezisi | Bulmaca |
| --- | --- | --- |
| Yeşil Vadi | 4 dk 57 sn | Kartlardaki fosil eşlerini bul ve adlarını dinle. |
| Gökkuşağı Dağları | 4 dk 55 sn | Renk ve şekil örüntüsünü tamamla. |
| Mercan Krallığı | 4 dk 54 sn | İncileri say, üst seviyelerde toplama ve çıkarma yap. |
| Işıltılı Orman | 4 dk 53 sn | Mantarların ışık ve ses sırasını hatırlayıp tekrarla. |
| Dino Festivali | 5 dk 00 sn | Kanalları döndürerek ağaca su ulaştır, ardından kendi melodini çal. |

Gezi süreleri, 4:3 tablet düzeninde altı türle yapılan otomatik denemelerin yaklaşık ortalamalarıdır. Bulmaca süreleri hariçtir.

| Yeşil Vadi | Gökkuşağı Dağları |
| --- | --- |
| ![Brachiosaurus şelale yakınında çiçek arıyor](docs/oyun/vadi.jpg) | ![Pteranodon dağların üzerinde tüy topluyor](docs/oyun/daglar.jpg) |
| **Mercan Krallığı** | **Işıltılı Orman** |
| ![Plesiosaurus mercanların arasında deniz kabuğu arıyor](docs/oyun/mercan.jpg) | ![T. rex ormanda ateş böceğini takip ediyor](docs/oyun/orman.jpg) |
| **Dino Festivali** | **Yeşil Vadi’nin sualtı dünyası** |
| ![Triceratops renkli tüyler arıyor](docs/oyun/festival.jpg) | ![Mosasaurus mercanların arasında yüzüyor](docs/oyun/mosasaurus.jpg) |

## Kontroller ve zorluk

- **Hareket** için sol çubuğu sürükle ya da gitmek istediğin yere dokun. Ekranı kaydırarak etrafa bak. Pusula kamerayı düzeltir.
- **Ok** karada engelleri aşmanı sağlar. Uçarken yükselmek veya yüzerken dalmak için basılı tut. Normal yüksekliğe dönmek için bırak.
- **Sarı yetenek düğmesi** seçtiğin hayvana özeldir. **Yıldız** ayrıca yol ipucu verir. Yetenek ve ipucu birbirinden bağımsız yenilenir.
- **Görev başlığına** dokunarak yönergeyi yeniden dinle. Bir arkadaşın sana alışması için işaretini bulup yanında hareketsiz bekle.
- **Minik** daha az hedef, geniş toplama alanı ve sürekli yol yardımı sunar. İlk açılışta seçili olan **Kaşif** seviyesinde üstteki simgenin eşini ara ve yüksekliği ayarla. **Usta** daha uzun bulmacalar, hareketli hedefler, dar toplama alanları ve daha kısa ipuçları sunar.

## Çocuklar ve aileler

- Hikâyede süre sınırı yoktur. Parkurda kendi süreni geçmeye çalışırsın. Tek kişilik düelloda süre dolunca yıldızı rakip alır. İki kişilik düelloda kimse doğru hamleyi yapmazsa tur puansız biter. Can kaybı ve yaralanma yoktur.
- Oyun internet veya kamera izni istemez. Reklam, hesap, satın alma veya analiz hizmeti içermez. **Fotoğraf** yalnızca oyundaki sahneyi kaydeder. Albüm uygulamanın kendi klasöründe tür başına bir fotoğraf saklar. Toplamda en çok dokuz JPEG saklanır. Hayvan sesleri oyun için tasarlandı.
- Her zorluğun ayrı hikâye kaydı vardır. Rozetler, keşifler ve aksesuarlar ortaktır. Kayıtlar cihazda saklanır. Uygulamayı silersen yerel kayıtlar da silinebilir.
- **Ayarlar → Daha az hareket** açıkken çevredeki sürüler ve zaman döngüsü durur. Çantadan günün saatini ve havayı seçebilirsin. Sürüleri yürürken ve yüzerken görmek için bu ayarı kapatıp oyuna dön. Sesleri ve Türkçe anlatımı da buradan ayarlayabilirsin.

## Kaynaktan çalıştırma

Projeyi **Godot 4.7.2 Standard** ile aç. `project.godot` dosyasını içe aktar ve F5’e bas. 3B modeller, animasyonlar ve adalar Godot içinde oluşturulur. Masaüstünde yön tuşları veya WASD ile hareket et. Boşluk sağdaki oku, E yeteneği, Q yıldızı, M ada haritasını, C pusulayı ve Esc geri düğmesini çalıştırır.

Gezide **F** ile saldır, **Shift** ile yürüyüş hızını değiştir. **1**, **2** ve **3** sırasıyla yemek, su ve uyku içindir. Düelloda **Enter** ile başla, **F** ile saldır ve **Boşluk** ile korun. İki kişilik düelloda soldaki oyuncu **A** ile saldırır ve **S** ile korunur. Sağdaki oyuncu **L** ile saldırır ve **K** ile korunur.

Bash ve `godot` komutu olan bir ortamda testleri çalıştırabilirsin.

```bash
./tools/check.sh
```

`DINO_SIZE=1920x1200 DINO_SEED=528921 ./tools/check.sh` ile farklı ekran ölçüsü ve görev yerleşimi seçilebilir. Testler oyuncunun kayıt dosyasına yazmaz.

| Test | Kapsam |
| --- | --- |
| `tests/interaction.gd` | Tür seçimi, çoklu dokunma, harita, bulmacalar, sahnede yürüyen yavru ve yetişkin, bacak hareketleri ve duraklatma |
| `tests/actions.gd` | Dokuz türün çene ve ağız yüzeyleri, renk kanalları, beslenme, uyku, koşu, zıplama, hedefler, davetler ve altı oynanabilir türle 36 düello turu |
| `tests/partners.gd` | İki oyuncunun aynı anda dokunması, tek yanıt, yanlış hamle, beraberlik ve tur sonu |
| `tests/outdoors.gd` | Çanta kartları, türe göre hava ve ışık, iz kaydı, sesler, göz hizasından bakış, yavru bakımı, fosiller, kayıtların yeniden açılması ve üç farklı fotoğraf oranında başlıkların görünmesi |
| `tests/treks.gd` | Altı tür, beş ada ve üç zorlukta 90 parkur, 90 gece rotası ve 90 yuva yolculuğu |
| `tests/exploration.gd` | Eski kayıtlar, haritalar, tüm sürülerin yakından gözlenmesi, engellerden uzak yürüyüş yolları, yol arkadaşları ve üç yaşam alanı |
| `tests/trials.gd` | Altı türün beş adada üç zorlukta oynanan özel görevleri |
| `tests/playthrough.gd` | Altı tür, beş ada ve üç zorlukta dokunarak ilerleme, gezi süresi, bulmacalar ve kayıtlar |

`tests/playthrough.gd` menülerde ve bulmacalarda geçen süreyi dışarıda bırakır. Hareket ve kısa gözlem anları oyun içinde ölçülür. 1920×1200 çözünürlükte, `DINO_SEED=528921` ile her zorlukta 30 rotanın ortalaması Minik’te 4 dakika 46 saniye, Kaşif’te 4 dakika 56 saniye, Usta’da 5 dakika 11 saniye oldu. Bunlar otomatik test sonuçlarıdır. Çocuklar kendi hızlarında oynayabilir.

Yemek, su, uyku ve hareket kontrollerinin testi 832×520, 1024×768, 1280×720, 1920×1200 ve 2400×1080 ekran ölçülerinde çalıştırıldı. Her ölçüde 763 kontrol tamamlandı. Aynı beş ölçüde Keşif çantasının 848 kontrolü ve iki kişilik düellonun 63 kontrolü de geçti. İsteğe bağlı `godot --headless --script tests/navigation.gd` testi her tür ve ada için başlangıçtan ve daha önce keşfedilmiş her noktadan haritadaki diğer noktalara gitmeyi dener. 14.520 rotanın tamamı bu testi geçti.

Grafik ekranı olan bir bilgisayarda `tests/photos.gd` gerçek oyun görüntüsünün albüme yazılmasını, dosyaları yeniden açmayı ve aynı türe ait fotoğrafın yenilenmesini sınar. `tests/kit_screens.gd` etkinliklerin ekran görüntülerini oluşturur.

```bash
godot --resolution 1280x800 --disable-vsync --fixed-fps 30 --script tests/photos.gd
SHOTS="$PWD/build/canta" DINO_JPEG=1 godot --resolution 1280x800 --disable-vsync --fixed-fps 30 --script tests/kit_screens.gd
SHOTS="$PWD/build/oyun" godot --resolution 1280x800 --script tests/capture.gd
SHOTS="$PWD/build/suru" DINO_JPEG=1 godot --resolution 1440x900 --fixed-fps 36 --script tests/herds.gd
SHOTS="$PWD/build/bulmaca" godot --resolution 1280x800 --script tests/screens.gd
```

Keşif çantası, T. rex’in yakın planı ve Yıldız Düellosu videoları oyunun masaüstü sürümünde Godot’un film kipiyle kaydedildi. Yakın planda kamera başı izler ve düğmeler gizlenir. Geçici bir profille aynı sahneleri çekmek ve telefon için sıkıştırmak istersen Godot ve FFmpeg kullanabilirsin.

```bash
mkdir -p build
godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/cene.avi --script tests/jaw_clip.gd
godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/duello.avi --script tests/field_clip.gd
godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/canta.avi --script tests/kit_clip.gd
for ad in cene duello canta; do
  ses=0dB
  if [ "$ad" = cene ]; then ses=10dB; fi
  ffmpeg -i "build/$ad.avi" -map 0:v -map 0:a -c:v libx264 -preset slow -crf 20 -maxrate 2320k -bufsize 3600k -g 48 \
    -vf "scale=1024:-2:flags=lanczos:in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p" \
    -color_primaries bt709 -color_trc bt709 -colorspace bt709 -af "volume=$ses" -c:a aac -b:a 112k -ar 48000 -movflags +faststart "build/$ad.mp4"
done
```

Keşif videosundaki dört sahneyi kaydetmek için Godot ve FFmpeg kullanabilirsin. Her sahne geçici bir kayıttan başlar. Hareketleri oyunun kendi denetimleri ve animasyonları üretir.

```bash
SHOTS="$PWD/build/video" godot --resolution 1152x720 --fixed-fps 24 --disable-vsync --script tests/footage.gd
ffmpeg -framerate 24 -i "build/video/%05d.jpg" -frames:v 360 -an -c:v libx264 -preset slow -crf 21 -maxrate 4400k -bufsize 6400k \
  -vf "scale=1024:640:flags=lanczos:in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p" \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -movflags +faststart build/kesif.mp4
```

### Android derlemesi

Bu sürüm OpenJDK 21 (javac dahil), Android SDK Platform 36, Build Tools 36.1.0 ve Python 3 ile derlendi. Godot 4.7.2 için dışa aktarma şablonlarını `android_source.zip` ile birlikte kur. Godot editör ayarlarından JDK ve Android SDK dizinlerini tanımla. `ANDROID_HOME` değişkenini SDK dizinine ayarla. İlk derlemede betik Godot’un Android şablonunu kurar ve Gradle gerekli bağımlılıkları indirir.

```bash
./tools/build-android.sh debug
```

Betik `build/` dizinine genel, ARM64 ve iki ARM mimarisini de içeren tablet APK’larını yazar. `tools/export-tablet.py` iki ARM paketini dahili depolamaya kurulacak şekilde üretir. ARM64 sürümünde `tools/android-arm64/` içindeki geçici Gradle kaynaklarıyla doğrudan başlatılabilen bir Android etkinliği, uygulama adı ve tek bir WebP simgesi tanımlar. Önceki sürümün başlatıcı bileşeninin adı korunur. Derleme bitince betik Godot şablonunu geri yükler.

Yayın paketleri v1, v2 ve v3 imzalarını taşır. `tools/verify-android.py` başlatıcıyı, imzaları, hizalamayı, işlemci mimarilerini ve sağlayıcı adreslerini denetler. Ayrıca oyun dosyalarını ve ARM64 kitaplıklarını genel paketle karşılaştırır.

İmzalı sürüm için `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` ve `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` ortam değişkenlerini özel olarak ayarla ve `./tools/build-android.sh release` komutunu çalıştır. İmzalama anahtarlarını deponun dışında tut. Uygulama kimliği `com.iozcelik.dinodunyasi.kesif` olarak ayarlandı.

### Tek dosyalı tarayıcı denemesi

Android kurulumundan bağımsız olarak aynı beş adayı tarayıcıda deneyebilirsin. Godot 4.7.2 için Web dışa aktarma şablonu ve Python 3 gerekir.

```bash
mkdir -p build/web
godot --headless --editor --import
godot --headless --export-release Web build/web/index.html
python3 tools/package-web.py
```

`build/portable/Dino-Kesif-web.zip` içindeki **Dino-Kesif.html** dosyasını çıkar. Tableti yatay çevirip dosyayı güncel bir tarayıcıda aç ve **Tam ekranda oyna** düğmesine dokun. Görseller, oyun motoru ve sesler HTML dosyasının içindedir. Tarayıcı ve Android uygulaması ayrı kayıtlar kullanır.

WebGL 2 ve güvenli tarayıcı ortamı gerekir. Bazı Android dosya görüntüleyicileri yerel HTML dosyasının çalışmasına izin vermeyebilir. Geliştirme sırasında `python3 -m http.server 8000 --bind 127.0.0.1 --directory build/portable` ile aynı bilgisayarda `http://127.0.0.1:8000/Dino-Kesif.html` adresini kullanabilirsin.

### Dosyalar ve kaynaklar

- `game/friend.gd`, `game/rex.gd` ve `game/skin.gd` hayvanların geometrisini ve hareketlerini üretir. `game/instinct.gd` ile `game/trial.gd` tür yeteneklerini ve rozet görevlerini yönetir.
- `game/mandible.gd` alt çeneyi ve ağız içini oluşturur. `game/gesture.gd` beslenme, dinlenme ve türlere özgü hareketleri canlandırır.
- `game/clay.gd` ve `game/relief.gd` dört renk kanalını `CUSTOM0` üzerinden aktarır. Android 16 emülatöründe ARM64 çevirisiyle standart 8 bit renk paketlemesi sırasında kırmızı ile yeşil, mavi ile alfa kanallarına da kopyalanıyordu. Yeni aktarımda sekiz renk örneği masaüstündeki sonuçla eşleşti.
- `game/field_controls.gd`, `game/care.gd`, `game/nap.gd` ve `game/target_practice.gd` gezideki molaları ve hedefleri yönetir. `game/duel.gd` ve `game/duel_hud.gd` karşılaşmaları yürütür.
- `game/atlas.gd`, `game/relief.gd`, `game/vegetation.gd` ve `game/sites.gd` adaları oluşturur. `game/trails.gd` ile `game/field_map.gd` rotaları ve keşif noktalarını yönetir.
- `game/wilds.gd` rotaları planlar. `game/reserve.gd`, `game/visitors.gd` ve `game/rig.gd` adalardaki hayvanları ve hareketlerini oluşturur. `game/journey.gd` gözlemleri ve yavrunun yolculuğunu yönetir.
- `game/backpack.gd` çantayı, `game/fieldkit.gd` etkinlikleri ve `game/climate.gd` hava koşullarını yönetir. `game/companion.gd` yavruları, `game/outings.gd` rotaları ve `game/excavation.gd` kazı masasını oluşturur. `game/safari.gd` fotoğrafları çeker. `game/collection.gd` albümü ve keşif ilerlemesini saklar.
- `game/expedition.gd`, `game/route.gd` ve `game/hud.gd` hareketi, görevleri ve dokunmatik kontrolleri yönetir. `game/profile.gd` ilerlemeyi kaydeder.
- Sesler projeye dahildir. `tools/foley.py` ortam ve hareket seslerini yeniden üretir. Bu araç için Python 3, NumPy, SciPy ve FFmpeg gerekir. Türkçe yönergeler sentezlenmiş seslerdir. Kapak, simge ve doku görselleri bu proje için üretildi.
- [Godot ve bileşenlerinin lisansları](art/Godot-COPYRIGHT.txt), [Nunito](art/fonts/OFL.txt) ve [Barlow Condensed](art/fonts/OFL-BarlowCondensed.txt) yazı tipi lisansları APK’ya dahildir.
- İmzalı `build/Dino-Kesif-ARM64.apk` dosyası [android-0.6.1](https://github.com/iozcelik/DinoGame/tree/android-0.6.1) dalında `Dino61.apk` adıyla yayımlanır. SHA-256 değeri `c0d2c22bd8f658addda14c79130b70f9d3750482650bdd90753dec2b3847fab1`.
