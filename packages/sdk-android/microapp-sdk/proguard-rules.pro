# MicroApp SDK ProGuard Rules

# Keep all classes in the SDK package
-keep class com.microapp.sdk.** { *; }

# Keep model classes
-keep class com.microapp.sdk.model.** { *; }

# Keep bridge classes
-keep class com.microapp.sdk.bridge.** { *; }

# Keep manager classes
-keep class com.microapp.sdk.manager.** { *; }

# Keep engine classes
-keep class com.microapp.sdk.engine.** { *; }

# Keep utility classes
-keep class com.microapp.sdk.util.** { *; }

# Kotlin Coroutines
-keepnames class kotlinx.coroutines.internal.MainDispatcherFactory {}
-keepnames class kotlinx.coroutines.CoroutineExceptionHandler {}
-keepclassmembers class kotlinx.coroutines.** {
    volatile <fields>;
}

# Kotlin Serialization
-keepattributes *Annotation*, InnerClasses
-dontnote kotlinx.serialization.AnnotationsKt

# Keep generic signature of Call, Response (R8 full mode strips signatures from non-kept items)
-keep,allowobfuscation,allowshrinking interface retrofit2.Call
-keep,allowobfuscation,allowshrinking class retrofit2.Response

# With R8 full mode generic signatures are stripped for classes that are not
# kept., we need to keep them
-keep class kotlin.coroutines.Continuation

# AndroidX AppCompat
-keep class androidx.appcompat.** { *; }

# Material Components
-keep class com.google.android.material.** { *; }

# Keep ViewBinding classes
-keep class * implements androidx.viewbinding.ViewBinding {
    public static * inflate(android.view.LayoutInflater);
    public static * inflate(android.view.LayoutInflater, android.view.ViewGroup, boolean);
}

# Keep data binding
-keep class androidx.databinding.** { *; }

# Keep View classes
-keep class android.view.** { *; }

# Keep Context classes
-keep class android.content.** { *; }

# Parcelable
-keepclassmembers class * implements android.os.Parcelable {
    public static final ** CREATOR;
}

# Serializable
-keepclassmembers class * implements java.io.Serializable {
    static final long serialVersionUID;
    private static final java.io.ObjectStreamField[] serialPersistentFields;
    !static !transient <fields>;
    private void writeObject(java.io.ObjectOutputStream);
    private void readObject(java.io.ObjectInputStream);
    java.lang.Object writeReplace();
    java.lang.Object readResolve();
}

# Enum
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}

# R8 compatibility
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile
