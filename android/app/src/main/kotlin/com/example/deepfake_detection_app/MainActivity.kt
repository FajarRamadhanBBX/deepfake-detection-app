package com.example.deepfake_detection_app

import android.graphics.BitmapFactory
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.example.deepfake_detection_app.mtcnn.MTCNN
import java.util.concurrent.Executors

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.deepfake_detection_app/mtcnn"
    private var mtcnn: MTCNN? = null
    // Menggunakan executor agar proses deteksi tidak memblokir UI thread (mencegah lag)
    private val executor = Executors.newSingleThreadExecutor()

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Inisialisasi model MTCNN ke memori
        try {
            mtcnn = MTCNN(assets)
        } catch (e: Exception) {
            e.printStackTrace()
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "detectFaces") {
                val imagePath = call.argument<String>("imagePath")
                
                if (imagePath != null && mtcnn != null) {
                    executor.execute {
                        try {
                            val bitmap = BitmapFactory.decodeFile(imagePath)
                            // Angka 40 adalah minFaceSize. Ubah jika ingin mendeteksi wajah yang lebih kecil/besar
                            val boxes = mtcnn?.detectFaces(bitmap, 40) 
                            
                            val faceList = ArrayList<Map<String, Int>>()
                            boxes?.forEach { box ->
                                val faceMap = HashMap<String, Int>()
                                // Memastikan koordinat tidak melebihi resolusi gambar asli
                                val left = Math.max(0, box.left())
                                val top = Math.max(0, box.top())
                                val right = Math.min(bitmap.width, box.right())
                                val bottom = Math.min(bitmap.height, box.bottom())
                                
                                faceMap["left"] = left
                                faceMap["top"] = top
                                faceMap["width"] = right - left
                                faceMap["height"] = bottom - top
                                faceList.add(faceMap)
                            }
                            
                            runOnUiThread {
                                result.success(faceList)
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("ERROR", "Gagal memproses gambar: ${e.message}", null)
                            }
                        }
                    }
                } else {
                    result.error("UNAVAILABLE", "Path gambar null atau MTCNN gagal dimuat", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}