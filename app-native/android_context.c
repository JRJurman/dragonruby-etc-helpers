#include <dragonruby.h>
#include <jni.h>

// call Bridge.load(activity), which sets up eclair's java side (see Bridge.java)
DRB_FFI_EXPORT void drb_register_c_extensions_with_api(mrb_state *state, struct drb_api_t *api) {
	JNIEnv *env = (JNIEnv *) api->drb_android_get_jni_env();
	jobject activity = (jobject) api->drb_android_get_sdl_activity();
	jclass bridge = (jclass) api->drb_android_get_bridge();

	jmethodID load = (*env)->GetStaticMethodID(env, bridge, "load", "(Landroid/app/Activity;)V");
	(*env)->CallStaticVoidMethod(env, bridge, load, activity);
}
