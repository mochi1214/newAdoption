//
//  SetChangeIconView.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/12.
//

import UIKit

class SetChangeIconView: UIView {
    
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var containerVIew: UIView!
    @IBOutlet weak var defaultCatImageView: UIImageView!
    @IBOutlet weak var blueCatImageView: UIImageView!
    @IBOutlet weak var houseImageVIew: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setUIStyle()
    }
    
    func setUIStyle() {
        titleLabel.font = UIFont.boldSystemFont(ofSize: 17)
        containerVIew.layer.cornerRadius = 10
        containerVIew.clipsToBounds = true
        defaultCatImageView.layer.cornerRadius = 10
        defaultCatImageView.clipsToBounds = true
        blueCatImageView.layer.cornerRadius = 10
        blueCatImageView.clipsToBounds = true
    }
    
}
