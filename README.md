# Préstamo Rápido 3.0.0

API REST para gestionar clientes, préstamos personales, pagos y bienes en custodia. La aplicación Flutter para Android consume esta API y cada prestamista administra su propia cartera.

**Universidad Señor de Sipán** · Ingeniería de Sistemas · Taller de Desarrollo de Aplicaciones Móviles

[Comprobar el servidor](https://rapido-v3-api.onrender.com/salud) · [Proyecto completo, SQL y Postman](https://github.com/Kataper31/prestamoservice/tree/entrega-ep) · [Código Java](src/main/java/com/flores/prestamoservice)

> Prototipo académico. Utiliza datos ficticios. La tasación y las suscripciones son simuladas. La firma manuscrita es una imagen y carece de certificación digital.

## Cómo verificar la API

Abre [GET /salud](https://rapido-v3-api.onrender.com/salud) en el navegador. La respuesta esperada es HTTP 200.

```json
{"estado":"ok","version":"3.0"}
```

La dirección base es `https://rapido-v3-api.onrender.com`. Al abrir la raíz sin token, el mensaje «Token requerido o invalido» indica que la ruta requiere autenticación. La comprobación de salud confirma que el servidor responde. Para comprobar la persistencia hay que consultar datos con una sesión válida.

## Arquitectura

El cliente Android envía solicitudes HTTPS con JSON. Spring Security valida el JWT y los permisos antes de que los controladores procesen la solicitud. Los servicios aplican las reglas de negocio y Spring Data JPA accede a PostgreSQL.

| Componente | Implementación |
| --- | --- |
| Backend | Java 21, Spring Boot 3.5.0 y Maven. [Dependencias](pom.xml) |
| Sesión | Spring Security, BCrypt y JJWT 0.12.6. [Configuración de acceso](src/main/java/com/flores/prestamoservice/config/SecurityConfig.java) |
| Gestión de cartera | [Clientes, cuotas, abonos y saldos](src/main/java/com/flores/prestamoservice/service/impl/PrestamoServiceImpl.java) |
| Custodia | [Tasaciones, empeños, garantías, daciones y acuerdos](src/main/java/com/flores/prestamoservice/service/Operaciones.java) |
| Persistencia | [Entidades JPA](src/main/java/com/flores/prestamoservice/entity) y [repositorios](src/main/java/com/flores/prestamoservice/repository) |
| Despliegue | [Dockerfile](Dockerfile) y [Blueprint de Render](render.yaml) |

El prestamista registra clientes, genera cronogramas y aplica pagos. El superadministrador revisa negocios, precios de referencia, denuncias y eventos. El cliente deudor no necesita instalar la aplicación.

## Operaciones principales

Los [cuatro controladores](src/main/java/com/flores/prestamoservice/controller) definen 36 combinaciones de método y ruta, incluida la página HTML de denuncias. Las rutas se agregan directamente a la URL base, sin prefijo `/api`.

| Método | Ruta | Función | Acceso |
| --- | --- | --- | --- |
| GET | `/salud` | Comprobar el servicio | Público |
| POST | `/auth/register` | Crear una cuenta de prestamista | Público |
| POST | `/auth/login` | Obtener un JWT | Público |
| GET | `/cuenta` | Consultar el perfil | Sesión válida |
| GET | `/clientes` | Consultar clientes propios | Prestamista o lectura |
| POST | `/prestamos` | Registrar un préstamo | Prestamista |
| GET | `/prestamos/resumen` | Consultar totales de cartera | Prestamista o lectura |
| POST | `/prestamos/{id}/pagos` | Registrar un abono | Prestamista |
| POST | `/prestamos/{id}/planes` | Reprogramar un saldo | Prestamista |
| PUT | `/bienes/{id}/cerrar` | Registrar el cierre según el tipo de bien | Prestamista |
| GET | `/admin/negocios` | Revisar cuentas | Administrador |
| GET | `/admin/eventos` | Consultar auditoría | Administrador |

Los importes de préstamos y pagos se expresan en céntimos de sol. Por ejemplo, `capital: 10000` representa S/ 100,00 e `interes: 500` representa el 5 % total. La devolución de una garantía exige saldo cero y constancia de entrega.

## Ejecución local con IntelliJ IDEA y pgAdmin 4

1. Clona el repositorio y abre `pom.xml` como proyecto Maven en IntelliJ IDEA. Selecciona JDK 21 y espera la descarga de dependencias.

   ```bash
   git clone https://github.com/Kataper31/rapido-v3-api.git
   cd rapido-v3-api
   ```

2. En pgAdmin 4 crea un rol con inicio de sesión, sin privilegios de superusuario. Crea una base vacía llamada `rapido_v3` y asigna ese rol como propietario. El entorno local del proyecto usa PostgreSQL 19.
3. En **Run > Edit Configurations** crea una configuración de tipo Application con la clase `com.flores.prestamoservice.PrestamoserviceApplication`. Añade las variables siguientes en **Environment variables**.

| Variable | Configuración local |
| --- | --- |
| `DB_URL` | `jdbc:postgresql://127.0.0.1:5432/rapido_v3` |
| `DB_USER` | Rol propietario de la base |
| `DB_PASSWORD` | Contraseña privada del rol |
| `JWT_SECRET` | Secreto aleatorio de 64 caracteres ASCII generado localmente y estable entre reinicios |
| `PORT` | `8080` |
| `SERVER_ADDRESS` | `127.0.0.1` |
| `ADMIN_EMAIL` | Correo de prueba disponible para crear el primer administrador |
| `ADMIN_PASSWORD` | Contraseña exclusiva de al menos 12 caracteres |

4. Pulsa **Run**. Hibernate inicializa las tablas mediante `ddl-auto=update`. Usa una base de pruebas independiente. La creación inicial de ADMIN requiere un correo libre. Después del primer acceso puedes retirar las dos variables de administración.
5. Abre `http://localhost:8080/salud` en Postman y comprueba la respuesta. Si prefieres usar Maven con las variables ya definidas en el entorno, ejecuta `mvn spring-boot:run`.

No publiques contraseñas, capturas con tokens, archivos de configuración personal ni copias de la base de datos.

## Pruebas con Postman y Android

Importa la [colección y el entorno de prueba](https://github.com/Kataper31/prestamoservice/tree/entrega-ep/postman). Configura `baseUrl` con la URL local para ensayar escrituras. Ejecuta cada operación por separado porque la colección incluye anulaciones y eliminaciones.

1. Registra una cuenta ficticia con `POST /auth/register` e inicia sesión con `POST /auth/login`.
2. Guarda el campo `token` solo en el entorno local de Postman. En **Authorization > Bearer Token** usa `{{token}}`.
3. Prueba `GET /cuenta` y `GET /clientes`. Sin token, la consulta de clientes debe devolver HTTP 401.

Para el teléfono físico, abre [prestamorapido_app](https://github.com/Kataper31/prestamoservice/tree/entrega-ep/prestamorapido_app) en Android Studio. Elige el dispositivo y configura los argumentos de Flutter según el entorno.

| Entorno | Argumento de ejecución |
| --- | --- |
| Render por internet | `--dart-define=API_URL=https://rapido-v3-api.onrender.com` |
| Servidor local por USB | `--dart-define=API_URL=http://127.0.0.1:8080` |

Para el servidor local ejecuta primero `adb reverse tcp:8080 tcp:8080`. El APK configurado para Render usa internet y no requiere ese túnel. Cada entorno mantiene sus propias cuentas y registros.

## Verificaciones del despliegue

En Render se comprobó que `GET /salud` respondió HTTP 200 y que `GET /clientes` sin token respondió HTTP 401. Las siete pruebas manuales de Postman documentadas en el informe corresponden al entorno local. Queda pendiente validar el ciclo completo de pagos en la nube.
