//
//  Setting.swift
//  MiniBale
//
//  Created by Rifqi Ziyad Imtinan on 29/12/26.
//

import Foundation

final class AppSetting {
    static let shared = AppSetting()
    var isAfterLogin:Bool = false
    
    private init() {}
}

// Kenapa final class + private init()? Ini pola Singleton standar Swift: final mencegah subclassing (lebih cepat di-dispatch compiler), dan private init() memastikan hanya ada satu instance lewat AppSetting.shared.
