allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    // Ninja uses ANSI filesystem calls on Windows. Keep JNI outputs outside
    // Unicode source paths; the app APK remains in the normal Flutter folder.
    val localAppData = System.getenv("LOCALAPPDATA")
    if (project.name == "jni" && localAppData != null) {
        project.layout.buildDirectory.set(
            file("$localAppData/vision-vocabulary-native-build/jni")
        )
    } else {
        project.layout.buildDirectory.value(newBuildDir.dir(project.name))
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
