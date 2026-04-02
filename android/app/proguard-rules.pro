# TensorFlow Lite GPU delegate classes are optional at runtime in this app.
# Suppress R8 errors for missing optional GPU classes when building release.
-dontwarn org.tensorflow.lite.gpu.GpuDelegateFactory$Options
-dontwarn org.tensorflow.lite.gpu.GpuDelegateFactory
