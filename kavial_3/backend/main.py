# VERSIÓN "v3.6" - CORREGIDO EL ENDPOINT 404 DE /api/admin/users

from fastapi import FastAPI, Response, status, WebSocket, WebSocketDisconnect, UploadFile, File, Form
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles
from fastapi.responses import JSONResponse
from pydantic import BaseModel
from typing import Optional, List
from datetime import date, datetime
import mysql.connector
import logging
import json
import uuid
import os

# --- CONFIGURACIÓN BÁSICA ---
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

os.makedirs("static_chat_images", exist_ok=True)

app = FastAPI()

# --- MIDDLEWARE Y ARCHIVOS ESTÁTICOS ---
origins = [
    "https://kavial-42310683-1edce.web.app",
    "https://kavial-42310683-1edce.firebaseapp.com",
    "https://parachutic-kolton-evangelistic.ngrok-free.dev",
]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)
app.mount("/static_chat_images", StaticFiles(directory="static_chat_images"), name="static_chat_images")

# --- GESTOR DE CONEXIONES WEBSOCKET ---
class ConnectionManager:
    def __init__(self):
        self.active_connections: List[WebSocket] = []
    async def connect(self, websocket: WebSocket): await websocket.accept(); self.active_connections.append(websocket)
    def disconnect(self, websocket: WebSocket): self.active_connections.remove(websocket)
    async def broadcast(self, message: str):
        for connection in self.active_connections: await connection.send_text(message)

manager = ConnectionManager()

# --- MODELOS DE DATOS ---
class PasswordUpdate(BaseModel): new_password: str
class VehiculoRegister(BaseModel): placa: str; tipo_vehiculo: str; marca: str; modelo: str; fecha_soat: str; aseguradora: str; fecha_tecno: str; centro_diagnostico: str
class UserRegister(BaseModel): nombre: str; correo: str; contrasena: str; telefono: Optional[str] = None; vehiculo: VehiculoRegister
class UserLogin(BaseModel): correo: str; contrasena: str
class MensajeCreate(BaseModel): usuario_id: int; nombre_usuario: str; mensaje: str
class RutaFavoritaCreate(BaseModel): usuario_id: int; nombre_ruta: str; destino_nombre: str; destino_lat: float; destino_lon: float

# --- BASE DE DATOS ---
def get_db_connection():
    try:
        conn = mysql.connector.connect(host="localhost", user="root", password="", database="kavial")
        return conn
    except mysql.connector.Error as e:
        logger.error(f"🔥🔥🔥 ERROR FATAL AL CONECTAR A MYSQL: {e}"); return None

def create_tables_if_not_exists():
    conn = get_db_connection()
    if not conn: return
    try:
        cursor = conn.cursor()
        cursor.execute("""CREATE TABLE IF NOT EXISTS users (id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, nombre VARCHAR(100) NOT NULL, correo VARCHAR(100) UNIQUE NOT NULL, contrasena VARCHAR(255) NOT NULL, telefono VARCHAR(20), is_admin BOOLEAN DEFAULT FALSE, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;""")
        cursor.execute("""CREATE TABLE IF NOT EXISTS vehiculos (id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, propietario_id INT UNSIGNED NOT NULL, placa VARCHAR(20) UNIQUE NOT NULL, tipo_vehiculo VARCHAR(50) NOT NULL,marca VARCHAR(50), modelo VARCHAR(50), fecha_soat DATE NOT NULL, aseguradora VARCHAR(100), fecha_tecno DATE NOT NULL, centro_diagnostico VARCHAR(100), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (propietario_id) REFERENCES users(id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;""")
        cursor.execute("""CREATE TABLE IF NOT EXISTS rutas_favoritas (id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, usuario_id INT UNSIGNED NOT NULL, nombre_ruta VARCHAR(100) NOT NULL, destino_nombre VARCHAR(255) NOT NULL, destino_lat DOUBLE NOT NULL, destino_lon DOUBLE NOT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (usuario_id) REFERENCES users(id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;""")
        cursor.execute('''CREATE TABLE IF NOT EXISTS mensajes (id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY, usuario_id INT UNSIGNED NOT NULL, nombre_usuario VARCHAR(100) NOT NULL, mensaje TEXT NULL, tipo VARCHAR(10) NOT NULL DEFAULT 'text', url_media VARCHAR(512) NULL, timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (usuario_id) REFERENCES users(id) ON DELETE CASCADE) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;''')
        try: cursor.execute("ALTER TABLE users ADD COLUMN is_admin BOOLEAN DEFAULT FALSE");
        except: pass
        try: cursor.execute("ALTER TABLE mensajes MODIFY COLUMN mensaje TEXT NULL");
        except: pass
        try: cursor.execute("ALTER TABLE mensajes ADD COLUMN tipo VARCHAR(10) NOT NULL DEFAULT 'text' AFTER mensaje");
        except: pass
        try: cursor.execute("ALTER TABLE mensajes ADD COLUMN url_media VARCHAR(512) NULL AFTER tipo");
        except: pass
        conn.commit()
    finally:
        if conn and conn.is_connected(): conn.close()

def safe_isoformat(obj):
    if isinstance(obj, (datetime, date)): return obj.isoformat()
    return obj

# --- ENDPOINTS DE USUARIO ---
@app.post("/api/login")
async def login(user_data: UserLogin):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"status": "error", "message": "No se pudo conectar a la BD."})
    try:
        cursor = conn.cursor(dictionary=True)
        clean_email = user_data.correo.strip()
        cursor.execute("""SELECT u.id, u.nombre, u.correo, u.contrasena, u.telefono, u.is_admin, v.placa, v.tipo_vehiculo, v.marca, v.modelo, v.fecha_soat, v.aseguradora, v.fecha_tecno, v.centro_diagnostico FROM users u LEFT JOIN vehiculos v ON u.id = v.propietario_id WHERE u.correo = %s""", (clean_email,))
        user = cursor.fetchone()

        if user and user["contrasena"].strip() == user_data.contrasena.strip():
            user.pop("contrasena", None)
            for k, v in user.items(): user[k] = safe_isoformat(v)
            return {"status": "success", "message": "Inicio de sesión exitoso", "data": user}
        else:
            logger.warning(f"Intento de login fallido para el correo: '{clean_email}'")
            return JSONResponse(status_code=401, content={"status": "error", "message": "Correo o contraseña incorrectos"})
    finally:
        if conn and conn.is_connected(): conn.close()

@app.post("/api/crear_usuario")
async def crear_usuario_y_vehiculo(usuario: UserRegister):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"success": False, "error": "Error de BD"})
    try:
        cursor = conn.cursor()
        conn.start_transaction()
        cursor.execute("INSERT INTO users (nombre, correo, contrasena, telefono) VALUES (%s, %s, %s, %s)", (usuario.nombre, usuario.correo, usuario.contrasena, usuario.telefono))
        user_id = cursor.lastrowid
        cursor.execute("""INSERT INTO vehiculos (propietario_id, placa, tipo_vehiculo, marca, modelo, fecha_soat, aseguradora, fecha_tecno, centro_diagnostico) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)""", (user_id, usuario.vehiculo.placa.upper(), usuario.vehiculo.tipo_vehiculo, usuario.vehiculo.marca or "N/A", usuario.vehiculo.modelo or "N/A", usuario.vehiculo.fecha_soat, usuario.vehiculo.aseguradora or "N/A", usuario.vehiculo.fecha_tecno, usuario.vehiculo.centro_diagnostico or "N/A"))
        conn.commit()
        return JSONResponse(status_code=200, content={"success": True, "message": "Usuario y vehículo creados con éxito"})
    except mysql.connector.IntegrityError:
        conn.rollback()
        return JSONResponse(status_code=409, content={"success": False, "error": "El correo o la placa ya existen."})
    finally:
        if conn and conn.is_connected(): conn.close()

# ... (El resto de tus endpoints de usuario y chat se mantienen igual)...
# ... (Los omito para no hacer el bloque de código tan largo)...
@app.get("/api/vehicle/{placa}")
async def get_vehicle_by_placa(placa: str):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"error": "Error de BD"})
    try:
        cursor = conn.cursor(dictionary=True)
        query = """SELECT v.*, u.nombre AS nombre_propietario FROM vehiculos v JOIN users u ON v.propietario_id = u.id WHERE UPPER(v.placa) = %s"""
        cursor.execute(query, (placa.upper(),))
        vehicle = cursor.fetchone()
        if vehicle:
            for k, v in vehicle.items(): vehicle[k] = safe_isoformat(v)
            return JSONResponse(status_code=200, content=vehicle)
        else:
            return JSONResponse(status_code=404, content={"error": f"Vehículo con placa {placa} no encontrado."})
    finally:
        if conn and conn.is_connected(): conn.close()
@app.post("/api/rutas_favoritas")
async def guardar_ruta_favorita(ruta: RutaFavoritaCreate):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"success": False, "error": "Error de BD"})
    try:
        cursor = conn.cursor()
        cursor.execute("INSERT INTO rutas_favoritas (usuario_id, nombre_ruta, destino_nombre, destino_lat, destino_lon) VALUES (%s, %s, %s, %s, %s)", (ruta.usuario_id, ruta.nombre_ruta, ruta.destino_nombre, ruta.destino_lat, ruta.destino_lon))
        conn.commit()
        return JSONResponse(status_code=201, content={"success": True, "message": "Ruta guardada con éxito"})
    finally:
        if conn and conn.is_connected(): conn.close()
@app.get("/api/rutas_favoritas/{usuario_id}")
async def get_rutas_favoritas(usuario_id: int):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content=[])
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM rutas_favoritas WHERE usuario_id = %s ORDER BY created_at DESC", (usuario_id,))
        rutas = cursor.fetchall()
        content = json.dumps(rutas, default=safe_isoformat)
        return Response(media_type="application/json", content=content)
    finally:
        if conn and conn.is_connected(): conn.close()
@app.get("/api/mensajes")
async def get_mensajes():
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content=[])
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM mensajes ORDER BY timestamp DESC LIMIT 100")
        messages = cursor.fetchall(); messages.reverse()
        content = json.dumps(messages, default=safe_isoformat)
        return Response(media_type="application/json", content=content)
    finally:
        if conn and conn.is_connected(): conn.close()
@app.post("/api/mensajes")
async def crear_mensaje_texto(mensaje: MensajeCreate):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"success": False})
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("INSERT INTO mensajes (usuario_id, nombre_usuario, mensaje, tipo) VALUES (%s, %s, %s, 'text')", (mensaje.usuario_id, mensaje.nombre_usuario, mensaje.mensaje))
        new_id = cursor.lastrowid; conn.commit()
        cursor.execute("SELECT * FROM mensajes WHERE id = %s", (new_id,))
        new_msg = cursor.fetchone()
        content = json.dumps(new_msg, default=safe_isoformat)
        await manager.broadcast(content)
        return JSONResponse(content={"success": True})
    finally:
        if conn and conn.is_connected(): conn.close()
@app.post("/api/mensajes_media")
async def crear_mensaje_media(usuario_id: int = Form(...), nombre_usuario: str = Form(...), file: UploadFile = File(...)):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"success": False})
    try:
        file_extension = file.filename.split(".")[-1] if "." in file.filename else "jpg"
        unique_filename = f"{uuid.uuid4()}.{file_extension}"
        file_path = os.path.join("static_chat_images", unique_filename)
        with open(file_path, "wb") as buffer: contents = await file.read(); buffer.write(contents)
        media_url = f"/static_chat_images/{unique_filename}"
        cursor = conn.cursor(dictionary=True)
        cursor.execute("INSERT INTO mensajes (usuario_id, nombre_usuario, tipo, url_media) VALUES (%s, %s, 'media', %s)", (usuario_id, nombre_usuario, media_url))
        new_id = cursor.lastrowid; conn.commit()
        cursor.execute("SELECT * FROM mensajes WHERE id = %s", (new_id,))
        new_msg = cursor.fetchone()
        content = json.dumps(new_msg, default=safe_isoformat)
        await manager.broadcast(content)
        return JSONResponse(status_code=201, content={"success": True})
    except Exception as e:
        logger.error(f"🔥🔥🔥 Error al subir media: {e}")
        return JSONResponse(status_code=500, content={"success": False, "error": str(e)})
    finally:
        if conn and conn.is_connected(): conn.close()

# --- ENDPOINTS DE ADMINISTRADOR ---

# ✅ CORREGIDO: Endpoint para la lista detallada de usuarios. El nombre de la ruta es lo que importa.
@app.get("/api/admin/users")
async def get_all_users_detailed():
    """ Devuelve una lista detallada de todos los usuarios para la gestión de administradores. """
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"error": "Error de BD"})
    try:
        cursor = conn.cursor(dictionary=True)
        query = """
            SELECT 
                u.id, u.nombre, u.correo, u.telefono, u.created_at,
                v.placa, v.tipo_vehiculo
            FROM users u
            LEFT JOIN vehiculos v ON u.id = v.propietario_id
            ORDER BY u.created_at DESC
        """
        cursor.execute(query)
        users = cursor.fetchall()
        content = json.dumps(users, default=safe_isoformat)
        return Response(media_type="application/json", content=content)
    finally:
        if conn and conn.is_connected(): conn.close()

# ✅ Endpoint para las estadísticas del Dashboard
@app.get("/api/admin/dashboard")
async def get_admin_dashboard_data():
    """ Devuelve datos consolidados para el dashboard del administrador. """
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"error": "Error de conexión con la BD"})
    try:
        cursor = conn.cursor(dictionary=True)
        query = """
            SELECT
                u.id, u.nombre, u.correo,
                COUNT(m.id) AS total_mensajes,
                MAX(m.timestamp) AS ultima_actividad
            FROM users u
            LEFT JOIN mensajes m ON u.id = m.usuario_id
            GROUP BY u.id, u.nombre, u.correo
            ORDER BY ultima_actividad DESC, u.nombre ASC;
        """
        cursor.execute(query)
        usuarios_actividad = cursor.fetchall()

        total_usuarios = len(usuarios_actividad)
        hoy = date.today()
        usuarios_activos_hoy = sum(1 for user in usuarios_actividad if user['ultima_actividad'] and isinstance(user['ultima_actividad'], datetime) and user['ultima_actividad'].date() == hoy)

        dashboard_data = {
            "total_usuarios": total_usuarios,
            "usuarios_activos_hoy": usuarios_activos_hoy,
            "usuarios": usuarios_actividad
        }

        content = json.dumps(dashboard_data, default=safe_isoformat)
        return Response(media_type="application/json", content=content)
    except Exception as e:
        logger.error(f"🔥🔥🔥 Error al generar datos del dashboard: {e}")
        return JSONResponse(status_code=500, content={"error": f"Error interno del servidor: {e}"})
    finally:
        if conn and conn.is_connected(): conn.close()

# ... (El resto de tus endpoints de admin: cambiar pass, borrar, etc. se mantienen igual)
@app.put("/api/admin/users/{user_id}/password")
async def admin_update_password(user_id: int, payload: PasswordUpdate):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"success": False, "error": "Error de BD"})
    if not payload.new_password or len(payload.new_password) < 6:
        return JSONResponse(status_code=400, content={"success": False, "error": "La contraseña debe tener al menos 6 caracteres"})
    try:
        cursor = conn.cursor()
        query = "UPDATE users SET contrasena = %s WHERE id = %s"
        cursor.execute(query, (payload.new_password, user_id))
        conn.commit()
        if cursor.rowcount == 0: return JSONResponse(status_code=404, content={"success": False, "error": "Usuario no encontrado"})
        return JSONResponse(status_code=200, content={"success": True, "message": "Contraseña actualizada correctamente"})
    except Exception as e:
        conn.rollback()
        return JSONResponse(status_code=500, content={"success": False, "error": "Error interno del servidor"})
    finally:
        if conn and conn.is_connected(): conn.close()

@app.delete("/api/admin/users/{user_id}")
async def admin_delete_user(user_id: int):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"success": False, "error": "Error de BD"})
    try:
        cursor = conn.cursor()
        query = "DELETE FROM users WHERE id = %s"
        cursor.execute(query, (user_id,))
        conn.commit()
        if cursor.rowcount == 0: return JSONResponse(status_code=404, content={"success": False, "error": "Usuario no encontrado"})
        return JSONResponse(status_code=200, content={"success": True, "message": "Usuario eliminado correctamente"})
    except Exception as e:
        conn.rollback()
        return JSONResponse(status_code=500, content={"success": False, "error": "Error interno del servidor"})
    finally:
        if conn and conn.is_connected(): conn.close()

@app.get("/api/admin/all_messages")
async def admin_get_all_messages():
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"error": "Error de BD"})
    try:
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM mensajes ORDER BY timestamp DESC")
        messages = cursor.fetchall()
        content = json.dumps(messages, default=safe_isoformat)
        return Response(media_type="application/json", content=content)
    finally:
        if conn and conn.is_connected(): conn.close()

@app.delete("/api/admin/messages/{message_id}")
async def admin_delete_message(message_id: int):
    conn = get_db_connection()
    if not conn: return JSONResponse(status_code=503, content={"success": False, "error": "Error de BD"})
    try:
        cursor = conn.cursor()
        query = "DELETE FROM mensajes WHERE id = %s"
        cursor.execute(query, (message_id,))
        conn.commit()
        if cursor.rowcount == 0: return JSONResponse(status_code=404, content={"success": False, "error": "Mensaje no encontrado"})
        return JSONResponse(status_code=200, content={"success": True, "message": "Mensaje eliminado correctamente"})
    except Exception as e:
        conn.rollback()
        return JSONResponse(status_code=500, content={"success": False, "error": "Error interno del servidor"})
    finally:
        if conn and conn.is_connected(): conn.close()

# --- WEBSOCKET Y STARTUP ---
@app.websocket("/ws/chat")
async def websocket_endpoint(websocket: WebSocket):
    await manager.connect(websocket)
    try:
        while True: await websocket.receive_text()
    except WebSocketDisconnect:
        manager.disconnect(websocket)

@app.on_event("startup")
async def startup_event(): create_tables_if_not_exists()

@app.get("/")
def read_root(): return {"message": "✅ Kavial API v3.6 lista para todo"}
