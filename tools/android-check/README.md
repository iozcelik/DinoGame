# Dino Kontrol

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

Android SDK 36, Build Tools 36.1.0 ve JDK 21 ile depo kökünden çalıştır. Oyunun imzalı sürümüyle aynı üç özel ortam değişkenini kullan. Anahtarlar ve parolalar depo dışında tutulur.

```bash
./tools/android-check/build.sh
mkdir -p build/check-test
javac --release 8 -d build/check-test tools/android-check/Archive.java tools/android-check/test/ArchiveTest.java
java -cp build/check-test com.iozcelik.dinodunyasi.kontrol.ArchiveTest /path/to/Dino43.apk
```

Test, yayımlanan APK’yı, boş veriyi, bir bayt eksik ve fazla dosyaları, boyutu aynı kalıp bir biti değişen veriyi ve iptal edilen okumayı kapsar. Örnekler bellekte üretilir.
