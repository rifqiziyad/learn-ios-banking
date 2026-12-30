//
//  AppDelegate.swift
//  MiniBale
//
//  Created by Rifqi Ziyad Imtinan on 16/12/26.
//

import UIKit

class AppDelegate: UIResponder, UIApplicationDelegate {
    
//    1. Wajib ada! property strong reference untuk menahan UIWindow tetap hidup di memori (ARC).
//    Tanda `?` (Optional) artinya awalnya boleh `nil` sebelum `didFinishLaunchingWithOptions` jalan.
    var window: UIWindow?
    
    func application(
        _ application: UIApplication, // Underscore _ adalah argument label kosong — artinya pemanggil tidak perlu menulis nama parameter application
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
//        2. Buat "kanvas utama" seukuran layar device (mirip `document.getElementById('root')`).
        let window = UIWindow(frame: UIScreen.main.bounds)
        
//        3. Buat 1 ViewController sementara secara programmatic (tanpa Storyboard).
        let rootVC = BootstrapVC()
        
//        Bungkus dengan UINavigationController agar app punya navigation stack (push/pop) sejak awal
        let nav = UINavigationController(rootViewController: rootVC)
//        navbar bawaan di hide
        nav.navigationBar.isHidden = true
        
//        4. Pasang sebagai layar root & tampilkan ke layar.
        window.rootViewController = nav
        window.makeKeyAndVisible()
        
//        5. Simpan ke property `self.window` agar tidak langsung dihapus oleh ARC!
        self.window = window
        
        return true
    }
    
    


}

