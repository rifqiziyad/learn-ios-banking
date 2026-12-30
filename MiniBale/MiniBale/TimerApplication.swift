//
//  TimerApplication.swift
//  MiniBale
//
//  Created by Rifqi Ziyad Imtinan on 29/12/26.
//

import Foundation
import UIKit

public protocol IdleTimerControlling:AnyObject {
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
    private var timeoutInSecond: TimeInterval = 300.0
    private var idleTimer: Timer?
    private var isIdleTimerPauseOnCurrentScreen = false
    
    override init() {
        super.init()
        resetIdleTimer()
    }
    
    private func resetIdleTimer() {
        idleTimer?.invalidate()
        idleTimer = Timer.scheduledTimer(timeInterval: timeoutInSecond, target: self, selector: #selector(timeHasExceeded), userInfo: nil, repeats: false)
    }
    
    @objc private func timeHasExceeded() {
        NotificationCenter.default.post(name: .appTimeout, object: nil)
    }
    
//    Menangkap seluruh event sentuhan di aplikasi
    override func sendEvent(_ event: UIEvent) {
        super.sendEvent(event)
        guard AppSetting.shared.isAfterLogin, !isIdleTimerPauseOnCurrentScreen else {return}
        
        if let touches = event.allTouches,
           touches.contains(where: {$0.phase == .began}) {
            resetIdleTimer()
        }
    }
}

extension TimerApplication: IdleTimerControlling {
    func getCurrentTimeout() -> TimeInterval {
        timeoutInSecond
    }
    
    func sendTimeoutNotification() {
        timeHasExceeded()
    }
    
    func disableIdleTimer() {
        isIdleTimerPauseOnCurrentScreen = true
        DispatchQueue.main.async {
            self.idleTimer?.invalidate()
            self.idleTimer = nil
        }
    }
    
    func enableIdleTimer() {
        isIdleTimerPauseOnCurrentScreen = false
        DispatchQueue.main.async {
            self.resetIdleTimer()
        }
    }
}
