//
//  ZoomInPictureViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/17.
//

import UIKit

class ZoomInPictureViewController: UIViewController {
    
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var selectImageView: UIImageView!
    
    var interactor: Interactor?
    var initialImageViewCenter: CGPoint?
    var imageToDisplay: UIImage?
    var lastScale: CGFloat = 1.0
    
    override func viewDidLoad() {
        super.viewDidLoad()

        loadImage()
        setImageGesture()
        initialImageViewCenter = selectImageView.center
    }
    
    func setImageGesture() {
        // Add the pinch gesture recognizer
        let pinchGesture = UIPinchGestureRecognizer(target: self, action: #selector(handlePinchGesture))
        selectImageView.isUserInteractionEnabled = true
        selectImageView.addGestureRecognizer(pinchGesture)
        
        // Add the pan gesture recognizer for the imageView
        let panGesture = UIPanGestureRecognizer(target: self, action: #selector(handlePanImageViewGesture))
        selectImageView.addGestureRecognizer(panGesture)
        
        // Add the pan gesture recognizer for the view
        let panGestureForView = UIPanGestureRecognizer(target: self, action: #selector(handlePanGesture))
        self.view.addGestureRecognizer(panGestureForView)
        interactor = Interactor()
    }

    @objc func handlePinchGesture(_ sender: UIPinchGestureRecognizer) {
        switch sender.state {
        case .began:
            lastScale = sender.scale
        case .changed:
            let currentScale = sender.view!.layer.value(forKeyPath: "transform.scale") as! CGFloat
            var newScale: CGFloat = 1 - (lastScale - sender.scale)
            
            newScale = min(newScale, 2.0 / currentScale)
            newScale = max(newScale, 0.5 / currentScale)
            
            sender.view?.transform = sender.view!.transform.scaledBy(x: newScale, y: newScale)
            lastScale = sender.scale
        case .ended:
            if lastScale < 1.0 {
                UIView.animate(withDuration: 0.3) {
                    sender.view?.transform = CGAffineTransform.identity
                    sender.view?.center = self.view.center  
                }
            }
        default:
            break
        }
    }


    @objc func handlePanGesture(_ sender: UIPanGestureRecognizer) {
        let translation = sender.translation(in: view)
        
        switch sender.state {
        case .began:
            initialImageViewCenter = selectImageView.center
            interactor?.hasStarted = true
            toggleCloseButton(isHidden: true)
        case .changed:
            if let initialCenter = initialImageViewCenter {
                selectImageView.center = CGPoint(x: initialCenter.x, y: initialCenter.y + translation.y)
            }
            let screenHeight = UIScreen.main.bounds.height
            let dragAmount = screenHeight / 3
            let threshold = min(translation.y / dragAmount, 1.0)
            interactor?.shouldFinish = threshold > 0.5
            interactor?.update(threshold)
        case .cancelled:
            interactor?.hasStarted = false
            interactor?.cancel()
            if let initialCenter = initialImageViewCenter {
                selectImageView.center = initialCenter
            }
        case .ended:
            interactor?.hasStarted = false
            if let shouldFinish = interactor?.shouldFinish, shouldFinish {
                dismiss(animated: true, completion: nil)
            } else {
                interactor?.cancel()
                if let initialCenter = initialImageViewCenter {
                    selectImageView.center = initialCenter
                }
                toggleCloseButton(isHidden: false)
            }
        default:
            break
        }
    }
    
    @objc func handlePanImageViewGesture(_ sender: UIPanGestureRecognizer) {
        let currentScale = selectImageView.transform.a
        if currentScale > 1.0 {
            let translation = sender.translation(in: view)
            var newCenter = CGPoint(x: (sender.view?.center.x)! + translation.x, y: (sender.view?.center.y)! + translation.y)

            // Restrict movement within image bounds
            let scaledWidth = view.frame.width * currentScale
            let scaledHeight = view.frame.height * currentScale
            let boundaryX = (scaledWidth - view.frame.width) / 2
            let boundaryY = (scaledHeight - view.frame.height) / 2
            newCenter.x = min(newCenter.x, view.center.x + boundaryX)
            newCenter.x = max(newCenter.x, view.center.x - boundaryX)
            newCenter.y = min(newCenter.y, view.center.y + boundaryY)
            newCenter.y = max(newCenter.y, view.center.y - boundaryY)

            if sender.state == .ended {
                if newCenter.x > view.center.x + boundaryX ||
                   newCenter.x < view.center.x - boundaryX ||
                   newCenter.y > view.center.y + boundaryY ||
                   newCenter.y < view.center.y - boundaryY {
                    UIView.animate(withDuration: 0.3, animations: {
                        sender.view?.center = self.view.center
                    })
                    return
                }
            }
            
            sender.view?.center = newCenter
            sender.setTranslation(CGPoint.zero, in: view)
        }
    }


    func clickImageView() {
        let storyboard = UIStoryboard(name: "selectPhotos", bundle: nil)
        if let zoomInPictureViewController = storyboard.instantiateViewController(identifier: "ZoomInPictureViewController") as? ZoomInPictureViewController {
            zoomInPictureViewController.modalPresentationStyle = .custom
            zoomInPictureViewController.transitioningDelegate = self
            present(zoomInPictureViewController, animated: true, completion: nil)
        }
    }
    
    func loadImage() {
        if let image = imageToDisplay {
            selectImageView.image = image
        }
    }

    @IBAction func ClickCloseButton(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    
    func toggleCloseButton(isHidden: Bool) {
        closeButton.isHidden = isHidden
    }
    
}

extension ZoomInPictureViewController: UIViewControllerTransitioningDelegate {
    
    func animationController(forDismissed dismissed: UIViewController) -> UIViewControllerAnimatedTransitioning? {
        return DismissAnimator()
    }
    
    func interactionControllerForDismissal(using animator: UIViewControllerAnimatedTransitioning) -> UIViewControllerInteractiveTransitioning? {
        return interactor?.hasStarted == true ? interactor : nil
    }
}
