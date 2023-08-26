//
//  ViewController.swift
//  pet_Adoption
//
//  Created by 吳佳臻 on 2023/7/11.
//

import UIKit
import Kingfisher
import FirebaseAnalytics
import FirebaseRemoteConfig
import OneSignal

class AdoptionViewController: UIViewController , AdoptionTopViewDelegate, AdoptionHeaderViewDelegate, OSSubscriptionObserver {
   
    @IBOutlet weak var headerView: AdoptionHeaderView!
    @IBOutlet weak var adoptionTopView: AdoptionTopView!
    @IBOutlet weak var tableView: UITableView!
    
    var selectedButton: UIButton?
    var pets: [Cat] = []
    var filteredPets: [Cat] = []
    var addLineView: AddLineView?
    var playerId: String?
    var isSubscribedToNotifications: Bool = false
    
    private let remoteConfig = RemoteConfig.remoteConfig()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.title = "精選2"
        tableView.delegate = self
        tableView.dataSource = self
        adoptionTopView.delegate = self
        headerView.delegate = self
        
        fetchValues()
        
        let didClickAddFriendButton = UserDefaults.standard.bool(forKey: "didClickAddFriendButton")

        if !didClickAddFriendButton {
            setupAddLineView()
        }
        loadCatsDataAPI()
        
        // 加入 OneSignal 訂閱觀察者
        OneSignal.add(self as OSSubscriptionObserver)
    }
    
    // FirebaseRemoteConfig 測試
    func fetchValues() {
        // 設置默認值
        let defaults: [String: NSObject] = [
            "change_AdoptionView_title": "精選" as NSObject
        ]
        remoteConfig.setDefaults(defaults)
        
        let setting = RemoteConfigSettings()
        setting.minimumFetchInterval = 0
        remoteConfig.configSettings = setting
        
        self.remoteConfig.fetch(withExpirationDuration: 0, completionHandler: { status, error in
            if status == .success, error == nil {
                self.remoteConfig.activate(completion: { changed, error  in
                    guard error == nil else {
                        print("Error activating config: \(error!.localizedDescription)")
                        return
                    }
                    let value = self.remoteConfig.configValue(forKey: "change_AdoptionView_title").stringValue
                    print("Fetched:\(value ?? "")")
                    DispatchQueue.main.async {
                        self.updateUI(value ?? "精選")
                    }
                })
            }
        })
    }
    
    func updateUI(_ title: String) {
        self.title = title
    }
    
    func sendUserDataAPI(userData: [String: Any]) {
        APIService.shared.sendData(userData: userData) { (success, error) in
            if success {
                print("Data sent successfully!")
            } else {
                print("Failed to send data with error: \(String(describing: error))")
            }
        }
    }
    
    func onOSSubscriptionChanged(_ stateChanges: OSSubscriptionStateChanges) {
        if let playerId = stateChanges.to.userId {
            self.playerId = playerId
            print("Player ID: \(playerId)")
            
            OneSignal.sendTag("player_id", value: playerId)
        }

        UNUserNotificationCenter.current().getNotificationSettings { (settings) in
            switch settings.authorizationStatus {
            case .authorized, .denied, .provisional, .ephemeral:
                if let playerId = self.playerId, !playerId.isEmpty {
                    self.isSubscribedToNotifications = stateChanges.to.isSubscribed

                    let userData = self.fetchUserData()
                    self.sendUserDataAPI(userData: userData)
                }
            default:
                break
            }
        }
    }


    func fetchUserData() -> [String: Any] {
        let platform = "iOS"
        let uid = UIDevice.current.identifierForVendor?.uuidString ?? "UnknownUUID"
        let deviceModel = UIDevice.current.model

        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        let currentDateTime = Date()

        let lastActive = dateFormatter.string(from: currentDateTime)
        let dateRegistered = dateFormatter.string(from: currentDateTime)

        let locale = Locale.current.identifier
        let language = NSLocale.preferredLanguages.first ?? "UnknownLanguage"

        let userData: [String: Any] = [
            "uid": uid,
            "platform": platform,
            "playerId": playerId ?? "",
            "deviceModel": deviceModel,
            "lastActive": lastActive,
            "dateRegistered": dateRegistered,
            "isSubscribed": isSubscribedToNotifications,
            "locale": locale,
            "language": language
        ]
        print("Sending the following data to API: \(userData)")
        return userData
    }
    
    func filterPets(by category: ButtonType, value: String) {
        switch category {
        case .all:
            filteredPets = pets
        case .age:
            filteredPets = value == "全部" ? pets : pets.filter { $0.age == value }
        case .personality:
            filteredPets = value == "全部" ? pets : pets.filter { $0.gender == value }
        case .color:
            filteredPets = value == "全部" ? pets : pets.filter { $0.species == value }
        case .region:
            filteredPets = value == "全部" ? pets : pets.filter { $0.location == value }
        }
        DispatchQueue.main.async {
            self.tableView.reloadData()
        }
    }
    
    func adoptionTopViewDidTapImage(_ adoptionTopView: AdoptionTopView, link: String) {
        let storyboard = UIStoryboard(name: "WKWebView", bundle: nil)
        if let viewController = storyboard.instantiateViewController(identifier: "WKWebViewController") as? WKWebViewController {
            viewController.urlString = link
            navigationController?.pushViewController(viewController, animated: true)
        }
    }

    func didTapButton(type: ButtonType) {
        switch type {
        case .all:
            filteredPets = pets
            DispatchQueue.main.async {
                self.tableView.reloadData()
            }
        default:
            createAlertController(for: type)
        }
    }
    
    func createAlertController(for type: ButtonType) {
        var titleText: String
        var buttonTitle: [String]

        switch type {
        case .all:
            titleText = "全部"
            buttonTitle = ["全部"]
        case .color:
            titleText = "選擇花色"
            buttonTitle = ["黑貓", "白貓", "橘貓", "虎斑貓", "黑白貓", "三花貓", "玳瑁貓"]
        case .age:
            titleText = "選擇年紀"
            buttonTitle = ["幼貓", "成貓"]
        case .personality:
            titleText = "選擇性別"
            buttonTitle = ["公貓", "母貓"]
        case .region:
            titleText = "選擇地區"
            buttonTitle = ["北部", "中部", "南部"]
        }

        var actionSheet = UIAlertController()

        let topView = UIView(frame: CGRect(x: 8.0, y: 8.0, width: actionSheet.view.bounds.size.width - 8.0 * 4.5, height: 60))
        let topLabel = UILabel(frame: topView.bounds)
        topLabel.text = titleText
        topLabel.textAlignment = .center
        topView.addSubview(topLabel)

        let separatorY = topView.frame.origin.y + topView.frame.size.height
        let separatorView = UIView(frame: CGRect(x: topView.frame.origin.x, y: separatorY, width: topView.frame.size.width, height: 1))
        separatorView.backgroundColor = UIColor.systemGray4

        let bottomViewY = separatorView.frame.origin.y + separatorView.frame.size.height
        var bottomViewHeight: CGFloat = 60
        let bottomView: UIView

        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false

        if type == .color {
            actionSheet = UIAlertController(title: "\n\n\n\n\n\n\n\n", message: nil, preferredStyle: .actionSheet)
            
            bottomViewHeight = 120
            bottomView = UIView(frame: CGRect(x: topView.frame.origin.x, y: bottomViewY, width: topView.frame.size.width, height: bottomViewHeight))
            stackView.axis = .vertical
            
            let buttonTitles1 = Array(buttonTitle.prefix(4))
            let buttonTitles2 = Array(buttonTitle.suffix(3))

            let stackView1 = createHorizontalStackView(with: buttonTitles1)
            let stackView2 = createHorizontalStackView(with: buttonTitles2)

            stackView.addArrangedSubview(stackView1)
            stackView.addArrangedSubview(stackView2)
        } else {
            actionSheet = UIAlertController(title: "\n\n\n\n\n\n", message: nil, preferredStyle: .actionSheet)
            bottomView = UIView(frame: CGRect(x: topView.frame.origin.x, y: bottomViewY, width: topView.frame.size.width, height: bottomViewHeight))
            for title in buttonTitle {
                let button = createButton(with: title)
                stackView.addArrangedSubview(button)
            }
        }

        bottomView.addSubview(stackView)

        NSLayoutConstraint.activate([
            stackView.leadingAnchor.constraint(equalTo: bottomView.leadingAnchor, constant: 10),
            stackView.trailingAnchor.constraint(equalTo: bottomView.trailingAnchor, constant: -10),
            stackView.centerYAnchor.constraint(equalTo: bottomView.centerYAnchor)
        ])

        actionSheet.view.addSubview(topView)
        actionSheet.view.addSubview(separatorView)
        actionSheet.view.addSubview(bottomView)

        actionSheet.addAction(UIAlertAction(title: "確認", style: .default, handler: { _ in
            if let title = self.selectedButton?.title(for: .normal) {
                self.filterPets(by: type, value: title)
                if let event = AnalyticsHelper.eventName(for: title) {
                    Analytics.logEvent(event, parameters: nil)
                }
            }
        }))
        self.present(actionSheet, animated: true, completion: {
            DispatchQueue.main.async {
                let tapGesture = UITapGestureRecognizer(target: self, action: #selector(self.dismissAlertController))
                actionSheet.view.superview?.subviews[0].addGestureRecognizer(tapGesture)
            }
        })
    }
    
    @objc func dismissAlertController(){
        self.dismiss(animated: true, completion: nil)
    }

    func createButton(with title: String) -> UIButton {
        let button = UIButton()
        button.setTitle(title, for: .normal)
        button.setTitleColor(.darkGray, for: .normal)
        button.backgroundColor = UIColor.systemGray5
        button.layer.cornerRadius = 10
        button.clipsToBounds = true
        button.titleLabel?.font = UIFont.systemFont(ofSize: 13)
        button.addTarget(self, action: #selector(self.buttonClicked(_:)), for: .touchUpInside)
        return button
    }

    func createHorizontalStackView(with titles: [String]) -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 10
        stackView.translatesAutoresizingMaskIntoConstraints = false
        for title in titles {
            let button = createButton(with: title)
            stackView.addArrangedSubview(button)
        }
        return stackView
    }
    
    @objc func buttonClicked(_ sender: UIButton) {
        selectedButton?.backgroundColor = UIColor.systemGray5
        sender.backgroundColor = UIColor.systemGray2
        selectedButton = sender
    }
    
    func setupAddLineView() {
        let backgroundView = UIView()
        backgroundView.backgroundColor = UIColor.black.withAlphaComponent(0.5)
        backgroundView.frame = self.view.bounds
        self.view.addSubview(backgroundView)
        
        addLineView = AddLineView.fromNib()
        
        guard let addLineView = addLineView else {
            return
        }

        addLineView.translatesAutoresizingMaskIntoConstraints = false
        self.view.addSubview(addLineView)
        
        NSLayoutConstraint.activate([
            addLineView.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            addLineView.centerYAnchor.constraint(equalTo: self.view.centerYAnchor),
            addLineView.widthAnchor.constraint(equalToConstant: 300),
            addLineView.heightAnchor.constraint(equalToConstant: 320)
        ])
        
        self.tabBarController?.tabBar.isUserInteractionEnabled = false
        
        addLineView.closeButtonTapped = { [weak self] in
            addLineView.removeFromSuperview()
            backgroundView.removeFromSuperview()
            self?.addLineView = nil
            
            self?.tabBarController?.tabBar.isUserInteractionEnabled = true
        }
    }

    
    func loadCatsDataAPI() {
        APIService.shared.getCatsAPI { [weak self] (cats, error) in
            if let error = error {
                print("Error occurred while trying to get cats from API: \(error)")
                self?.loadCatsDataJSON()
            } else if let cats = cats {
                DispatchQueue.main.async {
                    self?.pets = cats
                    self?.filteredPets = cats
                    self?.tableView.reloadData()
                }
            }
        }
    }
    
    func loadCatsDataJSON() {
        if let path = Bundle.main.path(forResource: "CatsData2", ofType: "json") {
            do {
                let data = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                let decoder = JSONDecoder()
                self.pets = try decoder.decode([Cat].self, from: data)
            } catch {
                print("Error occurred while reading file: \(error)")
            }
        } else {
            print("CatsData.json file not found.")
        }
        DispatchQueue.main.async {
            self.filteredPets = self.pets
            self.tableView.reloadData()
        }
    }

}

extension AdoptionViewController: UITableViewDelegate, UITableViewDataSource {
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return filteredPets.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(withIdentifier: "AdoptionTableViewCell") as? AdoptionTableViewCell else {
            return UITableViewCell()
        }
        let cat = filteredPets[indexPath.section]
        if let imageUrl = cat.imageUrl, let url = URL(string: imageUrl) {
            cell.featuredImageView.kf.setImage(with: url, placeholder: nil, options: nil, completionHandler: { result in
                switch result {
                case .success(_):
                    cell.featuredImageView.backgroundColor = nil
                case .failure(_):
                    cell.featuredImageView.image = UIImage(named: "defaultCat")
                    cell.featuredImageView.backgroundColor = .gray
                }
            })
        } else {
            cell.featuredImageView.image = UIImage(named: "defaultCat")
            cell.featuredImageView.backgroundColor = .gray
        }
        cell.nameLabel.text = cat.name ?? "找不到名字"
        cell.ageLabel.text = cat.age ?? "未知年齡"
        cell.descriptionLabel.text = cat.details ?? "描述"
        
        switch cat.gender?.lowercased() {
        case "公貓":
            cell.genderLabel.text = "♂"
        case "母貓":
            cell.genderLabel.text = "♀"
        default:
            cell.genderLabel.text = "?"
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let cat = filteredPets[indexPath.section]
        if let urlString = cat.url?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed),
           let url = URL(string: urlString) {
            UIApplication.shared.open(url, options: [:], completionHandler: nil)
        }
        
        // 網頁可能會點到需要登入帳號密碼的地方，會被apple送審拒絕
        
//        let storyboard = UIStoryboard(name: "WKWebView", bundle: nil)
//        if let viewController = storyboard.instantiateViewController(identifier: "WKWebViewController") as? WKWebViewController {
//            viewController.urlString = cat.url
//            navigationController?.pushViewController(viewController, animated: true)
//        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 150
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 50
    }
}
