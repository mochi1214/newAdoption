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
    var timeoutWorkItem: DispatchWorkItem?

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
        
        // 创建一个在10秒后执行的任务，如果超时则隐藏加载指示器并显示错误提示
        timeoutWorkItem = DispatchWorkItem { [weak self] in
            self?.translucentView?.removeFromSuperview()
            self?.animationView.stop()
            self?.showErrorAlert(message: "請求超時，無法取得貓咪辨識結果。")
            self?.tabBarController?.tabBar.isUserInteractionEnabled = true
        }
        
        // 在10秒后执行超时任务
        DispatchQueue.main.asyncAfter(deadline: .now() + 10, execute: timeoutWorkItem!)
        
        APIService.shared.fetchCatPrediction(with: image) { [weak self] (result) in
            // 如果 API 请求成功或失败，取消超时任务
            DispatchQueue.main.async {
                self?.timeoutWorkItem?.cancel()
                self?.translucentView?.removeFromSuperview()
                self?.animationView.stop()
                self?.tabBarController?.tabBar.isUserInteractionEnabled = true
                
                if let result = result {
                    let expectedResponses = ["黑貓", "白貓", "橘貓", "虎斑貓", "黑白貓", "三花貓", "玳瑁貓"]
                    if expectedResponses.contains(result) {
                        self?.updateCatCounter(for: result)

                        // Logging the event to Analytics
                        Analytics.logEvent("user_upload_catType:\(result)", parameters: nil)
                    }
                } else {
                    self?.showErrorAlert(message: "無法取得貓咪辨識結果，請稍後再試。")
                }
            }
        }

        APIService.shared.uploadImage(image) { [weak self] (matchedInfo, error) in
            DispatchQueue.main.async {
                self?.tabBarController?.tabBar.isUserInteractionEnabled = true
                self?.translucentView?.removeFromSuperview()
                self?.animationView.stop()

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
  
    func showErrorAlert(message: String) {
        let alert = UIAlertController(title: "錯誤", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "確定", style: .default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
}

