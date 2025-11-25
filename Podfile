# Uncomment the next line to define a global platform for your project
platform :ios, '15.6'
source "https://gitlab.linphone.org/BC/public/podspec.git"
source "https://github.com/CocoaPods/Specs.git"

def all_pods
	if ENV['PODFILE_PATH'].nil?
		pod 'linphone-sdk', '~>5.3.105'
	else
		pod 'linphone-sdk', :path => ENV['PODFILE_PATH']  # local sdk
	end

	crashlytics
end

def crashlytics
	if not ENV['USE_CRASHLYTICS'].nil?
		pod 'Firebase/Analytics'
		pod 'Firebase/Crashlytics'
	end
end

target 'linphone' do
  # Uncomment the next line if you're using Swift or would like to use dynamic frameworks
  use_frameworks!

  # Pods for linphone
	pod 'SVProgressHUD', '~> 2.3.1'
	pod 'SnapKit', '~> 5.7.0'
	pod 'DropDown'
	pod 'IQKeyboardManager'
	pod 'JVFloatLabeledTextField'
	pod 'SwipeCellKit'
		#License: https://github.com/SwipeCellKit/SwipeCellKit/blob/develop/LICENSE
	pod 'EmojiPicker', :git => 'https://github.com/htmlprogrammist/EmojiPicker'
		#License: https://github.com/htmlprogrammist/EmojiPicker/blob/main/LICENSE
	all_pods

end




post_install do |installer|

	# Path to bitcode_strip
  	bitcode_strip_path = `xcrun --find bitcode_strip`.chomp

  	def strip_bitcode_from_framework(bitcode_strip_path, framework_relative_path)
    		framework_path = File.join(Dir.pwd, framework_relative_path)
    		command = "#{bitcode_strip_path} #{framework_path} -r -o #{framework_path}"
    		puts "Stripping bitcode: #{command}"
    		system(command)
  	end

        system("sed 's/fileprivate let tableView =/public let tableView =/g' ./Pods/DropDown/DropDown/src/DropDown.swift > tmp.swift && mv -f tmp.swift ./Pods/DropDown/DropDown/src/DropDown.swift")
	# Get the version of linphone-sdk
	installer.pod_targets.each do |target|
		if target.pod_name == 'linphone-sdk'
			target.specs.each do |spec|
				$linphone_sdk_version = spec.version
			end
		end
	end

	installer.pods_project.targets.each do |target| 
		target.build_configurations.each do |config| 
			config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '11.2'
		end
	end
			
	app_project = Xcodeproj::Project.open(Dir.glob("*.xcodeproj")[0])
	app_project.native_targets.each do |target|
		target.build_configurations.each do |config|
			if target.name == "linphone" || target.name == 'msgNotificationService' || target.name == 'msgNotificationContent'
				if ENV['USE_CRASHLYTICS'].nil?
					if config.name == "Debug" then
						config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] = '$(inherited) DEBUG=1'
						else
						config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] = '$(inherited)'
					end
					config.build_settings['OTHER_SWIFT_FLAGS'] = '$(inherited)'
				else
					# activate crashlytics
					if config.name == "Debug" then
						config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] = '$(inherited) DEBUG=1 USE_CRASHLYTICS=1'
					else
						config.build_settings['GCC_PREPROCESSOR_DEFINITIONS'] = '$(inherited) USE_CRASHLYTICS=1'
					end
					config.build_settings['OTHER_SWIFT_FLAGS'] = '$(inherited) -DUSE_CRASHLYTICS'
				end
			end

			if target.name == "linphone"
				config.build_settings['OTHER_CFLAGS'] = '-DBCTBX_LOG_DOMAIN=\"ios\"',
																							'-DCHECK_VERSION_UPDATE=FALSE',
																							'-DENABLE_QRCODE=TRUE',
																							'-DENABLE_SMS_INVITE=TRUE',
																							'$(inherited)',
																							"-DLINPHONE_SDK_VERSION=\\\"#{$linphone_sdk_version}\\\""
			end


			if target.name == 'linphone-sdk'

      				device_framework_path = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/ZXing.xcframework/ios-arm64/ZXing.framework/ZXing'
      				simulator_framework_path = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/ZXing.xcframework/ios-arm64_x86_64-simulator/ZXing.framework/ZXing'
      				device_framework_path1 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/bctoolbox-ios.xcframework/ios-arm64/bctoolbox-ios.framework/bctoolbox-ios'
      				simulator_framework_path1 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/bctoolbox-ios.xcframework/ios-arm64_x86_64-simulator/bctoolbox-ios.framework/bctoolbox-ios'
      				device_framework_path2 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/bctoolbox-tester.xcframework/ios-arm64/bctoolbox-tester.framework/bctoolbox-tester'
      				simulator_framework_path2 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/bctoolbox-tester.xcframework/ios-arm64_x86_64-simulator/bctoolbox-tester.framework/bctoolbox-tester'
      				device_framework_path3 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/bctoolbox.xcframework/ios-arm64/bctoolbox.framework/bctoolbox'
      				simulator_framework_path3 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/bctoolbox.xcframework/ios-arm64_x86_64-simulator/bctoolbox.framework/bctoolbox'
      				device_framework_path4 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/belcard.xcframework/ios-arm64/belcard.framework/belcard'
      				simulator_framework_path4 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/belcard.xcframework/ios-arm64_x86_64-simulator/belcard.framework/belcard'
      				device_framework_path5 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/belle-sip.xcframework/ios-arm64/belle-sip.framework/belle-sip'
      				simulator_framework_path5 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/belle-sip.xcframework/ios-arm64_x86_64-simulator/belle-sip.framework/belle-sip'
      				device_framework_path6 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/belr.xcframework/ios-arm64/belr.framework/belr'
      				simulator_framework_path6 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/belr.xcframework/ios-arm64_x86_64-simulator/belr.framework/belr'
      				device_framework_path7  = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/lime.xcframework/ios-arm64/lime.framework/lime'
      				simulator_framework_path7 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/lime.xcframework/ios-arm64_x86_64-simulator/lime.framework/lime'
      				device_framework_path8 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/limetester.xcframework/ios-arm64/limetester.framework/limetester'
      				simulator_framework_path8 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/limetester.xcframework/ios-arm64_x86_64-simulator/limetester.framework/limetester'
      				device_framework_path9 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/linphone.xcframework/ios-arm64/linphone.framework/linphone'
      				simulator_framework_path9 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/linphone.xcframework/ios-arm64_x86_64-simulator/linphone.framework/linphone'
      				device_framework_path10  = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/linphonetester.xcframework/ios-arm64/linphonetester.framework/linphonetester'
      				simulator_framework_path10 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/linphonetester.xcframework/ios-arm64_x86_64-simulator/linphonetester.framework/linphonetester'
      				device_framework_path11  = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mediastreamer2.xcframework/ios-arm64/mediastreamer2.framework/mediastreamer2'
      				simulator_framework_path11 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mediastreamer2.xcframework/ios-arm64_x86_64-simulator/mediastreamer2.framework/mediastreamer2'
     			        device_framework_path12  = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/msamr.xcframework/ios-arm64/msamr.framework/msamr'
      				simulator_framework_path12 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/msamr.xcframework/ios-arm64_x86_64-simulator/msamr.framework/msamr'
      				device_framework_path13 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mscodec2.xcframework/ios-arm64/mscodec2.framework/mscodec2'
      				simulator_framework_path13 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mscodec2.xcframework/ios-arm64_x86_64-simulator/mscodec2.framework/mscodec2'
      				device_framework_path14 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/msopenh264.xcframework/ios-arm64/msopenh264.framework/msopenh264'
      				simulator_framework_path14 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/msopenh264.xcframework/ios-arm64_x86_64-simulator/msopenh264.framework/msopenh264'
      				device_framework_path15 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mssilk.xcframework/ios-arm64/mssilk.framework/mssilk'
      				simulator_framework_path15 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mssilk.xcframework/ios-arm64_x86_64-simulator/mssilk.framework/mssilk'
      				device_framework_path16 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mswebrtc.xcframework/ios-arm64/mswebrtc.framework/mswebrtc'
      				simulator_framework_path16 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/mswebrtc.xcframework/ios-arm64_x86_64-simulator/mswebrtc.framework/mswebrtc'
      				device_framework_path17 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/ortp.xcframework/ios-arm64/ortp.framework/ortp'
      				simulator_framework_path17 = 'Pods/linphone-sdk/linphone-sdk/apple-darwin/XCFrameworks/ortp.xcframework/ios-arm64_x86_64-simulator/ortp.framework/ortp'
      
      				# Strip bitcode from both binaries
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path1)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path1)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path2)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path2)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path3)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path3)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path4)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path4)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path5)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path5)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path6)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path6)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path7)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path7)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path8)
     		 		strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path8)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path9)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path9)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path10)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path10)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path11)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path11)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path12)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path12)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path13)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path13)
      				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path14)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path14)
				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path15)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path15)
				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path16)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path16)
				strip_bitcode_from_framework(bitcode_strip_path, device_framework_path17)
      				strip_bitcode_from_framework(bitcode_strip_path, simulator_framework_path17)
    			end

			app_project.save

			
		end
	end

end
