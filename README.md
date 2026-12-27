# Dino Dünyası · Doğanın İzinde

5–10 yaş için Türkçe, çevrimdışı bir 3B keşif oyunu. Karada ayak izlerini takip et, havada tüyleri ara veya mercanların arasına dal. Her adanın bulmacasını çözerek kristalini kazan. İlk dört kristal Dino Festivali’ni açar.

## Android için Dino Keşif 0.2.0

**[APK’yı indir · ARM64 · 33,8 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/393091d0855f93e8cbb230630e65bcc6da40a6d8/Dino-Kesif-ARM64.apk)**

Çoğu güncel Android telefon ve tablet için bu dosya yeterli.

[Genel APK’yı indir · 85,5 MB](https://raw.githubusercontent.com/iozcelik/DinoGame/393091d0855f93e8cbb230630e65bcc6da40a6d8/Dino-Kesif.apk)

32 bit ARM, ARM64 ve x86_64 cihazları destekler. İlk paket cihazla uyumsuzsa bunu dene.

Bir yetişkinin yardımıyla bağlantıyı tarayıcıda aç. **Dosyalar → İndirilenler** bölümünden tek bir APK kur. Android 7 veya üzeri ve OpenGL ES 3.0 gerekir. Oyun yatay ekrana göre tasarlandı.

### Önceki sürümü kullananlar için

Bu test sürümü uygulamalar listesinde **Dino Keşif** adıyla görünür. Ayrı bir Android paketi olduğu için eski Dino Dünyası’nı silmeden kurulabilir. Önceki ilerleme eski uygulamada kalır. Yeni oyunun kendi kaydı vardır. [0.1.0 sürüm sayfası](https://github.com/iozcelik/DinoGame/releases/tag/v0.1.0-test)

## İlk keşif

**Oyna → Minnoş → Yeşil Vadi** ile başla. Sol çubuğu sürükle ya da gitmek istediğin yere dokun. Ekranı kaydırarak etrafa bak, pusulaya dokunarak kamerayı düzelt.

- **Minik** ışıklı yolu sürekli gösterir. Kısa etkinlikler ve geniş bir toplama alanı sunar.
- **Kaşif** ilk açılışta seçilidir. Üstteki simgenin eşini ara. Bazı hedefler yüksekte veya deniz dibindedir. Yıldız kısa bir süre yolu gösterir.
- **Usta** hareketli hedefler, daha kısa ipuçları, daha dar bir toplama alanı ve uzun bulmacalar sunar.

Karada sağdaki oka dokunarak kütükleri aş ve yukarı uzan. Kanat’la yükselmek, Köpük veya Maviş’le dalmak için oka basılı tut. Normal yüksekliğe dönmek için oku bırak. Bir arkadaşın sana alışması için doğru simgeyi bulup yanında hareketsiz bekle. Görev yazısına dokunarak yönergeyi yeniden dinleyebilirsin.

| Yeşil Vadi | Gökkuşağı Dağları |
| --- | --- |
| ![Minnoş çiçekler arasındaki simgeyi arıyor](docs/oyun/vadi.jpg) | ![Kanat dağların üzerinde tüy topluyor](docs/oyun/daglar.jpg) |
| **Mercan Krallığı** | **Işıltılı Orman** |
| ![Köpük deniz dibindeki kabuklara dalıyor](docs/oyun/mercan.jpg) | ![Boncuk ormanda ateş böceğini takip ediyor](docs/oyun/orman.jpg) |

## Beş ada

| Ada | Bulmaca |
| --- | --- |
| Yeşil Vadi | Kartlardaki fosil eşlerini bul ve adlarını dinle. |
| Gökkuşağı Dağları | Renk ve şekil örüntüsünü tamamla. |
| Mercan Krallığı | İncileri say, üst seviyelerde toplama ve çıkarma yap. |
| Işıltılı Orman | Mantarların ışık ve ses sırasını belleğinde tutup tekrarla. |
| Dino Festivali | Kanalları döndürerek ağaca su ulaştır, ardından kendi melodini çal. |

Kaşif defterinde altı tarih öncesi canlıyı tanıyabilir, renklerini ve kazandığın aksesuarları seçebilirsin. Farklı dönemlerde yaşamış türler bu hayalî adalarda buluşur. Pteranodon uçan bir sürüngendir. Plesiosaurus ve Mosasaurus ise deniz sürüngenleridir.

## Çocuklar ve aileler

- Savaş, korkutma, can kaybı veya süre cezası yoktur. Bulmacalar tekrar denenebilir.
- Oyun internet izni istemez. Reklam, hesap, satın alma veya analiz hizmeti içermez.
- İlerleme her zorluk için ayrı ayrı cihazda saklanır. Aksesuarlar ortaktır. Uygulama silindiğinde yerel kayıt da silinebilir.
- Ayarlar menüsünde sesler, Türkçe anlatım ve hareket miktarı değiştirilebilir.

## Kaynaktan çalıştırma

Projeyi **Godot 4.7.2 Standard** ile aç. `project.godot` dosyasını içe aktar ve F5’e bas. 3B modeller, animasyonlar ve adalar Godot içinde oluşturulur. Masaüstünde yön tuşları veya WASD hareket ettirir. Boşluk sağdaki oku, E yıldızı, C pusulayı, Esc geri düğmesini çalıştırır.

Bash ve `godot` komutu olan bir ortamda testler için şu komut yeterli.

```bash
./tools/check.sh
```

`DINO_SIZE=1920x1200 DINO_SEED=528921 ./tools/check.sh` ile farklı ekran ölçüsü ve görev yerleşimi seçilebilir. `tests/interaction.gd` arayüz girişlerini, çoklu dokunmayı ve bulmaca geçişlerini sınar. `tests/playthrough.gd` altı karakteri üç zorlukta beş adanın her birinde yönlendirir ve kayıtları doğrular. Bu testler oyuncunun gerçek kayıt dosyasına yazmaz.

Grafik ekranı olan bir bilgisayarda oyun görüntülerini almak için aşağıdaki komutları kullanabilirsin.

```bash
SHOTS="$PWD/build/oyun" godot --resolution 1280x800 --script tests/capture.gd
SHOTS="$PWD/build/bulmaca" godot --resolution 1280x800 --script tests/screens.gd
```

### Android derlemesi

Godot’un aynı sürüme ait dışa aktarma şablonlarını kur. Editör ayarlarında Java ve Android SDK dizinlerini tanımla. Bu sürüm OpenJDK 21 ve Android SDK Build Tools 36.0.0 ile derlendi. Hazır Android şablonları kullanılır.

```bash
./tools/build-android.sh debug
```

İki APK `build/` dizinine yazılır. İmzalı sürüm için `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` ve `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` ortam değişkenlerini özel olarak ayarla ve `./tools/build-android.sh release` komutunu çalıştır. İmzalama anahtarlarını deponun dışında tut. Uygulama kimliği `com.iozcelik.dinodunyasi.kesif` olarak ayarlandı.

### Dosyalar ve kaynaklar

- `game/friend.gd`, `game/skin.gd` ve `game/nature.gd` karakterlerin ve doğanın geometrisini üretir.
- `game/expedition.gd`, `game/route.gd` ve `game/hud.gd` hareketi, görevleri ve dokunmatik kontrolleri yönetir.
- `game/activity.gd`, `game/board.gd` ve `game/river.gd` bulmacaları, `game/profile.gd` ilerlemeyi yönetir.
- Sesler projeye dahildir. `tools/foley.py` ortam ve hareket seslerini isteğe bağlı olarak yeniden üretir. Yalnızca bu işlem için Python 3, NumPy, SciPy ve FFmpeg gerekir. Türkçe yönergeler sentezlenmiş seslerdir.
- [Godot ve bileşenlerinin lisansları](art/Godot-COPYRIGHT.txt) ve [Nunito yazı tipi lisansı](art/fonts/OFL.txt) APK’ya dahildir.
- APK’lar [android-0.2.0](https://github.com/iozcelik/DinoGame/tree/android-0.2.0) dalında saklanır. Yukarıdaki indirmeler imzalı test paketlerinin doğrulanmış Git sürümüne bağlıdır.
