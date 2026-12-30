//
//  Bootstrap.swift
//  MiniBale
//
//  Created by Rifqi Ziyad Imtinan on 30/12/26.
//

import Combine
import UIKit

// Final class agar tidak bisa di subclass
// Mewarisi UIViewController = satu layar penuh di UIKit
final class BootstrapVC: UIViewController {
    
//    Untuk Menyimpan semua subscribtion Combine agar tidak langsung cancel diakhir fungsi.
//    Ssaat BootstrapVC dihapus dari memori (unmount), 'bag' ikut hancur -> semua listener otomatis stop
    private var bag = Set<AnyCancellable>()
    
//    ovveride func wajib ditulis saat menimpa method milik parent class UIViewController
//    dipanggil sekali ketika view sudah selesai dimuat ke memori (mirip `useEffect(() => {}, [])`)
    override func viewDidLoad() {
        super.viewDidLoad() // wajib panggil implementasi parent terlebih dahulu
        
//        Properti bawaan 'view' adalah root canvas layar ini.
        view.backgroundColor = .systemBackground
        
        setupUI()
        observerAppTimeout()
    }
    
    deinit {
        print("deinit BootstrapVC")
    }
    
    private func setupUI() {
//        Membuat UILabel secara programmatic (tanpa storyboard/XIB)
        let infoLabel = UILabel()
//        `0` artinya jumlah baris tidak dibatasi (boleh wrap ke bawah)
        infoLabel.numberOfLines = 0
        infoLabel.textAlignment = .center
        infoLabel.font = .monospacedSystemFont(ofSize: 14, weight: .regular)
        
        // Multi-line string literal `"""` + string interpolation `\(...)` (di TS: backtick `${...}`)
        infoLabel.text = """
        ENV      : \(Environment.config)
        BASE URL : \(Environment.baseURL.absoluteString)
        APP      : \(type(of: UIApplication.shared))
        """
        
        // Wajib `false` jika kita memakai Auto Layout (`NSLayoutConstraint`) secara manual di kode.
        // Kalau lupa (masih `true`), UIKit akan bentrok dengan constraint lama berbasis frame.
        infoLabel.translatesAutoresizingMaskIntoConstraints = false
        
//       Add label ke hierarchy view. sama seperti di JS: parent.appendChild(infoLabel)
        view.addSubview(infoLabel)
        
//        Memposisikan label di tengah layar dengan margin kiri/kanan
        NSLayoutConstraint.activate([
            infoLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            infoLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            infoLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24)
        ])
    }
    
    private func observerAppTimeout() {
//        Mendengarkan "NotificationCenter.Name.appTimeout" yg dikirm oleh "TimerApplication"
        NotificationCenter.default.publisher(for: .appTimeout)
//        Wajib pindah ke main thread sebelum menyentuh/mengubah UI
            .receive(on: DispatchQueue.main)
        // `[weak self]` = capture list ARC agar closure tidak menahan `self` (cegah memory leak / retain cycle!)
            .sink { [weak self] _ in
                guard let self else { return }
                print("TIMEOUT: Sesi habis! Notifikasi .appTimeout diterima.")
                self.view.backgroundColor = .systemRed.withAlphaComponent(0.15)
            }
//        tanda "&" (inout): mengirim referensi variable bag agar AnyCancelAble bisa disimpan ke dalamnya
            .store(in: &bag)
    }
}
