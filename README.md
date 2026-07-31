# ESHOT iOS App

SwiftUI ile hazırlanmış ESHOT iOS uygulaması.

## Özellikler

- İzmir Büyükşehir Belediyesi Açık Veri Portalı üzerinden gerçek ESHOT hat ve durak verileri
- ESHOT/İZTEK açık API üzerinden durağa yaklaşan otobüs bilgileri
- Hat arama, hat detayı, gerçek hareket saatleri ve güzergah durakları
- Durak arama, durak detayı ve yaklaşan otobüs listesi
- MapKit ile durak haritası
- İzmirim Kart demo ekranı ve demo bakiye yükleme akışı
- Favori hat/durak ekleme altyapısı

## Kullanılan Veri Kaynakları

- Otobüs Hatları: `https://acikveri.bizizmir.com/api/3/action/datastore_search?resource_id=bd6c84f8-49ba-4cf4-81f8-81a0fbb5caa3`
- Otobüs Durakları: `https://acikveri.bizizmir.com/api/3/action/datastore_search?resource_id=0c791266-a2e4-4f14-82b8-9a9b102fbf94`
- Otobüs Hareket Saatleri: `https://acikveri.bizizmir.com/api/3/action/datastore_search?resource_id=c6fa6046-f755-47d7-b69e-db6bb06a8b5a`
- Durağa Yaklaşan Otobüsler: `https://openapi.izmir.bel.tr/api/iztek/duragayaklasanotobusler/{durakId}`

## Gereksinimler

- Xcode 16 veya üstü önerilir
- iOS 17.0+
- Swift 5

## Çalıştırma

1. `ESHOTApp.xcodeproj` dosyasını Xcode ile açın.
2. `ESHOTApp` scheme'ini seçin.
3. iPhone Simulator veya fiziksel cihaz seçip çalıştırın.

## Proje Yapısı

```text
ESHOTApp/
├── Models/              # Hat, durak, varış, hareket saati ve kart modelleri
├── Services/            # Canlı ESHOT servisleri
├── ViewModels/          # Uygulama state yönetimi
├── Views/               # SwiftUI ekranları
└── Resources/           # Info.plist ve asset catalog
```

## Not

Hat, durak, hareket saati ve yaklaşan otobüs verileri canlı açık veri servislerinden alınır. İzmirim Kart bakiyesi kişisel kullanıcı/kart doğrulaması gerektirdiği için bu sürümde demo ekran olarak bırakılmıştır.
