# MercadoClick

**MercadoClick** es una tienda virtual que permite consultar productos, gestionar un carrito de compras y administrar usuarios y productos. El proyecto cuenta con una aplicación web y una aplicación móvil desarrollada con Flutter, ambas conectadas a un backend construido con Node.js, Express y MySQL.

Incluye catálogo de productos, búsqueda y filtros por categorías, registro e inicio de sesión, carrito de compras, historial de pedidos, reseñas, recuperación de contraseña por correo electrónico y un panel de administración.

## Tecnologías

- **Backend:** Node.js, Express 5.
- **Base de datos:** MySQL 8, mysql2.
- **Seguridad:** JWT, bcrypt y express-rate-limit.
- **Correo electrónico:** Nodemailer.
- **Frontend web:** HTML, CSS y JavaScript.
- **Aplicación móvil:** Flutter y Dart.
- **Almacenamiento local móvil:** Shared Preferences.
- **Pruebas:** Jest y Flutter Test.

## Funcionalidades principales

### Aplicación web
- Catálogo y consulta de productos.
- Registro e inicio de sesión.
- Carrito de compras y checkout.
- Historial y gestión de pedidos.
- Publicación y consulta de reseñas.
- Recuperación de contraseña por correo electrónico.
- Panel de administración para gestionar productos y pedidos.

### Aplicación móvil
- Visualización del catálogo de productos.
- Búsqueda y filtrado por categorías.
- Carrito de compras con gestión de cantidades.
- Persistencia del carrito.
- Registro e inicio de sesión.
- Consulta del perfil de usuario.
- Recuperación y restablecimiento de contraseña.

## Estructura del proyecto

```text
MercadoClick/
├── backend/
│   ├── config/          Conexión a la base de datos
│   ├── controllers/     Lógica de los módulos
│   ├── middleware/      Autenticación y validaciones
│   ├── routes/          Rutas de la API
│   ├── services/        Servicios de correo
│   ├── test/            Pruebas del backend
│   ├── utils/           Funciones auxiliares
│   ├── app.js           Configuración de Express
│   └── server.js        Inicio del servidor
│
├── database/
│   └── schema.sql       Esquema de la base de datos
│
├── frontend/
│   └── pages/           Interfaz web
│
└── mobile/
    ├── android/         Configuración de Android
    ├── assets/          Imágenes y recursos
    ├── lib/
    │   ├── constants/   Constantes de la aplicación
    │   ├── models/      Modelos de datos
    │   └── services/    Servicios de comunicación
    ├── test/            Pruebas automatizadas
    └── pubspec.yaml     Dependencias de Flutter
```

## Requisitos

- Node.js 18.11 o superior.
- MySQL 8 o superior.
- Flutter SDK.
- Android Studio o un emulador Android.
- Una cuenta de Gmail con clave de aplicación para la recuperación de contraseña.

## Instalación y configuración

### 1. Clonar el repositorio

```bash
git clone https://github.com/ddanii-dev/MercadoClick.git
cd MercadoClick
```

### 2. Configurar la base de datos

Importar el esquema de la base de datos:

```bash
mysql -u TU_USUARIO -p < database/schema.sql
```

### 3. Configurar el backend

Instalar las dependencias:

```bash
cd backend
npm install
```

Crear el archivo `.env` a partir del ejemplo:

```bash
copy .env.example .env
```

En Linux o Mac:

```bash
cp .env.example .env
```

Completar las variables de entorno:

```env
PORT=3000
APP_URL=http://localhost:3000

DB_HOST=localhost
DB_USER=tu_usuario
DB_PASSWORD=tu_contraseña
DB_NAME=mercadoclick
DB_PORT=3306

JWT_SECRET=un_secreto_largo_y_dificil_de_adivinar

EMAIL_USER=tu_correo
EMAIL_PASSWORD=tu_clave_de_aplicacion
```

> El archivo `.env` contiene información privada y no debe subirse al repositorio.

### 4. Ejecutar el backend

Desde la carpeta `backend`:

```bash
npm start
```

Para desarrollo:

```bash
npm run dev
```

El servidor estará disponible en:

```text
http://localhost:3000
```

### 5. Ejecutar la aplicación móvil

Desde la raíz del proyecto:

```bash
cd mobile
flutter pub get
flutter run
```

Es necesario tener un emulador Android iniciado o un dispositivo conectado.

**Importante:** Para utilizar la aplicación móvil con el emulador Android, el backend debe estar ejecutándose. Desde el emulador, `localhost` no apunta al computador, por lo que se debe utilizar `10.0.2.2` para acceder al servidor local.

## Pruebas

### Backend

Desde la carpeta `backend`:

```bash
npm test
```

Para generar el reporte de cobertura:

```bash
npm run test:coverage
```

### Aplicación móvil

Desde la carpeta `mobile`:

```bash
flutter test
```

Para analizar el código:

```bash
flutter analyze
```

## Rol de administrador

Los usuarios se registran inicialmente con el rol `cliente`.

Para asignar el rol de administrador a una cuenta, se puede ejecutar la siguiente consulta en MySQL:

```sql
UPDATE usuarios
SET rol = 'admin'
WHERE correo = 'tu_correo@ejemplo.com';
```

## Endpoints de la API

Las rutas protegidas requieren la cabecera:

```text
Authorization: Bearer <token>
```

El token se obtiene al iniciar sesión.

### Autenticación

| Método | Ruta | Descripción | Acceso |
|---|---|---|---|
| POST | `/api/auth/registro` | Registrar usuario | Público |
| POST | `/api/auth/login` | Iniciar sesión | Público |
| POST | `/api/auth/recuperar` | Solicitar recuperación | Público |
| POST | `/api/auth/restablecer` | Restablecer contraseña | Público |

### Productos

| Método | Ruta | Descripción | Acceso |
|---|---|---|---|
| GET | `/api/productos` | Listar productos activos | Público |
| GET | `/api/productos/admin/todos` | Listar todos los productos | Admin |
| GET | `/api/productos/:id` | Consultar producto | Público |
| POST | `/api/productos` | Crear producto | Admin |
| PUT | `/api/productos/:id` | Actualizar producto | Admin |
| DELETE | `/api/productos/:id` | Desactivar producto | Admin |

Parámetros opcionales: `pagina`, `limite`, `categoria` y `buscar`.

### Pedidos

| Método | Ruta | Descripción | Acceso |
|---|---|---|---|
| POST | `/api/pedidos` | Crear pedido | Cliente |
| GET | `/api/pedidos/mios` | Consultar mis pedidos | Cliente |
| GET | `/api/pedidos` | Listar pedidos | Admin |
| PUT | `/api/pedidos/:id/estado` | Cambiar estado | Admin |

### Reseñas

| Método | Ruta | Descripción | Acceso |
|---|---|---|---|
| GET | `/api/resenas/:productoId` | Consultar reseñas | Público |
| POST | `/api/resenas/:productoId` | Publicar reseña | Cliente que compró el producto |

### Perfil

| Método | Ruta | Descripción | Acceso |
|---|---|---|---|
| GET | `/api/perfil` | Consultar perfil del usuario | Cliente |

## Autores

- Daniel López