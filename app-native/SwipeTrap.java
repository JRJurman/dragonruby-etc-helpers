package org.dragonruby.app;

import android.app.Activity;
import android.os.Bundle;
import android.view.KeyEvent;
import android.view.View;
import android.view.ViewGroup.LayoutParams;
import android.view.accessibility.AccessibilityEvent;
import android.view.accessibility.AccessibilityNodeInfo;
import android.view.accessibility.AccessibilityNodeInfo.AccessibilityAction;
import android.widget.LinearLayout;

// turns TalkBack's one-finger gestures into key presses
//   by creating invisible views that the gestures navigate between
// note: this pre-dates DR's native support for TalkBack
public class SwipeTrap {
	public static void attach(Activity activity) {
		View left = new View(activity);
		View center = new View(activity);
		View right = new View(activity);

		// load package name for use on the main control element
		CharSequence packageName = activity.getApplicationInfo().loadLabel(activity.getPackageManager());

		left.setContentDescription("Left");
		center.setContentDescription(packageName);
		right.setContentDescription("Right");

		// if these views get focus, call our key event function (left or right)
		left.setAccessibilityDelegate(side(activity, center, KeyEvent.KEYCODE_DPAD_LEFT));
		right.setAccessibilityDelegate(side(activity, center, KeyEvent.KEYCODE_DPAD_RIGHT));
		center.setAccessibilityDelegate(center(activity, left, right));

		// TalkBack has to find the center view first, so hide the side boxes
		showToTalkBack(left, false);
		showToTalkBack(right, false);

		// cover the screen with the center panel, and include thin strips on the left and right
		int sideBoxWidth = 8;
		int remainingWidthWeight = 1;
		LinearLayout boxes = new LinearLayout(activity);
		boxes.setLayoutDirection(View.LAYOUT_DIRECTION_LTR);
		boxes.addView(left, new LinearLayout.LayoutParams(sideBoxWidth, LayoutParams.MATCH_PARENT));
		boxes.addView(center, new LinearLayout.LayoutParams(0, LayoutParams.MATCH_PARENT, remainingWidthWeight));
		boxes.addView(right, new LinearLayout.LayoutParams(sideBoxWidth, LayoutParams.MATCH_PARENT));
		activity.addContentView(boxes, new LayoutParams(LayoutParams.MATCH_PARENT, LayoutParams.MATCH_PARENT));
	}

	static View.AccessibilityDelegate side(Activity activity, View center, int key) {
		return new View.AccessibilityDelegate() {
			@Override public boolean performAccessibilityAction(View view, int action, Bundle args) {
				// only process focus interactions
				if (action != AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS) return false;

				// it's only a swipe if it came from the center
				// (otherwise hide this view so we re-target the center)
				if (!center.isAccessibilityFocused()) {
					showToTalkBack(view, false);
					return false;
				}

				// press the key, but don't take focus, so it stays in the center "trap"
				return press(activity, key);
			}

			// do not register an event when a user is "exploring by touch" in this area
			@Override public void sendAccessibilityEvent(View view, int event) {}
		};
	}

	static View.AccessibilityDelegate center(Activity activity, View left, View right) {
		return new View.AccessibilityDelegate() {
			@Override public void onInitializeAccessibilityNodeInfo(View view, AccessibilityNodeInfo info) {
				super.onInitializeAccessibilityNodeInfo(view, info);
				info.setClassName("android.widget.SeekBar");
				info.addAction(AccessibilityAction.ACTION_CLICK);
				info.addAction(AccessibilityAction.ACTION_SCROLL_FORWARD);
				info.addAction(AccessibilityAction.ACTION_SCROLL_BACKWARD);
			}

			@Override public boolean performAccessibilityAction(View view, int action, Bundle args) {
				switch (action) {
					case AccessibilityNodeInfo.ACTION_SCROLL_FORWARD: return press(activity, KeyEvent.KEYCODE_DPAD_UP);
					case AccessibilityNodeInfo.ACTION_SCROLL_BACKWARD: return press(activity, KeyEvent.KEYCODE_DPAD_DOWN);
					case AccessibilityNodeInfo.ACTION_CLICK: return press(activity, KeyEvent.KEYCODE_ENTER);

					// only show the side boxes while the center has the focus
					case AccessibilityNodeInfo.ACTION_ACCESSIBILITY_FOCUS:
						showToTalkBack(left, true);
						showToTalkBack(right, true);
						break;
					case AccessibilityNodeInfo.ACTION_CLEAR_ACCESSIBILITY_FOCUS:
						showToTalkBack(left, false);
						showToTalkBack(right, false);
						break;
				}

				return super.performAccessibilityAction(view, action, args);
			}

			@Override public void sendAccessibilityEvent(View view, int event) {
				// don't announce the box every time the screen is touched
				if (event == AccessibilityEvent.TYPE_VIEW_HOVER_ENTER && view.isAccessibilityFocused()) return;
				super.sendAccessibilityEvent(view, event);
			}
		};
	}

	static void showToTalkBack(View box, boolean show) {
		box.setImportantForAccessibility(show ? View.IMPORTANT_FOR_ACCESSIBILITY_YES : View.IMPORTANT_FOR_ACCESSIBILITY_NO);
	}

	static boolean press(Activity activity, int key) {
		activity.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_DOWN, key));
		activity.getWindow().getDecorView().postDelayed(() ->
			activity.dispatchKeyEvent(new KeyEvent(KeyEvent.ACTION_UP, key)), 50
		);
		return true;
	}
}
