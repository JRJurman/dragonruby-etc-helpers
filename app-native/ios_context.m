#import <UIKit/UIKit.h>

// allow direct touch when VoiceOver is enabled
__attribute__((constructor)) static void enable_direct_touch(void) {
	dispatch_async(dispatch_get_main_queue(), ^{
		for (UIWindow *window in UIApplication.sharedApplication.windows) {
			UIView *view = window.rootViewController.view;

			// have VoiceOver treat this game as one element, and allow direct interaction
			view.isAccessibilityElement = YES;
			view.accessibilityLabel = NSBundle.mainBundle.infoDictionary[@"CFBundleDisplayName"];
			view.accessibilityTraits = UIAccessibilityTraitAllowsDirectInteraction;
			view.accessibilityDirectTouchOptions = UIAccessibilityDirectTouchOptionSilentOnTouch;
		}
	});
}
