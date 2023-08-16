//
//  AIGenerateViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/14.
//

import UIKit
import QuickLook

class AIGenerateViewController: UIViewController, selectAIImagesViewDelegate, QLPreviewControllerDataSource {
    
    @IBOutlet var selectPhotosViewInstance: selectAIImagesView!
    var matchedCats: [matchInfo]?
    var matchedCatImages: [UIImage: matchInfo] = [:]
    
    var selectedImage: UIImage?
    var previewItemURL: URL?
    var addTeachView: AddTeachView?
    var translucentView: UIView?
    
    func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
        return previewItemURL != nil ? 1 : 0
    }
    
    func previewController(_ controller: QLPreviewController, previewItemAt index: Int) -> QLPreviewItem {
        return previewItemURL! as QLPreviewItem
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.title = "AI・推薦"
        selectPhotosViewInstance.delegate = self
        selectPhotosViewInstance.imageView1.image = selectedImage
        
        setImages()
        let didClickOKbutton = UserDefaults.standard.bool(forKey: "didClickOKbutton")

        if !didClickOKbutton {
            setupAddTeachView()
        }
    }
    
    func setImages() {
        guard let matchedCats = matchedCats, matchedCats.count >= 3 else {
            return
        }
        
        let selectedPets = Array(matchedCats.prefix(3))
        let imageViews = [selectPhotosViewInstance.imageView2, selectPhotosViewInstance.imageView3, selectPhotosViewInstance.imageView4]

        for (index, pet) in selectedPets.enumerated() {
            guard let url = URL(string: pet.image_url ) else {
                continue
            }
            
            let task = URLSession.shared.dataTask(with: url) { (data, _, _) in
                guard let data = data, let image = UIImage(data: data) else {
                    return
                }
                DispatchQueue.main.async {
                    imageViews[index]?.image = image
                    self.matchedCatImages[image] = pet
                    self.selectPhotosViewInstance.updateLabelVisibility()
                    self.selectPhotosViewInstance.setImagesButton()
                }
            }
            task.resume()
        }
    }
    
    func didTapImageView(_ imageView: UIImageView, withImage image: UIImage) {
        if imageView === selectPhotosViewInstance.imageView1 {
            if let orientedImage = image.correctlyOriented {
                showImageWithQuickLook(orientedImage, catName: "原圖")
            }
        } else {
            if let catInfo = matchedCatImages[image] {
                showImageWithQuickLook(image, catName: catInfo.name)
            }
        }
    }

    
    func showImageWithQuickLook(_ image: UIImage, catName: String) {
        guard let data = image.pngData() else { return }
        
        let tempFileURL = FileManager.default.temporaryDirectory.appendingPathComponent("\(catName).png")
        
        do {
            try data.write(to: tempFileURL)
            previewItemURL = tempFileURL
            
            let previewController = QLPreviewController()
            previewController.dataSource = self
            present(previewController, animated: true, completion: nil)
        } catch {
            print("Error saving image: \(error)")
        }
    }
    
    func setupAddTeachView() {
        let backgroundView = UIView()
        backgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        backgroundView.frame = self.view.bounds
        self.view.addSubview(backgroundView)
        
        addTeachView = AddTeachView.fromNib()
        
        guard let addTeachView = addTeachView else {
            return
        }
        
        addTeachView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(addTeachView)
        
        NSLayoutConstraint.activate([
            addTeachView.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            addTeachView.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
            addTeachView.widthAnchor.constraint(equalToConstant: 300),
            addTeachView.heightAnchor.constraint(equalToConstant: 450)
        ])
        
        addTeachView.closeButtonTapped = { [weak self] in
            addTeachView.removeFromSuperview()
            backgroundView.removeFromSuperview()
            self?.addTeachView = nil
        }
    }

//    func clickImageView(withImage image: UIImage) {
//        let storyboard = UIStoryboard(name: "selectPhotos", bundle: nil)
//        if let zoomInPictureViewController = storyboard.instantiateViewController(identifier: "ZoomInPictureViewController") as? ZoomInPictureViewController {
//            zoomInPictureViewController.modalPresentationStyle = .fullScreen
//            zoomInPictureViewController.imageToDisplay = image
//            present(zoomInPictureViewController, animated: true, completion: nil)
//        }
//    }
    
    @IBAction func clickSubmit(_ sender: UIButton) {
        guard let selectedButton = selectPhotosViewInstance.selectButtons.first(where: { $0.isSelected }),
              let imageView = selectedButton.superview as? UIImageView,
              let selectedImage = imageView.image else {
            return
        }

        let storyboard = UIStoryboard(name: "selectPhotos", bundle: nil)
        guard let detailVC = storyboard.instantiateViewController(identifier: "DetailViewController") as? DetailViewController else {
            return
        }
        let selectedPetInfo = matchedCats?[selectPhotosViewInstance.selectedPetIndex ?? 0]
        detailVC.selectedPetInfo = selectedPetInfo
        detailVC.selectedImage = selectedImage
        navigationController?.pushViewController(detailVC, animated: true)
    }

}

extension UIImage {
    var correctlyOriented: UIImage? {
        UIGraphicsBeginImageContextWithOptions(self.size, false, self.scale)
        self.draw(in: CGRect(origin: .zero, size: self.size))
        let correctImage = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        return correctImage
    }
}
