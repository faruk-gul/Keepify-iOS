# 📝 Keepify-iOS

> Modern, koyu temalı ve Google Keep'ten ilham alan premium bir iOS not uygulaması. 

Keepify-iOS, klasik sarı Google Keep görünümünü birebir kopyalamak yerine, **daha editoryal ve premium bir dark mode estetiği** sunacak şekilde tasarlanmıştır. Proje, SwiftUI ile asimetrik kart akışı (masonry) hissi veren bir arayüz ve SwiftData ile güçlü bir yerel veri kalıcılığı sunar.

![Swift](https://img.shields.io/badge/Swift-FA7343?style=for-the-badge&logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-000000?style=for-the-badge&logo=swift&logoColor=white)
![iOS 17+](https://img.shields.io/badge/iOS-17%2B-000000?style=for-the-badge&logo=apple&logoColor=white)
![Status](https://img.shields.io/badge/Status-Active-success?style=for-the-badge)

---

## ✨ Özellikler

- **Modern Arayüz:** Siyah tonların hakim olduğu cam hissiyatlı paneller ve güçlü tipografi.
- **Dinamik Yerleşim:** Asimetrik iki kolonlu (masonry benzeri) not akışı.
- **Hızlı ve Akıcı:** Anında not oluşturma, düzenleme ve arama çubuğu ile filtreleme.
- **Zengin İçerik:** - Fotoğraf ve galeri desteği.
  - Checklist (yapılacaklar listesi) özellikli not editörü.
  - Renk seçilebilir not kartları.
- **Kategorizasyon:** Sabitlenen (Pinned) notları üstte tutma ve arşivleme akışı.

---

## 🛠 Kullandığım Teknolojiler

- **Dil:** Swift
- **Arayüz:** SwiftUI & PhotosUI
- **Veritabanı:** SwiftData (Kalici yerel veritabanı)
- **Geliştirme Ortamı:** Xcode 16+
- **Minimum Sürüm:** iOS 17+

---

## 📱 Ekran Yapısı

### 🏠 Ana Ekran
- Hızlı arama çubuğu
- Notlar ve arşiv arasında kolay geçiş
- Pinned (Sabitlenmiş) ve diğer notlar ayrımı
- Not boyuna göre dengeli kolon dağılımı
- Alt kısımda kompakt bilgi kartı

### ✍️ Not Editörü
- Başlık ve içerik girişi
- Checklist elemanları ekleme, silme ve tamamlama
- Kart rengi seçimi (Premium dark mode uyumlu renk paleti)
- Pinleme ve arşiv durumunu değiştirme
- PhotosUI entegrasyonu ile galeriden fotoğraf ekleme

---

## 💾 Veri Yapısı (SwiftData)

Uygulama temel CRUD (Oluştur, Oku, Güncelle, Sil) işlemlerini yerel olarak gerçekleştirir. Temel `Note` modeli şu alanları içerir:

- `title` (Başlık)
- `content` (İçerik)
- `createdAt` / `updatedAt` (Zaman damgaları)
- `isPinned` / `isArchived` (Durum bayrakları)
- `color` (Kart rengi)
- `photoData` (Görsel verisi)
- `checklistItems` (Liste elemanları)

---

## 🚀 Kurulum

Projeyi kendi bilgisayarında çalıştırmak için aşağıdaki adımları izleyebilirsin:

**1. Projeyi klonla:**
```bash
git clone [https://github.com/faruk-gul/Keepify-iOS.git](https://github.com/faruk-gul/Keepify-iOS.git)
cd Keepify-iOS
