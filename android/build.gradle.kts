allprojects {
    repositories {
        // 使用国内镜像源
        maven { url = uri("https://maven.aliyun.com/repository/google") }
        maven { url = uri("https://maven.aliyun.com/repository/central") }
        maven { url = uri("https://maven.aliyun.com/repository/public") }
        // 备用源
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
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

// 部分三方插件（如 video_player_android）在旧的 source/target=1.8 下会产生警告；
// 某些 Gradle/Java 配置会把警告当错误（-Werror）导致构建失败，这里统一移除 -Werror 并屏蔽该类警告。
subprojects {
    tasks.withType<JavaCompile>().configureEach {
        // 移除 -Werror（如果存在）
        options.compilerArgs.removeAll(listOf("-Werror"))
        // 屏蔽 “source/target 8 已过时” 这类 options 警告
        if (!options.compilerArgs.contains("-Xlint:-options")) {
            options.compilerArgs.add("-Xlint:-options")
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
