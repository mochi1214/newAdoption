//
//  FirebaseRemoteConfig.swift
//  newAdoption
//
//  Created by 吳佳臻 on 2023/8/27.
//

import FirebaseRemoteConfig

enum ConfigValueType {
    case string
    case bool
    // 可以添加更多類型
}

class FirebaseRemoteConfig {
    static let shared = FirebaseRemoteConfig()
    private var remoteConfig: RemoteConfig

    private init() {
        self.remoteConfig = RemoteConfig.remoteConfig()

        let defaults: [String: NSObject] = [
            "change_AdoptionView_title": "精選" as NSObject,
            "change_catColorButton_title": "花色" as NSObject,
            "buildNumberLabel": false as NSObject
        ]
        remoteConfig.setDefaults(defaults)

        let setting = RemoteConfigSettings()
        setting.minimumFetchInterval = 0
        remoteConfig.configSettings = setting
    }
    
    func fetchRemoteValues(for key: String, type: ConfigValueType, completion: @escaping (Any?) -> Void) {
        self.remoteConfig.fetch(withExpirationDuration: 0) { status, error in
            if status == .success, error == nil {
                self.remoteConfig.activate { changed, error in
                    guard error == nil else {
                        print("Error activating config: \(error!.localizedDescription)")
                        completion(nil)
                        return
                    }
                    
                    var value: Any?
                    switch type {
                    case .string:
                        value = self.remoteConfig.configValue(forKey: key).stringValue
                    case .bool:
                        value = self.remoteConfig.configValue(forKey: key).boolValue
                    }
                    
                    print("Fetched: \(value ?? "")")
                    completion(value)
                }
            } else {
                print("Failed to fetch remote config: \(error?.localizedDescription ?? "")")
                completion(nil)
            }
        }
    }
}


