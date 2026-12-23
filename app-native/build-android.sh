# run from inside mygame folder
SDK=~/Library/Android/sdk
CC=$(ls $SDK/ndk/*/toolchains/llvm/prebuilt/*/bin/aarch64-linux-android26-clang | tail -1)
D8=$(ls $SDK/build-tools/*/d8 | tail -1)
ANDROID_JAR=$(ls $SDK/platforms/*/android.jar | tail -1)

STUB=../.dragonruby/stubs/googleplay/stub
mkdir -p native/googleplay-arm64 ../tmp/android

# libeclair.so - loaded by eclair's java code
$CC -shared -fPIC \
  app-native/eclair/eclair.c \
  app-native/eclair/eclair_android.c \
  -o $STUB/lib/arm64-v8a/libeclair.so

# android_context.so - gives eclair the app's context, must load before bindings
$CC -shared -fPIC \
  -isystem ../include \
  app-native/android_context.c \
  -o native/googleplay-arm64/android_context.so

# eclair.so - loaded by DragonRuby
$CC -shared -fPIC \
  -isystem ../include -I app-native \
  app-native/eclair_bindings.c \
  -L $STUB/lib/arm64-v8a -leclair \
  -o native/googleplay-arm64/eclair.so

# classes3.dex - eclair's java code
javac -cp $ANDROID_JAR -d ../tmp/android app-native/eclair/java/org/eclair/*.java app-native/Bridge.java app-native/ExploreByTouch.java app-native/SwipeTrap.java
$D8 --min-api 26 --lib $ANDROID_JAR --output ../tmp/android $(find ../tmp/android/ -name "*.class")
cp ../tmp/android/classes.dex $STUB/dex/classes3.dex

# package, then install on the connected device
cd ..
./dragonruby-publish --package --platforms=googleplay mygame

GAME_ID=$(grep "^gameid=" mygame/metadata/game_metadata.txt | cut -d= -f2)
bundletool build-apks --overwrite --bundle=builds/$GAME_ID-googleplay.aab --output=builds/$GAME_ID.apks
bundletool install-apks --apks=builds/$GAME_ID.apks
