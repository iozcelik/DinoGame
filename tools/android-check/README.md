# Android kurulumunu kontrol etme

**[Dino90.apk · 65,2 MB · ARM64](https://raw.githubusercontent.com/iozcelik/DinoGame/ced569a5d5fe74915f18fc6db6fc455159e04b2f/Dino90.apk)** oyunun tamamını içerir. Dosyanın boyutu **65.219.431 bayt** (62,2 MiB). Aşağıdaki kontroller için dosyayı tekrar indirmen veya ek bir uygulama kurman gerekmez.

## Dosyaya dokunur dokunmaz hata çıkıyorsa

**Dino Keşif** adı ve **Yükle** düğmesi görünmeden ayrıştırma hatası çıkarsa Android kurulum için geçici dosya oluşturamamış olabilir. Android 16 dosyaya erişemediğinde veya dahili alanda yer ayıramadığında [aynı hata penceresini gösterebilir](https://github.com/aosp-mirror/platform_frameworks_base/blob/android16-release/packages/PackageInstaller/src/com/android/packageinstaller/InstallStaging.java#L126-L152). Samsung’un yükleyicisi farklı davranabilir.

1. **Ayarlar → Cihaz bakımı → Depolama** ekranında dahili depolamadaki boş alana bak. Android kurulum için ayrıca geçici alan ayırır. SD karttaki boş alan bu amaçla kullanılamayabilir.
2. Tableti yeniden başlat. **Dosyalarım → Dahili depolama → Download → Dino90.apk** yolunu dene. Dosyayı Chrome ile indirdiysen **Chrome → ⋮ → İndirilenler** üzerinden de açabilirsin.
3. Hâlâ aynı hatayı alıyorsan ve boş alan yeterliyse **Dosyalarım** içinde dosyaya basılı tut. **Kopyala → Dahili depolama → Documents → Buraya kopyala** yolunu izle. **Documents** klasöründeki kopyaya dokun.
4. **Ayarlar → Güvenlik ve gizlilik → Otomatik Engelleyici** durumuna ve ekranda görünen uyarıya bak. Korumaları kapatma. Kurulu oyunu kaldırma.

Küçük kontrol APK’sı da açılmıyorsa tekrar kurmayı denemen gerekmez. Android 16 emülatöründe kurulum için ayrılabilir alanı sıfıra indirdiğimizde hem 17 KB’lık kontrol dosyası hem de **Dino44.apk** aynı ayrıştırma hatasını verdi. Yükleyici ilk dosyayı açarken dosyanın yolunu geçici olarak değiştirdiğimizde de aynı uyarı çıktı. Normal koşullarda Android iki dosyayı da okuyabildi. Bu testler, tek başına tabletindeki hatanın nedenini belirlemez.

## Uygulama kurmadan kontrol

Bu adım yalnızca kendi bilgisayarında **Android Platform Tools** kuruluysa ve tablet bu bilgisayara USB üzerinden ADB erişimi için zaten izin verdiyse uygundur. Bunun için güvenlik ayarlarını değiştirme.

1. [tablet.sh](tablet.sh) dosyasını incele ve GitHub’daki **Download raw file** düğmesiyle bilgisayara kaydet. Komut satırını dosyanın bulunduğu klasörde aç.
2. Tablette yalnızca kontrol etmek istediğin APK’ya dokun. Hata çıktıktan sonraki iki dakika içinde aşağıdaki komutu Windows **Komut İstemi** (cmd), Linux veya macOS terminalinde çalıştır. Bilgisayara tek bir yetkili Android cihaz bağlı olmalı.

```sh
adb -d shell -T sh < tablet.sh
```

Araç tabletteki `Download` klasöründe yalnızca tam adı `Dino90.apk`, `Dino80.apk`, `Dino70.apk`, `Dino61.apk`, `Dino60.apk`, `Dino51.apk`, `Dino50.apk`, `Dino45.apk`, `Dino44.apk`, `Dino43.apk` veya `DinoKontrol.apk` olan dosyaların boyutunu ve SHA-256 değerini karşılaştırır. Örneğin `Dino80 (1).apk` kontrol edilmez. ARM64 desteğini ve dahili boş alanı gösterir. Son iki dakikanın Android yükleyici iletilerini cihazda süzer. Dosya veya ayar değiştirmez, internet kullanmaz ve ham günlükleri yazdırmaz.

**Boyut veya içerik farklıysa o dosyayı kurma.** Eşleşme, indirilen dosyanın yayınla aynı olduğunu gösterir. Araç her hata türünün son görüldüğü saati gösterir. Başka bir kurulumun mesajları da çıkabileceği için dosyaya dokunduğun saate bak. Tanınan bir hata bulunmaması, kurulumun başarılı olduğunu kanıtlamaz.

| Yükleyici mesajı | Sonraki adım |
| --- | --- |
| Yeterli alan ayıramadı | Android’in kurulum için ayırabildiği miktar, görünen boş alandan az olabilir. Dahili depolama doluysa önce yedeklerini kontrol et. Yer açıldığında aynı dosyayı tekrar dene. |
| Dosyaya erişemedi | Yukarıdaki üçüncü adımla yeni bir kopya oluştur ve o kopyayı aç. |
| Kurulum kısıtlaması bildirdi | Cihazın güvenlik veya yönetim uyarısını incele. Korumaları kapatma. |
| Paket bilgilerini ayrıştıramadı veya kurulum hazırlığı başarısız oldu | Dosyanın eşleşip eşleşmediğine ve hangi uygulamadan açıldığına bak. |

Yardım alırken yalnızca özet satırlarını paylaş. Cihaz seri numarasına veya sistem günlüğüne ihtiyaç yok.

## Bilgisayardan isteğe bağlı APK kurulumu

Bu komut **oyunu kurar veya günceller**. Yalnızca kendi tabletin, önceden yetkilendirdiğin bilgisayar ve cihazda uygulama kurulumuna izin verildiği durumlar için uygundur. Bir güvenlik veya yönetici kısıtlaması görüyorsan burada dur.

Yukarıdaki bağlantıdan bilgisayarına indirdiğin orijinal `Dino90.apk` dosyasının bulunduğu klasörde çalıştır.

```sh
adb -d install -r Dino90.apk
```

`Success` kurulumun tamamlandığını gösterir. `-r`, mevcut uygulama verilerini koruyarak güncelleme ister. `Failure` çıkarsa yalnızca köşeli parantez içindeki `INSTALL_FAILED_…` veya `INSTALL_PARSE_FAILED_…` kodunu paylaş. Eski sürümü silme.

## Dino Kontrol uygulaması

[DinoKontrol.apk dosyasını indir · 17 KB](https://raw.githubusercontent.com/iozcelik/DinoGame/59a718e0a1679459b5a2ef69d6cef64ee6669e87/DinoKontrol.apk)

Bu yardımcı uygulama yalnızca [Dino43.apk](https://raw.githubusercontent.com/iozcelik/DinoGame/b41b402cfcc9236f57ae881dd82f53c0fbfbafd7/Dino43.apk) dosyasını kontrol eder. Oyundan ayrı kurulur. İnternet, depolama veya paket yükleme izni istemez. Oyun kayıtlarına erişmez.

1. Bir yetişkin olarak **Dosyalarım → Dahili depolama → Download** klasöründen `DinoKontrol.apk` dosyasına dokun. **Dino Kontrol** adıyla **Yükle** düğmesi görünürse Android küçük paketi okuyabilmiş demektir.
2. Kontrolü yapmak için **Yükle → Aç → Dino43.apk’yı seç** yolunu izle ve mevcut **Dino43.apk** dosyasını seç.
3. Sonucu aşağıdaki tabloyla karşılaştır. Sorunu bildirirken yalnızca sonuç kodu yeterli. Dosyanı veya kişisel bilgilerini paylaşman gerekmez.

| Sonuç | Anlamı ve sonraki adım |
| --- | --- |
| İki APK’da da **Yükle** düğmesinden önce hata | Sorun oyuna özgü olmayabilir. Aynı cihazda başka bir dosya yöneticisi yüklüyse dahili depolamadaki dosyayı oradan açmayı dene. Bir güvenlik uyarısı varsa korumaları kapatma. |
| D0 | İçerik, uygulama kimliği, sürüm kodu ve imza sertifikası eşleşti. Kurulum sorunu devam ediyorsa dosyayı açan uygulamayı ve Android’in yükleme uyarısını kontrol et. |
| D1, D2 | Android dosya seçiciyi açamadı veya dosyayı okuyamadı. İndirilenler klasöründeki yerel kopyayı seç. |
| D3 | İnceleme için boş alan yetersiz. |
| D4, D5 | Dosya beklenenden küçük veya büyük. Sürümü ve indirme işleminin tamamlandığını kontrol et. |
| D6 | Boyut aynı ancak içerik farklı. Bu dosyayı kurma. |
| D7, D8 | Dosya birebir aynı ancak cihaz paket bilgilerini veya imza sertifikasını okuyamadı. |

Uygulama Android’in dosya seçicisini kullanır. Seçilen dosya için özel önbellekte en fazla 63.604.566 baytlık geçici kopya oluşturur. Yalnızca SHA-256 değeri yayınla eşleşirse Android’in paket okuyucusuna başvurur. Kontrolden sonra geçici kopyayı siler. Seçtiğin dosyayı değiştirmez, çalıştırmaz veya kurmaz. İşin bitince Dino Kontrol’ü kaldırabilirsin.

## Derleme ve test

Uygulama kurmadan yapılan kontrolün örnek hata kayıtları ve dosyalarla testleri Linux üzerinde `python3 tools/android-check/test/tablet_test.py` komutuyla çalışır.

Android SDK 36, Build Tools 36.1.0 ve JDK 21 ile depo kökünden çalıştır. Oyunun imzalı sürümüyle aynı üç özel ortam değişkenini kullan. Anahtarlar ve parolalar depo dışında tutulur.

```bash
./tools/android-check/build.sh
mkdir -p build/check-test
javac --release 8 -d build/check-test tools/android-check/Archive.java tools/android-check/test/ArchiveTest.java
java -cp build/check-test com.iozcelik.dinodunyasi.kontrol.ArchiveTest /path/to/Dino43.apk
```

Test, yayımlanan APK’yı, boş veriyi, bir bayt eksik ve fazla dosyaları, boyutu aynı kalıp bir biti değişen veriyi ve iptal edilen okumayı kapsar. Örnekler bellekte üretilir.
