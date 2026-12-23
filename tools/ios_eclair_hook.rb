class IOSWizard < Wizard
	ECLAIR_IOS_MIN_VERSION = "15.0"

	def before_create_payload
		log_info "Building eclair.framework for iOS"

		fw = "#{app_path}/Frameworks/eclair.framework"

		sh "rm -rf \"#{fw}\""
		sh "mkdir -p \"#{fw}\""

		# compile eclair_bindings.c + eclair into one iOS dynamic library
		sh "xcrun --sdk iphoneos clang -arch arm64 -dynamiclib -fobjc-arc -fvisibility=hidden " \
			"-miphoneos-version-min=#{ECLAIR_IOS_MIN_VERSION} " \
			"-isystem ./include -I ./mygame/app-native " \
			"./mygame/app-native/eclair_bindings.c " \
			"./mygame/app-native/eclair/eclair.c " \
			"./mygame/app-native/eclair/eclair_apple.m " \
			"./mygame/app-native/ios_context.m " \
			"-install_name @rpath/eclair.framework/eclair " \
			"-framework UIKit -framework AVFoundation -framework Foundation " \
			"-o \"#{fw}/eclair\""

		# generate the info.plist
		$gtk.write_file_root "tmp/ios/eclair-Info.plist", eclair_framework_plist
		sh "/usr/bin/plutil -lint \"#{tmp_directory}/eclair-Info.plist\""
		sh "cp \"#{tmp_directory}/eclair-Info.plist\" \"#{fw}/Info.plist\""

		# sign the framework with the same certificate the wizard uses for the app.
		sh "CODESIGN_ALLOCATE=#{codesign_allocate_path} #{codesign_path} -f -s \"#{certificate_name}\" \"#{fw}\""
	end

	def eclair_framework_plist
		version = (@app_version || "").strip
		version = "1.0" if version.empty?

		<<~XML
			<?xml version="1.0" encoding="UTF-8"?>
			<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
			<plist version="1.0">
			<dict>
				<key>CFBundleExecutable</key><string>eclair</string>
				<key>CFBundleIdentifier</key><string>#{@app_id}.eclair</string>
				<key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
				<key>CFBundleName</key><string>eclair</string>
				<key>CFBundlePackageType</key><string>FMWK</string>
				<key>CFBundleShortVersionString</key><string>#{version}</string>
				<key>CFBundleVersion</key><string>#{version}</string>
				<key>CFBundleSupportedPlatforms</key><array><string>iPhoneOS</string></array>
				<key>MinimumOSVersion</key><string>#{ECLAIR_IOS_MIN_VERSION}</string>
			</dict>
			</plist>
		XML
	end
end
