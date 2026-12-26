allprojects {
    repositories {
        google()
        mavenCentral()
        // Poolakey (Cafe Bazaar billing) is published on JitPack
        // only. Scoped by content filtering so JitPack can serve
        // nothing else in this build.
        maven {
            url = uri("https://jitpack.io")
            content {
                includeGroup("com.github.cafebazaar.Poolakey")
            }
        }
        // Myket Billing Client SDK (ir.myket:billing) is published
        // on Myket's own Maven only (official docs). Content-scoped
        // so it can serve nothing else in this build. The docs put
        // this in settings.gradle.kts dependencyResolutionManagement;
        // this Flutter template resolves via allprojects, so it
        // lives here alongside JitPack.
        maven {
            url = uri("https://maven.myket.ir")
            content {
                includeGroup("ir.myket")
            }
        }
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
