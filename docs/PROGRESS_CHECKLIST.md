# MiniBale iOS Learning Roadmap & Progress Checklist

> **Progress Keseluruhan:** `2 / 38 sub-step selesai` (Sedang di **Milestone 0 — Step 0.3**)  
> Referensi utama: [IOS_LEARNING_SANDBOX_BLUEPRINT.md](../IOS_LEARNING_SANDBOX_BLUEPRINT.md)

---

## Milestone 0 — Setup Workspace, `.xcconfig`, & Custom Lifecycle
*Target: App UIKit murni tanpa Storyboard/SceneDelegate, punya env Dev/Prod, dan custom `TimerApplication`.*

- [x] **Step 0.1 — Setup folder & buat project Xcode `MiniBale`**
  - [x] Buat struktur folder monorepo (`MiniBale/`, `docs/`, `SharedSwiftPackages/`, `BaleModules/`)
  - [x] Buat Xcode App Project `MiniBale` (UIKit/Storyboard template, Swift)
  - [x] Set Minimum Deployment ke iOS 15.6
  - [x] Verifikasi `⌘R` berhasil jalan di iPhone Simulator (layar putih)
- [x] **Step 0.2 — Bersihkan `Main.storyboard` & `SceneDelegate`**
  - [x] Hapus `Main.storyboard`, `SceneDelegate.swift`, dan `ViewController.swift` bawaan
  - [x] Bersihkan key `Application Scene Manifest` & `Main storyboard file base name` di `Info.plist` / Build Settings
  - [x] Siapkan `var window: UIWindow?` di `AppDelegate`
- [ ] **Step 0.3 — Konfigurasi Environment (`.xcconfig` → `Info.plist` → `Environment.swift`)** *(Sedang dikerjakan)*
  - [ ] Buat `DevConfig.xcconfig` & `ProdConfig.xcconfig` (termasuk trik `https:/$()/`)
  - [ ] Hubungkan `.xcconfig` ke Build Configuration (`Debug` / `Release`) di Xcode Project
  - [ ] Mapping variabel `$(BASE_URL)`, `$(VARIANT)`, `$(URL_DEEPLINK)`, `$(HMAC_SHA256_KEY)` di `Info.plist`
  - [ ] Buat caseless `enum Environment` untuk membaca `Bundle.main.infoDictionary`
- [ ] **Step 0.4 — Custom Entry Point `main.swift` & `TimerApplication`**
  - [ ] Hapus `@main` dari `AppDelegate.swift` dan buat `main.swift` (`UIApplicationMain`)
  - [ ] Buat `IdleTimerControlling` protocol & `TimerApplication: UIApplication` (intercept touch via `sendEvent(_:)`)
  - [ ] Tambahkan `Notification.Name.appTimeout` untuk simulasi idle auto-logout
- [ ] **Step 0.5 — Bootstrap `AppDelegate` & Root `UINavigationController`**
  - [ ] Buat layar placeholder pertama (programmatic UIKit) yang menampilkan `Environment.config` & `Environment.baseURL`
  - [ ] Bungkus di `UINavigationController` pada `AppDelegate`
  - [ ] Uji idle timeout (misal set 5 detik sementara) hingga notifikasi `.appTimeout` terpicu di Console

---

## Milestone 1 — Local SPM `UtilityLibrary` & `SharedModel` (+ Git Submodule)
*Target: Fondasi monorepo Local Swift Packages sebagai Git Submodule, DI Container, Property Wrappers, dan Thread-Safe Caching.*

- [ ] **Step 1.1 — Setup `SharedSwiftPackages/SharedModel` (sebagai Git Submodule)**
  - [ ] Buat local Swift Package `SharedModel` dengan repo Git terpisah & mount via `git submodule add` ke `SharedSwiftPackages/SharedModel`
  - [ ] Tambahkan `AccountModel`, `AppLanguage`, dan pindahkan `IdleTimerControlling` ke `SharedModel`
  - [ ] Link `SharedModel` ke target aplikasi `MiniBale` & latih alur commit submodule → update pointer di root repo
- [ ] **Step 1.2 — Setup `SharedSwiftPackages/UtilityLibrary` & DI Container**
  - [ ] Buat local Swift Package `UtilityLibrary`
  - [ ] Implementasikan `protocol Module`, `final class Injector` (`shared`, `register`, `resolve`, `resolveOrNil`), dan `@propertyWrapper struct Inject<T>`
  - [ ] Pahami aturan urutan registrasi DI di `AppDelegate` & access control (`public` vs `internal`)
- [ ] **Step 1.3 — Custom Property Wrappers (`@Currency` & `PublishedBinding`)**
  - [ ] Implementasikan `@Currency` berbasis `Decimal?` (bukan `Double`/`Float`) + formatter Rupiah
  - [ ] Implementasikan `PublishedBinding<Value>` (`getter`, `setter`, `publisher`) untuk two-way binding
- [ ] **Step 1.4 — Caching Layer & `@PublishedCached`**
  - [ ] Implementasikan `CacheStorage` (`MemoryStorage` thread-safe dengan `DispatchQueue` concurrent + `.barrier`)
  - [ ] Implementasikan `UserDefaultsStorage` & `FileStorage` (`Library/Caches/*.json`)
  - [ ] Implementasikan `@PublishedCached(key:namespace:policy:)`
- [ ] **Step 1.5 — Unit Test Pertama (`XCTest`)**
  - [ ] Tulis unit test untuk `Injector` (`register`, `resolve`, override mock)
  - [ ] Tulis unit test untuk `@Currency` & `MemoryStorage` di `UtilityLibraryTests`

---

## Milestone 2 — Local SPM `BaleUI` (Custom Declarative UIKit DSL & SwiftUI Preview Interop)
*Target: DSL deklaratif ala React di atas UIKit + Combine, `AppRouter`, dan Live Preview `#Preview`.*

- [ ] **Step 2.1 — Fondasi `BaleUI` & `managedCancellables`**
  - [ ] Buat local Swift Package `BaleUI`
  - [ ] Implementasikan `DeclarativeView` & `NSObject.managedCancellables` dengan `objc_getAssociatedObject`
- [ ] **Step 2.2 — `@resultBuilder UIStackViewBuilder` & Layout Containers**
  - [ ] Implementasikan `@resultBuilder struct UIStackViewBuilder`
  - [ ] Implementasikan `VStackView`, `HStackView`, `ZStackView`, `ScrollStackView`, dan `SpacerView`
- [ ] **Step 2.3 — Reactive Containers & Fluent Modifiers**
  - [ ] Implementasikan `StateView<T>`, `EitherView`, dan `ForEachView`
  - [ ] Implementasikan fluent modifiers (`.padding`, `.backgroundColor`, `.cornerRadius`, `.border`, `.isHidden`, `.onTapGesture`)
- [ ] **Step 2.4 — Base Screen & Navigation Core**
  - [ ] Implementasikan `open class BuilderLayoutVC` & `open class BaleBaseVC` (dengan log `deinit` untuk deteksi leak)
  - [ ] Implementasikan `protocol AppRouting` & `final class AppRouter`
- [ ] **Step 2.5 — Komponen UI Dasar**
  - [ ] Bangun `BaleToolbarView`, `BaleButton`, dan `BaleFieldView` (terikat ke `PublishedBinding`)
- [ ] **Step 2.6 — Interop SwiftUI Modern (`UIViewControllerRepresentable` & `#Preview`)**
  - [ ] Implementasikan `UIViewControllerPreview<VC: UIViewController>` menggunakan `UIViewControllerRepresentable`
  - [ ] Buat 1 contoh layar DSL dan uji Live Preview via `#Preview` di Xcode Canvas

---

## Milestone 3 — Local SPM `NetworkLibrary` (& Opsional `BaleMacro`)
*Target: API layer berbasis `Combine` + `Alamofire` + `SwiftyJSON` dengan mode mock lokal.*

- [ ] **Step 3.1 — Setup `NetworkLibrary` & External SPM Dependencies**
  - [ ] Buat local Swift Package `NetworkLibrary`
  - [ ] Tambahkan dependency `Alamofire` dan `SwiftyJSON` di `Package.swift`
- [ ] **Step 3.2 — Serialization Asimetris & Error Model**
  - [ ] Implementasikan `APIError` & `MappedError`
  - [ ] Implementasikan `Encodable.toDictionary()` (Request) & `protocol JSONInitializable` + `BaseResponse<T>` (Response)
- [ ] **Step 3.3 — Request Headers & Security Signer**
  - [ ] Implementasikan `APIHeaderManager`
  - [ ] Implementasikan `Signer` (`HMAC-SHA256` via `CryptoKit` menggunakan key dari `Environment`)
- [ ] **Step 3.4 — `protocol Networking` (`Combine.Future`) & Mode Mock**
  - [ ] Bungkus `AF.request(...).validate().responseData` ke dalam `Future<ResponseData, APIError>`
  - [ ] Tambahkan mekanisme `isMock` lokal agar semua fitur sandbox berjalan mulus tanpa backend real
- [ ] **Step 3.5 — *(Opsional)* `BaleMacro` dengan `SwiftSyntax`**
  - [ ] Eksplorasi pembuatan macro `@JSONInit` & `@JSONKey`

---

## Milestone 4 — Simulasi Legacy Core App dengan VIPER
*Target: Menguasai arsitektur Gen 1/Gen 2 kantor (`VTP`/`PTV`/`PTI`/`ITP`/`PTR`, `.xib`, Keychain, `UITabBarController`).*

- [ ] **Step 4.1 — Modul `Splash` (VIPER 5-Protokol)**
  - [ ] Buat `SplashProtocol` (`VTP`, `PTV`, `PTI`, `ITP`, `PTR`), `SplashVC`, `SplashPresenter`, `SplashInteractor`, `SplashRouter`
  - [ ] Verifikasi ownership memori (`weak var view` di Presenter, `weak var presenter` di Interactor)
- [ ] **Step 4.2 — Modul `QuickAccess` (Latihan `.xib` & SnapKit)**
  - [ ] Bangun 1 layar menggunakan `.xib` (`@IBOutlet`, `@IBAction`) + SnapKit agar terbiasa membaca layar legacy kantor
- [ ] **Step 4.3 — Modul `Login` + Keychain & Biometric Mock**
  - [ ] Buat wrapper Keychain (`SecItemAdd`, `SecItemCopyMatching`, `SecItemDelete`) untuk simpan token sesi
  - [ ] Tambahkan autentikasi biometrik lokal (`LAContext`)
- [ ] **Step 4.4 — `MainTabbar` & Integrasi Idle Timer**
  - [ ] Bangun `MainTabbarView` (`UITabBarController`) dengan tab Home, Transfer, Mortgage
  - [ ] Sambungkan `AppSetting.shared.isAfterLogin = true` agar `TimerApplication` aktif setelah login

---

## Milestone 5 — `CoreDomains` & `CoreNavigation`
*Target: Shared Domain Store lintas fitur & komponen autentikasi transaksi `BaleMpin`.*

- [ ] **Step 5.1 — Local SPM `CoreNavigation`**
  - [ ] Buat package `CoreNavigation` berisi protokol `*Building` & `*Bridging` lintas modul
- [ ] **Step 5.2 — Local SPM `CoreDomains` & `AccountStore`**
  - [ ] Buat package `CoreDomains`
  - [ ] Implementasikan `AccountStore` (`@Published var sofData`, `selectedAccount`) dengan `MyAccountService`
- [ ] **Step 5.3 — `BaleMpin` (MVVM + `PassthroughSubject`)**
  - [ ] Implementasikan `MPINEvent` & `MPINViewModel` (`@Published private(set)` + `events`)
  - [ ] Bangun `BaleMpinViewController` menggunakan `BaleUI` DSL
- [ ] **Step 5.4 — `ScreenCaptureProtector`**
  - [ ] Proteksi area input MPIN dari screenshot/screen recording (`UITextField.isSecureTextEntry` canvas + `hitTest` forwarding)

---

## Milestone 6 — Feature SPM 1: `TransferModule` (`@Published` Store + Bridging)
*Target: Fitur mandiri pertama di `BaleModules/` dengan komunikasi lintas modul lewat Bridging.*

- [ ] **Step 6.1 — Setup `BaleModules/TransferModule`**
  - [ ] Buat standalone package `TransferModule` (tidak boleh `import MainApp`)
  - [ ] Buat `TransferModuleProvider: Module` & daftarkan di `AppDelegate`
- [ ] **Step 6.2 — Layar Inquiry & Input Nominal**
  - [ ] Bangun `TransferFeature` (`@Published` store) & layar input rekening + nominal (`@Currency` + `PublishedBinding`)
- [ ] **Step 6.3 — Integrasi `AccountStore` & Konfirmasi**
  - [ ] Ambil daftar rekening sumber dana dari `AccountStore` via `@Inject`
  - [ ] Bangun layar konfirmasi detail transfer
- [ ] **Step 6.4 — Bridging ke `BaleMpin` & Layar Resi**
  - [ ] Definisikan `TransferBridging` di SPM & implementasikan `TransferDestinationManager` di `MainApp/Providers/`
  - [ ] Sambungkan alur Konfirmasi → `BaleMpin` → Layar Resi Transfer

---

## Milestone 7 — Feature SPM 2: `MortgageModule` (Custom TCA `Store<Feature>`)
*Target: Menguasai Custom Lightweight TCA kantor (`FeatureProtocol`, `Effect`, `Store`, `store.scope`).*

- [ ] **Step 7.1 — Bangun Mesin Custom TCA di `UtilityLibrary`**
  - [ ] Implementasikan `EmptyDataStore`, `FeatureProtocol`, `Effect<Action>`, `@dynamicMemberLookup Store<Feature>`, dan `store.scope`
- [ ] **Step 7.2 — Setup `BaleModules/MortgageModule` & Katalog Properti**
  - [ ] Buat standalone package `MortgageModule`
  - [ ] Implementasikan `AuctionScheduleFeature` + search debounce (`.debounce(for: .milliseconds(250))`)
- [ ] **Step 7.3 — Nested Feature dengan `store.scope`**
  - [ ] Buat child filter bottom sheet (`FilterFeature`) yang di-scope dari parent `Store`
  - [ ] Hubungkan aksi child → parent dengan `Effect.fromChild` / `mapAction`
- [ ] **Step 7.4 — Bridging `MortgageDestinationManaging`**
  - [ ] Implementasikan `MortgageDestinationManager` di `MainApp/Providers/` untuk navigasi ke layar milik `MainApp`

---

## Milestone 8 — Comprehensive Unit Testing & Memory Leak Audit
*Target: Memastikan kualitas kode, testability DI, dan nol memory leak.*

- [ ] **Step 8.1 — Unit Test `AccountStoreTests`**
  - [ ] Buat `MockMyAccountService` berbasis `PassthroughSubject` & uji state publish dengan `XCTestExpectation`
- [ ] **Step 8.2 — Unit Test `TransferFeatureTests` & `MortgageFeatureTests`**
  - [ ] Uji reducer TCA & async effect dengan helper `awaitPublisher`
- [ ] **Step 8.3 — Audit Memory Leak (ARC)**
  - [ ] Uji navigasi push/pop seluruh layar dan verifikasi log `deinit Screen ...` muncul setiap kali layar ditutup
  - [ ] Verifikasi di Xcode Memory Graph Debugger bahwa ada **0 retain cycle**
