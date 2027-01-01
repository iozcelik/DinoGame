extends RefCounted

# Stable ids shared by the atlas, the save file, the voice clips and the rigs.
# Append new species. Never reuse an id, including the original three visitors.
enum Species {
	BRACHIOSAURUS,
	PTERANODON,
	PLESIOSAURUS,
	TYRANNOSAURUS,
	TRICERATOPS,
	MOSASAURUS,
	STEGOSAURUS,
	PARASAUROLOPHUS,
	ARCHELON,
	ALLOSAURUS,
	CARNOTAURUS,
	SPINOSAURUS,
	BARYONYX,
	GIGANOTOSAURUS,
	DILOPHOSAURUS,
	CERATOSAURUS,
	ACROCANTHOSAURUS,
	YUTYRANNUS,
	VELOCIRAPTOR,
	DEINONYCHUS,
	MICRORAPTOR,
	SINOSAUROPTERYX,
	OVIRAPTOR,
	GALLIMIMUS,
	THERIZINOSAURUS,
	COMPSOGNATHUS,
	COELOPHYSIS,
	DIPLODOCUS,
	APATOSAURUS,
	AMARGASAURUS,
	ARGENTINOSAURUS,
	CAMARASAURUS,
	MAMENCHISAURUS,
	SALTASAURUS,
	KENTROSAURUS,
	HUAYANGOSAURUS,
	ANKYLOSAURUS,
	EUOPLOCEPHALUS,
	EDMONTONIA,
	SAUROPELTA,
	SCELIDOSAURUS,
	STYRACOSAURUS,
	CENTROSAURUS,
	PROTOCERATOPS,
	CHASMOSAURUS,
	PACHYRHINOSAURUS,
	PSITTACOSAURUS,
	IGUANODON,
	OURANOSAURUS,
	CORYTHOSAURUS,
	EDMONTOSAURUS,
	LAMBEOSAURUS,
	MAIASAURA,
	PACHYCEPHALOSAURUS,
}
enum Group { HUNTER, RUNNER, NECK, ARMOR, FRILL, BEAK, DOME, OTHER }

# Each card describes a particular species. Measurements are rounded examples,
# not maxima. "mya" is a representative date within the fossil record.
# Pteranodon alone is measured by wingspan. Places are modern fossil localities.
const PAGES := [
	{
		"genus": "Brachiosaurus", "epithet": "altithorax", "spoken": "Brakiyozorus",
		"group": Group.NECK, "period": "Geç Jura", "mya": 150, "place": "ABD",
		"meters": 22.0, "food": "Yapraklar",
		"clue": "Ön bacakları arka bacaklarından daha uzundu.",
		"note": "Böylece omuzları çok yüksekte dururdu. Başını kaldırınca ağaçların üst dallarına ulaşabilirdi."
	},
	{
		"genus": "Pteranodon", "epithet": "longiceps", "spoken": "Pteranodon",
		"group": Group.OTHER, "period": "Geç Kretase", "mya": 85, "place": "ABD",
		"meters": 6.0, "food": "Balıklar",
		"clue": "Dişsiz bir gagası ve uzun bir baş ibiği vardı.",
		"note": "Bu uçan sürüngenin kanadı bir deri örtüsüydü. Elindeki çok uzun bir parmak kanadı desteklerdi."
	},
	{
		"genus": "Plesiosaurus", "epithet": "dolichodeirus", "spoken": "Pleziyozorus",
		"group": Group.OTHER, "period": "Erken Jura", "mya": 195, "place": "İngiltere",
		"meters": 3.5, "food": "Balıklar",
		"clue": "Dört yüzgecini suyun içinde kanat gibi çırpardı.",
		"note": "Bu deniz sürüngeni akciğerleriyle soluk alırdı. Hava almak için uzun boynunu suyun yüzüne uzatırdı."
	},
	{
		"genus": "Tyrannosaurus", "epithet": "rex", "spoken": "Tireks",
		"group": Group.HUNTER, "period": "Geç Kretase", "mya": 67, "place": "ABD",
		"meters": 12.0, "food": "Et",
		"clue": "İki güçlü bacağı ve her elinde iki parmağı vardı.",
		"note": "Koku duyusu çok gelişmişti. Kocaman başını dengede tutmasına yardım eden uzun kuyruğunu görebiliyor musun?"
	},
	{
		"genus": "Triceratops", "epithet": "horridus", "spoken": "Triseratops",
		"group": Group.FRILL, "period": "Geç Kretase", "mya": 67, "place": "ABD",
		"meters": 8.0, "food": "Bitkiler",
		"clue": "İki boynuzu gözlerinin üstünde, biri burnundaydı.",
		"note": "Başının arkasındaki kemik yakaya bak. Ağzının önündeki sert gagasıyla bitkileri koparırdı."
	},
	{
		"genus": "Mosasaurus", "epithet": "hoffmannii", "spoken": "Mozazorus",
		"group": Group.OTHER, "period": "Geç Kretase", "mya": 68, "place": "Hollanda",
		"meters": 12.0, "food": "Deniz canlıları",
		"clue": "Bu deniz sürüngeni güçlü kuyruğuyla ilerlerdi.",
		"note": "Suda yaşardı ama hava solurdu. İlk fosillerinden biri bugün Hollanda’da bulunan bir taş ocağında keşfedildi."
	},
	{
		"genus": "Stegosaurus", "epithet": "stenops", "spoken": "Stegozorus",
		"group": Group.ARMOR, "period": "Geç Jura", "mya": 150, "place": "ABD",
		"meters": 7.0, "food": "Bitkiler",
		"clue": "Sırtı boyunca iki sıra kemik levha uzanırdı.",
		"note": "Levhaların en büyükleri kalçasının yakınındaydı. Kuyruğunun ucundaki dört uzun dikeni sayabilir misin?"
	},
	{
		"genus": "Parasaurolophus", "epithet": "walkeri", "spoken": "Parasaurolofus",
		"group": Group.BEAK, "period": "Geç Kretase", "mya": 76, "place": "Kanada",
		"meters": 9.5, "food": "Bitkiler",
		"clue": "Başındaki uzun ibiğin içinde kıvrımlı hava yolları vardı.",
		"note": "Bu yollardan geçen hava, bir müzik aletindeki gibi ses çıkarmış olabilir. Sence sesi kalın mıydı?"
	},
	{
		"genus": "Archelon", "epithet": "ischyros", "spoken": "Arkelon",
		"group": Group.OTHER, "period": "Geç Kretase", "mya": 75, "place": "ABD",
		"meters": 4.0, "food": "Deniz canlıları",
		"clue": "Bu dev deniz kaplumbağasının ön yüzgeçleri çok uzundu.",
		"note": "Kabuğunun kemikleri arasında boşluklar vardı. Üstünü kalın bir deri örtmüş olabilir."
	},
	{
		"genus": "Allosaurus", "epithet": "fragilis", "spoken": "Allozorus",
		"group": Group.HUNTER, "period": "Geç Jura", "mya": 150, "place": "ABD",
		"meters": 9.0, "food": "Et",
		"clue": "Her gözünün üstünde küçük bir kemik çıkıntı vardı.",
		"note": "Ellerinde üçer kıvrık pençe taşırdı. Aynı dönemde Stegosaurus da yaşardı. İkisinin sırtını karşılaştır!"
	},
	{
		"genus": "Carnotaurus", "epithet": "sastrei", "spoken": "Karnotaurus",
		"group": Group.HUNTER, "period": "Geç Kretase", "mya": 70, "place": "Arjantin",
		"meters": 8.0, "food": "Et",
		"clue": "Gözlerinin üstünde yana doğru uzanan iki boynuzu vardı.",
		"note": "Kolları çok kısaydı. Derisinin fosilde kalan izlerinde minik pullar arasında iri kabartılar görülüyor."
	},
	{
		"genus": "Spinosaurus", "epithet": "aegyptiacus", "spoken": "Spinozorus",
		"group": Group.HUNTER, "period": "Geç Kretase", "mya": 96, "place": "Fas",
		"meters": 14.0, "food": "Balık ve et",
		"clue": "Sırtındaki uzun kemikler yelken gibi yükselirdi.",
		"note": "İnce uzun çenesindeki dişler balıkları tutmaya uygundu. Kuyruğu da yukarıdan aşağıya doğru genişti."
	},
	{
		"genus": "Baryonyx", "epithet": "walkeri", "spoken": "Bariyoniks",
		"group": Group.HUNTER, "period": "Erken Kretase", "mya": 125, "place": "İngiltere",
		"meters": 9.0, "food": "Balık ve et",
		"clue": "Her elinin ilk parmağında çok iri bir pençe vardı.",
		"note": "Bir fosilin karın bölgesinde balık pulları bulundu. Bazen bir dinozorun son yemeğinden bile izler kalır!"
	},
	{
		"genus": "Giganotosaurus", "epithet": "carolinii", "spoken": "Giganotozorus",
		"group": Group.HUNTER, "period": "Geç Kretase", "mya": 98, "place": "Arjantin",
		"meters": 12.5, "food": "Et",
		"clue": "Kafatası çok uzundu. Dişleri yassı ve kenarları tırtıklıydı.",
		"note": "Fosilleri Güney Amerika’da bulundu. T. rex ise çok daha sonra Kuzey Amerika’da yaşadı."
	},
	{
		"genus": "Dilophosaurus", "epithet": "wetherilli", "spoken": "Dilofozorus",
		"group": Group.HUNTER, "period": "Erken Jura", "mya": 193, "place": "ABD",
		"meters": 6.0, "food": "Et",
		"clue": "Başında yan yana duran iki ince kemik ibik vardı.",
		"note": "İbikler uzaktan tanınmasını sağlamış olabilir. Başını çevir ve iki ibiğe önden bak!"
	},
	{
		"genus": "Ceratosaurus", "epithet": "nasicornis", "spoken": "Seratozorus",
		"group": Group.HUNTER, "period": "Geç Jura", "mya": 150, "place": "ABD",
		"meters": 6.0, "food": "Et",
		"clue": "Burnunun üstünde tek bir kemik boynuz vardı.",
		"note": "Sırtının ortasında küçük kemik plakalar sıralanırdı. Burnunu iki boynuzlu Carnotaurus ile karşılaştır."
	},
	{
		"genus": "Acrocanthosaurus", "epithet": "atokensis", "spoken": "Akrokantozorus",
		"group": Group.HUNTER, "period": "Erken Kretase", "mya": 112, "place": "ABD",
		"meters": 11.5, "food": "Et",
		"clue": "Boynundan kuyruğuna kadar yüksek bir sırt çizgisi vardı.",
		"note": "Omurgasından yukarı uzanan kemikler bu çıkıntıyı oluştururdu. Bu kemiklerin çevresinde güçlü kaslar vardı."
	},
	{
		"genus": "Yutyrannus", "epithet": "huali", "spoken": "Yutirannus",
		"group": Group.HUNTER, "period": "Erken Kretase", "mya": 125, "place": "Çin",
		"meters": 9.0, "food": "Et",
		"clue": "Bu iri dinozorun fosillerinde ince tüy izleri bulundu.",
		"note": "Boynu, kolları ve kuyruğu da tüylüydü. Tüyler soğuk havalarda sıcak kalmasına yardım etmiş olabilir."
	},
	{
		"genus": "Velociraptor", "epithet": "mongoliensis", "spoken": "Velosiraptor",
		"group": Group.RUNNER, "period": "Geç Kretase", "mya": 73, "place": "Moğolistan",
		"meters": 2.0, "food": "Et",
		"clue": "Her arka ayağında orak gibi kıvrılan bir pençe vardı.",
		"note": "Kol kemiğinde tüylerin bağlandığı minik kabartılar bulundu. Kolları tüylüydü ama uçamıyordu."
	},
	{
		"genus": "Deinonychus", "epithet": "antirrhopus", "spoken": "Daynonikus",
		"group": Group.RUNNER, "period": "Erken Kretase", "mya": 110, "place": "ABD",
		"meters": 3.5, "food": "Et",
		"clue": "Ayaklarının ikinci parmağındaki iri pençeyi yukarı kaldırırdı.",
		"note": "Kuyruğundaki ince kemik uzantıları kuyruğu sertleştirirdi. Koşarken dengede kalmak için iyi bir yardımcı!"
	},
	{
		"genus": "Microraptor", "epithet": "gui", "spoken": "Mikroraptor",
		"group": Group.RUNNER, "period": "Erken Kretase", "mya": 120, "place": "Çin",
		"meters": 0.8, "food": "Küçük hayvanlar",
		"clue": "Hem kollarında hem de bacaklarında uzun uçuş tüyleri vardı.",
		"note": "Dört kanatlı gibi görünürdü. Ağaçlar arasında süzülmüş olabilir. Kuyruğunun ucundaki tüy yelpazesini bul!"
	},
	{
		"genus": "Sinosauropteryx", "epithet": "prima", "spoken": "Sinozoropteriks",
		"group": Group.RUNNER, "period": "Erken Kretase", "mya": 125, "place": "Çin",
		"meters": 1.0, "food": "Küçük hayvanlar",
		"clue": "Uzun kuyruğunda açık ve koyu renkli halkalar vardı.",
		"note": "Tüylerinin fosillerinde renk veren minicik yapılar bulundu. Bazı halkalar kızıl kahverengi olabilir."
	},
	{
		"genus": "Oviraptor", "epithet": "philoceratops", "spoken": "Oviraptor",
		"group": Group.RUNNER, "period": "Geç Kretase", "mya": 75, "place": "Moğolistan",
		"meters": 2.0, "food": "Karışık olabilir",
		"clue": "Kısa, güçlü gagasının önünde hiç diş yoktu.",
		"note": "İlk iskeleti bir yumurta yuvasının yakınında bulundu. Belki de kendi yumurtalarını koruyordu."
	},
	{
		"genus": "Gallimimus", "epithet": "bullatus", "spoken": "Gallimimus",
		"group": Group.RUNNER, "period": "Geç Kretase", "mya": 70, "place": "Moğolistan",
		"meters": 6.0, "food": "Karışık olabilir",
		"clue": "Uzun bacakları ve küçük başıyla bir deve kuşuna benzerdi.",
		"note": "Geniş gagası dişsizdi. Ne yediğini kesin olarak bilmiyoruz. Uzun kuyruğu koşarken dengede kalmasına yardım ederdi."
	},
	{
		"genus": "Therizinosaurus", "epithet": "cheloniformis", "spoken": "Terizinozorus",
		"group": Group.RUNNER, "period": "Geç Kretase", "mya": 70, "place": "Moğolistan",
		"meters": 10.0, "food": "Belki bitkiler",
		"clue": "Her elinde üç çok uzun, kıvrık pençe vardı.",
		"note": "Pençeleriyle dalları kendine çekmiş olabilir. Sence hangisi daha uzun, pençesi mi yoksa senin kolun mu?"
	},
	{
		"genus": "Compsognathus", "epithet": "longipes", "spoken": "Kompsognatus",
		"group": Group.RUNNER, "period": "Geç Jura", "mya": 150, "place": "Almanya",
		"meters": 1.0, "food": "Küçük hayvanlar",
		"clue": "İnce bacakları ve gövdesinden uzun bir kuyruğu vardı.",
		"note": "Almanya’da bulunan fosilin karnında minik bir kertenkele iskeleti görüldü. Bu, besiniyle ilgili bir ipucu!"
	},
	{
		"genus": "Coelophysis", "epithet": "bauri", "spoken": "Sölofis",
		"group": Group.RUNNER, "period": "Geç Triyas", "mya": 210, "place": "ABD",
		"meters": 3.0, "food": "Küçük hayvanlar",
		"clue": "Kemiklerinin bir bölümünün içi boştu. Bu onu hafifletirdi.",
		"note": "Birbirine yakın yüzlerce iskelet bulundu. Farklı boylardaki bu fosiller nasıl büyüdüğünü anlamamıza yardım ediyor."
	},
	{
		"genus": "Diplodocus", "epithet": "carnegii", "spoken": "Diplodokus",
		"group": Group.NECK, "period": "Geç Jura", "mya": 150, "place": "ABD",
		"meters": 25.0, "food": "Bitkiler",
		"clue": "Kuyruğu ucuna doğru bir kamçı gibi incelirdi.",
		"note": "Dişleri ağzının en önünde toplanmıştı. İnce dişleriyle dallardan yaprakları sıyırmış olabilir."
	},
	{
		"genus": "Apatosaurus", "epithet": "louisae", "spoken": "Apatozorus",
		"group": Group.NECK, "period": "Geç Jura", "mya": 150, "place": "ABD",
		"meters": 22.0, "food": "Bitkiler",
		"clue": "Boynu çok kalındı. Dört bacağı da sütun gibiydi.",
		"note": "Boyun kemiklerinin içinde hafif hava boşlukları vardı. Koca boynunu taşımak böylece biraz daha kolaydı."
	},
	{
		"genus": "Amargasaurus", "epithet": "cazaui", "spoken": "Amargazorus",
		"group": Group.NECK, "period": "Erken Kretase", "mya": 125, "place": "Arjantin",
		"meters": 10.0, "food": "Bitkiler",
		"clue": "Boynundan sırtına doğru iki sıra uzun kemik uzanırdı.",
		"note": "En uzun çıkıntılar boynundaydı. Bu kemiklerin üzerini nasıl bir dokunun örttüğü henüz kesin olarak bilinmiyor."
	},
	{
		"genus": "Argentinosaurus", "epithet": "huinculensis", "spoken": "Arjantinozorus",
		"group": Group.NECK, "period": "Geç Kretase", "mya": 94, "place": "Arjantin",
		"meters": 32.0, "food": "Bitkiler",
		"clue": "Bulunan sırt kemiklerinden biri bir çocuktan daha yüksek!",
		"note": "Dev gövdesini dört kalın bacak taşırdı. İskeletinin yalnızca bir bölümü bulunduğu için uzunluğu bir tahmin."
	},
	{
		"genus": "Camarasaurus", "epithet": "lentus", "spoken": "Kamarazorus",
		"group": Group.NECK, "period": "Geç Jura", "mya": 150, "place": "ABD",
		"meters": 15.0, "food": "Bitkiler",
		"clue": "Küt bir burnu ve kaşığa benzeyen geniş dişleri vardı.",
		"note": "Güçlü dişleriyle sert yaprakları da koparabilirdi. Kafatasının içindeki geniş boşluklar başını hafifletirdi."
	},
	{
		"genus": "Mamenchisaurus", "epithet": "hochuanensis", "spoken": "Mamençizorus",
		"group": Group.NECK, "period": "Geç Jura", "mya": 155, "place": "Çin",
		"meters": 22.0, "food": "Bitkiler",
		"clue": "Boynu neredeyse bütün uzunluğunun yarısı kadardı.",
		"note": "Boynunda art arda dizilmiş on dokuz kemik vardı. Ayaklarını yerinden oynatmadan pek çok dala ulaşabilirdi."
	},
	{
		"genus": "Saltasaurus", "epithet": "loricatus", "spoken": "Saltazorus",
		"group": Group.NECK, "period": "Geç Kretase", "mya": 70, "place": "Arjantin",
		"meters": 12.0, "food": "Bitkiler",
		"clue": "Uzun boynuna ek olarak derisinde kemik zırh da vardı.",
		"note": "Bazı zırh parçaları minik boncuklar gibiydi. Uzun boyunlu dev Argentinosaurus’tan çok daha küçüktü."
	},
	{
		"genus": "Kentrosaurus", "epithet": "aethiopicus", "spoken": "Kentrozorus",
		"group": Group.ARMOR, "period": "Geç Jura", "mya": 151, "place": "Tanzanya",
		"meters": 5.0, "food": "Bitkiler",
		"clue": "Sırtındaki küçük levhalar kuyruğa doğru uzun dikenlere dönüşürdü.",
		"note": "Arka bacakları ön bacaklarından uzundu. Modeli çevirip sırtındaki levhalarla kuyruğundaki dikenleri karşılaştır."
	},
	{
		"genus": "Huayangosaurus", "epithet": "taibaii", "spoken": "Huayangozorus",
		"group": Group.ARMOR, "period": "Orta Jura", "mya": 165, "place": "Çin",
		"meters": 4.5, "food": "Bitkiler",
		"clue": "Sırtındaki dik levhaların yanında omuzlarında da dikenler vardı.",
		"note": "Stegosaurus’un eski bir akrabasıydı. Ön bacakları ile arka bacaklarının uzunlukları birbirine daha yakındı."
	},
	{
		"genus": "Ankylosaurus", "epithet": "magniventris", "spoken": "Ankilozorus",
		"group": Group.ARMOR, "period": "Geç Kretase", "mya": 67, "place": "ABD",
		"meters": 7.0, "food": "Bitkiler",
		"clue": "Kuyruğunun ucunda kalın, yuvarlak bir kemik topuz vardı.",
		"note": "Sırtını farklı boylarda kemik parçaları kaplardı. Yere yakın başıyla alçak bitkilerden beslenirdi."
	},
	{
		"genus": "Euoplocephalus", "epithet": "tutus", "spoken": "Öyoplosefalus",
		"group": Group.ARMOR, "period": "Geç Kretase", "mya": 76, "place": "Kanada",
		"meters": 6.0, "food": "Bitkiler",
		"clue": "Başını bile koruyan bir zırhı ve topuzlu bir kuyruğu vardı.",
		"note": "Göz kapaklarında da küçük kemikler bulunurdu. Burnunun içinde hava, kıvrımlı bir yoldan geçerdi."
	},
	{
		"genus": "Edmontonia", "epithet": "longiceps", "spoken": "Edmontonya",
		"group": Group.ARMOR, "period": "Geç Kretase", "mya": 72, "place": "Kanada",
		"meters": 6.0, "food": "Bitkiler",
		"clue": "Omuzlarındaki kalın dikenlerin bazıları öne bakardı.",
		"note": "Sırtı sıra sıra zırh plakalarıyla kaplıydı. Ankylosaurus ile kuyruklarını karşılaştır. Hangisinde topuz var?"
	},
	{
		"genus": "Sauropelta", "epithet": "edwardsorum", "spoken": "Sauropelta",
		"group": Group.ARMOR, "period": "Erken Kretase", "mya": 110, "place": "ABD",
		"meters": 5.5, "food": "Bitkiler",
		"clue": "Boynunun iki yanında dışarı doğru uzanan iri dikenler vardı.",
		"note": "Kuyruğu, başı ile gövdesinin toplamından bile uzundu. Sırtında küçük kemiklerden bir zırh taşırdı."
	},
	{
		"genus": "Scelidosaurus", "epithet": "harrisonii", "spoken": "Skelidozorus",
		"group": Group.ARMOR, "period": "Erken Jura", "mya": 193, "place": "İngiltere",
		"meters": 4.0, "food": "Bitkiler",
		"clue": "Derisindeki kemikli çıkıntılar sırtında uzun sıralar oluştururdu.",
		"note": "Zırhlı dinozorların ilk akrabalarındandı. Fosilleri İngiltere’de deniz kıyısındaki kayalarda bulundu."
	},
	{
		"genus": "Styracosaurus", "epithet": "albertensis", "spoken": "Stirakozorus",
		"group": Group.FRILL, "period": "Geç Kretase", "mya": 76, "place": "Kanada",
		"meters": 5.5, "food": "Bitkiler",
		"clue": "Kemik yakasından geriye doğru altı iri diken uzanırdı.",
		"note": "Burnunun üstünde büyük bir boynuzu vardı. Başına arkadan bakıp yakasındaki uzun dikenleri say!"
	},
	{
		"genus": "Centrosaurus", "epithet": "apertus", "spoken": "Sentrozorus",
		"group": Group.FRILL, "period": "Geç Kretase", "mya": 76, "place": "Kanada",
		"meters": 5.0, "food": "Bitkiler",
		"clue": "Burnunda uzun bir boynuz, yakasında kıvrık çıkıntılar vardı.",
		"note": "Kanada’da birçok bireyin kemikleri bir arada bulundu. Belki de bu dinozorlar kalabalık sürülerle geziyordu."
	},
	{
		"genus": "Protoceratops", "epithet": "andrewsi", "spoken": "Protoseratops",
		"group": Group.FRILL, "period": "Geç Kretase", "mya": 75, "place": "Moğolistan",
		"meters": 1.8, "food": "Bitkiler",
		"clue": "Başının arkasındaki kemik yaka büyüdükçe genişlerdi.",
		"note": "Gagası bir papağanınkine benzerdi. Triceratops’un akrabasıydı ama onun gibi uzun boynuzları yoktu."
	},
	{
		"genus": "Chasmosaurus", "epithet": "belli", "spoken": "Kazmozorus",
		"group": Group.FRILL, "period": "Geç Kretase", "mya": 76, "place": "Kanada",
		"meters": 5.0, "food": "Bitkiler",
		"clue": "Uzun ve geniş yakası arkaya doğru köşeli bir şekil alırdı.",
		"note": "Yakasının kemiğinde iki kocaman açıklık vardı. Hayattayken bu açıklıkların üzerini deri kaplıyordu."
	},
	{
		"genus": "Pachyrhinosaurus", "epithet": "canadensis", "spoken": "Pakirinozorus",
		"group": Group.FRILL, "period": "Geç Kretase", "mya": 72, "place": "Kanada",
		"meters": 6.0, "food": "Bitkiler",
		"clue": "Burnunun üstünde geniş ve kalın bir kemik kabartı vardı.",
		"note": "Yavrularda bu kabartı çok daha küçüktü. Burnunu, sivri boynuzlu Styracosaurus’un burnuyla karşılaştır!"
	},
	{
		"genus": "Psittacosaurus", "epithet": "mongoliensis", "spoken": "Psitakozorus",
		"group": Group.FRILL, "period": "Erken Kretase", "mya": 120, "place": "Moğolistan",
		"meters": 2.0, "food": "Bitkiler",
		"clue": "Kıvrık gagası yüzünden adı “papağan kertenkelesi” anlamına gelir.",
		"note": "Yanaklarından iki yana küçük kemik çıkıntılar uzanırdı. Güçlü arka bacaklarının üzerinde yürürdü."
	},
	{
		"genus": "Iguanodon", "epithet": "bernissartensis", "spoken": "İguanodon",
		"group": Group.BEAK, "period": "Erken Kretase", "mya": 125, "place": "Belçika",
		"meters": 10.0, "food": "Bitkiler",
		"clue": "Başparmağı sivri bir diken gibiydi.",
		"note": "Ortadaki üç parmağı yürürken ağırlığını taşırdı. En küçük parmağı ise dalları kavramasına yardım etmiş olabilir."
	},
	{
		"genus": "Ouranosaurus", "epithet": "nigeriensis", "spoken": "Uranozorus",
		"group": Group.BEAK, "period": "Erken Kretase", "mya": 115, "place": "Nijer",
		"meters": 7.0, "food": "Bitkiler",
		"clue": "Sırtının üstünde yelken gibi yüksek bir sıra kemik vardı.",
		"note": "Bu kemikleri deri ya da daha kalın bir doku örtmüş olabilir. Yassı gagasıyla bitkileri koparırdı."
	},
	{
		"genus": "Corythosaurus", "epithet": "casuarius", "spoken": "Koritozorus",
		"group": Group.BEAK, "period": "Geç Kretase", "mya": 76, "place": "Kanada",
		"meters": 9.0, "food": "Bitkiler",
		"clue": "Başının üstündeki yuvarlak ibik bir miğfere benzerdi.",
		"note": "İbiğin içinden hava yolları geçerdi. Belki de sürüsüne seslenirken bu boşluklar sesini değiştirirdi."
	},
	{
		"genus": "Edmontosaurus", "epithet": "regalis", "spoken": "Edmontozorus",
		"group": Group.BEAK, "period": "Geç Kretase", "mya": 72, "place": "Kanada",
		"meters": 12.0, "food": "Bitkiler",
		"clue": "Geniş gagasının arkasında sık sıralar hâlinde dişler vardı.",
		"note": "Dişleri bitkileri öğütürdü. Bir fosilin başında kemikten oluşmayan, yumuşak bir ibik izi bulundu."
	},
	{
		"genus": "Lambeosaurus", "epithet": "lambei", "spoken": "Lambeozorus",
		"group": Group.BEAK, "period": "Geç Kretase", "mya": 76, "place": "Kanada",
		"meters": 9.0, "food": "Bitkiler",
		"clue": "Başındaki ibik yandan bakınca küçük bir baltaya benzerdi.",
		"note": "Önde geniş bir bölüm, arkada ince bir uzantı vardı. İbiğini Corythosaurus’un yuvarlak ibiğiyle karşılaştır."
	},
	{
		"genus": "Maiasaura", "epithet": "peeblesorum", "spoken": "Mayazora",
		"group": Group.BEAK, "period": "Geç Kretase", "mya": 76, "place": "ABD",
		"meters": 9.0, "food": "Bitkiler",
		"clue": "Fosillerinin yakınında yuvalar, yumurtalar ve yavrular bulundu.",
		"note": "Adı “iyi anne kertenkele” anlamına gelir. Yavrular bir süre yuvada kalmış ve büyüklerden yardım almış olabilir."
	},
	{
		"genus": "Pachycephalosaurus", "epithet": "wyomingensis", "spoken": "Pakisefalozorus",
		"group": Group.DOME, "period": "Geç Kretase", "mya": 67, "place": "ABD",
		"meters": 4.5, "food": "Belki bitkiler",
		"clue": "Başının üstündeki kemik, kalın bir kubbe gibi yükselirdi.",
		"note": "Kubbenin kenarında küçük çıkıntılar sıralanırdı. Bu kalın kubbeyi ne için kullandığı hâlâ bir bilmece!"
	},
]
const COUNT := Species.PACHYCEPHALOSAURUS + 1
const GROUPS := [
	"İri etçil", "İki ayaklı", "Uzun boyunlu", "Zırhlı", "Gagalı", "Bitki yiyen", "Kubbeli başlı", "Sürüngen"
]


static func title(id: int) -> String:
	return "T. rex" if id == Species.TYRANNOSAURUS else PAGES[id].genus


static func scientific(id: int) -> String:
	return PAGES[id].genus + " " + PAGES[id].epithet


static func classified(id: int) -> String:
	if id == Species.PTERANODON:
		return "Uçan sürüngen"
	if id == Species.ARCHELON:
		return "Deniz kaplumbağası"
	if PAGES[id].group == Group.OTHER:
		return "Deniz sürüngeni"
	if id == Species.MICRORAPTOR:
		return "Süzülen dinozor"
	return GROUPS[PAGES[id].group] + " dinozor"


static func length_text(id: int) -> String:
	return str(PAGES[id].meters).trim_suffix(".0").replace(".", ",") + " m"


static func measurement(id: int) -> String:
	return "Kanat açıklığı" if id == Species.PTERANODON else "Uzunluk"
