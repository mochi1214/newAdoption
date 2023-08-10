//
//  DetailViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/19.
//

import UIKit
import QuickLook
import FirebaseAnalytics

class DetailViewController: UIViewController, QLPreviewControllerDataSource {

    var selectedImage: UIImage?
    var selectedPetInfo: matchInfo?
    @IBOutlet weak var detailImageView: UIImageView!
    @IBOutlet var detailView: DetailView!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        detailImageView.image = selectedImage
        detailImageView?.layer.cornerRadius = 10
        detailImageView?.clipsToBounds = true
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(didTapImageView))
        detailImageView.isUserInteractionEnabled = true
        detailImageView.addGestureRecognizer(tapGesture)
        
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
    
    @IBAction func clickAdoption(_ sender: UIButton) {
        let eventName = "click_Adoption"
        let petNameParameter = "pet_name"
        let parameters: [String: Any] = [petNameParameter: selectedPetInfo?.name ?? "Unknown"]

        Analytics.logEvent(eventName, parameters: parameters)
        
        let alert = UIAlertController(title: "申請已提交",
                                      message: "我們已經收到您的申請",
                                      preferredStyle: .alert)
        
        let okAction = UIAlertAction(title: "確定", style: .default) { _ in
            self.tabBarController?.selectedIndex = 1
            self.navigationController?.popToRootViewController(animated: true)
        }
        alert.addAction(okAction)
        self.present(alert, animated: true, completion: nil)
    }
    
    @objc func didTapImageView() {
        let previewController = QLPreviewController()
        previewController.dataSource = self
        self.present(previewController, animated: true, completion: nil)
    }
    
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return selectedImage != nil ? 1 : 0
    }

    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        let tempURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(selectedPetInfo?.name ?? "Unknown").png")
        if let imageData = selectedImage?.pngData() {
            try? imageData.write(to: tempURL)
        }
        return tempURL as QLPreviewItem
    }
    
}


