# Dino Dünyası · Doğanın İzinde

5–10 yaş için Türkçe, çevrimdışı bir 3B keşif oyunu. **Sonsuz Dünya**’da bir yavruya ad ver ve onunla dilediğin kadar gez. T. rex ile iz sür, Pteranodon ile dağlardan süzül veya Plesiosaurus ile mercanlara dal. **Oyna** düğmesiyle beş adanın hikâyesine de devam edebilirsin.

## Android için Dino Keşif 0.9.0

**[Dino90.apk dosyasını indir · ARM64 · 65,2 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/ced569a5d5fe74915f18fc6db6fc455159e04b2f/Dino90.apk)**

[Sonsuz Dünya’yı izle · 1 dk 3 sn](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/sonsuz-dunya.mp4) · [Sonsuz Dünya rehberi](docs/sonsuz-dunya.md)

[Türkçe anlatımı dinle](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/turkce.mp3) · [Hamleleri ve düelloyu izle · 1 dk 2 sn](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/hamleler.mp4) · [54 türün yetenekleri](docs/hamleler.md) · [Android kurulum yardımı](tools/android-check/README.md) · [Sürüm notları](https://github.com/iozcelik/DinoGame/releases/tag/v0.9.0-test)

1. Bir yetişkinin yardımıyla bağlantıyı tablette aç ve **Dino90.apk** dosyasının inmesini bekle. Tek dosya yeterli.
2. Chrome ile indirdiysen **Chrome → ⋮ → İndirilenler → Dino90.apk** yolunu izle. Dosyayı **Dosyalarım → Dahili depolama → Download** klasöründen de açabilirsin.
3. **Dino Keşif** için **Yükle** veya önceki sürüm kuruluysa **Güncelle** seçeneğine dokun. Kurulum tamamlanınca **Aç** düğmesini seç.

**Oyunu silmeden güncelle.** Kaldırırsan cihazdaki kayıtlar silinebilir. 0.9.0, 0.8.0 ile aynı uygulama kimliğini ve imza anahtarını kullanır. Hikâye, rozet, yuva, parkur ve albüm kayıtlarını, Diopedia yıldızlarını ve okunan kartları korur.

0.3.0 kaydında adanın ilk görevini geçtiysen **Devam et** seni kaldığın aşamaya götürür. Yeni rotayı görmek için adayı bitirip **Tekrar oyna** seçeneğine dokun. İlk sürüm [Dino Dünyası 0.1.0](https://github.com/iozcelik/DinoGame/releases/tag/v0.1.0-test) ayrı bir uygulamadır ve kayıtları o uygulamada kalır.

**Dosyaya dokunduğunda hemen ayrıştırma hatası alırsan** dahili depolamadaki boş alanı kontrol et. İmzalı `Dino90.apk` tam olarak **65.219.431 bayt** (62,2 MiB). Aynı dosyayı bir kez de yukarıdaki diğer yoldan açmayı dene. Güvenlik korumalarını kapatma. [Uygulama kurmadan kontrol etme rehberi](tools/android-check/README.md) dosya erişimi, içerik ve kurulum alanıyla ilgili hataları ayırt etmene yardımcı olur.

Bu deneme sürümü Android 7 ve üzeri, OpenGL ES 3.0 destekli **64 bit ARM** cihazlar içindir. Galaxy Tab A9+’ta önceki 0.8.0 sürümünün çalıştığı doğrulandı. [Android 16 emülatöründe 0.9.0’a güncellemeyi ve Sonsuz Dünya’ya girişi denedik](docs/sonsuz-dunya.md#android-16-denemesi). 0.9.0 için fiziksel tabletteki hız ve uyumluluk henüz ölçülmedi.

<details>
<summary>Önceki sürüm 0.6.1’in Android 16 ve albüm denemeleri</summary>

GitHub’dan indirilen `Dino61.apk` iki Android 16 emülatöründe sınandı. İki emülatör de x86_64 üzerinde ARM64 çevirisi kullandı. Her iki güncellemede de uygulamanın kimliği ve veri dizinleri korundu.

- **Dosyalar uygulaması** üzerinden 0.4.3’ten 0.6.0’a, ardından 0.6.1’e [güncelleme tamamlandı](docs/oyun/android-kurulum-061.png). Android’in kurduğu APK ile indirilen dosya bayt bayt aynıydı.
- **İkinci emülatörde** 0.5.1’den 0.6.0’a, ardından 0.6.1’e geçildi. 0.6.0’da Yeşil Vadi’de çekilen Stegosaurus fotoğrafı, güncellemeden ve yeniden başlatmadan sonra [Keşif çantası](docs/oyun/android-canta-061.png) içindeki [albümde](docs/oyun/android-album-061.png) açıldı. Yatay ekranda (832 × 520) hem türün hem adanın adı çerçevenin üstünde okunuyor.

İkinci emülatörde bir Android sistem hizmeti zaman aşımına uğrayınca emülatör yeniden başlatıldı. Oyun açılana kadar sistem arayüzü ve oyun için “yanıt vermiyor” uyarıları görüldü. Bu deneme fiziksel tabletteki hızı veya kurulum sonucunu göstermez.

</details>

32 bit ARM cihazlar için [önceki 0.4.3 sürümü](https://github.com/iozcelik/DinoGame/releases/tag/v0.4.3-test) kullanılabilir. [Dino Kontrol](tools/android-check/README.md) yalnızca eski `Dino43.apk` dosyasını karşılaştıran isteğe bağlı bir araçtır. Oyun için gerekli değildir.

## Sonsuz Dünya

![Taş kemerin önünde bir T. rex yavrusu ve yürüyen Triceratops ailesi](docs/oyun/sonsuz-kemer.webp)

1. **Sonsuz Dünya → T. rex → Başla** yolunu izle. Yumurtaya üç kez dokun. Adını seçip **Keşfe başla** de.
2. Sarı oka dokunarak ilk kemere git. Çevrendeki hayvanlara dokun. Gördüğün türler **Diopedia → Gördüklerim** listene eklenir.
3. Sol üstte yavrunun adına dokun. Yemek, su ve uyku işaretlerini tamamla. Bir damga ve 300 metreyle genç, üç damga ve toplam 1.500 metreyle yetişkin olursun. Gençken üç bakım işini yeniden yap.
4. **Dinozorum → Macera** bölümünde **Kaybolan Nehir** ile suyun yolunu aç. Yavruyu ailesine götür, kehribar hedefleri kır ve sürüye seslen. Bitirdiğin maceraların ardından yeni rotalar gelir.

| Adını ve büyümeni gör | Üç sevdiğin yeri işaretle |
| --- | --- |
| ![Yavrunun özellikleri ve altı damga](docs/oyun/sonsuz-defter.webp) | ![Çevrendeki noktalar ve yuvaya dönüş](docs/oyun/sonsuz-harita.webp) |

İlerledikçe önünde yeni bölgeler açılır. Her tür için ayrı bir yavru, büyüme kaydı, üç yer işareti ve son konum saklanır. Aynı türü seçip **Devam et** düğmesine dokunarak gezine geri dönebilirsin. [Altı damganın ipuçları ve aileler için rehber](docs/sonsuz-dunya.md)

## Her türün kendi yeteneği ve saldırısı var

**Diopedia → T. rex → Yetenek ve saldırı** yolunu izle. Üstteki **Dene** ile koku izini, alttaki **Dene** ile kükremenin hedefine gidişini gör. **Dinle** ile iki hareketi Türkçe dinle. Oklarla başka bir canlıya geçince aynı sekme açık kalır. Tür seçerken saldırı adına dokunarak da buraya gelebilirsin. Diopedia aramasına `kükreme`, `dort tuy` veya `topuz` yazarak bir hayvanı hamlesiyle bulabilirsin.

| Gür kükreme | Dört tüy |
| --- | --- |
| ![T. rex’in kükremesi üç halkayla hedefe gidiyor](docs/oyun/kukreme.png) | ![Microraptor’un kanat ve bacak tüyleri süzülüyor](docs/oyun/dort-tuy.png) |

- **Sarı yetenek düğmesi** gezide kullanılır. Velociraptor zıplarken havada yön değiştirebilir. Spinosaurus su çubuğunu doldurup hızlanır. Ankylosaurus kütükleri iterek gücünün süresini uzatır.
- **Saldır** ile serbest gezide kehribar hedefleri kırabilir, düelloda yıldız kazanabilirsin. Hareketler oyun için tasarlandı. Hayvanlar yaralanmaz. [54 türün özel gücünü ve hamlesini karşılaştır.](docs/hamleler.md)
- Kısa oyun yönlendirmeleri ve Diopedia anlatımı için iki farklı yapay Türkçe ses kullanılıyor. 407 ses dosyası çevrimdışı çalışır. **Ayarlar → Türkçe anlatım** kapalıyken de kartı **Dinle** ile okutabilirsin. **Daha az hareket** açıkken önizleme, hamleyi sabit bir duruşla gösterir.

## Diopedia

**Ana ekran → Diopedia** ile **50 dinozor** ve **4 başka tarih öncesi sürüngen** hakkında bilgi edinebilirsin. 54 türün tamamı oynanabilir. Tüm kartlar Türkçe ve çevrimdışı çalışır.

![Diopedia’da T. rex, Spinosaurus, Ankylosaurus, Microraptor, Amargasaurus ve Styracosaurus](docs/oyun/diopedia.png)

1. Bir karta dokun. Hayvanı parmağınla çevir, özelliğini oku veya **Dinle** ile anlatımı başlat. **Sesini duy** oyundaki sesini çalar.
2. **Boy cetveli** ile yan yana görmek istediğin iki canlıyı aynı ölçekte karşılaştır. Microraptor ile Argentinosaurus arasında kaç metre fark var?
3. **Hangisi?** oyununda ipucunu dinleyip üç resim arasından doğru canlıyı bul. Dilediğin kadar deneyebilirsin.
4. **Yıldız ekle** ile sevdiğin türleri işaretle. **Birlikte oyna** ile doğrudan ada seçimine geç. Gezi sırasında çantadan bir kart açarsan yakındaki ailenin yönünü bulabilirsin.

| Spinosaurus | Boy cetveli |
| --- | --- |
| ![Spinosaurus’un yelkeni, besini, uzunluğu ve dönem bilgileri](docs/oyun/spinosaurus.png) | ![Microraptor ile Argentinosaurus’un uzunlukları](docs/oyun/boy-cetveli.png) |

[Hangi dinozoru hangi adada bulabilirim?](docs/diopedia.md) · [0.7.0 sürümünün eski seslerle kaydedilmiş Diopedia ve gezi videosunda](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/diopedia.mp4) 00:08’de Spinosaurus’u dinle, 00:31’de cetveli, 00:38’de **Hangisi?** oyununu dene. 00:48’de Yeşil Vadi’ye, 00:59’da Işıltılı Orman’a geçiliyor.

## Keşif çantası

**Oyna → T. rex → Ada seç → Yeşil Vadi → Serbest gez** yolunu izle. Sol üstteki **Keşif çantası** düğmesine dokunup resimlerden birini seç. Örneğin **Yuvam → Başla** ile yavruya bir yuva hazırlayabilirsin. Açtığın her adada 54 canlının da çantası var.

![Keşif çantasındaki on resimli etkinlik, Diopedia, albüm ve müze](docs/oyun/canta-diopedia.png)

**Tablette fotoğrafı büyütmek için** çantadan **Albüm**’ü aç ve çektiğin fotoğrafa dokun. Hayvanın ve adanın adı fotoğrafın üstünde ayrı bir satırda kalır. Farklı ekran oranlarında da fotoğrafın tamamını görebilirsin.

[Oynanış videosunda](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/canta.mp4) 00:19’da fotoğraf çekimini, 00:25’te fosil kazısını, 00:32’de yumurtadan çıkan yavruyu ve 00:47’de iki kişilik düelloyu görebilirsin.

| Etkinlik | Nasıl oynanır? |
| --- | --- |
| **Gece keşfi** | Karada ve havada ateş böceklerini, denizde parlayan denizanalarını takip et. Adaya göre ilerlemen kaydedilir. |
| **Hava** | Gündüzü, gün batımını veya geceyi seç. Yağmurda koşmayı ve siste yol bulmayı dene. Denizde **Akıntı** kartını seç. Akıntıyla aynı yönde yüzünce hızlanırsın. |
| **İz bırak** | **Başla** düğmesine dokun. Biraz ilerle, ardından **Geri dön** düğmesine dokun. Karada ayak izlerini, uçarken tüyleri, suda kabarcıkları takip et. En uzun dönüş mesafeni çantada görebilirsin. |
| **Seslen** | Yakındaki hayvanların yanıtlarını dinle. Daha fazla tür için yeni sürülerin yanına git. 54 türe ait oyun seslerini **Albüm** içindeki hoparlörlerden yeniden dinleyebilirsin. |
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

[Videoda 00:25’ten itibaren T. rex ile Ankylosaurus’un düellosunu izleyebilirsin.](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/hamleler.mp4) Aşağıdaki iki görüntü Android 16 emülatöründen alındı.

| Yıldız Düellosu | Serbest gezi |
| --- | --- |
| ![T. rex’in Gür kükreme hamlesi Triceratops’un önüne ulaşıyor](docs/oyun/android80-duello.png) | ![T. rex, Yeşil Vadi’de Saklı Şelale’ye giden izleri buluyor](docs/oyun/android80-koku.png) |

### Serbest gezide hedef kırma

**Serbest gez** seçeneğine dokun. Yakındaki halkalı hedefi **Saldır** ile kır. T. rex kükrer, Pteranodon kanatlarıyla rüzgâr oluşturur. Sonraki hedefe gitmek için bir halkaya ya da ekranın üstündeki **0/3** sayacına dokun. Üç hedef kırınca özel yeteneğin yeniden hazır olur. Hedefler bir süre sonra geri gelir.

Yakındaki bir hayvana dokunursan bilgi kartı açılır. Aynı ortamda yaşıyorsanız karttaki **Düello** düğmesiyle onu oyuna çağırabilirsin. Sadece halkalı hedefler kırılır. Hayvanlar zarar görmez.

### Beslenme, uyku ve hareket

- Sol taraftaki **Yemek** düğmesini dene. T. rex et, Brachiosaurus yaprak, Spinosaurus balık yer. **Su** ile su içebilirsin.
- **Uyku** ile gece olur. Dinozorun gözlerini kapatıp dinlenir. **Uyan** ile aynı yerde güne dön. Üç gösterge doluyken yeteneğin %50 daha hızlı yenilenir. İstersen molasız da oynayabilirsin.
- **Koş** ile T. rex, Velociraptor ve Triceratops gibi türler koşar. Sol çubukla yön ver. **Yürü** ile yavaşla. Brachiosaurus **Hızlan** ile adımlarını sıklaştırır.
- **Zıpla** ile T. rex havalanır. İri otçullar **Aş** ile engelin üstünden adım atar. Pteranodon ve Microraptor **Yüksel**, deniz sürüngenleri **Dal** düğmesini kullanır.

### T. rex’in çenesine yakından bak

[Nefes alma, kükreme, yemek ve su içme hareketlerini izle · 10 saniye · 3,2 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/cene.mp4)

Her türün alt çenesi başın arkasına yakın bir eklemden döner. Dinlenirken ve uyurken ağız hafif aralık kalır. T. rex kükrerken alt çenesini genişçe açar. Çene yukarı kalktığında kısa alt dişler üst diş sırasının hemen iç tarafına yerleşir. Triceratops’un kıvrık üst gagası yerinde kalır, alt gagası çeneyle birlikte hareket eder.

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

Seçim ekranında oklarla dokuz sayfa arasında gezip hayvanı parmağınla döndür. Microraptor’u seçtiğinde **Dört tüy** düğmesine dokunarak hareketlerini deneyebilirsin. **Özellikler** bölümünden özel yeteneğini ve rozetlerini, **Diopedia** kartından besinini, yaşadığı dönemi ve fosillerinin bulunduğu yerlerden birini öğrenebilirsin. Boy cetveli Pteranodon için kanat açıklığını, diğer canlılar için uzunluğu gösterir. Ölçüler yaklaşıktır.

| Yetenek örneği | Özel yetenek | Rozet için üç kez yap |
| --- | --- | --- |
| T. rex | Koku izi | Koklayarak gizli ayak izlerini bul. |
| Brachiosaurus | Yüksek dal | Uzun boynunla yüksekteki yapraklara uzan. |
| Triceratops | Güçlü itiş | Yolu kapatan kütükleri it. |
| Pteranodon | Süzül | Hava akımıyla yükselip tüyleri yakala. |
| Plesiosaurus | Usta dalış | Dört yüzgecinle derindeki kabuklara dal. |
| Mosasaurus | Kuyruk gücü | Akıntıya karşı hızlanıp kabarcıkların arasından geç. |

| Tür seçimi | Yetenek ve saldırı |
| --- | --- |
| ![Tür seçiminin ikinci sayfasında Microraptor ve beş dinozor](docs/oyun/microraptor.png) | ![Pachycephalosaurus’un Kubbe atlayışı ve Kubbe sektirmesi](docs/oyun/pachycephalosaurus.png) |
| **Boy karşılaştırması** | **Ada haritası** |
| ![Dokuzuncu sayfadaki türlerin yaklaşık uzunlukları](docs/oyun/uzunluklar.png) | ![Yeşil Vadi’nin yolları, altı doğal durağı ve 16 gözlem alanı](docs/oyun/harita.jpg) |

54 türün her birinin kendi yeteneği, saldırısı, renkleri, ölçüleri ve rozet kaydı var. Altı farklı rozet görevi, hareket biçimine göre belirlenir. Farklı dönemlerde yaşamış canlılar bu hayalî adalarda buluşur. **Kaşif defteri** bölümünde renkleri ve kazandığın aksesuarları seçebilirsin.

| Sürüdeki Parasaurolophus | Stegosaurus’un bilgi kartı |
| --- | --- |
| ![T. rex, ibikli Parasaurolophus ve yavrusunu izliyor](docs/oyun/ibik.jpg) | ![Bir Stegosaurus ailesini gözlemleyince sesli bilgi kartı açılıyor](docs/oyun/gozlem.jpg) |

## Beş ada

Her adada 0.3.0 sürümünün yaklaşık **4,8 katı** büyüklüğünde bir alanı gezebilirsin. Kara ve hava aynı haritayı paylaşır. Su altında ayrı bir harita bulunur. Her haritada altı doğal durak ve dürbünle işaretli 16 gözlem alanı var. Beş adada toplam **220 yer** keşfedebilir, 30 tür rozeti toplayabilirsin.

Haritadan bir yer seçip **Yönü göster** düğmesiyle yolu kendin bulabilir veya **Yola çık** ile oraya ilerleyebilirsin. Daha önce gördüğün yerlere **Hemen dön** ile ulaşabilirsin.

| Ada | Kaşif gezisi | Bulmaca |
| --- | --- | --- |
| Yeşil Vadi | 4 dk 55 sn | Kartlardaki fosil eşlerini bul ve adlarını dinle. |
| Gökkuşağı Dağları | 4 dk 57 sn | Renk ve şekil örüntüsünü tamamla. |
| Mercan Krallığı | 4 dk 51 sn | İncileri say, üst seviyelerde toplama ve çıkarma yap. |
| Işıltılı Orman | 4 dk 52 sn | Mantarların ışık ve ses sırasını hatırlayıp tekrarla. |
| Dino Festivali | 4 dk 59 sn | Kanalları döndürerek ağaca su ulaştır, ardından kendi melodini çal. |

Bu süreler 1920×1200 tablet düzeninde Kaşif zorluğunda yapılan 270 otomatik gezinin ortalamalarıdır. Her adayı 54 türün tamamı dolaştı. Menü ve bulmaca süreleri hariçtir.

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
- Oyun internet veya kamera izni istemez. Reklam, hesap, satın alma veya analiz hizmeti içermez. **Fotoğraf** yalnızca oyundaki sahneyi kaydeder. Albüm uygulamanın kendi klasöründe tür başına bir fotoğraf saklar. Toplamda en çok 54 JPEG saklanır. Hayvan sesleri oyun için tasarlandı.
- Her zorluğun ayrı hikâye kaydı vardır. Rozetler, keşifler, Diopedia yıldızları ve aksesuarlar ortaktır. Kayıtlar cihazda saklanır. Uygulamayı silersen yerel kayıtlar da silinebilir.
- **Ayarlar → Daha az hareket** açıkken çevredeki sürüler ve zaman döngüsü durur. Çantadan günün saatini ve havayı seçebilirsin. Sürüleri yürürken ve yüzerken görmek için bu ayarı kapatıp oyuna dön. Sesleri ve Türkçe anlatımı da buradan ayarlayabilirsin.

## Kaynaktan çalıştırma

Projeyi **Godot 4.7.2 Standard** ile aç. `project.godot` dosyasını içe aktar ve F5’e bas. 3B modeller, animasyonlar ve adalar Godot içinde oluşturulur. Masaüstünde yön tuşları veya WASD ile hareket et. Boşluk sağdaki oku, E yeteneği, Q yıldızı, M ada haritasını, C pusulayı ve Esc geri düğmesini çalıştırır.

Gezide **F** ile saldır, **Shift** ile yürüyüş hızını değiştir. **1**, **2** ve **3** sırasıyla yemek, su ve uyku içindir. Düelloda **Enter** ile başla, **F** ile saldır ve **Boşluk** ile korun. İki kişilik düelloda soldaki oyuncu **A** ile saldırır ve **S** ile korunur. Sağdaki oyuncu **L** ile saldırır ve **K** ile korunur.

Bash ve `godot` komutu olan bir ortamda testleri çalıştırabilirsin.

```bash
./tools/check.sh
```

`DINO_SIZE=1920x1200 DINO_SEED=528921 ./tools/check.sh` ile ekran ölçüsü ve görev yerleşimi seçilebilir. Testler oyuncunun kayıt dosyasına yazmaz. Normal çalıştırmada Diopedia için 54 tür, ada gezilerinde ilk altı tür kullanılır. `DINO_LONG=1` Sonsuz Dünya maceralarını dokuz türle dener. Kesintisiz uzun yol testi için `godot --headless --fixed-fps 60 --script tests/horizon_distance.gd` komutunu çalıştırabilirsin. `DINO_ALL=1 ./tools/check.sh` ile hikâyeyi, özel görevleri, bakımı, düelloları ve çanta rotalarını 54 tür × 5 ada × 3 zorluk için çalıştırabilirsin.

| Test | Kapsam |
| --- | --- |
| `tests/horizon_ground.gd` | Karada ve suda komşu arazilerin yükseklik, yüzey normali, renk ve bölge sürekliliği |
| `tests/horizon.gd` | Eski kayıtla başlama, yumurta, Türkçe ad, büyüme, bakım, damgalar, Diopedia, işaretler, sürüler ve kayıt dönüşü |
| `tests/horizon_trek.gd` | Dört macera, adımlar, geri dönüş, yavrunun ailesi ve kalıcı su kaynağı. `DINO_LONG=1` ile daha fazla tür ve rota |
| `tests/horizon_roster.gd` | `DINO_ALL=1` ile tüm türler, uzak bölgelere geçiş, seçim değişimi ve 54 ayrı kayıt |
| `tests/horizon_distance.gd` | Ayrı çalıştırılan uzun gezi denemesi. Üç farklı ortamda 12 km’den uzak bir hedefe kesintisiz yolculuk |
| `tests/interaction.gd` | Tür seçimi, çoklu dokunma, harita, bulmacalar, sahnede yürüyen yavru ve yetişkin, bacak hareketleri ve duraklatma |
| `tests/diopedia.gd` | 54 kart, türlere göre model ve ses dosyaları, arama, yıldızlar, döndürme, cetvel, sorular, ada bağlantısı ve eski kayıtlar |
| `tests/speech.gd` | 407 kaydın tümünü oyun motoruyla açar, ses düzeyini ve boşlukları ölçer, verilen APK ile karşılaştırır. |
| `tests/signatures.gd` | 54 farklı etki birleşimi, gerçek yetenek sonuçları, saldırı duruşları, hedef yolları, ses sırası ve gösterimden çıkış |
| `tests/framing.gd` | Dört kart boyutunda 30.672 pozun ve görünen tüm efektlerin kadraja sığması |
| `tests/actions.gd` | 54 türün çene ve ağız yüzeyleri, renk kanalları, beslenme, uyku, koşu, zıplama, hedefler, davetler ve düellolar. `DINO_ALL=1` ile 324 düello turu |
| `tests/partners.gd` | İki oyuncunun aynı anda dokunması, tek yanıt, yanlış hamle, beraberlik ve tur sonu |
| `tests/outdoors.gd` | Çanta kartları, türe göre hava ve ışık, iz kaydı, sesler, göz hizasından bakış, yavru bakımı, fosiller, kayıtların yeniden açılması ve üç farklı fotoğraf oranında başlıkların görünmesi |
| `tests/treks.gd` | Beş adada üç zorlukta parkurlar, gece rotaları ve yuva yolculukları |
| `tests/exploration.gd` | Eski kayıtlar, haritalar, tüm sürülerin yakından gözlenmesi, engellerden uzak yürüyüş yolları, yol arkadaşları ve üç yaşam alanı |
| `tests/trials.gd` | Beş adada üç zorlukta oynanan özel görevler |
| `tests/playthrough.gd` | Beş ada ve üç zorlukta dokunarak ilerleme, gezi süresi, bulmacalar ve kayıtlar |

### Sonsuz Dünya denemeleri

```bash
DINO_ALL=1 DINO_LONG=1 DINO_SIZE=1920x1200 DINO_SEED=528921 ./tools/check.sh
godot --headless --fixed-fps 60 --script tests/horizon_distance.gd
```

0.9.0’da yönü baştan belirlenmiş üç kesintisiz yolculukta T. rex 12.997 m yürüdü, Pteranodon 13.403 m uçtu ve Plesiosaurus 13.332 m yüzdü. Oyun motorundaki bu denemede 767 kez arazi parçası değişti. Her geçişte konum, pusula ve kamera kontrol edildi. Görüş çevresinde aynı anda en fazla 20 arazi parçası ve 21 yabani hayvan ölçüldü. Her geziden sonra kaydedilen konum ve yol sayacı yeniden okundu.

- 54 tür için ayrı ayrı doğum, yetenek, hamle ve kayıt denendi. Uzun macera testinde 158 durak tamamlandı.
- APK’dan çıkarılan oyun dosyaları ve test betiğiyle 832×520, 1024×768, 1280×720, 1920×1200, 2400×1080 ve 3088×1440 yatay görünümlerinin her birinde 762 kontrol geçti. Bunlar bilgisayarda çalıştırılan oyun mantığı ve arayüz kontrolleridir. Cihazdaki kare hızını ölçmezler.

### Adalar, ses, harita ve fotoğraflar

0.9.0’da beş adanın tamamını 54 tür ve üç zorluk düzeyiyle sınadık. 810 parkur, 810 gece rotası, 810 yuva yolculuğu, 810 özel görev ve 324 düello turu tamamlandı.

`tests/playthrough.gd` süre ölçümünde menüleri ve bulmacaları dışarıda bırakır. Hareket ve kısa gözlem anlarını oyun içinde ölçer. 1920×1200 çözünürlükte `DINO_SEED=528921` ve `DINO_ALL=1` ile 810 gezi boyunca 5.832 aşama ve 12.501 yol noktası geçildi. Her zorlukta 270 gezinin ortalaması Minik’te 4 dakika 44 saniye, Kaşif’te 4 dakika 55 saniye, Usta’da 5 dakika 8 saniye oldu. Çocuklar kendi hızlarında oynayabilir.

İmzalı paketteki konuşmaları denetlemek için `godot --headless --script tests/speech.gd -- build/Dino-Kesif-ARM64.apk` çalıştır. APK yolunu ve önündeki `--` işaretini kaldırırsan yalnızca yerel kayıtları dinleme düzeyi açısından sınar. [Türkçe seslerin üretimi ve son ölçüm](docs/diopedia.md#türkçe-seslerin-üretimi) hakkında ayrıntıları okuyabilirsin.

Diopedia ve tür seçimi için 832×520, 1024×768, 1280×720, 1920×1200 ve 2400×1080 yatay ekranlarda metinlerin sığması ve düğmelerin ayrılması sınanır. `tests/skills_clip.gd` ile oyundan görüntü ve ses kaydetmek için `godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/hamleler.avi --script tests/skills_clip.gd` çalıştırılabilir.

Harita için isteğe bağlı `DINO_ALL=1 godot --headless --script tests/navigation.gd` testini çalıştırabilirsin. İlk altı türle her duraktan her hedefe gidilir. Diğer türlerle kamptan her durak ve aileye giden yollar sınanır. Bu denemede 19.800 rotanın tamamı geçildi.

Grafik ekranı olan bir bilgisayarda `tests/photos.gd` beş ada fotoğrafını ve üç Sonsuz Dünya fotoğrafını albüme kaydeder. Çekim iptalini, aynı türün fotoğrafını değiştirme onayını, konum bilgisini ve kayıt sonrası JPEG dosyalarını denetler. OpenGL ES 3.0 ile 832×520 ve 1920×1200 çözünürlüklerinin her birinde 61 kontrol tamamlandı. `tests/kit_screens.gd` etkinliklerin ekran görüntülerini oluşturur.

```bash
godot --resolution 1280x800 --disable-vsync --fixed-fps 30 --script tests/photos.gd
SHOTS="$PWD/build/canta" DINO_JPEG=1 godot --resolution 1280x800 --disable-vsync --fixed-fps 30 --script tests/kit_screens.gd
SHOTS="$PWD/build/oyun" godot --resolution 1280x800 --script tests/capture.gd
SHOTS="$PWD/build/suru" DINO_JPEG=1 godot --resolution 1440x900 --fixed-fps 36 --script tests/herds.gd
SHOTS="$PWD/build/bulmaca" godot --resolution 1280x800 --script tests/screens.gd
```

Sonsuz Dünya, hamleler, Diopedia, keşif çantası, T. rex’in yakın planı ve Yıldız Düellosu videoları oyunun masaüstü sürümünde Godot’un film kipiyle kaydedildi. Yakın planda kamera başı izler ve düğmeler gizlenir. Geçici bir profille aynı sahneleri çekmek ve telefon için sıkıştırmak istersen Godot ve FFmpeg kullanabilirsin.

```bash
mkdir -p build
godot --rendering-method gl_compatibility --fixed-fps 24 --disable-vsync \
  --write-movie "$PWD/build/diopedia.avi" --script tests/diopedia_clip.gd
godot --resolution 1280x720 --rendering-method gl_compatibility --fixed-fps 24 --disable-vsync \
  --write-movie "$PWD/build/sonsuz-dunya.avi" --script tests/horizon_clip.gd
ffmpeg -i build/sonsuz-dunya.avi -map 0:v:0 -map 0:a:0 -c:v libx264 -preset medium -pix_fmt yuv420p \
  -crf 21 -maxrate 4900k -bufsize 9200k -c:a aac -b:a 160k -movflags +faststart build/sonsuz-dunya.mp4
godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/cene.avi --script tests/jaw_clip.gd
godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/duello.avi --script tests/field_clip.gd
godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/canta.avi --script tests/kit_clip.gd
for ad in diopedia cene duello canta; do
  ses="volume=0dB"
  if [ "$ad" = cene ]; then ses="volume=10dB"; fi
  if [ "$ad" = diopedia ]; then ses="loudnorm=I=-18:TP=-1.5:LRA=11"; fi
  ffmpeg -i "build/$ad.avi" -map 0:v -map 0:a -c:v libx264 -preset slow -crf 20 -maxrate 2320k -bufsize 3600k -g 48 \
    -vf "scale=1024:-2:flags=lanczos:in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p" \
    -color_primaries bt709 -color_trc bt709 -colorspace bt709 -af "$ses" -c:a aac -b:a 112k -ar 48000 -movflags +faststart "build/$ad.mp4"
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

Yayın paketleri v1, v2 ve v3 imzalarını taşır. `tools/verify-android.py` Diopedia kartlarının görsellerini, seslerini ve betiklerini, başlatıcıyı, imzaları, hizalamayı, işlemci mimarilerini ve sağlayıcı adreslerini denetler. Ayrıca oyun dosyalarını ve ARM64 kitaplıklarını genel paketle karşılaştırır. Godot’un paralel dışa aktarımında dizin sırası değişebildiği için `assets.sparsepck` başlığını ve dizinin tüm kayıtlarını dosya adına göre karşılaştırır. `python3 tools/test_android_export.py` ile dizin karşılaştırmasını, `python3 tools/android-check/test/tablet_test.py` ile kurulum yardımcısını denetleyebilirsin.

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

- `game/horizon/` dizininde `geography.gd` ile `tile.gd` araziyi üretir, `country.gd` yakındaki parçaları yükler. `voyage.gd` yürüyüşü ve kayıtları, `life.gd` büyümeyi, `herds.gd` sürüleri ve `trek.gd` maceraları yönetir.
- `game/bestiary.gd` 54 kartın kaynağıdır. `game/diopedia.gd`, `game/library.gd` ve `game/ruler.gd` kartları, aramayı, soruları ve boy cetvelini yönetir. [Model, anlatım ve kaynak bilgileri](docs/diopedia.md) rehberde yer alır.
- `game/friend.gd`, `game/rex.gd` ve `game/skin.gd` hayvanların geometrisini ve hareketlerini üretir. `game/repertoire.gd` her türün yetenek ve saldırısını tanımlar. `game/instinct.gd` ile `game/trial.gd` yetenekleri ve rozet görevlerini yönetir. `game/rehearsal.gd`, `game/talent_cue.gd` ve `game/strike_trail.gd` Diopedia’da ve adalarda hareketleri gösterir.
- `game/mandible.gd` alt çeneyi ve ağız içini oluşturur. `game/gesture.gd` beslenme, dinlenme ve türlere özgü hareketleri canlandırır.
- `game/clay.gd` ve `game/relief.gd` dört renk kanalını `CUSTOM0` üzerinden aktarır. Android 16 emülatöründe ARM64 çevirisiyle standart 8 bit renk paketlemesi sırasında kırmızı ile yeşil, mavi ile alfa kanallarına da kopyalanıyordu. Yeni aktarımda sekiz renk örneği masaüstündeki sonuçla eşleşti.
- `game/field_controls.gd`, `game/care.gd`, `game/nap.gd` ve `game/target_practice.gd` gezideki molaları ve hedefleri yönetir. `game/duel.gd` ve `game/duel_hud.gd` karşılaşmaları yürütür.
- `game/atlas.gd`, `game/relief.gd`, `game/vegetation.gd` ve `game/sites.gd` adaları oluşturur. `game/trails.gd` ile `game/field_map.gd` rotaları ve keşif noktalarını yönetir.
- `game/wilds.gd` rotaları planlar. `game/reserve.gd`, `game/visitors.gd` ve `game/rig.gd` adalardaki hayvanları ve hareketlerini oluşturur. `game/journey.gd` gözlemleri ve yavrunun yolculuğunu yönetir.
- `game/backpack.gd` çantayı, `game/fieldkit.gd` etkinlikleri ve `game/climate.gd` hava koşullarını yönetir. `game/companion.gd` yavruları, `game/outings.gd` rotaları ve `game/excavation.gd` kazı masasını oluşturur. `game/safari.gd` fotoğrafları çeker. `game/collection.gd` albümü ve keşif ilerlemesini saklar.
- `game/expedition.gd`, `game/route.gd` ve `game/hud.gd` hareketi, görevleri ve dokunmatik kontrolleri yönetir. `game/profile.gd` ilerlemeyi kaydeder.
- Sesler projeye dahildir. `tools/foley.py` ortam ve hareket seslerini yeniden üretir. Bu araç için Python 3, NumPy, SciPy ve FFmpeg gerekir. [Türkçe seslerin üretim rehberi](docs/diopedia.md#türkçe-seslerin-üretimi) modelin kaynağını, lisansını ve kayıtları yenileme adımlarını içerir. Kapak, simge ve doku görselleri bu proje için üretildi.
- [Godot ve bileşenlerinin lisansları](art/Godot-COPYRIGHT.txt), [Nunito](art/fonts/OFL.txt) ve [Barlow Condensed](art/fonts/OFL-BarlowCondensed.txt) yazı tipi lisansları APK’ya dahildir.
- İmzalı `build/Dino-Kesif-ARM64.apk` dosyası [android-0.9.0](https://github.com/iozcelik/DinoGame/tree/android-0.9.0) dalında `Dino90.apk` adıyla yayımlanır. SHA-256 değeri `5aadd5cf066ebd339c04398b30e73f139b9a216299b247144621ba60779550a5`.
