//
//  DetailViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/19.
//

import UIKit

class DetailViewController: UIViewController {

    var selectedImage: UIImage?
    @IBOutlet weak var detailImageView: UIImageView!

    override func viewDidLoad() {
        super.viewDidLoad()

        detailImageView.image = selectedImage
        detailImageView?.layer.cornerRadius = 10
        detailImageView?.clipsToBounds = true
    }
}


