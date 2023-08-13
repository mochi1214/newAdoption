//
//  SetsUpViewController.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/9.
//

import UIKit
import FirebaseAnalytics

class SetsUpViewController: UIViewController {
    
    var setNotificationView: SetNotificationView?
    var setChangeIconView: SetChangeIconView?
    var setVersionView: SetVersionView?
    let userDefaultsIconKey = "SelectedIconName"

    override func viewDidLoad() {
        super.viewDidLoad()

        setupNotificationView()
        setupVersionView()
        setupChangeIconView()
        addTapGesturesToIcons()
        highlightPreviouslySelectedIcon()
    }
    
    func setupNotificationView() {
        let nib = UINib(nibName: "SetNotificationView", bundle: nil)
        let notificationView = nib.instantiate(withOwner: self, options: nil).first as! SetNotificationView
        
        notificationView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(notificationView)

        NSLayoutConstraint.activate([
            notificationView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            notificationView.leftAnchor.constraint(equalTo: view.leftAnchor),
            notificationView.rightAnchor.constraint(equalTo: view.rightAnchor),
            notificationView.heightAnchor.constraint(equalToConstant: 50)
        ])
        self.setNotificationView = notificationView
    }
    
    func setupChangeIconView() {
        let nib = UINib(nibName: "SetChangeIconView", bundle: nil)
        let changeIconView = nib.instantiate(withOwner: self, options: nil).first as! SetChangeIconView

        changeIconView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(changeIconView)

        guard let setupVersionView = setVersionView else {
            return
        }

        NSLayoutConstraint.activate([
            changeIconView.bottomAnchor.constraint(equalTo: setupVersionView.topAnchor),
            changeIconView.leftAnchor.constraint(equalTo: view.leftAnchor),
            changeIconView.rightAnchor.constraint(equalTo: view.rightAnchor),
            changeIconView.heightAnchor.constraint(equalToConstant: 150)
        ])

        self.setChangeIconView = changeIconView
        setSelectedImageViewBorder(for: setChangeIconView?.defaultCatImageView)
    }
    
    func setupVersionView() {
        setVersionView = SetVersionView.fromNib()

        guard let setVersionView = setVersionView else {
            return
        }

        setVersionView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(setVersionView)
        NSLayoutConstraint.activate([
            setVersionView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            setVersionView.leftAnchor.constraint(equalTo: view.leftAnchor),
            setVersionView.rightAnchor.constraint(equalTo: view.rightAnchor),
            setVersionView.heightAnchor.constraint(equalToConstant: 80)
        ])
    }
    
    func addTapGesturesToIcons() {
        let defaultTap = UITapGestureRecognizer(target: self, action: #selector(changeIconToDefault))
        setChangeIconView?.defaultCatImageView.addGestureRecognizer(defaultTap)
        setChangeIconView?.defaultCatImageView.isUserInteractionEnabled = true
        
        let blueTap = UITapGestureRecognizer(target: self, action: #selector(changeIconToBlueCat))
        setChangeIconView?.blueCatImageView.addGestureRecognizer(blueTap)
        setChangeIconView?.blueCatImageView.isUserInteractionEnabled = true
    }
    
    func setSelectedImageViewBorder(for imageView: UIImageView?) {
        [setChangeIconView?.defaultCatImageView, setChangeIconView?.blueCatImageView, setChangeIconView?.houseImageVIew].forEach {
            $0?.layer.borderWidth = 0
            $0?.layer.borderColor = nil
        }
        imageView?.layer.borderWidth = 2
        imageView?.layer.borderColor = UIColor.darkGray.cgColor
    }
    
    @objc func changeIconToDefault() {
        changeAppIcon(to: nil, imageView: setChangeIconView?.defaultCatImageView)
        UserDefaults.standard.set("default", forKey: userDefaultsIconKey)
        Analytics.logEvent("click_default_Icon", parameters: nil)
    }

    @objc func changeIconToBlueCat() {
        changeAppIcon(to: "blueCat", imageView: setChangeIconView?.blueCatImageView)
        UserDefaults.standard.set("blueCat", forKey: userDefaultsIconKey)
        Analytics.logEvent("click_blueCat_Icon", parameters: nil)
    }

    func changeAppIcon(to iconName: String?, imageView: UIImageView?) {
        if UIApplication.shared.supportsAlternateIcons {
            UIApplication.shared.setAlternateIconName(iconName) { error in
                if let error = error {
                    print("App icon failed due to \(error.localizedDescription)")
                } else {
                    print("App icon changed successfully")
                    self.setSelectedImageViewBorder(for: imageView)
                }
            }
        }
    }
    
    func highlightPreviouslySelectedIcon() {
        if let iconName = UserDefaults.standard.string(forKey: userDefaultsIconKey) {
            switch iconName {
            case "default":
                setSelectedImageViewBorder(for: setChangeIconView?.defaultCatImageView)
            case "blueCat":
                setSelectedImageViewBorder(for: setChangeIconView?.blueCatImageView)
            default:
                break
            }
        }
    }
    
}

