# Uncomment the next line to define a global platform for your project
platform :ios, '15.0'

target 'Joysale' do
  # Comment the next line if you don't want to use dynamic frameworks
  use_frameworks!

  # Pods for Joysale
pod 'SwiftyJSON'
pod 'Alamofire'
pod 'SDWebImage'

# Loader
pod 'NVActivityIndicatorView'

# Custom Work
pod 'Cosmos'
pod 'MXSegmentedPager'
pod 'DropDown'
pod 'SwiftRangeSlider'
pod "ImageSlideshow/SDWebImage"
pod "YoutubePlayer-in-WKWebView"

# Google
pod 'GoogleMaps'
pod 'GooglePlaces'
pod 'GoogleSignIn'

# Add Cards
pod 'Stripe'

pod 'Socket.IO-Client-Swift', '~> 15.2.0'

pod 'FirebaseUI/Auth'
pod 'FirebaseUI/Phone'
pod 'Firebase/Messaging'

pod 'PhoneNumberKit'

pod 'FBSDKCoreKit'
pod 'FBSDKLoginKit'
pod 'FBSDKShareKit'

pod 'Charts'
pod 'AssetsPickerViewController'
pod 'Toast-Swift'
pod 'GSImageViewerController'
pod 'Firebase/Crashlytics'

#Addons 
pod 'Google-Mobile-Ads-SDK'
#pod ‘Giphy’
#pod 'GoogleMLKit/SmartReply' 
#pod 'iRecordView'
#pod 'GoogleWebRTC'

end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      if config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'].to_f < 15.0
        config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '15.0'
      end
      if target.name == 'SDWebImage'
        config.build_settings['HEADER_SEARCH_PATHS'] ||= ['$(inherited)']
        config.build_settings['HEADER_SEARCH_PATHS'] << '"${PODS_TARGET_SRCROOT}/SDWebImage/Core"'
        config.build_settings['HEADER_SEARCH_PATHS'] << '"${PODS_TARGET_SRCROOT}/SDWebImage/Private"'
      end
    end
  end
end
