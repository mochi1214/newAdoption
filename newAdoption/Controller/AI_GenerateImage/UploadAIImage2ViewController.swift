//
//  UploadAIImage2ViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/20.
//

import UIKit
import FirebaseAnalytics
import Lottie

class UploadAIImage2ViewController: UIViewController, UIImagePickerControllerDelegate & UINavigationControllerDelegate {
    
    let activityIndicator = UIActivityIndicatorView(style: .large)
    let animationView = LottieAnimationView(name: "CatLoding")
    
    var translucentView: UIView?

    override func viewDidLoad() {
        super.viewDidLoad()

        self.title = "領養"
//        setupActivityIndicator()
    }
    
    func setAnimationView() {
        translucentView = UIView(frame: self.view.bounds)
        translucentView?.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        self.view.addSubview(translucentView!)

        animationView.frame = CGRect(x: 0, y: 0, width: 350, height: 350)
        animationView.center = self.view.center
        animationView.contentMode = .scaleAspectFill
        animationView.loopMode = .loop

        translucentView?.addSubview(animationView)

        animationView.play()
    }


    
    func setupActivityIndicator() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(activityIndicator)
        activityIndicator.center = view.center
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    @IBAction func clickUpload(_ sender: UIButton) {
        Analytics.logEvent("upload_Image_clicked", parameters: nil)
        openImagePicker()
    }
    
    func openImagePicker() {
        let pickerController = UIImagePickerController()
        pickerController.delegate = self
        let alertController = UIAlertController(title: "選擇圖片", message: "從以下選項選擇一個", preferredStyle: .actionSheet)
        let cameraAction = UIAlertAction(title: "相機", style: .default) { (action) in
            pickerController.sourceType = .camera
            self.present(pickerController, animated: true, completion: nil)
        }
        let photosLibraryAction = UIAlertAction(title: "相簿", style: .default) { (action) in
            pickerController.sourceType = .photoLibrary
            self.present(pickerController, animated: true, completion: nil)
        }
        let cancelAction = UIAlertAction(title: "取消", style: .cancel, handler: nil)
        alertController.addAction(cameraAction)
        alertController.addAction(photosLibraryAction)
        alertController.addAction(cancelAction)
        present(alertController, animated: true, completion: nil)
    }
        
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    // 紀錄使用者上傳的貓咪種類
    func updateCatCounter(for catType: String) {
        let defaults = UserDefaults.standard
        let currentCount = defaults.integer(forKey: catType)
        defaults.set(currentCount + 1, forKey: catType)
    }
    
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        picker.dismiss(animated: true, completion: nil)

        guard let image = info[UIImagePickerController.InfoKey.originalImage] as? UIImage else {
            return
        }

        setAnimationView()
        tabBarController?.tabBar.isUserInteractionEnabled = false
        
        APIService.shared.fetchCatPrediction(with: image) { (result) in
            if let result = result {
                print("Predicted Species: \(result)")
                
                // 確認回傳結果是否在我們的預期範圍內
                let expectedResponses = ["黑貓", "白貓", "橘貓", "虎斑貓", "黑白貓", "三花貓", "玳瑁貓"]
                if expectedResponses.contains(result) {
                    self.updateCatCounter(for: result)
                    
                    // 如果你想要顯示目前的計數
                    let currentCount = UserDefaults.standard.integer(forKey: result)
//                    print("\(result) count is now: \(currentCount)")

                    // Logging the event to Analytics
                    Analytics.logEvent("upload_Image_clicked", parameters: [
                        "cat_type": result as NSObject,
                        "cat_count": currentCount as NSObject
                    ])
                }
                
            } else {
                print("No response from the server.")
            }
        }

        APIService.shared.uploadImage(image) { [weak self] (matchedInfo, error) in
            DispatchQueue.main.async {
                self?.tabBarController?.tabBar.isUserInteractionEnabled = true
                self?.translucentView?.removeFromSuperview()
                self?.animationView.removeFromSuperview()

                if let error = error {
                    print("Error fetching data from API: \(error.localizedDescription)")
                    return
                }

                if let matchedInfo = matchedInfo {
                    let storyboard = UIStoryboard(name: "selectPhotos", bundle: nil)
                    if let nextViewController = storyboard.instantiateViewController(identifier: "AIGenerateViewController") as? AIGenerateViewController {
                        nextViewController.selectedImage = image
                        nextViewController.matchedCats = matchedInfo
                        self?.navigationController?.pushViewController(nextViewController, animated: true)
                    }
                }
            }
        }
    }

}
