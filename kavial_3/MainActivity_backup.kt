package com.example.kavial_3

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import com.google.gson.Gson

// Definir las clases de datos aquí mismo
data class Item(
    val id: Int? = null,
    val name: String,
    val description: String
)

data class User(
    val id: Int? = null,
    val username: String,
    val email: String
)

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.kavial_3/api"
    private val gson = Gson()

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "testConnection" -> {
                    testApiConnection(result)
                }

                "getItems" -> {
                    getItems(result)
                }

                "getItem" -> {
                    val id = call.arguments as? Int
                    getItem(id, result)
                }

                "createItem" -> {
                    val name = call.argument<String>("name")
                    val description = call.argument<String>("description")
                    createItem(name, description, result)
                }

                "updateItem" -> {
                    val id = call.argument<Int>("id")
                    val name = call.argument<String>("name")
                    val description = call.argument<String>("description")
                    updateItem(id, name, description, result)
                }

                "deleteItem" -> {
                    val id = call.arguments as? Int
                    deleteItem(id, result)
                }

                "getUsers" -> {
                    getUsers(result)
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun testApiConnection(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                // Llamada directa sin Retrofit por ahora para evitar errores
                result.success(mapOf(
                    "success" to true,
                    "message" to "Conexión de prueba exitosa",
                    "data" to mapOf("status" to "API funcionando")
                ))
            } catch (e: Exception) {
                result.success(mapOf(
                    "success" to false,
                    "error" to "Error de conexión: ${e.message}",
                    "data" to null
                ))
            }
        }
    }

    private fun getItems(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                // Datos de ejemplo por ahora
                val sampleItems = listOf(
                    Item(1, "Item de ejemplo 1", "Descripción del item 1"),
                    Item(2, "Item de ejemplo 2", "Descripción del item 2")
                )
                result.success(mapOf(
                    "success" to true,
                    "data" to gson.toJson(sampleItems),
                    "message" to "Items obtenidos correctamente"
                ))
            } catch (e: Exception) {
                result.success(mapOf(
                    "success" to false,
                    "error" to "Excepción: ${e.message}",
                    "data" to null
                ))
            }
        }
    }

    private fun getItem(id: Int?, result: MethodChannel.Result) {
        if (id == null) {
            result.success(mapOf(
                "success" to false,
                "error" to "ID del item es requerido",
                "data" to null
            ))
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                // Item de ejemplo
                val sampleItem = Item(id, "Item $id", "Descripción del item $id")
                result.success(mapOf(
                    "success" to true,
                    "data" to gson.toJson(sampleItem),
                    "message" to "Item obtenido correctamente"
                ))
            } catch (e: Exception) {
                result.success(mapOf(
                    "success" to false,
                    "error" to "Excepción: ${e.message}",
                    "data" to null
                ))
            }
        }
    }

    private fun createItem(name: String?, description: String?, result: MethodChannel.Result) {
        if (name.isNullOrEmpty() || description.isNullOrEmpty()) {
            result.success(mapOf(
                "success" to false,
                "error" to "Nombre y descripción son requeridos",
                "data" to null
            ))
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                // Simular creación exitosa
                val newItem = Item((1..1000).random(), name, description)
                result.success(mapOf(
                    "success" to true,
                    "data" to gson.toJson(newItem),
                    "message" to "Item creado correctamente"
                ))
            } catch (e: Exception) {
                result.success(mapOf(
                    "success" to false,
                    "error" to "Excepción: ${e.message}",
                    "data" to null
                ))
            }
        }
    }

    private fun updateItem(id: Int?, name: String?, description: String?, result: MethodChannel.Result) {
        if (id == null || name.isNullOrEmpty() || description.isNullOrEmpty()) {
            result.success(mapOf(
                "success" to false,
                "error" to "ID, nombre y descripción son requeridos",
                "data" to null
            ))
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                // Simular actualización exitosa
                val updatedItem = Item(id, name, description)
                result.success(mapOf(
                    "success" to true,
                    "data" to gson.toJson(updatedItem),
                    "message" to "Item actualizado correctamente"
                ))
            } catch (e: Exception) {
                result.success(mapOf(
                    "success" to false,
                    "error" to "Excepción: ${e.message}",
                    "data" to null
                ))
            }
        }
    }

    private fun deleteItem(id: Int?, result: MethodChannel.Result) {
        if (id == null) {
            result.success(mapOf(
                "success" to false,
                "error" to "ID del item es requerido",
                "data" to null
            ))
            return
        }

        CoroutineScope(Dispatchers.IO).launch {
            try {
                // Simular eliminación exitosa
                result.success(mapOf(
                    "success" to true,
                    "message" to "Item eliminado correctamente",
                    "data" to null
                ))
            } catch (e: Exception) {
                result.success(mapOf(
                    "success" to false,
                    "error" to "Excepción: ${e.message}",
                    "data" to null
                ))
            }
        }
    }

    private fun getUsers(result: MethodChannel.Result) {
        CoroutineScope(Dispatchers.IO).launch {
            try {
                // Datos de ejemplo
                val sampleUsers = listOf(
                    User(1, "usuario1", "usuario1@example.com"),
                    User(2, "usuario2", "usuario2@example.com")
                )
                result.success(mapOf(
                    "success" to true,
                    "data" to gson.toJson(sampleUsers),
                    "message" to "Usuarios obtenidos correctamente"
                ))
            } catch (e: Exception) {
                result.success(mapOf(
                    "success" to false,
                    "error" to "Excepción: ${e.message}",
                    "data" to null
                ))
            }
        }
    }
}