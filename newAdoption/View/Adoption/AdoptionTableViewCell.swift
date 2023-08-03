//
//  AdoptionTableViewCell.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/12.
//

import UIKit

class AdoptionTableViewCell: UITableViewCell {

    @IBOutlet weak var featuredImageView: UIImageView!
    @IBOutlet weak var nameLabel: UILabel!
    @IBOutlet weak var ageLabel: UILabel!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var genderLabel: UILabel!
    @IBOutlet weak var descriptionTextView: UITextView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        nameLabel.text = "橘貓"
        ageLabel.text = "一個月七天"
        descriptionLabel.text = "描述"
        descriptionLabel.alpha = 0.8
        genderLabel.text = "?"
        genderLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        featuredImageView.layer.cornerRadius = 10
        featuredImageView.clipsToBounds = true
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
}
