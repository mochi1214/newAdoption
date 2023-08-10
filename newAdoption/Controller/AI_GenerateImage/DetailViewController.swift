//
//  DetailViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/19.
//

import UIKit

class DetailViewController: UIViewController {

    var selectedImage: UIImage?
    var selectedPetInfo: matchInfo?
    @IBOutlet weak var detailImageView: UIImageView!
    @IBOutlet var detailView: DetailView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        detailImageView.image = selectedImage
        detailImageView?.layer.cornerRadius = 10
        detailImageView?.clipsToBounds = true
        
        setdetailInfo()
        self.tabBarController?.tabBar.isHidden = true
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        self.tabBarController?.tabBar.isHidden = false
    }
    
    func setdetailInfo() {
        detailView.nameLabel.text = "名字：\(selectedPetInfo?.name ?? "")"
        detailView.genderLabel.text = "性別：\(selectedPetInfo?.gender ?? "")"
        detailView.ageLabel.text = "年齡：\(selectedPetInfo?.age ?? "")"
        detailView.addressLabel.text = "地址：\(selectedPetInfo?.address ?? "")"
        detailView.sterilizationLabel.text = "狀態：\(selectedPetInfo?.sterilization ?? "")"
        setTextViewSpace()
    }
    
    func setTextViewSpace() {
        let text = selectedPetInfo?.details ?? ""
        let paragraphStyle = NSMutableParagraphStyle()
        paragraphStyle.lineSpacing = 10

        let attributes: [NSAttributedString.Key: Any] = [
            .paragraphStyle: paragraphStyle,
            .font: UIFont.systemFont(ofSize: 17)
        ]

        let attributedString = NSAttributedString(string: text, attributes: attributes)
        detailView.detailsTextView.attributedText = attributedString
    }
}


