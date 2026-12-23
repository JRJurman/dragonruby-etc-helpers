package org.dragonruby.app;

import android.view.MotionEvent;
import android.view.View;

// this enables touch events when dragging while TalkBack is on
public class ExploreByTouch {
	public static void attach(View game) {
		game.setOnHoverListener((view, hover) -> {
			// if this is a real mouse, ignore
			if (hover.getToolType(0) == MotionEvent.TOOL_TYPE_MOUSE) return false;

			MotionEvent touch = MotionEvent.obtain(hover);
			switch (hover.getActionMasked()) {
				case MotionEvent.ACTION_HOVER_ENTER:
					touch.setAction(MotionEvent.ACTION_DOWN);
					break;
				case MotionEvent.ACTION_HOVER_MOVE:
					touch.setAction(MotionEvent.ACTION_MOVE);
					break;
				case MotionEvent.ACTION_HOVER_EXIT:
					touch.setAction(MotionEvent.ACTION_UP);
					break;
			}

			view.dispatchTouchEvent(touch);
			touch.recycle();
			return true;
		});
	}
}
