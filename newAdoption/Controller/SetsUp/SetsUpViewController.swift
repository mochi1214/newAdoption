//
//  SetsUpViewController.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/9.
//

import UIKit

class SetsUpViewController: UIViewController {
    
    var setNotificationView: SetNotificationView?
    var setVersionView: SetVersionView?

    override func viewDidLoad() {
        super.viewDidLoad()

        setupNotificationView()
        setupVersionView()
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
    
}
