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
        
        print(self.selectedPetInfo?.id ?? "")
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        self.tabBarController?.tabBar.isHidden = false
    }
    
    func setdetailInfo() {
        detailView.nameLabel.text = "名字：\(selectedPetInfo?.name ?? "")"
        detailView.genderLabel.text = "性別：\(selectedPetInfo?.gender ?? "")"
        detailView.ageLabel.text = "年齡：\(selectedPetInfo?.age ?? "")"
        detailView.addressLabel.text = "地址：\(selectedPetInfo?.address.removingHTMLTags() ?? "")"
        detailView.sterilizationLabel.text = "狀態：\(selectedPetInfo?.sterilization ?? "")"
        setTextViewSpace()
    }
    
    func setTextViewSpace() {
        let text = selectedPetInfo?.details.removingHTMLTags() ?? ""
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
        let alert = UIAlertController(title: "請填寫領養資料", message: nil, preferredStyle: .alert)

        alert.addTextField { (textField) in
            textField.placeholder = "名字"
            textField.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
        }

        alert.addTextField { (textField) in
            textField.placeholder = "手機"
            textField.keyboardType = .phonePad
            textField.addTarget(self, action: #selector(self.textFieldDidChange(_:)), for: .editingChanged)
        }

        alert.addTextField { (textField) in
            textField.placeholder = "email"
            textField.keyboardType = .emailAddress
        }

        let okAction = UIAlertAction(title: "確定", style: .default) { _ in
            guard let name = alert.textFields?[0].text,
                  let phone = alert.textFields?[1].text,
                  let email = alert.textFields?[2].text else { return }

            var errorMessage: String?

            if name.count > 5 {
                errorMessage = "名字不能超過5個字"
            } else if !phone.hasPrefix("09") || phone.count != 10 {
                errorMessage = "手機號碼格式不正確，必須是09開頭並且是10碼"
            } else if !email.contains("@") {
                errorMessage = "Email格式不正確"
            }

            if let error = errorMessage {
               let errorAlert = UIAlertController(title: "錯誤", message: error, preferredStyle: .alert)
               let confirmAction = UIAlertAction(title: "確定", style: .default) { _ in
                   self.tabBarController?.selectedIndex = 1
               }
               errorAlert.addAction(confirmAction)
               self.present(errorAlert, animated: true, completion: nil)
           }  else {
                let currentDate = Date()
                let formatter = DateFormatter()
                formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
                let formattedDate = formatter.string(from: currentDate)

                let requestData: [String: Any] = [
                    "name": self.selectedPetInfo?.name ?? "",
                    "species": self.selectedPetInfo?.species ?? "",
                    "type": self.selectedPetInfo?.type ?? "",
                    "gender": self.selectedPetInfo?.gender ?? "",
                    "size": self.selectedPetInfo?.size ?? "",
                    "cat_color": self.selectedPetInfo?.cat_color ?? "",
                    "age": self.selectedPetInfo?.age ?? "",
                    "sterilization": self.selectedPetInfo?.sterilization ?? "",
                    "address": self.selectedPetInfo?.address.removingHTMLTags() ?? "",
                    "url": self.selectedPetInfo?.url ?? "",
                    "image_url": self.selectedPetInfo?.image_url ?? "",
                    "location": self.selectedPetInfo?.location ?? "",
                    "details": self.selectedPetInfo?.details.removingHTMLTags() ?? "",
                    "user_name": name,
                    "user_phone": phone,
                    "user_email": email,
                    "adoption_application_date": formattedDate,
                    "cat_id": self.selectedPetInfo?.id ?? 0,
                    "uid": UIDevice.current.identifierForVendor?.uuidString ?? "UnknownUUID"
                ]

               APIService.shared.postUserAdoption(with: requestData) { result in
                   DispatchQueue.main.async {
                       var alertTitle = "申請成功"
                       var alertMessage = "請等待審核"
                       
                       switch result {
                       case .success(let message):
                           print(message)
                           if message == "Adoption for this cat using provided email or phone already exists!" {
                               alertTitle = "重複領養"
                               alertMessage = "這個手機或email已經領養過這隻貓咪了"
                           }
                       case .failure(let error):
                           if let data = error as? Data,
                              let errorJson = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                              let errorMessage = errorJson["error"] as? String {
                               print("Detailed error: \(errorMessage)")
                           } else {
                               print("General error: \(error.localizedDescription)")
                           }
                           alertTitle = "錯誤"
                           alertMessage = "未知的錯誤"
                       }

                       let resultAlert = UIAlertController(title: alertTitle, message: alertMessage, preferredStyle: .alert)
                       let confirmAction = UIAlertAction(title: "確定", style: .default) { _ in
                           self.tabBarController?.selectedIndex = 1
                           if let navController = self.tabBarController?.viewControllers?[1] as? UINavigationController {
                               navController.popToRootViewController(animated: false)
                           }
                       }
                       resultAlert.addAction(confirmAction)
                       self.present(resultAlert, animated: true, completion: nil)
                   }
               }
           }
        }

        let cancelAction = UIAlertAction(title: "取消", style: .cancel, handler: nil)

        alert.addAction(okAction)
        alert.addAction(cancelAction)
        self.present(alert, animated: true, completion: nil)
    }

    @objc func textFieldDidChange(_ textField: UITextField) {
        if let textFieldPlaceholder = textField.placeholder {
            switch textFieldPlaceholder {
            case "名字":
                if let text = textField.text, text.count > 5 {
                    textField.text = String(text.prefix(5))
                }
            case "手機":
                if let text = textField.text, text.count > 10 {
                    textField.text = String(text.prefix(10))
                }
            default:
                break
            }
        }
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

extension String {
    func removingHTMLTags() -> String {
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression, range: nil)
    }
}
