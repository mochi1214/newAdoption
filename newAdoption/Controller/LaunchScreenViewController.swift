//
//  LaunchScreenViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/18.
//

import UIKit
import Lottie

class LaunchScreenViewController: UIViewController {
    
    @IBOutlet weak var launchScreenLabel: UILabel!
    @IBOutlet weak var launchScreenImageView: UIImageView!
    
    let animationView = LottieAnimationView(name: "LaunchScreenCatAnimation")
    
    override func viewDidLoad() {
        super.viewDidLoad()

//        animation()
        _ = Timer.scheduledTimer(timeInterval: 2.3, target: self, selector: #selector(someSelector), userInfo: nil, repeats: false)
        
        launchScreenLabel.isHidden = true
        launchScreenImageView.isHidden = true
        
        setAnimationView()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
        self.animationView.removeFromSuperview()
    }
    
    func setAnimationView() {
        animationView.frame = CGRect(x: 0, y: 0, width: 350, height: 350)
        animationView.center = self.view.center
        animationView.contentMode = .scaleAspectFill
        animationView.loopMode = .loop

        self.view.addSubview(animationView)

        animationView.play { (finished) in
        }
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
