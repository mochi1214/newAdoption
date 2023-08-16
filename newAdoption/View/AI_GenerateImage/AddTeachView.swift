//
//  AddTeachView.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/16.
//

import UIKit

class AddTeachView: UIView, NibLoadable {

    @IBOutlet weak var teachImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var okButton: UIButton!
    
    var closeButtonTapped: (() -> Void)?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        okButton.layer.cornerRadius = 10
        okButton.clipsToBounds = true
        
        self.layer.cornerRadius = 10
        self.clipsToBounds = true
        
        titleLabel.font = UIFont.boldSystemFont(ofSize: titleLabel.font.pointSize)
        
    }
    
    @IBAction func clickOKbutton(_ sender: UIButton) {
        UserDefaults.standard.set(true, forKey: "didClickOKbutton")
        closeButtonTapped?()
    }
    
    
}
