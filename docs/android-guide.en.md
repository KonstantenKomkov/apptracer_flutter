# Android setup guide

Current SDK coordinates and supported environments are summarized in
[platform-matrix.md](platform-matrix.md). Historical acceptance results are not
installation instructions; use this guide for setup.

## Dependencies and tokens

Create an Android project in Tracer and copy its `appToken` and `pluginToken`.
The application needs `appToken`; the build needs `pluginToken` only for mapping
and native-symbol uploads.

Keep Flutter `includeBuild` in `android/settings.gradle.kts`, then configure
repositories and the plugin:

```kotlin
pluginManagement {
    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("ru.ok.tracer") version "1.7.0" apply false
}
```

Include Maven Central in the dependency repositories in `android/build.gradle.kts` or
`dependencyResolutionManagement.repositories`.

```kotlin
google()
mavenCentral()
```

In `android/app/build.gradle.kts`:

```kotlin
plugins {
    // Keep the existing Flutter and Android plugins.
    id("ru.ok.tracer")
}

android {
    buildFeatures {
        resValues = true
    }
}

tracer {
    create("defaultConfig") {
        appToken = "ANDROID_APP_TOKEN"
        pluginToken = providers.gradleProperty("androidPluginToken").orNull
        uploadMapping = true
        uploadNativeSymbols = true
    }
}

dependencies {
    implementation(platform("ru.ok.tracer:tracer-platform:1.7.0"))
    implementation("ru.ok.tracer:tracer-crash-report")
    // Optional native minidumps
    implementation("ru.ok.tracer:tracer-crash-report-native")
}
```

The Android SDK reads `appToken` from the generated resource. Do not pass it to
`TracerOptions`; it is ignored on Android. `environment` also comes from the
Gradle plugin, by default the build variant name.

Store `pluginToken` outside the repository in `~/.gradle/gradle.properties`:

```properties
androidPluginToken=...
```

In CI use `ORG_GRADLE_PROJECT_androidPluginToken` or `-PandroidPluginToken=…`.
With both upload flags false, only `appToken` is required; either enabled
upload requires `pluginToken`.

## Debug and native crashes

Debug uploads are off by default. Enable them only through an `Application`
implementing `HasTracerConfiguration` (`setDebugUpload`). Such an application
replaces package settings; subclass `ru.apptracer.flutter.TracerApplication`
and add custom configuration to `super.tracerConfiguration` to retain the
package's non-fatal rate limit.

On Android 12+ (API 31+), SDK 1.7.0 collects system tombstones by default.
Only `tracer-crash-report` is required. The optional native module captures
minidumps and also covers older Android versions. With both mechanisms enabled,
one crash can produce two reports. To disable tombstones with the adapter's
default configuration, add this entry inside `<application>`.

```xml
<meta-data
    android:name="ru.apptracer.flutter.experimentalTombstoneEnabled"
    android:value="false" />
```

The existing manifest key still works. If it is absent, the SDK default applies.
For SDK 1.5.2, 1.6.1 and 1.6.2 use `true` to opt in. If your application supplies
its own `CrashReportConfiguration` through `HasTracerConfiguration`, use
`setTombstonesEnabled(false)` on its 1.7.0 builder to opt out.

## Consent and lifecycle

For deferred consent, remove both startup providers from the manifest and start
collection explicitly after authorization. `pauseCollection`/`resumeCollection`
pauses an authorized session without clearing context; logout requires
`stopAndClearCollection`. See [native-collection-consent.md](native-collection-consent.md)
and [privacy.md](privacy.md).

For symbolication, upload mapping and native symbols from the exact build. The
known Kotlin console file/line defect and configuration-cache limitation are
recorded in [release-history.md](release-history.md), not treated as fixed.
