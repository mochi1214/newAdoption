//
//  AdoptionImageAIView.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/13.
//

import UIKit

protocol UploadAIImageViewDelegate: AnyObject {
    func didTapImageView(_ imageView: UIImageView)
}

class UploadAIImageView: UIView {
    
    @IBOutlet weak var uploadImageView: UIImageView!
    
    weak var delegate: UploadAIImageViewDelegate?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        clickImageView()
        
        uploadImageView.layer.cornerRadius = 10
        uploadImageView.clipsToBounds = true
    }
    
    private func clickImageView() {
        let imageTap = UITapGestureRecognizer(target: self, action: #selector(didTapUploadImageView))
        uploadImageView.isUserInteractionEnabled = true
        uploadImageView.addGestureRecognizer(imageTap)
        uploadImageView.clipsToBounds = true
    }
    
    @objc private func didTapUploadImageView() {
        delegate?.didTapImageView(uploadImageView)
    }
    
}
