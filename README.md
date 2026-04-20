Keepify-iOS
Modern, koyu temali ve Google Keep'ten ilham alan bir iOS not uygulamasi. Proje SwiftUI ile arayuz, SwiftData ile yerel veri kaliciligi kullanilarak gelistirildi.

Preview
Asimetrik kart akisi hissi veren iki kolonlu masonry benzeri not yerlesimi
Premium dark mode arayuzu
Hizli not olusturma ve duzenleme deneyimi
Foto, checklist, pinleme ve arsivleme destekli notlar
Ozellikler
SwiftUI tabanli modern iOS arayuzu
SwiftData ile kalici yerel veritabani
Arama cubugu ile notlar icinde filtreleme
Sabitlenen notlari ustte tutma
Arsiv akisi
Renk secilebilir not kartlari
Checklist destekli not editörü
PhotosUI ile galeri/fotograf ekleme
Koyu tema odakli ozgun tasarim
Kullandigim Teknolojiler
Swift
SwiftUI
SwiftData
PhotosUI
Xcode 16+
iOS 17+
Ekran Yapisi
Ana Ekran
Arama cubugu
Notlar ve arsiv arasinda gecis
Pinned ve diger notlar ayrimi
Asimetrik iki kolonlu not akisi
Altta kompakt bilgi karti
Not Editoru
Baslik ve icerik girisi
Checklist elemanlari ekleme/silme/tamamlama
Kart rengi secimi
Pin ve arsiv durumunu degistirme
Galeriden fotograf ekleme
Proje Yapisi
keep-clone-ios/
├── KeepCloneApp.xcodeproj
├── .gitignore
├── README.md
└── KeepCloneApp/
    ├── KeepCloneApp.swift
    ├── ContentView.swift
    ├── Note.swift
    ├── NotesStore.swift
    ├── NoteCardView.swift
    ├── NoteEditorView.swift
    ├── README.md
    └── Assets.xcassets/
Kurulum
1. Projeyi klonla
git clone https://github.com/faruk-gul/Keepify-iOS.git
cd Keepify-iOS
2. Xcode ile ac
open KeepCloneApp.xcodeproj
3. Calistir
Xcode icinde bir iPhone simulator sec
Cmd + R ile uygulamayi baslat
Gereksinimler
macOS
Xcode 16 veya ustu
iOS 17 simulator veya gercek cihaz
Veri Yapisi
Not modeli su alanlari icerir:

title
content
createdAt
updatedAt
isPinned
isArchived
color
photoData
checklistItems
Bu yapi sayesinde uygulama temel CRUD islemlerini yerel olarak gerceklestirir:

Not ekleme
Not listeleme
Not guncelleme
Not silme
Tasarim Notlari
Bu proje, klasik sari Google Keep gorunumunu birebir kopyalamak yerine daha editoral ve premium bir dark mode estetik sunacak sekilde tasarlandi.

Arayuzde odaklanilan noktalar:

Daha guclu tipografi
Siyah tonlarin hakim oldugu cam hissiyatli paneller
Kart bazli hiyerarsi
Not boyuna gore daha dengeli kolon dagilimi
Gelistirme Fikirleri
Surukle birak ile not siralama
Etiket sistemi
Hatirlaticilar
iCloud senkronizasyonu
Widget destegi
Favori filtreleri
Durum
Proje aktif gelistirme mantigiyla hazirlandi ve portfolyo / ogrenme amacli kullanima uygundur.

Lisans
Bu proje su an icin ogrenme ve portfolyo amaclidir. Istersen daha sonra MIT License da ekleyebiliriz.
