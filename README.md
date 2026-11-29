# Afluencia Café

Prototipo académico móvil para registrar datos experimentales de afluencia en una cafetería y explorar predicciones de visitantes por hora. Incluye app Flutter, API Node.js/Express, MongoDB Atlas, roles de cliente y administrador, y panel de estadísticas.

> **Alcance:** es un prototipo escolar. Los datos incluidos por la semilla son sintéticos y solo sirven para mostrar el flujo de la app y del modelo; no describen una cafetería real ni demuestran precisión comercial.

## Demostración en línea

La API publicada en Render usa MongoDB Atlas y tiene 900 conteos sintéticos para la evaluación. El APK de la entrega apunta a esta API. [Comprobar el estado de la API](https://afluencia-cafe-api.onrender.com/api/health)

Para iniciar sesión con los dos roles, solicita al responsable del proyecto las contraseñas de evaluación por separado. Los correos son `cliente@afluenciacafe.local` y `admin@afluenciacafe.local`.

## Qué permite demostrar

- Inicio de sesión con los roles cliente y administrador.
- Captura de conteos de personas por hora desde la app móvil.
- Registros guardados en MongoDB y protegidos por usuario en el backend.
- Predicción supervisada de personas para una fecha y hora elegidas.
- Comparación de error del modelo con una predicción de referencia.
- Panel administrativo con tabla, gráfica, estadísticas y promoción persistente de un cliente.
- API publicada en Render y APK Android construido con Flutter.

## Tecnologías

| Parte | Tecnología | Organización |
| --- | --- | --- |
| Aplicación móvil | Dart y Flutter | MVVM |
| API | Node.js y Express | Modelo y Controlador (MC) |
| Base de datos | MongoDB Atlas | Mongoose |
| Modelo didáctico | Regresión lineal supervisada | Entrenada en la API con registros guardados |
| Publicación | GitHub y Render | Código fuente y servicio web |

## Estructura

```text
app/       Aplicación Flutter y vistas MVVM
api/       API, control de permisos, persistencia y predicción
docs/      Alcance y notas de diseño
render.yaml Configuración base del servicio web de Render
```

## Ejecutar la API localmente

1. Instala Node.js 22 o posterior y crea un clúster de prueba en MongoDB Atlas.
2. Entra a `api/`, instala dependencias y crea tu configuración privada:

   ```powershell
   cd api
   npm ci
   Copy-Item .env.example .env
   ```

3. Edita `.env` con el URI de tu base de datos y una clave JWT aleatoria de al menos 32 caracteres. No compartas ese archivo ni lo subas a GitHub.
4. Para cargar datos sintéticos de demostración, configura `ALLOW_DEMO_SEED=true` y asigna las dos contraseñas indicadas abajo. Ejecuta:

   ```powershell
   npm run seed:demo
   ```

   La semilla está bloqueada si `NODE_ENV=production`. Después de ejecutarla, vuelve a dejar `ALLOW_DEMO_SEED=false`.
Para repetir las comprobaciones automatizadas de roles y predicción con la semilla sintética, ejecuta `npm test` desde `api/`. Las pruebas comprueban el token/rol, el mínimo de datos, la separación temporal y que el resultado sea reproducible; no miden precisión en una cafetería real ni sustituyen la prueba con MongoDB Atlas.

5. Inicia la API:

   ```powershell
   npm run dev
   ```

   La ruta `http://localhost:10000/api/health` muestra el estado de la API. Si la base no está conectada, la API no inicia para evitar aparentar que los registros se guardan.

### Cuentas locales de demostración

| Rol | Correo | Variable de contraseña en `.env` |
| --- | --- | --- |
| Administrador | `admin@afluenciacafe.local` | `DEMO_ADMIN_PASSWORD` |
| Cliente | `cliente@afluenciacafe.local` | `DEMO_CLIENT_PASSWORD` |

Usa contraseñas aleatorias distintas de al menos 16 caracteres y como máximo 72 bytes. Comparte las claves de evaluación por separado con quien vaya a probar la app. Volver a ejecutar la semilla restablece estas dos cuentas y reemplaza los conteos sintéticos.

## Ejecutar la app Flutter

1. Instala Flutter y Android Studio o configura un dispositivo Android.
2. Entra a `app/` y descarga las dependencias:

   ```powershell
   cd app
   flutter pub get
   ```

3. Para el emulador Android local, la app usa por defecto `http://10.0.2.2:10000/api`. Inicia la API y luego ejecuta:

   ```powershell
   flutter run
   ```

4. Cuando Render tenga una URL activa, genera el APK para esa API:

   ```powershell
   flutter build apk --release --dart-define=API_BASE_URL=https://TU-SERVICIO.onrender.com/api
   ```

   Flutter crea el instalable en `app/build/app/outputs/flutter-apk/app-release.apk`.

## Predicción y límites del modelo

La API valida los conteos guardados y los ordena por fecha y hora. Con al menos 30 periodos válidos, separa cronológicamente los registros: la parte anterior entrena una regresión lineal y la parte más reciente sirve para calcular el error absoluto medio (MAE). También calcula el MAE de una referencia que predice el promedio de entrenamiento para esa misma hora.

Las variables del modelo son la hora, el día de la semana y si cae en fin de semana. El resultado solo es una demostración escolar: la calidad depende de los datos y el modelo no conoce clima, eventos, promociones ni horarios especiales. Si la app aún tiene menos de 30 periodos, explica que faltan datos en vez de inventar una predicción.

La semilla crea conteos sintéticos para 60 días en horas de cafetería. La app identifica su origen como **demostración**. Los nuevos conteos capturados desde la cuenta cliente aparecen como **captura**.

## Rutas principales de la API

| Método | Ruta | Acceso |
| --- | --- | --- |
| `POST` | `/api/auth/login` | Público; devuelve token y rol |
| `GET` | `/api/auth/me` | Usuario autenticado |
| `GET` / `POST` | `/api/registros` | Autenticado; el cliente solo consulta sus registros |
| `GET` | `/api/registros/:id` | Autenticado; el cliente solo consulta el suyo |
| `POST` | `/api/predicciones` | Autenticado |
| `GET` | `/api/estadisticas` | Administrador |
| `GET` / `POST` | `/api/usuarios` | Administrador |
| `PATCH` | `/api/usuarios/:id/promote` | Administrador |

El backend valida las entradas y los permisos en cada operación. Cambiar un identificador en una petición no concede acceso a registros ajenos. Las contraseñas se guardan con hash; la API nunca devuelve hashes ni tokens ajenos.

## Recorrido manual en una base desechable

1. Inicia sesion con ambas cuentas y confirma que cada rol recibe su panel.
2. En cliente, captura una hora libre; confirma que aparece en **Mis registros**. Intenta repetir la misma fecha y hora: el servidor debe rechazar el duplicado.
3. Antes de sembrar datos, solicita una prediccion. La API debe explicar que faltan periodos, no inventar un resultado.
4. Carga los datos de demostracion y vuelve a solicitar una prediccion. El resultado debe indicar la estimacion, variables, cantidad de periodos usados y los dos MAE.
5. En administrador, revisa la tabla y la grafica. Promueve la cuenta cliente; cierra e inicia sesion otra vez y confirma que el nuevo rol persiste.
6. Intenta llamar una ruta de administrador con el token cliente; el servidor debe responder con acceso denegado.
7. Como comprobacion directa del backend, envia un cuerpo invalido desde Postman. Un registro invalido no debe guardarse. Si insertas una fila corrupta directamente en Atlas, las listas, estadisticas y entrenamiento deben excluirla; su consulta individual debe devolver un error controlado.

Estas son instrucciones para la demostracion; no significan que esas comprobaciones ya se hayan ejecutado.

## Publicar la API en Render

El archivo `render.yaml` prepara un servicio Node.js en el plan gratuito. Render suspende el servicio gratuito después de 15 minutos sin tráfico; su primera respuesta al reactivarse puede tardar cerca de un minuto. El plan tiene límites de uso y el ancho de banda excedente puede generar cargos, así que revisa el consumo en Render. Al conectar el repositorio, configura `MONGODB_URI` y `JWT_SECRET` como variables privadas; no las escribas en este README ni en el código Flutter. La base de datos permanece en Atlas y el sistema de archivos del servicio no se usa para guardar datos. [Límites actuales del plan gratuito de Render](https://render.com/docs/free).

Para subir el código desde el navegador, configurar Atlas y publicar el Blueprint paso a paso, consulta [docs/PUBLICACION.md](docs/PUBLICACION.md).
