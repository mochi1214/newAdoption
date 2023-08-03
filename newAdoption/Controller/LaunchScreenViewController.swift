//
//  LaunchScreenViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/18.
//

import UIKit

class LaunchScreenViewController: UIViewController {
    
    @IBOutlet weak var launchScreenLabel: UILabel!
    @IBOutlet weak var launchScreenImageView: UIImageView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        animation()
        _ = Timer.scheduledTimer(timeInterval: 2.3, target: self, selector: #selector(someSelector), userInfo: nil, repeats: false)
    }
    
    @objc func someSelector() {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        if let navigationController = storyboard.instantiateViewController(identifier: "TabBarController") as? TabBarController {
            navigationController.modalPresentationStyle = .fullScreen
            navigationController.modalTransitionStyle = .flipHorizontal
            present(navigationController, animated: true, completion: nil)
        }
    }
    
    private func animation() {
        
        launchScreenImageView.alpha = 0
        launchScreenLabel.text = ""

        UIView.animate(withDuration: 2) {
            self.launchScreenImageView.alpha = 1
        }
        
        let welcomeText = "Welcome"
        var charIndex = 0
        let timer = Timer.scheduledTimer(withTimeInterval: 0.2, repeats: true) { [weak self] timer in
            guard let self = self else { return }
            if charIndex < welcomeText.count {
                let index = welcomeText.index(welcomeText.startIndex, offsetBy: charIndex)
                self.launchScreenLabel.text?.append(welcomeText[index])
                charIndex += 1
            } else {
                timer.invalidate()
                if self.launchScreenLabel.text?.prefix(3) == "Wel" {
                    self.bounceAnimation()
                }
            }
        }
        RunLoop.current.add(timer, forMode: .default)
    }

    private func bounceAnimation() {
        let originalFrame = self.launchScreenLabel.frame
        
        UIView.animate(withDuration: 0.5, delay: 0.1, usingSpringWithDamping: 0.3, initialSpringVelocity: 0.3, options: .curveEaseOut, animations: {
            self.launchScreenLabel.frame = CGRect(x: originalFrame.minX, y: originalFrame.minY - 30, width: originalFrame.width, height: originalFrame.height)
        }) { _ in
            UIView.animate(withDuration: 0.3, delay: 0, options: .curveEaseOut, animations: {
                self.launchScreenLabel.frame = originalFrame
            }, completion: nil)
        }
    }
}
