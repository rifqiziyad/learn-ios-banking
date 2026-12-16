# Blueprint Belajar iOS Swift & Konteks AI Sandbox (Pola Enterprise Mobile Banking `bale by BTN`)

> **Cara Memakai File Ini di Folder Belajar Baru Anda:**
> 1. Pindahkan file ini ke folder baru khusus belajar iOS Anda (misalnya `~/Documents/Belajar-iOS/mini-bale-sandbox/`).
> 2. Anda bahkan bisa menduplikasi atau me-rename file ini menjadi `GEMINI.md` / `CLAUDE.md` / `AGENTS.md` di root folder proyek baru tersebut, atau meminta AI di chat baru: *"Baca `IOS_LEARNING_SANDBOX_BLUEPRINT.md` secara penuh sebelum menjawab, lalu bantu saya mulai dari Milestone 0."*
> 3. Seluruh contoh URL, bundle ID, dan key di dokumen ini telah disanitasi menjadi dummy placeholder yang aman, namun **struktur arsitektur, pola desain, penamaan tipe, dan syntax Swift-nya 100% mereplikasi pola codebase real**.

---

## BAGIAN 0 — INSTRUKSI PENYELARASAN UNTUK AI ASSISTANT DI PROYEK BARU

*(Bagian ini ditujukan langsung kepada AI Assistant di workspace baru agar tidak melenceng dari tujuan belajar user.)*

### 0.1 Profil & Preferensi Developer
- **Background User**: Experienced **React + TypeScript** developer (terbiasa dengan Hooks `useState`/`useEffect`/`useMemo`, Props, Context, Redux Toolkit / Zustand, RxJS, Axios + Interceptors, `async/await`, Monorepo `npm`/`pnpm` workspaces, `.env`, ESLint/Prettier, Jest).
- **Tujuan Belajar**: User **TIDAK MAU belajar teori Swift acak atau tutorial SwiftUI generik**. User ingin membangun **aplikasi Sandbox Mini Mobile Banking ("MiniBale") dari nol** yang memakai **arsitektur, custom framework internal, dan syntax yang SAMA PERSIS** dengan codebase produksi yang harus di-maintain user.
- **Bahasa**: Gunakan **Bahasa Indonesia** yang ringkas, tajam, dan praktis. Seluruh istilah teknis (`struct`, `protocol`, `Publisher`, `AnyCancellable`, `retain cycle`, `ViewController`, `reducer`, dll.) tetap dalam **Bahasa Inggris**.
- **Gaya Mengajar**:
  1. Selalu petakan konsep baru dari mental model **React/TypeScript → Swift** terlebih dahulu dalam 2–3 kalimat.
  2. Bangun secara bertahap mengikuti **Milestone 0 s/d Milestone 8** di Bagian 11 dokumen ini.
  3. Di setiap milestone, jelaskan *mengapa* kode ditulis demikian (terutama perilaku memori ARC `[weak self]`, value vs reference type, dan batas modul `public` vs `internal`), tulis kodenya, pastikan bisa di-build/test di Xcode, lalu beri latihan modifikasi kecil agar user benar-benar menulis dan memahami sendiri.

### 0.2 Pantangan Keras bagi AI Assistant (JANGAN LAKUKAN INI!)
Codebase real yang harus di-maintain user memiliki minimum deployment target **iOS 13.0** dan memakai fondasi custom di atas **UIKit + Combine**. Oleh karena itu, saat membimbing di proyek sandbox:
1. **JANGAN** membuat aplikasi berbasis pure SwiftUI (`@main struct MyApp: App`, `WindowGroup`, `NavigationStack`, `@Observable` macro iOS 17+). Gunakan **`main.swift` → `TimerApplication` → `AppDelegate` → `UINavigationController`** seperti di Bagian 2.
2. **JANGAN** menulis layar fitur modern dengan storyboard/XIB ataupun pure SwiftUI `View`; gunakan **Custom Declarative UIKit DSL (`BaleBaseVC` / `BuilderLayoutVC`, `@resultBuilder UIStackViewBuilder`, `VStackView`, `HStackView`, `ZStackView`, `StateView`, `ForEachView`)** yang dibangun sendiri di package `BaleUI` (lihat Bagian 5), **KECUALI** pada modul simulasi Legacy yang memang sengaja memakai **VIPER + UIKit/SnapKit/XIB** (lihat Bagian 8) agar user menguasai kedua era codebase!
3. **JANGAN** memakai `async/await` + `URLSession` murni sebagai pola utama API layer. Pola utama networking di project real adalah **`Combine` (`AnyPublisher<ResponseData, APIError>`, `Future`) + `Alamofire` + `Encodable` (untuk Request) + `SwiftyJSON` / `JSONInitializable` (untuk Response)** (lihat Bagian 9).
4. **JANGAN** memakai CoreData, SwiftData, atau Realm. Gunakan **`UserDefaults`**, **Keychain (`SecItem*`)**, dan **`@PublishedCached` (`CacheStorage`: Memory, UserDefaults, JSON File)** (lihat Bagian 10).

### 0.3 Starter Prompt (Copy-Paste Saat Membuka Chat Baru)
```text
Baca file IOS_LEARNING_SANDBOX_BLUEPRINT.md di folder ini sampai tuntas.
Ikuti seluruh aturan di BAGIAN 0 tanpa terkecuali:
- Saya developer React + TypeScript yang sedang membangun sandbox mini mobile banking dari nol agar 100% paham codebase iOS real kantor saya.
- Jangan kasih teori acak dan jangan melenceng ke tutorial SwiftUI murni. Semua konsep, nama abstraksi, dan syntax wajib mengikuti blueprint ini.
- Jelaskan dalam Bahasa Indonesia (istilah teknis tetap English).
Mari kita mulai dari Milestone 0: bantu saya menyiapkan struktur workspace Xcode + Local Swift Packages pertama dan jelaskan langkah demi langkah.
```

---

## BAGIAN 1 — PETA BESAR ARSITEKTUR CODEBASE REAL (3 GENERASI)

Di codebase real, ada **3 generasi arsitektur** yang hidup berdampingan dalam satu aplikasi:

| Generasi | Lokasi di Project Real | Pola UI | State & Logic | Networking | Kapan Anda Menyentuhnya? |
|---|---|---|---|---|---|
| **Gen 1 (Legacy Core)** | `btn_ios/Modules/*` & `MobileKeyboardBTN/Modules/*` | UIKit `.xib` & `.storyboard` (`@IBOutlet`, `@IBAction`) | **VIPER** (`View`, `Interactor`, `Presenter`, `Entity`, `Router`, 5 `Protocol`) | `ApiRequest.shared` / `APIService.shared` (Callback Closure) | Saat bugfix di layar lama (Splash, Login, TabBar, Home lama, Payment lama). |
| **Gen 2 (Transisional)** | `btn_ios/BaleModules/*` & sebagian `CoreDomains` | Programmatic UIKit + **SnapKit** (`snp.makeConstraints`) & komponen `BaleUI` | **VIPER + Module Factory + DI `@Inject`** atau **MVVM + Combine** (`MPINViewModel`) | Campuran `Networking` Combine & legacy service | Saat menyentuh Transfer, QR, Purchase, BalePinjam, atau komponen MPIN shared. |
| **Gen 3 (Modern Modular SPM)** | `BaleModules/*` (`MortgageModule`, `OpenAccountModule`, `HelpCenterModule`, `LifeStyleModule`) + `SharedSwiftPackages/*` | **Custom Declarative UIKit DSL** (`BaleBaseVC`, `VStackView`, `StateView`) + `UIKitPreview` | **Custom Lightweight TCA** (`FeatureProtocol`, `Store<Feature>`, `Effect`) atau **`@Published` Feature/Domain Store** + `@Inject` | `NetworkLibrary` (`Networking` protocol + `Combine` + `@ServiceProtocol` / `@JSONInit` Macros) | Saat membangun fitur baru atau me-maintain modul SPM modern. |

### Diagram Arsitektur & Aliran Dependency Sandbox ("MiniBale")
```
MainApp (Target Aplikasi Utama: iOS 13+)
 ├── main.swift → TimerApplication → AppDelegate (Bootstrap DI Injector.shared & Root UINavigationController)
 ├── LegacyModules/ (Simulasi Gen 1 VIPER: Splash → QuickAccess → Login → MainTabbar)
 ├── Providers/ (Implementasi Bridging / DestinationManager dari SPM Feature ke MainApp)
 │
 ├── Local Swift Packages — SharedSwiftPackages/ (Fondasi Inti)
 │    ├── UtilityLibrary   (Injector + @Inject, TCA Store/Feature/Effect, @PublishedBinding, @Currency, @PublishedCached, Signer)
 │    ├── SharedModel      (Entity lintas modul: AccountModel, AppLanguage, IdleTimerControlling)
 │    ├── BaleMacro        (SwiftSyntax Macros: @JSONInit, @JSONKey, @ServiceProtocol, @ServiceImpl, @PublishedBindable)
 │    ├── BaleUI           (BaleBaseVC, BuilderLayoutVC, @resultBuilder UIStackViewBuilder, DeclarativeView modifiers, AppRouter)
 │    ├── NetworkLibrary   (Protocol Networking + Alamofire + SwiftyJSON JSONInitializable + APIError + Services)
 │    ├── CoreNavigation   (Protocol *Building & *Bridging lintas modul)
 │    └── CoreDomains      (Shared Domain Store seperti AccountStore & layar autentikasi transaksi BaleMpin)
 │
 └── Local Swift Packages — BaleModules/ (Fitur Mandiri)
      ├── TransferFeatureModule  (Contoh pakai @Published Feature/Domain Store + BaleUI DSL)
      └── MortgageFeatureModule  (Contoh pakai Custom TCA Store<Feature> + store.scope + BaleUI DSL)
```

> **Aturan Emas Modularisasi SPM**: Package di `BaleModules/*` **TIDAK BOLEH** `import MainApp` dan **TIDAK BOLEH** saling import sesama `BaleModules/*`. Jika `MortgageFeatureModule` ingin membuka layar `Login` atau `MPIN` milik `MainApp`, ia harus memanggil `protocol MortgageDestinationManaging` (yang didefinisikan di modul/CoreNavigation, diimplementasikan oleh `MortgageDestinationManager` di `MainApp`, dan disuntikkan via `@Inject`)!

---

## BAGIAN 2 — LIFECYCLE, BUILD CONFIG (`.xcconfig`), & ENTRY POINT

### 2.1 `.xcconfig` → `Info.plist` → `Environment.swift` (Padanan `.env` di Vite/Next.js)
Di iOS tidak ada file `.env` yang otomatis terbaca saat runtime. Alurnya terdiri dari 3 tahap:

**1. File `DevConfig.xcconfig`** *(catatan trik syntax: `//` dianggap komentar di xcconfig, sehingga `https://` ditulis `https:/$()/`)_*:
```ini
BASE_URL = https:/$()/api-dev.sandboxbank.local/
APP_NAME = MiniBale Dev
APP_IDENTIFIER = com.sandbox.minibale.dev
VARIANT = DEV
URL_DEEPLINK = minibaledev
HMAC_SHA256_KEY = dummy_dev_hmac_secret_key_2026
```

**2. Mapping di `Info.plist`**:
```xml
<key>Base URL</key>
<string>$(BASE_URL)</string>
<key>Config</key>
<string>$(VARIANT)</string>
<key>URL Deep Link</key>
<string>$(URL_DEEPLINK)</string>
<key>HMAC SHA256 SECRET KEY</key>
<string>$(HMAC_SHA256_KEY)</string>
```

**3. Pembacaan Runtime di `Environment.swift`** *(memakai caseless `enum` sebagai pure namespace yang tidak bisa di-instantiate)*:
```swift
import Foundation

enum Environment {
    enum Keys {
        enum Plist {
            static let baseURL = "Base URL"
            static let config = "Config"
            static let urlDeepLink = "URL Deep Link"
            static let hmacKey = "HMAC SHA256 SECRET KEY"
        }
    }

    private static let infoDictionary: [String: Any] = {
        guard let dict = Bundle.main.infoDictionary else {
            fatalError("Info.plist tidak ditemukan")
        }
        return dict
    }()

    static let baseURL: URL = {
        guard let str = infoDictionary[Keys.Plist.baseURL] as? String,
              let url = URL(string: str) else {
            fatalError("Base URL belum diset di Info.plist")
        }
        return url
    }()

    static let config: String = {
        guard let str = infoDictionary[Keys.Plist.config] as? String else {
            fatalError("Config belum diset")
        }
        return str
    }()
}
```

### 2.2 Custom Entry Point `main.swift` & `TimerApplication` (Global Idle Session Timeout)
Aplikasi perbankan wajib auto-logout bila layar tidak disentuh selama *N* detik (misal 300 detik). Alih-alih memasang listener di tiap layar, project real memakai `main.swift` untuk mengganti class `UIApplication` dengan subclass `TimerApplication`:

**`main.swift`** *(pastikan tidak ada `@main` di `AppDelegate.swift`!)*:
```swift
import Foundation
import UIKit

UIApplicationMain(
    CommandLine.argc,
    CommandLine.unsafeArgv,
    NSStringFromClass(TimerApplication.self),
    NSStringFromClass(AppDelegate.self)
)
```

**`TimerApplication.swift`**:
```swift
import UIKit

public protocol IdleTimerControlling: AnyObject {
    func disableIdleTimer()
    func enableIdleTimer()
    func getCurrentTimeout() -> TimeInterval
    func sendTimeoutNotification()
}

extension Notification.Name {
    static let appTimeout = Notification.Name("appTimeout")
    static let userEvents = Notification.Name("userEvents")
}

final class TimerApplication: UIApplication {
    private var timeoutInSeconds: TimeInterval = 300.0
    private var idleTimer: Timer?
    private var isIdleTimerPausedOnCurrentScreen = false

    override init() {
        super.init()
        resetIdleTimer()
    }

    private func resetIdleTimer() {
        idleTimer?.invalidate()
        idleTimer = Timer.scheduledTimer(
            timeInterval: timeoutInSeconds,
            target: self,
            selector: #selector(timeHasExceeded),
            userInfo: nil,
            repeats: false
        )
    }

    @objc private func timeHasExceeded() {
        NotificationCenter.default.post(name: .appTimeout, object: nil)
    }

    // Menangkap SELURUH event sentuhan layar di aplikasi
    override func sendEvent(_ event: UIEvent) {
        super.sendEvent(event)
        guard AppSetting.shared.isAfterLogin, !isIdleTimerPausedOnCurrentScreen else { return }

        if let touches = event.allTouches,
           touches.contains(where: { $0.phase == .began }) {
            resetIdleTimer()
        }
    }
}

extension TimerApplication: IdleTimerControlling {
    func disableIdleTimer() {
        isIdleTimerPausedOnCurrentScreen = true
        DispatchQueue.main.async {
            self.idleTimer?.invalidate()
            self.idleTimer = nil
        }
    }

    func enableIdleTimer() {
        isIdleTimerPausedOnCurrentScreen = false
        DispatchQueue.main.async { self.resetIdleTimer() }
    }

    func getCurrentTimeout() -> TimeInterval { timeoutInSeconds }
    func sendTimeoutNotification() { timeHasExceeded() }
}
```

### 2.3 Bootstrap di `AppDelegate.swift` (Tanpa `SceneDelegate`)
```swift
import UIKit

class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?
    let appRouter: AppRouting = AppRouter()

    private func injectDependencies() {
        let injector = Injector.shared
        injector.register(appRouter, for: AppRouting.self)
        injector.register(AppSetting.shared, for: AppSettingUtility.self)
        injector.register(module: APIModuleProvider())
        injector.register(module: CoreDomainsProvider())
        injector.register(MortgageDestinationManager(), for: MortgageDestinationManaging.self)
        injector.register(module: MortgageModuleProvider())
    }

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        injectDependencies()

        let window = UIWindow(frame: UIScreen.main.bounds)
        let splashVC = SplashRouter.createSplashModule()
        let nav = UINavigationController(rootViewController: splashVC)
        nav.navigationBar.isHidden = true
        appRouter.attach(to: nav)

        window.rootViewController = nav
        window.makeKeyAndVisible()
        self.window = window
        return true
    }
}
```

---

## BAGIAN 3 — KONSEP & SYNTAX BAHASA SWIFT KRITIS (DARI KACAMATA REACT/TS)

### 3.1 `struct` (Value Type) vs `class` (Reference Type) + Deep Immutability
Di TypeScript/JS, semua `object` dan `array` adalah **reference type**, dan `const user = { name: "Budi" }` masih mengizinkan `user.name = "Andi"`. Di Swift:
```swift
// 1. STRUCT = Value Type (disalin saat di-assign / dikirim ke fungsi, Copy-on-Write untuk Array/Dictionary)
struct AccountState: Equatable {
    var balance: Decimal = 0
    var isHidden: Bool = false
}

let fixedState = AccountState()
// fixedState.balance = 100 // ❌ COMPILER ERROR! `let` pada struct membekukan SELURUH propertinya!

var draftState = fixedState
draftState.balance = 500_000 // ✅ `fixedState.balance` tetap 0! (Mirip buat copy baru di React)

// 2. CLASS = Reference Type (hidup di Heap, dikelola ARC, bisa inheritance)
// Gunakan `final class` secara default kecuali memang dirancang untuk di-subclass (`open class BaleBaseVC`).
final class AccountStore {
    var state = AccountState()
}
let store = AccountStore()
store.state.balance = 500_000 // ✅ Valid walau `let store`, karena pointer `store` tidak berubah (sama seperti `const` di JS!)
```

### 3.2 Optionals (`T?`), `guard let`, & Shorthand Unwrapping
Swift tidak punya `undefined` vs `null` — hanya ada `enum Optional<Wrapped> { case none; case some(Wrapped) }` yang ditulis `T?` dan bernilai `nil` jika kosong.
```swift
var middleName: String? = nil

// 1. Nil-coalescing & Optional Chaining (sama persis dengan TS `??` dan `?.`)
let display = middleName?.uppercased() ?? "-"

// 2. `if let` (cabang lokal) & Swift 5.7+ shorthand (`if let middleName` = `if let middleName = middleName`)
if let middleName {
    print("Punya nama tengah: \(middleName)")
}

// 3. `guard let` (Early Return — POLA PALING WAJIB di seluruh codebase ini!)
func processTransfer(amountText: String?, destination: String?) {
    guard let amountText,
          let amount = Decimal(string: amountText),
          let destination, !destination.isEmpty else {
        return // Wajib keluar dari scope (`return`, `throw`, `continue`, `break`)
    }
    // Di bawah garis ini, `amountText`, `amount`, dan `destination` SUDAH non-optional!
    print("Transfer \(amount) ke \(destination)")
}
```

### 3.3 `enum` dengan Associated Values & Pattern Matching (Padanan Discriminated Union TS)
Di TypeScript Anda biasa menulis:
`type Action = { type: 'SEARCH'; query: string } | { type: 'LOADED'; items: Item[] } | { type: 'RETRY' }`
Di Swift:
```swift
enum AuctionAction {
    case viewDidLoad
    case searchTextChanged(String)
    case loaded(items: [String], hasMore: Bool)
    case failed(APIError)
}

func handle(action: AuctionAction) {
    switch action {
    case .viewDidLoad:
        print("Init")
    case .searchTextChanged(let query):
        print("Cari: \(query)")
    case let .loaded(items, hasMore): // `let` di depan membongkar semua parameter sekaligus
        print("Dapat \(items.count), more: \(hasMore)")
    case .failed(let error):
        if case .sessionExpired = error { // Single-case pattern matching tanpa switch penuh
            print("Harus login ulang!")
        }
    }
}
```

### 3.4 `protocol`, `associatedtype`, Protocol Extension, & Access Control Antar SPM Package
- **Access Control di Monorepo SPM**:
  - `open`: Bisa diakses & **di-subclass / di-override** dari package lain (contoh: `open class BaleBaseVC`).
  - `public`: Bisa diakses dari package lain, tetapi **tidak bisa di-subclass/override** di luar package asalnya. **Catatan penting**: `public struct` di Swift secara default memiliki `init` yang `internal`! Anda **wajib menulis `public init(...)` secara eksplisit** agar struct bisa dibuat dari package lain!
  - `internal` *(default jika tidak ditulis)*: Hanya terlihat di dalam 1 target/package SPM yang sama.
  - `fileprivate` / `private`: Hanya terlihat di dalam file / deklarasi yang sama.

```swift
// Protocol dengan constraint `AnyObject` (= hanya boleh diadopsi oleh `class`, wajib agar bisa ditandai `weak var delegate`)
public protocol BottomSheetDelegate: AnyObject {
    func didTapConfirm()
}

// Protocol dengan Default Implementation via Extension
public protocol FormValidatable {
    var rawText: String { get }
    var isValid: Bool { get }
}

public extension FormValidatable {
    var isValid: Bool { !rawText.trimmingCharacters(in: .whitespaces).isEmpty }
}
```

### 3.5 ARC (Automatic Reference Counting) & `[weak self]` — Jebakan #1 bagi Developer React!
JavaScript memakai **Garbage Collector (Mark-and-Sweep)** yang otomatis membebaskan dua objek yang saling menunjuk. Swift memakai **ARC**: setiap referensi `strong` menambah *reference count* `+1`; objek baru dihapus dari memori (`deinit` dipanggil) saat count mencapai `0`.

**Skenario Memory Leak Paling Umum di Project Ini:**
`ViewController` menyimpan `bag: Set<AnyCancellable>` (strong) → `AnyCancellable` menyimpan closure `.sink { ... }` (strong) → jika di dalam closure Anda memanggil `self.showError()` tanpa `[weak self]`, maka closure menahan `ViewController` (`+1`). Akibatnya: `VC → bag → closure → VC` (**Retain Cycle** — layar tidak pernah hilang dari RAM walau user sudah kembali ke Home!).

```swift
// ❌ SALAH (MEMORY LEAK / RETAIN CYCLE):
feature.$error
    .sink { error in
        self.renderError(error) // Menangkap `self` secara strong!
    }
    .store(in: &bag)

// ✅ BENAR (STANDAR WAJIB PROJECT REAL):
feature.$error
    .sink { [weak self] error in
        guard let self, let error else { return }
        self.renderError(error)
    }
    .store(in: &bag)
```
Begitu pula untuk referensi balik pada VIPER / Delegate:
- `ViewController` → `var presenter` (strong), maka di `Presenter` → `weak var view: PTVProtocol?` (**wajib `weak`**!).
- `ParentVC` → child view (strong), maka di child view → `weak var delegate: ChildDelegate?` (**wajib `weak`**!).

### 3.6 `inout`, Custom `@propertyWrapper`, `KeyPath`, & `@dynamicMemberLookup`
Empat fitur bahasa Swift ini adalah "mesin rahasia" di balik framework internal `UtilityLibrary` dan `BaleUI`:

1. **`inout` (Mutasi Value Type secara langsung)**:
   ```swift
   func increment(count: inout Int) { count += 1 }
   var total = 10
   increment(count: &total) // tanda `&` menandakan mutasi in-place
   ```
2. **`@propertyWrapper` (`wrappedValue` & `projectedValue` `$`)**:
   Saat Anda menulis `@Published var isLoading = false`, ada **dua** cara mengaksesnya:
   - `isLoading` → mengakses `wrappedValue` (`Bool`).
   - `$isLoading` (awalan `$`) → mengakses `projectedValue` (`Published<Bool>.Publisher`, yaitu stream reaktifnya!).
3. **`KeyPath` (`\Type.property` atau `\.property`)**:
   Referensi bertipe kuat ke suatu properti tanpa langsung mengeksekusinya (di TS Anda biasa memakai string `'user.name'` di Lodash; di Swift `\.user.name` adalah objek `KeyPath<Root, String>` yang aman saat compile-time!).
   ```swift
   let list = items.map(\.title) // sama dengan `items.map { $0.title }`
   ```
4. **`@dynamicMemberLookup`**:
   Mengizinkan `store.searchedText` meneruskan akses properti secara dinamis ke `store.state[keyPath: keyPath]` melalui `subscript(dynamicMember:)`.

---

## BAGIAN 4 — DEPENDENCY INJECTION (`Injector`, `Module`, & `@Inject`)

Project real menggunakan Service Locator / DI Container ringan di `UtilityLibrary` agar setiap modul terlepas dari implementasi konkret dan mudah di-mock saat unit testing.

### Exact Syntax Blueprint (`UtilityLibrary/Injector/`)
```swift
import Foundation

// 1. Kontrak registrasi per modul
public protocol Module {
    init()
    func register(for injector: Injector)
}

// 2. Container Singleton
public final class Injector {
    public static let shared = Injector()
    private var dependencies: [(key: String, value: Any)] = []

    public init() {}

    public func register(module: Module) {
        module.register(for: .shared)
    }

    public func register<T>(_ dependency: Any, for type: T.Type) {
        let key = String(describing: type)
        if let index = dependencies.firstIndex(where: { $0.key == key }) {
            dependencies[index] = (key: key, value: dependency)
        } else {
            dependencies.append((key: key, value: dependency))
        }
    }

    public func resolve<T>() -> T {
        let key = String(describing: T.self)
        guard let match = dependencies.first(where: { $0.key == key && $0.value is T })?.value as? T else {
            fatalError("Missing dependency untuk tipe: \(key)")
        }
        return match
    }

    public func resolveOrNil<T>() -> T? {
        let key = String(describing: T.self)
        return dependencies.first(where: { $0.key == key && $0.value is T })?.value as? T
    }
}

// 3. Property Wrapper @Inject
@propertyWrapper
public struct Inject<T> {
    private var value: T

    public var wrappedValue: T {
        get { value }
        set { value = newValue } // Mengizinkan override manual di unit test!
    }

    public init() {
        self.value = Injector.shared.resolve()
    }
}
```

### Cara Pakai di Module Provider & Feature
```swift
// Di Infrastructure/HelpCenterModule.swift:
public struct HelpCenterProvider: Module {
    public init() {}
    public func register(for injector: Injector) {
        injector.register(BTNCallStore(), for: BTNCallStore.self)
        injector.register(HelpCenterNavigator(), for: HelpCenterNavigator.self)
        injector.register(LandingCallFeature(), for: LandingCallFeature.self)
    }
}

// Di Feature / Screen / Router:
public final class LandingCallFeature {
    @Inject private var informationService: InformationService
    @Inject private var store: BTNCallStore
    @Inject private var navigator: HelpCenterNavigator
}
```
> **Perhatian Urutan Waktu!** Karena `Injector.shared.resolve()` dipanggil di dalam `Inject.init()`, pastikan `injector.register(...)` sudah dieksekusi di `AppDelegate` (atau di `setUpWithError()` pada unit test) **sebelum** class yang memiliki `@Inject` di-instantiate!

---

## BAGIAN 5 — REACTIVE (`Combine`) & CONCURRENCY (`GCD`)

Jika Anda pernah memakai **RxJS**, maka **Combine** adalah RxJS resmi bawaan Apple:
- `Observable<T>` (RxJS) → `AnyPublisher<Output, Failure>` (Combine)
- `BehaviorSubject<T>` (RxJS) → `CurrentValueSubject<Output, Failure>` atau `@Published var prop: Output`
- `Subject<T>` (RxJS) → `PassthroughSubject<Output, Failure>`
- `new Observable(observer => ...)` sekali tembak / `Promise` → `Future<Output, Failure> { promise in ... }`
- `Subscription` (RxJS) → `AnyCancellable` (disimpan di `var bag = Set<AnyCancellable>()`)

### Pola Combine yang Paling Sering Muncul di Codebase Real
```swift
import Combine
import Foundation

final class TransferSearchViewModel {
    // State reaktif (Failure-nya selalu `Never`)
    @Published var query: String = ""
    @Published private(set) var results: [String] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var isEmptyStateVisible: Bool = false

    // Event one-shot (seperti toast / navigasi) -> pakai PassthroughSubject agar nilai lama tidak ter-replay
    let events = PassthroughSubject<String, Never>()

    private var bag = Set<AnyCancellable>()

    init() {
        // 1. Derived state dari beberapa state sekaligus (mirip `useMemo` / RxJS `combineLatest`)
        Publishers.CombineLatest($isLoading, $results)
            .map { isLoading, list in !isLoading && list.isEmpty }
            .removeDuplicates()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isHidden in
                self?.isEmptyStateVisible = isHidden
            }
            .store(in: &bag)

        // 2. Debounce input pencarian
        $query
            .dropFirst() // Abaikan nilai awal `""` saat pertama kali subscribe
            .debounce(for: .milliseconds(250), scheduler: RunLoop.main)
            .removeDuplicates()
            .sink { [weak self] keyword in
                self?.performSearch(keyword)
            }
            .store(in: &bag)
    }

    private func performSearch(_ keyword: String) {
        isLoading = true
        fetchMockAPI(keyword: keyword)
            .receive(on: DispatchQueue.main) // ⚠️ WAJIB pindah ke Main Thread sebelum ubah state UI!
            .sink(
                receiveCompletion: { [weak self] completion in
                    self?.isLoading = false
                    if case .failure(let error) = completion {
                        self?.events.send("Gagal: \(error.localizedDescription)")
                    }
                },
                receiveValue: { [weak self] items in
                    self?.results = items
                }
            )
            .store(in: &bag)
    }

    private func fetchMockAPI(keyword: String) -> AnyPublisher<[String], APIError> {
        Future<[String], APIError> { promise in
            DispatchQueue.global(qos: .userInitiated).asyncAfter(deadline: .now() + 0.3) {
                if keyword == "error" {
                    promise(.failure(.unknownError))
                } else {
                    promise(.success(["BTN - 000123 (\(keyword))", "BTN - 000456 (\(keyword))"]))
                }
            }
        }
        .eraseToAnyPublisher() // Menyembunyikan tipe panjang Combine menjadi `AnyPublisher`
    }
}
```

### Aturan Concurrency GCD (`DispatchQueue`) di Project Ini
1. **Main Thread Rule**: Seluruh mutasi `UIView` / `UIViewController` **wajib** di `DispatchQueue.main.async { ... }` atau `.receive(on: DispatchQueue.main)`. Mengubah `UILabel.text` dari background thread akan memicu runtime Purple Warning atau crash!
2. **Thread-Safe In-Memory Dictionary** (dipakai di `MemoryStorage`):
   ```swift
   private var cache: [String: Data] = [:]
   private let queue = DispatchQueue(label: "MemoryStorage.queue", attributes: .concurrent)

   func set(_ data: Data, forKey key: String) {
       queue.async(flags: .barrier) { self.cache[key] = data } // Exclusive write
   }
   func data(forKey key: String) -> Data? {
       queue.sync { cache[key] } // Concurrent read
   }
   ```

---

## BAGIAN 6 — UI MODERN: CUSTOM DECLARATIVE UIKIT DSL (`BaleUI`)

> **Mengapa Project Real Membuat Ini?**
> Di React, Anda menulis pohon komponen deklaratif dengan JSX. Karena app real mendukung iOS 13 (di mana SwiftUI generasi pertama belum matang untuk navigasi kompleks perbankan), tim membangun **`BaleUI/DeclarativeView`**: sebuah DSL berbasis `@resultBuilder` di atas `UIView` & `UIStackView` murni yang diikat langsung ke `Combine`!

### 6.1 Mesin Inti `BaleUI` yang Akan Kita Bangun di Sandbox
Berikut adalah arsitektur ringkas namun **100% kompatibel dengan syntax project real**:

**1. Penyimpanan `managedCancellables` Otomatis di Setiap `NSObject`/`UIView` (via Objective-C Associated Objects)**:
Setiap `UIView` diberi penyimpanan `Set<AnyCancellable>` otomatis sehingga saat `UIView` dihapus dari layar (`deinit`), seluruh subscription Combine yang menempel pada view tersebut otomatis berhenti tanpa perlu variabel `bag` manual di tiap komponen!
```swift
import Combine
import ObjectiveC
import UIKit

public protocol DeclarativeView: AnyObject {}
extension NSObject: DeclarativeView {}

private final class CancellableBox {
    var set = Set<AnyCancellable>()
}

private var cancellableKey: UInt8 = 0

public extension NSObject {
    var managedCancellables: Set<AnyCancellable> {
        get {
            if let box = objc_getAssociatedObject(self, &cancellableKey) as? CancellableBox {
                return box.set
            }
            let box = CancellableBox()
            objc_setAssociatedObject(self, &cancellableKey, box, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            return box.set
        }
        set {
            let box = (objc_getAssociatedObject(self, &cancellableKey) as? CancellableBox) ?? CancellableBox()
            box.set = newValue
            objc_setAssociatedObject(self, &cancellableKey, box, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        }
    }
}
```

**2. `@resultBuilder UIStackViewBuilder` + Layout Containers (`VStackView`, `HStackView`, `ZStackView`, `ScrollStackView`, `SpacerView`)**:
```swift
@resultBuilder
public struct UIStackViewBuilder {
    public typealias Component = [UIView]

    public static func buildExpression(_ element: UIView) -> Component { [element] }
    public static func buildExpression(_ component: Component) -> Component { component }
    public static func buildOptional(_ component: Component?) -> Component { component ?? [] }
    public static func buildEither(first component: Component) -> Component { component }
    public static func buildEither(second component: Component) -> Component { component }
    public static func buildArray(_ components: [Component]) -> Component { Array(components.joined()) }
    public static func buildBlock(_ components: Component...) -> Component { Array(components.joined()) }
    public static func buildBlock() -> Component { [] }
}

public class VStackView: UIStackView {
    public init(
        spacing: CGFloat = 0,
        alignment: UIStackView.Alignment = .fill,
        @UIStackViewBuilder _ content: () -> [UIView]
    ) {
        super.init(frame: .zero)
        self.axis = .vertical
        self.spacing = spacing
        self.alignment = alignment
        self.translatesAutoresizingMaskIntoConstraints = false
        content().forEach(addArrangedSubview)
    }
    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

public class HStackView: UIStackView {
    public init(
        spacing: CGFloat = 0,
        alignment: UIStackView.Alignment = .center,
        @UIStackViewBuilder _ content: () -> [UIView]
    ) {
        super.init(frame: .zero)
        self.axis = .horizontal
        self.spacing = spacing
        self.alignment = alignment
        self.translatesAutoresizingMaskIntoConstraints = false
        content().forEach(addArrangedSubview)
    }
    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

public class SpacerView: UIView {
    public init(width: CGFloat? = nil, height: CGFloat? = nil) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        setContentHuggingPriority(.defaultLow, for: .horizontal)
        setContentHuggingPriority(.defaultLow, for: .vertical)
        if let width { widthAnchor.constraint(equalToConstant: width).isActive = true }
        if let height { heightAnchor.constraint(equalToConstant: height).isActive = true }
    }
    required init?(coder: NSCoder) { fatalError() }
}
```

**3. Reactive View Containers (`StateView`, `EitherView`, `ForEachView`)**:
Inilah padanan reaktif dari `{state && <Child />}` dan `{items.map(...)}` di React:
```swift
public class StateView<T: Equatable>: UIView {
    private let content: (T) -> UIView
    private var currentView: UIView?
    private var lastValue: T?

    public init<P: Publisher>(_ publisher: P, _ content: @escaping (T) -> UIView)
    where P.Output == T, P.Failure == Never {
        self.content = content
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        publisher
            .receive(on: RunLoop.main)
            .sink { [weak self] value in self?.render(value) }
            .store(in: &managedCancellables)
    }

    private func render(_ value: T) {
        guard lastValue != value else { return }
        currentView?.removeFromSuperview()
        let next = content(value)
        next.translatesAutoresizingMaskIntoConstraints = false
        addSubview(next)
        NSLayoutConstraint.activate([
            next.topAnchor.constraint(equalTo: topAnchor),
            next.bottomAnchor.constraint(equalTo: bottomAnchor),
            next.leadingAnchor.constraint(equalTo: leadingAnchor),
            next.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])
        currentView = next
        lastValue = value
    }

    required init?(coder: NSCoder) { fatalError() }
}

public final class EitherView: StateView<Bool> {
    public init<P: Publisher>(
        _ publisher: P,
        true trueContent: @escaping () -> UIView,
        false falseContent: @escaping () -> UIView
    ) where P.Output == Bool, P.Failure == Never {
        super.init(publisher) { flag in flag ? trueContent() : falseContent() }
    }
    required init?(coder: NSCoder) { fatalError() }
}
```

**4. Base Screen Class (`BuilderLayoutVC` → `BaleBaseVC`)**:
```swift
open class BuilderLayoutVC: UIViewController {
    open var shouldUseBuilderLayout: Bool { true }
    open var builderLayout: UIView { UIView() }

    public init() { super.init(nibName: nil, bundle: nil) }

    @available(*, unavailable)
    public required init?(coder: NSCoder) { fatalError() }

    open override func viewDidLoad() {
        super.viewDidLoad()
        guard shouldUseBuilderLayout else { return }
        let root = builderLayout
        root.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(root)
        NSLayoutConstraint.activate([
            root.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            root.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            root.leadingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.leadingAnchor),
            root.trailingAnchor.constraint(equalTo: view.safeAreaLayoutGuide.trailingAnchor)
        ])
    }
}

open class BaleBaseVC: BuilderLayoutVC, UIGestureRecognizerDelegate {
    open var canSwipeBack = true
    deinit { print("deinit Screen \(self)") } // Memantau apakah ada memory leak!
}
```

### 6.2 Contoh Penulisan Screen Modern di Project Real (`BaleBaseVC` + Fluent Modifiers)
Perhatikan betapa miripnya kode nyata di bawah ini dengan komponen React, meskipun 100% di-render sebagai `UIView` UIKit:
```swift
public final class AccountSummaryScreen: BaleBaseVC {
    @Inject private var feature: AccountSummaryFeature
    private var bag = Set<AnyCancellable>()

    override public var builderLayout: UIView {
        VStackView(spacing: 16) {
            BaleToolbarView()
                .title("Rekening Saya")
                .leadingButtonAction { [weak self] in
                    self?.navigationController?.popViewController(animated: true)
                }

            ScrollStackView(spacing: 12) {
                UILabel()
                    .text("Daftar Sumber Dana")
                    .font(.systemFont(ofSize: 16, weight: .semibold))
                    .textColor(.darkText)

                // Reaktif menyembunyikan/menampilkan view dari Combine Publisher!
                UIActivityIndicatorView(style: .medium)
                    .isHidden(feature.$isLoading.map { !$0 }.eraseToAnyPublisher())

                ForEachView(feature.$accounts, spacing: 10) { account in
                    HStackView(spacing: 12) {
                        VStackView(spacing: 4) {
                            UILabel().text(account.productName)
                            UILabel().text(account.accountNumber)
                        }
                        SpacerView()
                        UILabel().text("Rp \(account.balance)")
                    }
                    .padding(top: 12, left: 16, bottom: 12, right: 16)
                    .backgroundColor(.white)
                    .cornerRadius(10)
                    .border(width: 1, color: .systemGray5)
                    .onTapGesture { [weak self] in
                        self?.feature.selectAccount(account)
                    }
                }
            }
            .padding(left: 16, right: 16)
        }
        .backgroundColor(.systemGroupedBackground)
    }

    override public func viewDidLoad() {
        super.viewDidLoad()
        feature.loadAccounts()
    }

    override public func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        guard isMovingFromParent || isBeingDismissed else { return }
        bag.removeAll() // Cleanup seperti return function pada `useEffect`!
    }
}
```

### 6.3 Trik Live Preview UIKit di Xcode Canvas (`UIKitPreview`)
Walaupun layarnya UIKit, developer di project real tetap bisa melihat live preview ala Hot Reload menggunakan wrapper `UIViewControllerRepresentable` dari `SwiftUI`:
```swift
import SwiftUI
import UIKit

public struct UIViewControllerPreview<VC: UIViewController>: UIViewControllerRepresentable {
    private let builder: () -> VC
    public init(_ builder: @escaping () -> VC) { self.builder = builder }
    public func makeUIViewController(context: Context) -> VC { builder() }
    public func updateUIViewController(_ uiViewController: VC, context: Context) {}
}

// Taruh di bagian paling bawah file Screen untuk preview instan di Xcode:
#Preview {
    UIViewControllerPreview {
        AccountSummaryScreen()
    }
}
```

---

## BAGIAN 7 — STATE MANAGEMENT MODERN (POLA A): CUSTOM LIGHTWEIGHT TCA (`Store<Feature>`)

Di modul seperti `MortgageModule`, project real menggunakan custom **TCA (The Composable Architecture)** yang mereka tulis sendiri di `UtilityLibrary/TCA/`. Bagi Anda yang berlatar **Redux Toolkit + Redux-Observable**, pola ini akan langsung terasa familiar!

### 7.1 Pemetaan 1:1 Redux Toolkit → Custom TCA Project Ini
- `Slice State` → `struct State` di dalam `struct MyFeature: FeatureProtocol`
- `Action Union` → `enum Action`
- `Extra Context / Non-UI Cache` → `struct DataStore` (default `EmptyDataStore`)
- `createSlice({ reducers })` dengan Immer → `func reducer(state: inout State, action: Action, dataStore: inout DataStore) -> Effect<Action>`
- `Epic / Thunk` → `Effect<Action>` (`.none`, `.just(action)`, `.run { send in ... }`, `.fromPublisher(...)`, `.merge(...)`, `.fireAndForget { ... }`, `.cancellable(id:cancelInFlight:)`)
- `useSelector` → `store.someProp.publisher` (lewat `@dynamicMemberLookup`)
- Controlled Two-Way Binding → `store.someProp.publishedBinding` (`PublishedBinding<T>`)
- Nested Feature / Sub-slice → `store.scope(state: \.childState, action: { .child($0) }, feature: ChildFeature())` & `Effect.fromChild(...)`

### 7.2 Exact Syntax Blueprint (`FeatureProtocol`, `Effect`, & `Store`)
```swift
import Combine
import SwiftUI

public struct EmptyDataStore {
    public init() {}
}

public protocol FeatureProtocol {
    associatedtype State
    associatedtype Action
    associatedtype DataStore = EmptyDataStore

    var state: State { get }
    var dataStore: DataStore { get }
    func reducer(state: inout State, action: Action, dataStore: inout DataStore) -> Effect<Action>
}

public extension FeatureProtocol where DataStore == EmptyDataStore {
    var dataStore: DataStore { EmptyDataStore() }
}

public struct Effect<Action> {
    let publisher: AnyPublisher<Action, Never>?

    public static var none: Effect { Effect(publisher: nil) }

    public static func just(_ action: Action) -> Effect {
        Effect(publisher: Just(action).eraseToAnyPublisher())
    }

    public static func fromPublisher(_ publisher: AnyPublisher<Action, Never>) -> Effect {
        Effect(publisher: publisher)
    }

    public static func run(_ work: @escaping (@escaping (Action) -> Void) -> AnyCancellable) -> Effect {
        let subject = PassthroughSubject<Action, Never>()
        let cancellable = work { action in subject.send(action) }
        return Effect(
            publisher: subject
                .handleEvents(receiveCancel: {
                    cancellable.cancel()
                    subject.send(completion: .finished)
                })
                .eraseToAnyPublisher()
        )
    }

    public static func merge(_ effects: Effect...) -> Effect {
        let pubs = effects.compactMap(\.publisher)
        return pubs.isEmpty ? .none : Effect(publisher: Publishers.MergeMany(pubs).eraseToAnyPublisher())
    }

    public func mapAction<NewAction>(_ transform: @escaping (Action) -> NewAction) -> Effect<NewAction> {
        guard let publisher else { return .none }
        return Effect<NewAction>(publisher: publisher.map(transform).eraseToAnyPublisher())
    }
}

@dynamicMemberLookup
public final class Store<Feature: FeatureProtocol>: ObservableObject {
    @Published public var state: Feature.State
    private var dataStore: Feature.DataStore
    private let feature: Feature
    private var cancellables = Set<AnyCancellable>()
    private var _sendOverride: ((Feature.Action) -> Void)?

    public init(feature: Feature) {
        self.feature = feature
        self.state = feature.state
        self.dataStore = feature.dataStore
    }

    public func send(_ action: Feature.Action) {
        if let override = _sendOverride {
            override(action)
            return
        }
        let effect = feature.reducer(state: &state, action: action, dataStore: &dataStore)
        effect.publisher?
            .receive(on: DispatchQueue.main)
            .sink { [weak self] nextAction in self?.send(nextAction) }
            .store(in: &cancellables)
    }

    @dynamicMemberLookup
    public struct Property<T> {
        fileprivate let store: Store
        fileprivate let keyPath: WritableKeyPath<Feature.State, T>

        public var value: T {
            get { store.state[keyPath: keyPath] }
            set { store.state[keyPath: keyPath] = newValue }
        }

        public var publishedBinding: PublishedBinding<T> {
            PublishedBinding(
                getter: { [weak store] in store!.state[keyPath: keyPath] },
                setter: { [weak store] in store?.state[keyPath: keyPath] = $0 },
                publisher: store.$state.map { $0[keyPath: keyPath] }.eraseToAnyPublisher()
            )
        }
    }

    public subscript<T>(dynamicMember keyPath: WritableKeyPath<Feature.State, T>) -> Property<T> {
        Property(store: self, keyPath: keyPath)
    }

    public func scope<Child: FeatureProtocol>(
        state toChildState: @escaping (Feature.State) -> Child.State,
        action fromChildAction: @escaping (Child.Action) -> Feature.Action,
        feature: Child
    ) -> Store<Child> {
        let childStore = Store<Child>(feature: feature)
        self.$state
            .map(toChildState)
            .receive(on: DispatchQueue.main)
            .sink { [weak childStore] newState in childStore?.state = newState }
            .store(in: &childStore.cancellables)
        childStore._sendOverride = { [weak self] childAction in
            self?.send(fromChildAction(childAction))
        }
        return childStore
    }
}

public extension Store.Property where T: Equatable {
    var publisher: AnyPublisher<T, Never> {
        store.$state.map(keyPath).removeDuplicates().eraseToAnyPublisher()
    }
}
```

### 7.3 Contoh Pemakaian Nyata `FeatureProtocol` + `Store`
```swift
struct AuctionScheduleFeature: FeatureProtocol {
    struct State {
        var searchedText: String = ""
        var items: [AuctionItem] = []
        var isLoading: Bool = false
    }

    enum Action {
        case viewDidLoad
        case searchTextChanged(String)
        case fetchItems
        case itemsLoaded(Result<[AuctionItem], APIError>)
    }

    var state = State()
    @Inject var mortgageService: MortgageService

    func reducer(state: inout State, action: Action, dataStore: inout EmptyDataStore) -> Effect<Action> {
        switch action {
        case .viewDidLoad:
            return .just(.fetchItems)

        case .searchTextChanged(let text):
            state.searchedText = text
            return .just(.fetchItems)

        case .fetchItems:
            state.isLoading = true
            let query = state.searchedText
            return .run { send in
                mortgageService.searchAuction(query: query)
                    .sink(
                        receiveCompletion: { completion in
                            if case .failure(let err) = completion {
                                send(.itemsLoaded(.failure(err)))
                            }
                        },
                        receiveValue: { response in
                            send(.itemsLoaded(.success(response.items)))
                        }
                    )
            }

        case .itemsLoaded(.success(let items)):
            state.isLoading = false
            state.items = items
            return .none

        case .itemsLoaded(.failure):
            state.isLoading = false
            state.items = []
            return .none
        }
    }
}
```

---

## BAGIAN 8 — STATE MANAGEMENT LAINNYA: DOMAIN STORE, MVVM, VIPER, & BRIDGING

Selain TCA `Store<Feature>`, ada **3 pola lain** yang wajib Anda kuasai karena dipakai aktif di project real:

### 8.1 Shared Domain Store (`@Published` Class Store — ala Zustand)
Dipakai di `CoreDomains` (`AccountStore`), `OpenAccountModule` (`NewToBankStore`), dan `HelpCenterModule` (`BTNCallStore`, `LandingCallFeature`) untuk menyimpan state yang dipakai bersama oleh beberapa layar dalam satu flow:
```swift
public final class AccountStore {
    @Inject private var myAccountService: MyAccountService

    @Published public var sofData: [OpenAccountSOF] = []
    @Published public var selectedAccount: OpenAccountSOF?

    private var cancellables = Set<AnyCancellable>()
    public init() {}

    public func getSofData() {
        myAccountService.getSofList(requestBody: .init(isSofDof: false, nominal: true))
            .replaceError(with: .init())
            .map { response in response.dataSOF.map(OpenAccountSOF.init) }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] list in self?.sofData = list }
            .store(in: &cancellables)
    }
}
```

### 8.2 MVVM dengan Output Stream (`MPINViewModel` di `CoreDomains`)
Untuk komponen reusable berkeamanan tinggi seperti layar input **MPIN**, project memakai `ViewModel` murni dengan `@Published public private(set)` untuk UI state dan `PassthroughSubject<MPINEvent, Never>` untuk melapor hasil ke layar pemanggil (host):
```swift
public enum MPINEvent {
    case submitMPIN(pin: String)
    case response(Data)
    case dismissed
    case forgotPINTapped
    case apiFailure(APIError)
}

public final class MPINViewModel {
    @Published public private(set) var enteredCount: Int = 0
    @Published public private(set) var isSubmitting: Bool = false
    public let events = PassthroughSubject<MPINEvent, Never>()
    // Intent methods: appendDigit(_:), deleteLast(), submit(params:headers:), reset()
}
```

### 8.3 Legacy VIPER (`btn_ios/Modules/*` & `MobileKeyboardBTN/Modules/*`)
Saat Anda memperbaiki bug di layar lama (misal `SplashScreen`, `Login`, `Notification`, `Payment`), Anda akan bertemu **5 protokol VIPER** dengan singkatan khas project ini:
- **`VTP`** = **V**iew **T**o **P**resenter *(diimplementasi oleh `Presenter`, dipanggil oleh `ViewController`)*
- **`PTV`** = **P**resenter **T**o **V**iew *(diimplementasi oleh `ViewController`, dipanggil oleh `Presenter`)*
- **`PTI`** = **P**resenter **T**o **I**nteractor *(diimplementasi oleh `Interactor`, dipanggil oleh `Presenter`)*
- **`ITP`** = **I**nteractor **T**o **P**resenter *(diimplementasi oleh `Presenter`, dipanggil oleh `Interactor`)*
- **`PTR`** = **P**resenter **T**o **R**outer *(diimplementasi oleh `Router`, dipanggil oleh `Presenter`)*

```swift
// 1. Protocol File (PromoProtocol.swift)
protocol VTPPromoProtocol: AnyObject {
    var view: PTVPromoProtocol? { get set }
    var interactor: PTIPromoProtocol? { get set }
    var router: PTRPromoProtocol? { get set }
    func viewDidLoad(nav: UINavigationController)
    func didSelectPromo(code: String, nav: UINavigationController)
}

protocol PTVPromoProtocol: AnyObject {
    func onFetchPromoSuccess(items: [PromoEntity])
    func onFetchPromoFailed(message: String)
}

protocol PTIPromoProtocol: AnyObject {
    var presenter: ITPPromoProtocol? { get set }
    func fetchPromoList(nav: UINavigationController)
}

protocol ITPPromoProtocol: AnyObject {
    func fetchPromoSuccess(items: [PromoEntity])
    func fetchPromoFailed(message: String)
}

protocol PTRPromoProtocol: AnyObject {
    static func createPromoModule() -> PromoVC
    func pushToPromoDetail(nav: UINavigationController, code: String)
}

// 2. Perakitan Modul di Router (Perhatikan mana yang strong vs weak!)
final class PromoRouter: PTRPromoProtocol {
    static func createPromoModule() -> PromoVC {
        let view = PromoVC()
        let presenter = PromoPresenter()
        let interactor = PromoInteractor()
        let router = PromoRouter()

        view.presenter = presenter          // strong: View menahan Presenter
        presenter.view = view               // ⚠️ WAJIB `weak var view` di dalam PromoPresenter!
        presenter.router = router           // strong
        presenter.interactor = interactor   // strong
        interactor.presenter = presenter    // ⚠️ WAJIB `weak var presenter` di dalam PromoInteractor!

        return view
    }

    func pushToPromoDetail(nav: UINavigationController, code: String) {
        let detailVC = DetailPromoRouter.createModule(code: code)
        nav.pushViewController(detailVC, animated: true)
    }
}
```

### 8.4 Cross-Module Navigation & Bridging (`Navigator` + `*Bridging` / `*DestinationManaging`)
Bagaimana caranya fitur modern di SPM (`HelpCenterModule` / `MortgageModule`) berpindah layar?
1. **Navigasi Internal Modul**: Menggunakan `enum` Route + class `Navigator` yang meng-inject `AppRouting`:
   ```swift
   public enum HelpCenterRouter {
       case callScreen
       var viewController: UIViewController {
           switch self {
           case .callScreen: return VoiceCallScreen()
           }
       }
   }

   public final class HelpCenterNavigator {
       @Inject private var appRouter: AppRouting
       @Inject private var bridge: HelpCenterBridging
       public init() {}

       public func pushTo(to route: HelpCenterRouter) {
           appRouter.navigationController?.pushViewController(route.viewController, animated: true)
       }

       public func pop() {
           appRouter.navigationController?.popViewController(animated: true)
       }

       // Keluar dari SPM menuju layar/popup milik MainApp!
       public func showBottomSheetSessionExpired() {
           bridge.showBottomSheetSessionExpired(navigationController: appRouter.navigationController)
       }
   }
   ```
2. **Navigasi Lintas Modul (SPM → MainApp)**:
   - Di dalam SPM package didefinisikan `public protocol HelpCenterBridging`.
   - Di dalam `MainApp/Providers/` dibuat `final class HelpCenterDestinationManager: HelpCenterBridging` yang memanggil `LoginRouter`, `MpinRouter`, atau `PopupErrorView` milik main app.
   - Di `AppDelegate.injectDependencies()`, didaftarkan: `injector.register(HelpCenterDestinationManager(), for: HelpCenterBridging.self)`.

---

## BAGIAN 9 — NETWORKING, SERIALIZATION ASIMETRIS, & SWIFT MACROS

### 9.1 Mengapa Serialization-nya Asimetris (`Encodable` Request vs `SwiftyJSON` Response)?
Di TypeScript, `JSON.parse()` tidak peduli jika backend kadang mengirim `"amount": 0`, kadang `"amount": "0"`, atau kadang field-nya `null`/hilang.
Di Swift, `Decodable` standar **sangat ketat**: satu saja field non-optional bernilai `null` atau beda tipe (`Int` vs `String`), seluruh proses decode langsung gagal (`throw DecodingError`)!
Untuk mencegah crash produksi akibat inkonsistensi payload backend perbankan:
1. **Request Body** memakai `Encodable` standar Swift + helper `.toDictionary()`:
   ```swift
   public extension Encodable {
       func toDictionary(strategy: JSONEncoder.KeyEncodingStrategy = .useDefaultKeys) -> [String: Any]? {
           let encoder = JSONEncoder()
           encoder.keyEncodingStrategy = strategy
           guard let data = try? encoder.encode(self) else { return nil }
           return (try? JSONSerialization.jsonObject(with: data, options: .allowFragments)) as? [String: Any]
       }
   }
   ```
2. **Response Body** memakai `protocol JSONInitializable` berbasis `SwiftyJSON` (`.stringValue` otomatis menghasilkan `""` jika null, `.intValue` menghasilkan `0`, `.boolValue` menghasilkan `false`):
   ```swift
   import SwiftyJSON

   public protocol JSONInitializable {
       init(_ json: JSON)
   }

   extension Array: JSONInitializable where Element: JSONInitializable {
       public init(_ json: JSON) {
           self = json.arrayValue.map { Element($0) }
       }
   }
   ```

### 9.2 Cara Penulisan Model API (`RequestBody` & `ResponseBody` + Macro `@JSONInit`)
```swift
import BaleMacro
import Foundation
import SwiftyJSON

public enum TransferServiceModel {
    public enum InquiryAccount {
        public struct RequestBody: Encodable {
            public let accountNumber: String
            public let bankCode: String

            public init(accountNumber: String, bankCode: String) {
                self.accountNumber = accountNumber
                self.bankCode = bankCode
            }
        }

        // Dengan Swift Macro @JSONInit, compiler otomatis men-generate `public init(_ json: JSON)`!
        @JSONInit
        public struct ResponseBody: JSONInitializable {
            public let accountNumber: String
            @JSONKey("account_holder_name")
            public let accountHolderName: String
            public let adminFee: Decimal
            public let isTransferAllowed: Bool
        }
    }
}
```
*(Jika tanpa macro `@JSONInit`, kode yang di-generate compiler di balik layar persis seperti ini:)*
```swift
public init(_ json: JSON) {
    self.accountNumber = json["accountNumber"].stringValue
    self.accountHolderName = json["account_holder_name"].stringValue
    self.adminFee = Decimal(string: json["adminFee"].stringValue) ?? 0
    self.isTransferAllowed = json["isTransferAllowed"].boolValue
}
```

### 9.3 Protocol `Networking` + `APIError` + Macro `@ServiceProtocol` & `@ServiceImpl`
**`APIError.swift`**:
```swift
import Alamofire

public enum APIError: Error {
    case invalidURL
    case sessionExpired
    case serverError(statusCode: Int)
    case missingData
    case encodingError
    case noInternet
    case mappedError(MappedError)
    case generalError(message: String, code: String)
    case unknownError
}

public struct MappedError: JSONInitializable, Equatable {
    public let errorCode: String
    public let messageError: String
    public init(_ json: JSON) {
        self.errorCode = json["errorCode"].stringValue
        self.messageError = json["message"].stringValue
    }
}
```

**Inti `Networking.swift` (Membungkus `Alamofire` ke dalam `Combine.Future`)**:
```swift
import Alamofire
import Combine
import Foundation
import SwiftyJSON

public protocol Networking {
    func request<ResponseData: JSONInitializable>(
        path: String,
        method: HTTPMethod,
        parameters: Parameters?,
        withAuth: Bool
    ) -> AnyPublisher<ResponseData, APIError>
}

public extension Networking {
    func request<ResponseData: JSONInitializable>(
        path: String,
        method: HTTPMethod,
        parameters: Parameters? = nil,
        withAuth: Bool = true
    ) -> AnyPublisher<ResponseData, APIError> {
        guard NetworkReachabilityManager()?.isReachable ?? true else {
            return Fail(error: .noInternet).eraseToAnyPublisher()
        }
        guard let url = URL(string: AppConfig.shared.baseURLString + path) else {
            return Fail(error: .invalidURL).eraseToAnyPublisher()
        }

        let headers = HTTPHeaders(APIHeaderManager.generateHeaders(withAuth: withAuth))

        return Future<ResponseData, APIError> { promise in
            AF.request(url, method: method, parameters: parameters, encoding: JSONEncoding.default, headers: headers)
                .validate()
                .responseData { response in
                    switch response.result {
                    case .success(let data):
                        let json = JSON(data)
                        promise(.success(ResponseData(json)))
                    case .failure:
                        if response.response?.statusCode == 401 {
                            promise(.failure(.sessionExpired))
                            return
                        }
                        if let data = response.data {
                            promise(.failure(.mappedError(MappedError(JSON(data)))))
                        } else {
                            promise(.failure(.unknownError))
                        }
                    }
                }
        }
        .eraseToAnyPublisher()
    }
}
```

**Deklarasi Service dengan Macro `@ServiceProtocol` & `@ServiceImpl` (atau Manual)**:
```swift
@ServiceProtocol(
    name: "transferservice",
    endpoints: [
        .init(name: "inquiryAccount", path: "/v1/inquiry", method: .post, auth: true)
    ]
)
public protocol TransferService {
    // Bisa juga ditambah deklarasi method manual di sini
}

@ServiceImpl(
    name: "transferservice",
    endpoints: [
        .init(name: "inquiryAccount", path: "/v1/inquiry", method: .post, auth: true)
    ]
)
final class TransferServiceAPI: Networking, TransferService {}
```

---

## BAGIAN 10 — CACHING, CUSTOM PROPERTY WRAPPERS, SECURITY, & UNIT TESTING

### 10.1 Custom Property Wrappers Khas Project Ini
1. **`@PublishedCached(key:namespace:policy:)`**:
   Menggabungkan `@Published` (Combine) dengan `CacheStorage` (`MemoryStorage`, `UserDefaultsStorage`, atau `FileStorage` di `Library/Caches/*.json`). Saat aplikasi dibuka, nilai awal otomatis dimuat dari cache; setiap kali properti diubah, cache ditulis secara async di `DispatchQueue.global(qos: .utility)`.
2. **`@Currency(.id, displayStyle: .symbol)`**:
   Menyimpan nilai uang secara presisi memakai `Decimal?` (**jangan pernah memakai `Double`/`Float` untuk nominal uang!**), sambil menyediakan `$nominal.formattedValue` (`"Rp10.000"`) dan mutasi sanitasi input string user (`updateValue("10.000,50")`).
3. **`PublishedBinding<Value>`**:
   Membungkus `getter: () -> Value`, `setter: (Value) -> Void`, dan `publisher: AnyPublisher<Value, Never>` untuk two-way data binding antara `BaleFieldView` / `SearchBar` dengan `Store` atau `ViewModel` (mirip `value` + `onChange` yang dipaketkan menjadi satu objek di React).

### 10.2 Security Perbankan Penting di iOS
1. **Keychain Services (`SecItemAdd`, `SecItemCopyMatching`, `SecItemDelete`)**:
   Untuk menyimpan token sensitif, device key biometrik, atau RSA keypair (berbeda dengan `UserDefaults` yang hanya berupa file `.plist` plaintext di sandbox app).
2. **SSL Certificate Pinning (`Alamofire.ServerTrustManager` + `PinnedCertificatesTrustEvaluator`)**:
   Memastikan `Session` hanya mempercayai sertifikat `.der` resmi milik server bank (mencegah penyadapan proxy MITM seperti Charles/Proxyman/Burp di build Production).
3. **Request & Response Signature (`HMAC-SHA256` via `CryptoKit` & `RSA`)**:
   ```swift
   import CryptoKit
   import Foundation

   func hmacSHA256Hex(data: Data, secretKey: String) -> String {
       let key = SymmetricKey(data: Data(secretKey.utf8))
       let code = HMAC<SHA256>.authenticationCode(for: data, using: key)
       return Data(code).map { String(format: "%02x", $0) }.joined()
   }
   ```
4. **Anti-Screenshot / Screen Recording (`ScreenCaptureProtector`)**:
   Menempatkan konten sensitif (seperti keypad & dot MPIN) di dalam canvas internal `UITextField` yang diset `isSecureTextEntry = true` + meneruskan interaksi sentuhan lewat override `hitTest(_:with:)`, serta memantau `UIScreen.capturedDidChangeNotification`.

### 10.3 Pola Unit Testing (`XCTest` + Combine `PassthroughSubject` + Mock DI `Injector`)
Ini adalah pola standar unit test di `OpenAccountModuleTests`, `CoreDomainsTests`, dan `MortgageModuleTests` (setara `Jest` + manual mock service):

```swift
import Combine
import XCTest
@testable import CoreDomains
@testable import NetworkLibrary
@testable import UtilityLibrary

// 1. Buat Mock Service dengan PassthroughSubject agar kita bisa mengontrol kapan response/error datang
final class MockMyAccountService: MyAccountService {
    let sofListSubject = PassthroughSubject<MyAccountServiceModel.GetSofList.ResponseBody, APIError>()
    private(set) var callCount = 0

    func getSofList(
        requestBody: MyAccountServiceModel.GetSofList.RequestBody
    ) -> AnyPublisher<MyAccountServiceModel.GetSofList.ResponseBody, APIError> {
        callCount += 1
        return sofListSubject.eraseToAnyPublisher()
    }
}

// 2. Test Case
final class AccountStoreTests: XCTestCase {
    private var sut: AccountStore! // SUT = System Under Test
    private var mockService: MockMyAccountService!
    private var cancellables: Set<AnyCancellable>!

    override func setUpWithError() throws {
        try super.setUpWithError()
        mockService = MockMyAccountService()
        // Register mock ke Injector SEBELUM meng-instantiate SUT!
        Injector.shared.register(mockService!, for: MyAccountService.self)
        sut = AccountStore()
        cancellables = []
    }

    override func tearDownWithError() throws {
        sut = nil
        mockService = nil
        cancellables = nil
        try super.tearDownWithError()
    }

    func test_getSofData_whenSuccess_publishesMappedAccounts() {
        // Given
        let expectation = XCTestExpectation(description: "Menerima daftar rekening SOF")
        var received: [OpenAccountSOF] = []

        sut.$sofData
            .dropFirst() // Lewati nilai initial `[]`
            .sink { items in
                received = items
                expectation.fulfill()
            }
            .store(in: &cancellables)

        // When
        sut.getSofData()
        mockService.sofListSubject.send(.mockTwoAccounts())

        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(mockService.callCount, 1)
        XCTAssertEqual(received.count, 2)
    }
}
```

**Alternatif Helper `awaitPublisher` (Jembatan Combine → `async throws` Test di `MortgageModuleTests`)**:
```swift
func awaitPublisher<T: Publisher>(_ publisher: T) async throws -> T.Output {
    try await withCheckedThrowingContinuation { continuation in
        var cancellable: AnyCancellable?
        cancellable = publisher.sink(
            receiveCompletion: { completion in
                if case .failure(let error) = completion {
                    continuation.resume(throwing: error)
                }
            },
            receiveValue: { value in
                continuation.resume(returning: value)
                cancellable?.cancel()
            }
        )
    }
}
```

---

## BAGIAN 11 — ROADMAP PEMBANGUNAN SANDBOX "MINIBALE" (MILESTONE 0 → 8)

*(Gunakan urutan milestone ini bersama AI di proyek baru. Jangan lompat ke milestone berikutnya sebelum milestone aktif berhasil compile, jalan di Simulator, dan lulus test!)*

- **Milestone 0 — Setup Workspace, `.xcconfig`, & Custom Lifecycle (`main.swift` + `TimerApplication`)**
  - Buat Xcode App project `MiniBale` (UIKit, minimum iOS 13/15, tanpa `SceneDelegate`, tanpa SwiftUI App).
  - Konfigurasi `DevConfig.xcconfig` & `ProdConfig.xcconfig` → `Info.plist` → `Environment.swift`.
  - Buat `main.swift`, `TimerApplication` (idle timeout), dan `AppDelegate` yang menampilkan layar placeholder pertama di dalam `UINavigationController`.
- **Milestone 1 — Local SPM `UtilityLibrary` & `SharedModel` (DI, Property Wrappers, & Caching)**
  - Buat local Swift Package `SharedSwiftPackages/UtilityLibrary` dan `SharedModel`.
  - Implementasikan `Injector`, `Module`, `@Inject`, `@Currency`, `PublishedBinding`, `CacheStorage` (`MemoryStorage` dengan GCD `.barrier`, `UserDefaultsStorage`, `FileStorage`), dan `@PublishedCached`.
  - Tulis unit test `XCTest` pertama untuk `Injector` dan `@Currency`.
- **Milestone 2 — Local SPM `BaleUI` (Custom Declarative UIKit DSL & `AppRouter`)**
  - Bangun `DeclarativeView`, `managedCancellables` (`objc_getAssociatedObject`), `@resultBuilder UIStackViewBuilder`, `VStackView`, `HStackView`, `ZStackView`, `ScrollStackView`, `SpacerView`, `StateView`, `EitherView`, `ForEachView`, `BuilderLayoutVC`, `BaleBaseVC`, komponen `BaleToolbarView`, `BaleButton`, `BaleFieldView`, `AppRouter`, serta `UIViewControllerPreview`.
- **Milestone 3 — Local SPM `NetworkLibrary` (& Opsional `BaleMacro`)**
  - Tambahkan dependency `Alamofire` & `SwiftyJSON` via SPM.
  - Bangun `APIError`, `JSONInitializable`, `BaseResponse<T>`, `Encodable.toDictionary()`, `APIHeaderManager` + `Signer` (`HMAC-SHA256`), dan `protocol Networking` berbasis `Combine.Future` (termasuk mode `isMock` lokal agar sandbox bisa jalan tanpa backend sungguhan!).
  - *(Opsional tingkat lanjut)*: Buat package `BaleMacro` dengan `SwiftSyntax` untuk macro `@JSONInit`.
- **Milestone 4 — Simulasi Legacy Core App dengan VIPER (`Splash` → `QuickAccess` → `Login` → `MainTabbar`)**
  - Bangun alur masuk utama di `MainApp` memakai pola **VIPER 5-protokol (`VTP`/`PTV`/`PTI`/`ITP`/`PTR`)** + UIKit (`SnapKit` dan 1 contoh `.xib`) + Keychain penyimpanan session/biometric mock (`LAContext`) + `MainTabbarView` (`UITabBarController`).
  - Tujuan: Anda lancar membaca dan memodifikasi ratusan layar legacy VIPER di codebase kantor tanpa bingung atau menyebabkan retain cycle.
- **Milestone 5 — `CoreDomains` & `CoreNavigation` (`AccountStore` + `BaleMpin` MVVM + `ScreenCaptureProtector`)**
  - Bangun shared `AccountStore` (`@Published` daftar rekening SOF), layar input PIN transaksi `BaleMpinViewController` + `MPINViewModel` (`PassthroughSubject<MPINEvent, Never>`), dan `ScreenCaptureProtector`.
- **Milestone 6 — Feature SPM Package 1: `TransferModule` (Pola `@Published` Feature Store + `BaleUI` DSL + Bridging)**
  - Buat standalone package `BaleModules/TransferModule`: inquiry rekening tujuan, input nominal dengan `@Currency` + `PublishedBinding`, pilih sumber dana dari `AccountStore`, konfirmasi transaksi, jembatan `TransferBridging` ke layar `BaleMpin`, hingga layar resi transaksi.
- **Milestone 7 — Feature SPM Package 2: `MortgageModule` (Pola Custom TCA `Store<Feature>` + `store.scope`)**
  - Bangun `FeatureProtocol`, `Store<Feature>`, dan `Effect<Action>` di `UtilityLibrary`.
  - Buat standalone package `BaleModules/MortgageModule` berisi layar katalog/lelang properti dengan search debounce (`.debounce(for: .milliseconds(250))`), child filter bottom sheet menggunakan `store.scope(...)` & `Effect.fromChild(...)`, dan bridging `MortgageDestinationManaging` ke `MainApp`.
- **Milestone 8 — Comprehensive Unit Testing & Memory Leak Audit**
  - Tulis `XCTest` untuk `AccountStore`, `TransferFeature`, dan `MortgageFeature` (menggunakan `XCTestExpectation` dan `awaitPublisher`).
  - Audit memori dengan memperhatikan log `deinit Screen ...` dari `BaleBaseVC` setiap kali layar di-pop untuk memastikan **nol retain cycle**.

---

## BAGIAN 12 — CHEAT SHEET CEPAT REACT/TS → SWIFT PROJECT INI

| Di React + TypeScript | Di Project Swift Ini |
|---|---|
| `const [loading, setLoading] = useState(false)` | `@Published var isLoading: Bool = false` |
| `useEffect(() => { load(); return cleanup; }, [])` | `viewDidLoad()` + `bag.removeAll()` di `viewDidDisappear` (`isMovingFromParent \|\| isBeingDismissed`) |
| `useEffect(() => { ... }, [query])` | `$query.removeDuplicates().sink { [weak self] q in ... }.store(in: &bag)` |
| `<VStack><HStack>{cond && <Badge/>}</HStack></VStack>` | `VStackView { HStackView { BadgeView().isHidden(publisher) } }` di `override var builderLayout: UIView` |
| `{items.map(item => <Card key={item.id} />)}` | `ForEachView($items) { item in CardView(item) }` atau `BaseCollectionView($items, layout: .columns(1)) { ... }` |
| Controlled `<Input value={v} onChange={setV} />` | `BaleFieldView(text: store.query.publishedBinding)` |
| Redux Toolkit `createSlice` + `dispatch(action)` | `struct MyFeature: FeatureProtocol` (`State`, `Action`, `reducer`) + `store.send(.action)` |
| Redux-Observable Epic / `createAsyncThunk` | `Effect.run { send in service.fetch().sink { send(.loaded($0)) } }` |
| Zustand Global Store | `@Published` class store (`AccountStore`) yang di-inject via `@Inject` |
| React Context / InversifyJS `@inject` | `Injector.shared.register(Impl(), for: Proto.self)` + `@Inject private var service: Proto` |
| React Router `navigate('/detail')` / `navigate(-1)` | `navigator.pushTo(to: .detail)` / `appRouter.navigationController?.popViewController(animated: true)` |
| Micro-frontend Host Callback | `protocol *Bridging` / `*DestinationManaging` di SPM → diimplementasi `*DestinationManager` di `MainApp` |
| `axios.post<Res>('/path', body)` | `request(path: "/path", method: .post, parameters: body.toDictionary(), withAuth: true) -> AnyPublisher<Res, APIError>` |
| `JSON.parse` + safe fallback / Zod | `struct ResponseBody: JSONInitializable` + macro `@JSONInit` (`SwiftyJSON`) |
| `localStorage` dengan TTL | `@PublishedCached(key: "...", namespace: "...", policy: .persistent(expiresIn: 3600))` |
| Secure HTTPOnly / Encrypted Credential | iOS **Keychain Services** (`SecItemAdd` / `SecItemCopyMatching`) |
| `.env.development` / `.env.production` | `DevConfig.xcconfig` / `ProdConfig.xcconfig` → `Info.plist` → `Environment.swift` |
| `Jest` + `jest.mock()` | `XCTestCase` + Mock class conforming ke service `protocol` + `Injector.shared.register(mock, for: ...)` |
| Garbage Collector otomatis | **ARC** — wajib `[weak self]` di closure `.sink` / UI handler & `weak var delegate` / `weak var view`! |

### Konsep Populer iOS yang SENGAJA TIDAK DIPAKAI di Project Real (Tapi Perlu Tahu Nama & Bedanya)
1. **`@main struct MyApp: App` & SwiftUI `NavigationStack` / `@Observable` (iOS 17+)**: Standar untuk app baru yang minimum targetnya iOS 16/17+, tetapi tidak dipakai di sini karena minimum target iOS 13.0 dan kebutuhan kontrol penuh `UINavigationController` + custom idle `TimerApplication`.
2. **`SceneDelegate` Multi-Window**: Dimatikan; seluruh window dikelola di `AppDelegate`.
3. **Swift `actor` & Full `async/await` Networking**: Project ini memilih `Combine` sebagai tulang punggung reaktif dari API hingga UI binding; `async/await` hanya dipakai sporadis untuk file I/O Base64 dan helper unit test `awaitPublisher`.
4. **`CoreData` / `SwiftData` / `Realm` / `SQLite`**: Aplikasi perbankan ini tidak menyimpan database relasional transaksi di perangkat demi kepatuhan keamanan/pentest.
5. **CocoaPods (`Podfile`) & `Swift Testing` (`@Test`)**: Dependency dikelola dengan **Carthage + SPM**, dan testing menggunakan **`XCTest`**.
