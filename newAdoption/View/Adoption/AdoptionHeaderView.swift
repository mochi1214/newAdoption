//
//  AdoptionHeaderView.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/18.
//

import UIKit

protocol AdoptionHeaderViewDelegate: AnyObject {
    func didTapButton(type: ButtonType)
}

class AdoptionHeaderView: UIView {
    
    @IBOutlet weak var allButton: UIButton!
    @IBOutlet weak var colorButton: UIButton!
    @IBOutlet weak var ageButton: UIButton!
    @IBOutlet weak var personalityButton: UIButton!
    @IBOutlet weak var regionButton: UIButton!
    
    weak var delegate: AdoptionHeaderViewDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        setupButtonStyles()
        fetchRemoteValues()
    }
    
    func setupButtonStyles() {
        let buttons = [allButton, colorButton, ageButton, personalityButton, regionButton]

        for button in buttons {
            button?.layer.cornerRadius = 10
            button?.clipsToBounds = true
        }
    }
    
    func fetchRemoteValues() {
        FirebaseRemoteConfig.shared.fetchRemoteValues(for: "change_catColorButton_title", type: .string) { value in
            DispatchQueue.main.async {
                if let buttonTitle = value as? String {
                    self.colorButton.setTitle(buttonTitle, for: .normal)
                }
            }
        }
    }
    
    @IBAction func clickAllButton(_ sender: UIButton) {
        let type: ButtonType
        
        switch sender.tag {
        case 0:
            type = .all
        case 1:
            type = .color
        case 2:
            type = .age
        case 3:
            type = .personality
        case 4:
            type = .region
        default:
            return
        }
        
        delegate?.didTapButton(type: type)
    }
    
}
