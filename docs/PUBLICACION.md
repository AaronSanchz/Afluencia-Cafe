# Publicar Afluencia Café

La entrega usa el servicio gratuito [afluencia-cafe-api](https://afluencia-cafe-api.onrender.com/api/health) y un clúster gratuito de Atlas. Esta guía permite preparar una copia del proyecto con una base de prueba propia.

## 1. Subir el código a GitHub

1. Descomprime el archivo `Afluencia-Cafe-source.zip`.
2. En `AaronSanchz/Afluencia-Cafe`, sube el **contenido descomprimido** en la raíz del repositorio. La raíz debe mostrar `README.md`, `app/`, `api/`, `docs/` y `render.yaml`.
3. No subas un archivo `.env`, `local.properties`, `node_modules/`, cachés ni el APK. El APK se comparte por separado.
4. Confirma los cambios en la rama principal.

## 2. Preparar MongoDB Atlas

1. Crea un clúster de prueba y un usuario de base de datos. El usuario de base de datos es distinto de tu cuenta para entrar al panel de Atlas.
2. En Atlas, abre **Database & Network Access > IP Access List**. Agrega temporalmente la IP desde la que cargarás los datos de demostración.
3. Después de publicar la API en Render, abre el servicio y consulta **Connect > Outbound**. Agrega a la lista de Atlas las direcciones CIDR que Render muestre para ese servicio; Render puede usar cualquiera de esas direcciones para conectarse a Atlas.
4. Evita habilitar el acceso desde todas las IP (`0.0.0.0/0`). Mantén la lista limitada a las conexiones necesarias.
5. Copia el URI de conexión y sustituye en él los marcadores de usuario, contraseña y clúster. No lo pegues en GitHub ni en el chat.

Fuentes oficiales: [lista de acceso IP de Atlas](https://www.mongodb.com/docs/atlas/security/ip-access-list/), [rangos de salida de Render](https://render.com/docs/outbound-ip-addresses).

## 3. Crear el servicio en Render

1. En Render, crea un **Blueprint** y conecta el repositorio que contiene `render.yaml`.
2. Revisa la configuración detectada. Debe crear el servicio web gratuito `afluencia-cafe-api` desde la carpeta `api/`. El plan gratuito suspende el servicio tras 15 minutos sin tráfico y la primera respuesta después de despertar puede tardar cerca de un minuto. Revisa los límites y el uso de ancho de banda, porque el excedente puede generar cargos.
3. En las variables privadas del Blueprint, agrega `MONGODB_URI` con el URI de Atlas. Render genera `JWT_SECRET` al crear el servicio.
4. Despliega el Blueprint. La ruta de estado será `https://TU-SERVICIO.onrender.com/api/health`.

Render documenta el flujo en [Blueprints](https://render.com/docs/infrastructure-as-code) y [su especificación YAML](https://render.com/docs/blueprint-spec).

## 4. Cargar las cuentas y los datos de demostración

Hazlo **una vez** desde una computadora que esté permitida en la lista IP de Atlas:

```powershell
cd api
npm ci
Copy-Item .env.example .env
```

En `api/.env`, configura el URI de Atlas, `ALLOW_DEMO_SEED=true` y dos contraseñas aleatorias distintas en `DEMO_ADMIN_PASSWORD` y `DEMO_CLIENT_PASSWORD`. Usa al menos 16 caracteres y como máximo 72 bytes por contraseña. Después ejecuta:

```powershell
npm run seed:demo
```

La semilla crea una cuenta cliente, una administradora y conteos sintéticos para 60 días. No representa afluencia real. Al terminar, cambia `ALLOW_DEMO_SEED=false`. El script se bloquea si `NODE_ENV=production`.

## 5. Construir el APK para la URL publicada

Cuando Render muestre la URL real de tu servicio, usa esa dirección en el comando:

```powershell
cd app
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://TU-SERVICIO.onrender.com/api
```

El archivo queda en `app/build/app/outputs/flutter-apk/app-release.apk`. Si el servicio gratuito de Render estuvo inactivo, su primera respuesta puede tardar mientras vuelve a iniciarse; revisa los [límites del plan gratuito](https://render.com/docs/free).

## Verificar un nuevo despliegue

- Comprueba que `/api/health` devuelva un estado disponible.
- Inicia sesión con las dos cuentas de demostración y prueba una predicción.
- Compila el APK con la URL del nuevo servicio si cambió y comprueba el inicio de sesión desde Android.
