source 'https://github.com/CocoaPods/Specs.git'
platform :ios, '12.0'
use_frameworks!

target 'newAdoption' do
  # Your other pods
  pod 'Kingfisher', '~> 7.0'
  pod 'Firebase/Analytics'
  pod 'Firebase/Crashlytics'
  
  # Add OneSignal
  pod 'OneSignalXCFramework', '>= 3.0.0', '< 4.0'

  pod 'lottie-ios'

  pod 'Firebase/RemoteConfig'

  pod 'RxSwift'

  pod 'RxCocoa'


  target 'newAdoptionTests' do
    inherit! :search_paths
    # Pods for testing
  end

  target 'newAdoptionUITests' do
    # Pods for testing
  end
end

target 'OneSignalNotification' do
  use_frameworks!
  pod 'OneSignalXCFramework', '>= 3.0.0', '< 4.0'
end
