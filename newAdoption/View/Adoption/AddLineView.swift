//
//  AddLineView.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/3.
//

import UIKit
import FirebaseAnalytics

class AddLineView: UIView, NibLoadable {

    @IBOutlet weak var addFriendLabel: UILabel!
    @IBOutlet weak var addFriendButton: UIButton!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var lineFriendImageView: UIImageView!
    
    var closeButtonTapped: (() -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        addFriendLabel.font = UIFont.boldSystemFont(ofSize: addFriendLabel.font.pointSize)
        
        addFriendButton.layer.cornerRadius = 10
        addFriendButton.clipsToBounds = true
        
        addFriendButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 19)
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.boldSystemFont(ofSize: 14)
        ]

        let attributedTitle = NSAttributedString(string: "下次再說", attributes: attributes)
        closeButton.setAttributedTitle(attributedTitle, for: .normal)
        
        self.layer.cornerRadius = 10
        self.clipsToBounds = true
    }
    
    
    @IBAction func clickAddFriendButton(_ sender: UIButton) {
        guard let url = URL(string: "line://ti/p/@141udfbm") else {
            return
        }
        
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
            
            UserDefaults.standard.set(true, forKey: "didClickAddFriendButton")
            
            Analytics.logEvent("add_friend_clicked", parameters: nil)
        } else {
            print("Cannot open LINE")
        }
        closeButtonTapped?()
    }
    
    @IBAction func clickcloseButton(_ sender: UIButton) {
        Analytics.logEvent("cancel_add_friend_clicked", parameters: nil)
        closeButtonTapped?()
    }
    
}
