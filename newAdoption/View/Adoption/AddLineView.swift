//
//  AddLineView.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/3.
//

import UIKit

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
        
        addFriendButton.titleLabel?.font = UIFont.boldSystemFont(ofSize: 17)
        
        self.layer.cornerRadius = 10
        self.clipsToBounds = true
    }
    
    
    @IBAction func clickAddFriendButton(_ sender: UIButton) {
        guard let url = URL(string: "line://ti/p/@141udfbm") else {
            return
        }
        
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        } else {
            print("Cannot open LINE")
        }
        closeButtonTapped?()
    }
    
    @IBAction func clickcloseButton(_ sender: UIButton) {
        closeButtonTapped?()
    }
    
}
