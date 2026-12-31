# Dino Dünyası · Doğanın İzinde

5–10 yaş için Türkçe, çevrimdışı bir 3B keşif oyunu. **T. rex** ile kokuları takip et, Pteranodon ile dağlardan süzül ya da Plesiosaurus ile mercanların arasına dal. Her adanın bulmacasını çözüp kristalini kazan. İlk dört kristal Dino Festivali’ni açar.

## Android için Dino Keşif 0.5.0

**[Dino50.apk dosyasını indir · ARM64 · 38,0 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/c5ac69e91908c6c287f63e2edc1d2b419613f2f0/Dino50.apk)**

[28 saniyelik oyun kaydını izle · 7 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/main/docs/oyun/duello.mp4) · [Sürüm notları](https://github.com/iozcelik/DinoGame/releases/tag/v0.5.0-test)

1. Bir yetişkinin yardımıyla bağlantıyı tablette aç ve indirmenin bitmesini bekle. Oyun tek bir APK dosyasıdır.
2. Chrome ile indirdiysen **Chrome → ⋮ → İndirilenler → Dino50.apk** yolunu izle. Dosyayı **Dosyalarım → Dahili depolama → Download** klasöründen de açabilirsin.
3. **Dino Keşif** için **Yükle** veya önceki sürüm kuruluysa **Güncelle** seçeneğine dokun. Kurulum tamamlanınca **Aç** düğmesini seç.

**Oyunu silmeden güncelle.** Uygulamayı kaldırırsan cihazdaki kayıtların silinebilir. 0.5.0, önceki 0.4.5, 0.4.4 ve 0.4.3 sürümleriyle aynı uygulama kimliğini, imza anahtarını ve kayıt biçimini kullanır.

0.3.0 kaydında adanın ilk görevini geçtiysen **Devam et** seni kaldığın aşamaya götürür. Yeni rotayı görmek için adayı bitirip **Tekrar oyna** seçeneğine dokun. İlk sürüm [Dino Dünyası 0.1.0](https://github.com/iozcelik/DinoGame/releases/tag/v0.1.0-test) ayrı bir uygulamadır ve kayıtları o uygulamada kalır.

**Dosyaya dokunduğunda hemen ayrıştırma hatası alırsan** dahili depolamadaki boş alanı kontrol et. İmzalı `Dino50.apk` tam olarak **38.032.813 bayt** (36,3 MiB). Aynı dosyayı bir kez de yukarıdaki diğer yoldan açmayı dene. Güvenlik korumalarını kapatma. [Uygulama kurmadan kontrol etme rehberi](tools/android-check/README.md) dosya erişimi, içerik ve kurulum alanıyla ilgili hataları ayırt etmene yardımcı olur.

Bu deneme sürümü Android 7 ve üzeri, OpenGL ES 3.0 destekli **64 bit ARM** cihazlar içindir. Android 16 emülatöründe ADB ile 0.4.5’ten 0.5.0’a güncelleme tamamlandı. İlk kurulum tarihi ve uygulamanın veri klasörleri korundu. Cihazdan geri alınan APK, GitHub’dan indirilen dosyayla birebir eşleşti. Fiziksel Galaxy Tab A9+ üzerinde 0.5.0 kurulumu henüz doğrulanmadı.

32 bit ARM cihazlar için [önceki 0.4.3 sürümü](https://github.com/iozcelik/DinoGame/releases/tag/v0.4.3-test) kullanılabilir. [Dino Kontrol](tools/android-check/README.md) yalnızca eski `Dino43.apk` dosyasını karşılaştıran isteğe bağlı bir araçtır. Oyun için gerekli değildir.

## Yıldız Düellosu

**Oyna → T. rex → Ada seç → Yeşil Vadi → Düello → Başla** yolunu izle. İlk rakibin Triceratops. Ekranın ortasındaki işareti takip et. Turuncu pençe için **Saldır**, mavi kalkan için **Koru** düğmesine dokun. İşareti zamanında yakalarsan yıldız senin, kaçırırsan rakibin. **Üç yıldızı önce toplayan kazanır.**

**Minik** seviyesinde sırayla saldırıp korunursun. **Kaşif** ve **Usta** seviyelerinde ilk iki turdan sonra işaretler karışır. Düellolar tek kişilik. Oyun arkadaşın daima seninle aynı ortamda yaşar. **Keşfe dön** ile gezine devam edebilirsin.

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

Dokuz türün de alt çenesi hareket eder. T. rex nefes alırken ağzı hafif aralık kalır. Yemek yerken çiğner, su içerken başını eğer ve kükrerken çenesini genişçe açar.

| T. rex nefes alırken | T. rex kükrerken |
| --- | --- |
| ![T. rex’in hafif aralık çenesi](docs/oyun/nefes.jpg) | ![Kükreme sırasında açılan alt çene](docs/oyun/kukreme.jpg) |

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

- Hikâyede süre sınırı yoktur. Düelloda süre dolunca yıldızı rakip alır. Can kaybı ve yaralanma yoktur. Bulmacalar ve düellolar tekrar denenebilir.
- Oyun internet izni istemez. Reklam, hesap, satın alma veya analiz hizmeti içermez.
- Her zorluğun ayrı hikâye kaydı vardır. Rozetler, keşifler ve aksesuarlar ortaktır. Kayıtlar cihazda saklanır. Uygulamayı silersen yerel kayıtlar da silinebilir.
- **Ayarlar → Daha az hareket** açıkken çevredeki sürüler durur. Onları yürürken ve yüzerken görmek için bu ayarı kapatıp oyuna dön. Sesleri ve Türkçe anlatımı da buradan ayarlayabilirsin.

## Kaynaktan çalıştırma

Projeyi **Godot 4.7.2 Standard** ile aç. `project.godot` dosyasını içe aktar ve F5’e bas. 3B modeller, animasyonlar ve adalar Godot içinde oluşturulur. Masaüstünde yön tuşları veya WASD ile hareket et. Boşluk sağdaki oku, E yeteneği, Q yıldızı, M ada haritasını, C pusulayı ve Esc geri düğmesini çalıştırır.

Gezide **F** ile saldır, **Shift** ile yürüyüş hızını değiştir. **1**, **2** ve **3** sırasıyla yemek, su ve uyku içindir. Düelloda **Enter** ile başla, **F** ile saldır ve **Boşluk** ile korun.

Bash ve `godot` komutu olan bir ortamda testleri çalıştırabilirsin.

```bash
./tools/check.sh
```

`DINO_SIZE=1920x1200 DINO_SEED=528921 ./tools/check.sh` ile farklı ekran ölçüsü ve görev yerleşimi seçilebilir. Testler oyuncunun kayıt dosyasına yazmaz.

| Test | Kapsam |
| --- | --- |
| `tests/interaction.gd` | Tür seçimi, çoklu dokunma, harita, bulmacalar, sahnede yürüyen yavru ve yetişkin, bacak hareketleri ve duraklatma |
| `tests/actions.gd` | Dokuz türün çene hareketleri, beslenme, uyku, koşu, zıplama, hedefler, davetler ve altı oynanabilir türle 36 düello turu |
| `tests/exploration.gd` | Eski kayıtlar, haritalar, tüm sürülerin yakından gözlenmesi, engellerden uzak yürüyüş yolları, yol arkadaşları ve üç yaşam alanı |
| `tests/trials.gd` | Altı türün beş adada üç zorlukta oynanan özel görevleri |
| `tests/playthrough.gd` | Altı tür, beş ada ve üç zorlukta dokunarak ilerleme, gezi süresi, bulmacalar ve kayıtlar |

`tests/playthrough.gd` menülerde ve bulmacalarda geçen süreyi dışarıda bırakır. Hareket ve kısa gözlem anları oyun içinde ölçülür. 1920×1200 çözünürlükte, `DINO_SEED=528921` ile her zorlukta 30 rotanın ortalaması Minik’te 4 dakika 46 saniye, Kaşif’te 4 dakika 56 saniye, Usta’da 5 dakika 11 saniye oldu. Bunlar otomatik test sonuçlarıdır. Çocuklar kendi hızlarında oynayabilir.

Yeni kontrollerin testi 832×520, 1024×768, 1280×720, 1920×1200 ve 2400×1080 ekran ölçülerinde çalıştırıldı. Her ölçüde 708 kontrol tamamlandı. İsteğe bağlı `godot --headless --script tests/navigation.gd` testi her tür ve ada için başlangıçtan ve daha önce keşfedilmiş her noktadan haritadaki diğer noktalara gitmeyi dener. 14.520 rotanın tamamı bu testi geçti.

Grafik ekranı olan bir bilgisayarda oyun görüntüleri için aşağıdaki komutları kullanabilirsin.

```bash
SHOTS="$PWD/build/oyun" godot --resolution 1280x800 --script tests/capture.gd
SHOTS="$PWD/build/suru" DINO_JPEG=1 godot --resolution 1440x900 --fixed-fps 36 --script tests/herds.gd
SHOTS="$PWD/build/bulmaca" godot --resolution 1280x800 --script tests/screens.gd
```

Yıldız Düellosu videosu oyunun masaüstü sürümünde, Godot’un film kipiyle kaydedildi. Geçici bir profille aynı sahneleri çekmek ve telefon için sıkıştırmak istersen Godot ve FFmpeg kullanabilirsin.

```bash
mkdir -p build
godot --resolution 1280x720 --fixed-fps 24 --disable-vsync --write-movie build/duello.avi --script tests/field_clip.gd
ffmpeg -i build/duello.avi -map 0:v -map 0:a -c:v libx264 -preset slow -crf 21 -maxrate 1820k -bufsize 2900k -g 48 \
  -vf "scale=1024:-2:flags=lanczos:in_range=full:out_range=tv:out_color_matrix=bt709,format=yuv420p" \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 -c:a aac -b:a 112k -ar 48000 -movflags +faststart build/duello.mp4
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
- `game/field_controls.gd`, `game/care.gd`, `game/nap.gd` ve `game/target_practice.gd` gezideki molaları ve hedefleri yönetir. `game/duel.gd` ve `game/duel_hud.gd` karşılaşmaları yürütür.
- `game/atlas.gd`, `game/relief.gd`, `game/vegetation.gd` ve `game/sites.gd` adaları oluşturur. `game/trails.gd` ile `game/field_map.gd` rotaları ve keşif noktalarını yönetir.
- `game/wilds.gd` rotaları planlar. `game/reserve.gd`, `game/visitors.gd` ve `game/rig.gd` adalardaki hayvanları ve hareketlerini oluşturur. `game/journey.gd` gözlemleri ve yavrunun yolculuğunu yönetir.
- `game/expedition.gd`, `game/route.gd` ve `game/hud.gd` hareketi, görevleri ve dokunmatik kontrolleri yönetir. `game/profile.gd` ilerlemeyi kaydeder.
- Sesler projeye dahildir. `tools/foley.py` ortam ve hareket seslerini yeniden üretir. Bu araç için Python 3, NumPy, SciPy ve FFmpeg gerekir. Türkçe yönergeler sentezlenmiş seslerdir. Kapak, simge ve doku görselleri bu proje için üretildi.
- [Godot ve bileşenlerinin lisansları](art/Godot-COPYRIGHT.txt), [Nunito](art/fonts/OFL.txt) ve [Barlow Condensed](art/fonts/OFL-BarlowCondensed.txt) yazı tipi lisansları APK’ya dahildir.
- İmzalı `build/Dino-Kesif-ARM64.apk` dosyası [android-0.5.0](https://github.com/iozcelik/DinoGame/tree/android-0.5.0) dalında `Dino50.apk` adıyla yayımlanır. SHA-256 değeri `c7dd23a2060ae0d085b87ab00cd9e3c79de82d90be8665fdd7a5b3d571dd180f`.
