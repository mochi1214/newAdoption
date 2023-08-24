//
//  DetailView.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/19.
//

import UIKit

class DetailView: UIView {
    
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var adoptionButton: UIButton!
    
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var genderLabel: UILabel!
    @IBOutlet weak var ageLabel: UILabel!
    @IBOutlet weak var addressLabel: UILabel!
    @IBOutlet weak var sterilizationLabel: UILabel!
    @IBOutlet weak var detailsLabel: UILabel!
    @IBOutlet weak var detailsTextView: UITextView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        bottomView.layer.cornerRadius = 10
        bottomView.clipsToBounds = true
        adoptionButton.layer.cornerRadius = 10
        adoptionButton.clipsToBounds = true
    }
    
}

