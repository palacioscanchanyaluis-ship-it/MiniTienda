# MiniTienda | Laboratorio de despliegue

Catálogo sencillo, no comercio real: dos tablas, tres productos iniciales, API CRUD protegida por clave para escrituras, imágenes opcionales en Cloudinary. No incluye pagos, carrito ni cuentas. Usa Node.js 22+ y Express para reducir configuración; frontend HTML/CSS/JS sin compilación. MySQL/MariaDB. No se requieren credenciales para consultar el catálogo.

## 1. Probar localmente en Windows
1. Extrae el ZIP en C:\MiniTienda (la carpeta debe contener backend, frontend, database y postman).
2. Inicia MySQL de XAMPP. En DBeaver crea conexión MySQL o MariaDB a 127.0.0.1:3306, root, contraseña según tu instalación. Crea una BD nueva llamada minitienda (puedes ejecutar `CREATE DATABASE minitienda CHARACTER SET utf8mb4;`).
3. Selecciona minitienda como base activa. En DBeaver abre el archivo database/minitienda.sql con Archivo > Abrir archivo (si no abre como editor SQL, usa Editor SQL > Importar script SQL). Asocia el editor a la conexión local y a minitienda. Ejecuta todo con Alt+X. Actualiza con F5. Deben aparecer categorias y productos. El SQL no contiene CREATE DATABASE, USE ni DROP para poder importarse también a Railway. No lo ejecutes en bases ajenas.
4. Abre PowerShell:
```powershell
cd C:\MiniTienda\backend
Copy-Item .env.example .env
notepad .env
npm install
npm start
```
Ajusta .env antes de iniciar: DB_NAME=minitienda y contraseña local. Cambia ADMIN_KEY por una clave larga. Visita http://localhost:3000/api/health y http://localhost:3000/api/productos.
5. En otra ventana PowerShell:
```powershell
cd C:\MiniTienda\frontend
npx --yes http-server . -p 5500
```
Abre http://localhost:5500. Deja ambas terminales abiertas. Cloudinary no es necesario para esta primera prueba.

## 2. GitHub
Crea un repositorio vacío privado llamado minitienda (sin README inicial). Instala Git si no está instalado. En PowerShell:
```powershell
cd C:\MiniTienda
git init
git add .
git status
git commit -m "MiniTienda inicial"
git branch -M main
git remote add origin https://github.com/TU_USUARIO/minitienda.git
git push -u origin main
```
No subas .env, contraseñas ni claves. Revisa git status. Si Git solicita identidad, configura user.name y user.email. Si npm generó package-lock.json, inclúyelo. GitHub guarda código, no ejecuta MySQL.

## 3. Railway + DBeaver
Crea un proyecto nuevo en Railway, agrega servicio MySQL. En Networking habilita TCP Proxy si no existe. En Variables/Connect identifica MYSQL_PUBLIC_URL: mysql://usuario:contraseña@host-publico:puerto/base. Usa los valores individuales, no la URL completa como host. No uses un host .railway.internal desde DBeaver o Render. No compartas capturas con claves.
En DBeaver crea OTRA conexión MySQL, con host público, puerto público, base (normalmente railway), usuario y contraseña. Probar conexión > Finalizar. Selecciona la base remota como activa y abre el mismo SQL, asigna esa conexión al editor y Alt+X. F5. Confirma dos tablas y tres productos con SELECT * FROM productos; También puedes comprobar desde la vista de datos de Railway si está disponible.
La base local es independiente. Ahora todos los servicios remotos utilizarán únicamente la base de Railway.

## 4. Render (API)
New > Web Service > conecta GitHub > repositorio minitienda. Root Directory: backend. Runtime: Node. Build Command: npm install (o npm ci si ya tienes package-lock.json). Start Command: npm start. Health Check Path: /api/health. En Environment agrega DB_HOST, DB_PORT, DB_USER, DB_PASSWORD y DB_NAME de la conexión pública de Railway. ADMIN_KEY: clave larga nueva. No establezcas PORT: Render lo proporciona. Despliega. Abre https://TU-SERVICIO.onrender.com/api/health y /api/productos. Si falla, revisa logs y TCP Proxy. El proxy público puede generar costos de transferencia. Activa TLS verificado si tu servidor MySQL lo admite y configura el cliente de acuerdo con el proveedor; este laboratorio no configura TLS MySQL explícitamente, no uses datos reales.

## 5. Vercel (web)
Edita frontend/config.js y cambia la URL local por https://TU-SERVICIO.onrender.com (sin /api). Guarda y ejecuta desde la raíz:
```powershell
git add frontend/config.js
git commit -m "Conectar frontend a API remota"
git push
```
En Vercel: Add New Project > importa GitHub minitienda > Root Directory: frontend > Framework Preset: Other > sin Build Command > Output Directory: . (si solicita) > Deploy. Abre el dominio .vercel.app. No pongas claves en config.js. Para volver a probar local con API local, cambia config.js solo en tu copia local.

## 6. Cloudinary (imágenes)
Crea cuenta y abre el entorno de producto. Busca cloud name, API key y API secret. En Render > Environment agrega CLOUDINARY_CLOUD_NAME, CLOUDINARY_API_KEY, CLOUDINARY_API_SECRET. Guarda y redespliega. No expongas el secret en Vercel, GitHub ni capturas. La API sube imágenes firmadas en backend y devuelve imagen_url; el producto conserva esa URL en MySQL. No se elimina automáticamente la imagen de Cloudinary cuando borras un producto; borra recursos de prueba manualmente en Media Library.

## 7. Postman + sincronización
Importa postman/MiniTienda.postman_collection.json. En Variables de colección establece base_url con la URL de Render y admin_key con la clave de Render (no exportes los secretos). Guarda. Ejecuta 01, 02, 03 y 04. Debe obtenerse HTTP 201 y guardarse producto_id. En DBeaver remoto refresca la tabla productos; en Railway comprueba el registro y en Vercel pulsa Actualizar catálogo. Ejecuta 05, 06 y 07. El precio y stock deben cambiar y la petición sin clave debe recibir 401. En 08, Body > form-data > imagen, selecciona archivo JPG/PNG/WebP de hasta 5 MB. Send; recibe URL 201. Ejecuta 09 y comprueba imagen en web. Si no configuraste Cloudinary, omite 08 y 09. Ejecuta 10 y 11 solo después de comprobar todo: eliminan el producto de prueba y verifican 404. No uses el Runner sin seleccionar el archivo primero. Puedes repetir creando otro producto nuevo.
Prueba inversa: en DBeaver remoto ejecuta UPDATE productos SET stock=15 WHERE id=1; después GET /api/productos/1 y Actualizar catálogo en la web. Los tres deben indicar 15. No es sincronización por copias: todos consultan la misma BD. La web refresca al pulsar el botón, no usa WebSocket.

## 8. ¿Túnel?
TCP Proxy de Railway permite conectar Render y DBeaver sin un túnel local permanente. Un túnel SSH local puede servir para DBeaver, pero Render no puede usar el localhost de tu PC. Si prefieres túnel para practicar, consulta https://docs.railway.com/cli/connect; no es necesario para esta arquitectura.

## 9. Límites y diagnóstico
Proyecto educativo: no usar para ventas reales ni datos sensibles. CORS abierto para pruebas; lectura pública, escrituras con clave administrativa, sin usuarios ni rate limiting. En producción: restringir CORS, autenticación por roles, TLS verificado, credenciales de mínimo privilegio, backups y límites de peticiones. Los servicios pueden cobrar, suspender por inactividad o pedir método de pago; revisa planes antes de activar. Si la API falla: verificar host/puerto/contraseña/base, tablas y logs. Si la web falla: verificar config.js HTTPS y despliegue. Si 401: revisar x-admin-key. Si 503 al subir imagen: revisar Cloudinary. No se han realizado despliegues ni pruebas remotas desde este entorno.
