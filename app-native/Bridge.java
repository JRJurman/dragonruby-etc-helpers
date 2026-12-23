// DragonRuby looks for this exact package and class name
package org.dragonruby.app;

import android.app.Activity;
import android.view.View;
import android.view.ViewGroup;
import org.eclair.Eclair;

public class Bridge {
	public static void load(Activity activity) {
		// give eclair the app's context, so it can reach TalkBack and TextToSpeech
		Eclair.setContext(activity.getApplicationContext());

		activity.runOnUiThread(() -> {
			ViewGroup content = activity.findViewById(android.R.id.content);

			// hide the game's view from TalkBack (which by default shows as an unlabeled view)
			content.getChildAt(0).setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO_HIDE_DESCENDANTS);

			// let the game see one-finger drags (explore-by-touch) while TalkBack is on
			ViewGroup layout = (ViewGroup) content.getChildAt(0);
			ExploreByTouch.attach(layout.getChildAt(0));

			// turn TalkBack's one-finger gestures into key presses
			SwipeTrap.attach(activity);
		});
	}
}
