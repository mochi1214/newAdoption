//
//  uploadImageViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/13.
//

import UIKit

class uploadImageViewController: UIViewController, UINavigationControllerDelegate, UIImagePickerControllerDelegate, UploadAIImageViewDelegate {
    
    @IBOutlet weak var uploadAIImageView: UploadAIImageView!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = "領養"
        uploadAIImageView.delegate = self
    }

    func didTapImageView(_ imageView: UIImageView) {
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

    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            uploadAIImageView.uploadImageView.image = pickedImage
            
            let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            let fileName = "pickedImage.jpg"
            let fileURL = documentsDirectory.appendingPathComponent(fileName)
            if let data = pickedImage.jpegData(compressionQuality: 1.0) {
                try? data.write(to: fileURL)
            }
        }
        picker.dismiss(animated: true, completion: nil)
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        picker.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func submitClick(_ sender: UIButton) {
        if uploadAIImageView.uploadImageView.image != nil {
            let storyboard = UIStoryboard(name: "selectPhotos", bundle: nil)
            if let viewController = storyboard.instantiateViewController(identifier: "AIGenerateViewController") as? AIGenerateViewController {
                self.navigationItem.backBarButtonItem = UIBarButtonItem(title: "", style: .plain, target: nil, action: nil)
                navigationController?.pushViewController(viewController, animated: true)
            }
        }
        else {
            let alertController = UIAlertController(title: "提示", message: "請先上傳照片", preferredStyle: .alert)
            let okAction = UIAlertAction(title: "確定", style: .default, handler: nil)
            alertController.addAction(okAction)
            present(alertController, animated: true, completion: nil)
        }
    }
    
}

