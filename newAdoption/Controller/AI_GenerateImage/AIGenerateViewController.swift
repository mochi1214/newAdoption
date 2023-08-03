//
//  AIGenerateViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/14.
//

import UIKit
import QuickLook

class AIGenerateViewController: UIViewController, selectAIImagesViewDelegate {
    
    @IBOutlet var selectPhotosViewInstance: selectAIImagesView!
    
    var selectedImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()

        self.title = "AI・推薦"
        selectPhotosViewInstance.delegate = self
        selectPhotosViewInstance.imageView1.image = selectedImage
        
        fetchAndSetImages()
    }
    
    func fetchAndSetImages() {
        guard let url = Bundle.main.url(forResource: "CatsData2", withExtension: "json") else {
            return
        }
        
        do {
            let data = try Data(contentsOf: url)
            let pets = try JSONDecoder().decode([Cat].self, from: data)
            DispatchQueue.main.async {
                self.setImages(with: pets)
            }
        } catch {
            print("Error: \(error)")
        }
    }

    func setImages(with pets: [Cat]) {
        let selectedPets = pets.shuffled().prefix(3)
        let imageViews = [selectPhotosViewInstance.imageView2, selectPhotosViewInstance.imageView3, selectPhotosViewInstance.imageView4]

        for (index, pet) in selectedPets.enumerated() {
            guard let url = URL(string: pet.imageUrl ?? "") else {
                continue
            }
            
            let task = URLSession.shared.dataTask(with: url) { (data, _, _) in
                guard let data = data, let image = UIImage(data: data) else {
                    return
                }
                DispatchQueue.main.async {
                    imageViews[index]?.image = image
                    self.selectPhotosViewInstance.updateLabelVisibility()
                    self.selectPhotosViewInstance.setImagesButton()
                }
            }
            task.resume()
        }
    }
    
    func didTapImageView(_ imageView: UIImageView) {
        clickImageView()
    }

    func clickImageView() {
        let storyboard = UIStoryboard(name: "selectPhotos", bundle: nil)
        if let zoomInPictureViewController = storyboard.instantiateViewController(identifier: "ZoomInPictureViewController") as? ZoomInPictureViewController {
            zoomInPictureViewController.modalPresentationStyle = .fullScreen
            present(zoomInPictureViewController, animated: true, completion: nil)
        }
    }
    
    @objc func dismissZoomInViewController() {
        navigationController?.popViewController(animated: true)
    }
    
    func didTapImageView(_ imageView: UIImageView, withImage image: UIImage) {
        clickImageView(withImage: image)
    }

    func clickImageView(withImage image: UIImage) {
        let storyboard = UIStoryboard(name: "selectPhotos", bundle: nil)
        if let zoomInPictureViewController = storyboard.instantiateViewController(identifier: "ZoomInPictureViewController") as? ZoomInPictureViewController {
            zoomInPictureViewController.modalPresentationStyle = .fullScreen
            zoomInPictureViewController.imageToDisplay = image 
            present(zoomInPictureViewController, animated: true, completion: nil)
        }
    }
    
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

        detailVC.selectedImage = selectedImage
        navigationController?.pushViewController(detailVC, animated: true)
    }

}
