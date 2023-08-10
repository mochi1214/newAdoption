//
//  UploadAIImage2View.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/20.
//

import UIKit

class UploadAIImage2View: UIView {
    
    @IBOutlet weak var bottomView: UIView!
    @IBOutlet weak var planImageView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    @IBOutlet weak var uploadButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        setUIStyle()
    }
    
    private func setUIStyle() {
        bottomView.layer.cornerRadius = 10
        bottomView.clipsToBounds = true
        planImageView.layer.cornerRadius = 10
        planImageView.clipsToBounds = true
        descriptionLabel.alpha = 0.75
        descriptionLabel.text = "請上傳心目中的理想貓咪照片，讓我們在認養平台上配對最相似的貓咪！"
        uploadButton.layer.cornerRadius = 10
        uploadButton.clipsToBounds = true
        uploadButton.layer.borderWidth = 1.0
        uploadButton.layer.borderColor = UIColor.white.cgColor
    }
    
    private func createGradient() {
        let gradientView = UIView(frame: planImageView.bounds)
        planImageView.addSubview(gradientView)
        gradientView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            gradientView.leadingAnchor.constraint(equalTo: planImageView.leadingAnchor),
            gradientView.trailingAnchor.constraint(equalTo: planImageView.trailingAnchor),
            gradientView.topAnchor.constraint(equalTo: planImageView.topAnchor),
            gradientView.bottomAnchor.constraint(equalTo: planImageView.bottomAnchor)
        ])

        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = gradientView.bounds
        gradientLayer.colors = [UIColor.black.cgColor, UIColor.clear.cgColor]
        gradientLayer.locations = [0.0, 1.0]
        
        gradientView.layer.insertSublayer(gradientLayer, at: 0)
    }
}
