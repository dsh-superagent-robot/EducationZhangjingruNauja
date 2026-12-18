platform :ios, '16.0'

target 'EducationZhangjingruNauja' do
  use_frameworks!

  # 阿里云 OSS 官方 iOS SDK。版本与 API 接入说明保持一致。
  pod 'AliyunOSSiOS', '~> 2.10.19'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
      config.build_settings['ENABLE_BITCODE'] = 'NO'
    end
  end
end
