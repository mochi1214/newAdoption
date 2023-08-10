//
//  selectAIImagesView.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/14.
//

import UIKit

protocol selectAIImagesViewDelegate: AnyObject {
    func didTapImageView(_ imageView: UIImageView, withImage image: UIImage)
}

class selectAIImagesView: UIView {
    
    @IBOutlet weak var submitButton: UIButton!
    @IBOutlet weak var imageView1: UIImageView!
    @IBOutlet weak var imageView2: UIImageView!
    @IBOutlet weak var imageView3: UIImageView!
    @IBOutlet weak var imageView4: UIImageView!
    
    var loadingLabels: [UILabel] = []
    var selectButtons: [UIButton] = []
    var selectedPetIndex: Int?
    
    weak var delegate: selectAIImagesViewDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
        submitButton.layer.cornerRadius = 10
        submitButton.clipsToBounds = true
        setImagesButton()
        clickImageView()
        setupLabels()
        updateLabelVisibility()
    }
    
    private func setupLabels() {
        let imageViews = [imageView2, imageView3, imageView4]

        for imageView in imageViews {
            let label = UILabel()
            label.translatesAutoresizingMaskIntoConstraints = false
            label.textAlignment = .center
            label.numberOfLines = 0
            label.font = UIFont.systemFont(ofSize: 12)
            label.text = "AI配對中... \n請勿退出此頁面"
            self.addSubview(label)

            NSLayoutConstraint.activate([
                label.centerXAnchor.constraint(equalTo: imageView!.centerXAnchor),
                label.centerYAnchor.constraint(equalTo: imageView!.centerYAnchor),
                label.widthAnchor.constraint(equalToConstant: 200),
                label.heightAnchor.constraint(equalToConstant: 42)
            ])
            
            loadingLabels.append(label)
        }
    }
    
    func updateLabelVisibility() {
        let imageViews = [imageView2, imageView3, imageView4]

        for (index, imageView) in imageViews.enumerated() {
            loadingLabels[index].isHidden = imageView?.image != nil
        }
    }
    
    @objc private func didTapUploadImageView(_ gesture: UITapGestureRecognizer) {
        if let imageView = gesture.view as? UIImageView, let image = imageView.image {
            delegate?.didTapImageView(imageView, withImage: image)
            
            let imageViews = [imageView2, imageView3, imageView4]
            
            if let index = imageViews.firstIndex(of: imageView) {
                loadingLabels[index].isHidden = true
            }
        }
    }
    
    private func clickImageView() {
        let imageViews = [imageView1, imageView2, imageView3, imageView4]
            
        for imageView in imageViews {
            let imageTap = UITapGestureRecognizer(target: self, action: #selector(didTapUploadImageView))
            imageView?.isUserInteractionEnabled = true
            imageView?.addGestureRecognizer(imageTap)
            imageView?.clipsToBounds = true
        }
    }
    
    func setImagesButton() {
        let imageViews = [imageView1, imageView2, imageView3, imageView4]

        for imageView in imageViews {
                    
            imageView?.layer.cornerRadius = 10
            imageView?.clipsToBounds = true

            if imageView != imageView1 {
                        
                let button = UIButton(type: .custom)
                if let image = UIImage(named: "circle2") {
                    let largeImage = image.withRenderingMode(.alwaysTemplate)
                    button.setImage(largeImage, for: .normal)
                }
                button.contentMode = .scaleAspectFit
                button.tintColor = UIColor(hex: "31BEA6")
                button.addTarget(self, action: #selector(didTapSelectButton(_:)), for: .touchUpInside)
                button.translatesAutoresizingMaskIntoConstraints = false
                imageView?.addSubview(button)
                button.isHidden = imageView?.image == nil
                if imageView != imageView1 {
                    selectButtons.append(button)
                }

                NSLayoutConstraint.activate([
                    button.trailingAnchor.constraint(equalTo: imageView!.trailingAnchor, constant: -5),
                    button.topAnchor.constraint(equalTo: imageView!.topAnchor, constant: 5),
                    button.widthAnchor.constraint(equalToConstant: 30),
                    button.heightAnchor.constraint(equalToConstant: 30),
                ])
            }
            else {
                let label = UILabel()
                label.text = "原圖"
                label.textAlignment = .center
                label.backgroundColor = UIColor.lightGray.withAlphaComponent(0.8)
                label.textColor = .white
                label.font = UIFont.systemFont(ofSize: 12)
                label.layer.cornerRadius = 10
                label.clipsToBounds = true
                label.translatesAutoresizingMaskIntoConstraints = false
                imageView1?.addSubview(label)

                NSLayoutConstraint.activate([
                    label.trailingAnchor.constraint(equalTo: imageView1!.trailingAnchor, constant: -5),
                    label.topAnchor.constraint(equalTo: imageView1!.topAnchor, constant: 5),
                    label.widthAnchor.constraint(equalToConstant: 50),
                    label.heightAnchor.constraint(equalToConstant: 20)
                ])
            }
        }
    }

    
    @objc private func didTapSelectButton(_ sender: UIButton) {
        if sender.isSelected {
            sender.isSelected = false
            if let image = UIImage(named: "circle2") {
                let largeImage = image.withRenderingMode(.alwaysTemplate)
                sender.setImage(largeImage, for: .normal)
            }
            sender.tintColor = UIColor(hex: "31BEA6")
            submitButton.backgroundColor = UIColor.opaqueSeparator
        } else {
            for button in selectButtons {
                button.isSelected = false
                if let image = UIImage(named: "circle2") {
                    let largeImage = image.withRenderingMode(.alwaysTemplate)
                    button.setImage(largeImage, for: .normal)
                }
                button.tintColor = UIColor(hex: "31BEA6")
                submitButton.backgroundColor = UIColor.opaqueSeparator
            }

            sender.isSelected = true
            if let selectedImage = UIImage(named: "checkCircle") {
                let originalImage = selectedImage.withRenderingMode(.alwaysOriginal)
                sender.setImage(originalImage, for: .selected)
            }
            sender.tintColor = UIColor(hex: "31BEA6")
            submitButton.backgroundColor = UIColor(hex: "60BBA7")
        }
        if let imageView = sender.superview as? UIImageView,
           let index = [imageView2, imageView3, imageView4].firstIndex(of: imageView) {
            selectedPetIndex = index
        }
    }

}

extension UIColor {
    convenience init(hex: String, alpha: CGFloat = 1.0) {
        let scanner = Scanner(string: hex)
        scanner.currentIndex = hex.hasPrefix("#") ? hex.index(after: hex.startIndex) : hex.startIndex
        var rgbValue: UInt64 = 0
        scanner.scanHexInt64(&rgbValue)
        let r = CGFloat((rgbValue & 0xFF0000) >> 16) / 255.0
        let g = CGFloat((rgbValue & 0x00FF00) >> 8) / 255.0
        let b = CGFloat(rgbValue & 0x0000FF) / 255.0
        self.init(red: r, green: g, blue: b, alpha: alpha)
    }
}
