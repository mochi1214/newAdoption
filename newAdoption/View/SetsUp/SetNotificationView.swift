//
//  SetNotificationView.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/9.
//

import UIKit
import OneSignal

class SetNotificationView: UIView {

    @IBOutlet weak var iconImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var notificationSwitch: UISwitch!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setImageViewIcon()
        setInitialSwitchState()
        notificationSwitch.addTarget(self, action: #selector(notificationSwitchChanged), for: .valueChanged)
    }
    
    func setInitialSwitchState() {
        if UserDefaults.standard.object(forKey: "openPush") != nil {
            let openPush = UserDefaults.standard.bool(forKey: "openPush")
            self.notificationSwitch.setOn(openPush, animated: false)
        } else {
            UNUserNotificationCenter.current().getNotificationSettings { (settings) in
                DispatchQueue.main.async {
                    switch settings.authorizationStatus {
                    case .authorized, .provisional:
                        self.notificationSwitch.setOn(true, animated: false)
                    default:
                        self.notificationSwitch.setOn(false, animated: false)
                    }
                }
            }
        }
        
    }
    
    @objc func notificationSwitchChanged(_ sender: UISwitch) {
        if sender.isOn {
            OneSignal.disablePush(false)
            UserDefaults.standard.set(true, forKey: "openPush")
        } else {
            UserDefaults.standard.set(false, forKey: "openPush")
            OneSignal.disablePush(true)
        }
    }
    
    func setImageViewIcon() {
        if let notificationImage = UIImage(named: "notification") {
            iconImageView.image = notificationImage.tinted(with: .darkGray)
        }
        iconImageView.contentMode = .center
        iconImageView.backgroundColor = UIColor.systemGray5
        iconImageView.layer.cornerRadius = iconImageView.bounds.size.width / 2
        iconImageView.layer.masksToBounds = true
    }
}

extension UIImage {
    func tinted(with color: UIColor) -> UIImage {
        UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)

        color.set()

        let rect = CGRect(x: 0, y: 0, width: self.size.width, height: self.size.height)
        UIRectFill(rect)
        self.draw(in: rect, blendMode: .destinationIn, alpha: 1.0)

        let tintedImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()

        return tintedImage!
    }
}
