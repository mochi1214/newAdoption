//
//  SetVersionView.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/9.
//

import UIKit

class SetVersionView: UIView, NibLoadable {

    @IBOutlet weak var setIconImageView: UIImageView!
    @IBOutlet weak var versionTitleLabel: UILabel!
    @IBOutlet weak var versionNumberLabel: UILabel!
    @IBOutlet weak var buildNumberLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setImageViewIcon()
        setversionNumber()
        fetchRemoteValues()
    }
    
    func fetchRemoteValues() {
        FirebaseRemoteConfig.shared.fetchRemoteValues(for: "buildNumberLabel", type: .bool) { value in
            DispatchQueue.main.async {
                if let shouldHide = value as? Bool {
                    self.buildNumberLabel.isHidden = shouldHide
                }
            }
        }
    }
    
    func setImageViewIcon() {
        if let myIconImage = UIImage(named: "defaultCat") {
            setIconImageView.image = myIconImage
        }
    }
    
    func setversionNumber() {
        if let version = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String {
            versionNumberLabel.text = version
        }
        if let buildNumber = Bundle.main.infoDictionary?["CFBundleVersion"] as? String {
            buildNumberLabel.text = "(\(buildNumber))"
        }
    }
    
}
