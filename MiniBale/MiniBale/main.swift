//
//  main.swift
//  MiniBale
//
//  Created by Rifqi Ziyad Imtinan on 29/12/26.
//

import Foundation
import UIKit

UIApplicationMain(
    CommandLine.argc,
    CommandLine.unsafeArgv,
    NSStringFromClass(TimerApplication.self),
    NSStringFromClass(AppDelegate.self)
)

// Kenapa NSStringFromClass(...)? UIApplicationMain adalah API warisan Objective-C yang menerima nama class sebagai String. Parameter ke-3 yang biasanya nil (default UIApplication) kita ganti dengan TimerApplication.
