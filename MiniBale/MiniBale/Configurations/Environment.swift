//
//  Environment.swift
//  MiniBale
//
//  Created by Rifqi Ziyad Imtinan on 29/12/26.
//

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
            fatalError("Config belum diset di Info.plist")
        }
        return str
    }()

    static let urlDeepLink: String = {
        guard let str = infoDictionary[Keys.Plist.urlDeepLink] as? String else {
            fatalError("URL Deep Link belum diset di Info.plist")
        }
        return str
    }()

    static let hmacKey: String = {
        guard let str = infoDictionary[Keys.Plist.hmacKey] as? String else {
            fatalError("HMAC SHA256 SECRET KEY belum diset di Info.plist")
        }
        return str
    }()
}
