@tool
extends EditorExportPlugin

func _get_name() -> String:
	return "OneTouchQuestManifest"

func _supports_platform(platform: EditorExportPlatform) -> bool:
	return platform is EditorExportPlatformAndroid

func _get_android_manifest_activity_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
	# Keep MAIN, LAUNCHER and the Quest VR category in the same filter.
	# Android's aapt launchable-activity check requires MAIN + LAUNCHER together.
	return '<intent-filter><action android:name="android.intent.action.MAIN" /><category android:name="android.intent.category.LAUNCHER" /><category android:name="com.oculus.intent.category.VR" /></intent-filter>'

func _get_android_manifest_application_element_contents(_platform: EditorExportPlatform, _debug: bool) -> String:
	return '<meta-data android:name="com.oculus.supportedDevices" android:value="quest2|questpro|quest3|quest3s" />'
