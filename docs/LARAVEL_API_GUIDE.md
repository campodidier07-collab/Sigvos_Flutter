# Guía Completa de APIs SIGVOS (Laravel Sanctum ↔ Flutter)

Esta guía documenta el catálogo completo de **62 rutas API** implementadas en `C:\laragon\www\Sigvos_laravel\routes\api.php` y consumidas desde el frontend Flutter (`C:\src\sigvos`).

---

## 1. Autenticación y Landing Pública

| Método | Ruta | Controlador | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/landing` | `Api\LandingController@index` | Obtiene el anuncio activo y los slides del Hero de inicio. |
| `POST` | `/api/auth/login` | `Api\AuthController@login` | Inicia sesión, valida estado/bloqueo y emite token Sanctum. |
| `POST` | `/api/auth/register` | `Api\AuthController@register` | Registra nuevo trabajador y emite token Sanctum. |
| `POST` | `/api/auth/forgot-password` | `Api\AuthController@forgotPassword` | Solicita recuperación de contraseña. |
| `GET` | `/api/auth/me` | `Api\AuthController@me` | *(Sanctum)* Devuelve el usuario autenticado con su rol. |
| `POST` | `/api/auth/logout` | `Api\AuthController@logout` | *(Sanctum)* Revoca el token de acceso actual. |

---

## 2. Administración de Landing y Dashboard (Sanctum)

| Método | Ruta | Controlador | Descripción |
| :--- | :--- | :--- | :--- |
| `POST` | `/api/landing/announcement` | `Api\LandingController@updateAnnouncement` | Actualiza el banner superior de anuncio (Solo Admin). |
| `POST` | `/api/landing/hero` | `Api\LandingController@updateHero` | Actualiza el título, subtítulo y destacado del Hero (Solo Admin). |
| `GET` | `/api/dashboard` | `Api\DashboardController@index` | KPIs en tiempo real según rol, actividades próximas, actividades de hoy, lotes asignados y cosechas. |
| `POST` | `/api/dashboard/sync` | `Api\DashboardController@sync` | Sincronización offline y resolución de conflictos por timestamp (`cambios_locales` - HU DP-19). |

---

## 3. Catálogos Auxiliares (`/api/catalogos/*`)

| Método | Ruta | Controlador | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/catalogos/tipos-cultivo` | `Api\CatalogoController@tiposCultivo` | Tipos de cultivo activos con sus variedades anidadas. |
| `GET` | `/api/catalogos/lotes-disponibles` | `Api\CatalogoController@lotesDisponibles` | Lotes disponibles sin cultivo activo (filtrados por trabajador si aplica). |
| `GET` | `/api/catalogos/tipos-actividad` | `Api\CatalogoController@tiposActividad` | Tipos de labores agrícolas (Riego, Poda, Fertilización, etc.). |
| `GET` | `/api/catalogos/trabajadores` | `Api\CatalogoController@trabajadores` | Listado de trabajadores activos (`id_rol = 2`). |
| `GET` | `/api/catalogos/cultivos-activos` | `Api\CatalogoController@cultivosActivos` | Cultivos activos en lote para asociar actividades. |

---

## 4. Lotes y Asignaciones de Personal

| Método | Ruta | Controlador | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/lotes` | `Api\LoteController@index` | Listado paginado de lotes, filtros (`estado`, `buscar`) y conteo por estado. |
| `POST` | `/api/lotes` | `Api\LoteController@store` | Crear nuevo lote con identificador único de 1 carácter (Solo Admin). |
| `GET` | `/api/lotes/{lote}` | `Api\LoteController@show` | Detalle del lote, cultivo activo, trabajadores e `historial_cambios` (Auditoría). |
| `PUT/PATCH` | `/api/lotes/{lote}` | `Api\LoteController@update` | Actualizar lote con bloqueo de identificador/área con cultivo activo y registro en `auditoria`. |
| `DELETE` | `/api/lotes/{lote}` | `Api\LoteController@destroy` | Elimina el lote o lo desactiva lógicamente si posee historial de cultivos. |
| `GET` | `/api/asignaciones` | `Api\AsignacionController@index` | Panel de trabajadores, lotes asignados, actividades e historial de asignaciones. |
| `POST` | `/api/asignaciones/lotes` | `Api\AsignacionController@asignarLote` | Asigna un lote activo a un trabajador evitando duplicidad activa. |
| `POST` | `/api/asignaciones/lotes/desactivar` | `Api\AsignacionController@desactivarLote` | Desactiva una asignación activa conservando el historial. |
| `POST` | `/api/asignaciones/lotes/reasignar` | `Api\AsignacionController@reasignarLote` | Reasigna un lote de un trabajador a otro en transacción atómica. |

---

## 5. Cultivos, Actividades, Calendario y Cosechas

| Método | Ruta | Controlador | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/cultivos` | `Api\CultivoController@index` | Listado paginado de cultivos con filtros (`estado`, `id_lote`, `buscar`). |
| `POST` | `/api/cultivos` | `Api\CultivoController@store` | Registra siembra, calcula cosecha estimada, ocupa el lote y notifica trabajadores. |
| `GET` | `/api/cultivos/{cultivo}` | `Api\CultivoController@show` | Detalle completo del cultivo con actividades y galería de fotos. |
| `PUT/PATCH` | `/api/cultivos/{cultivo}` | `Api\CultivoController@update` | Actualiza cultivo y gestiona liberación o reactivación del lote. |
| `DELETE` | `/api/cultivos/{cultivo}` | `Api\CultivoController@destroy` | Elimina un cultivo sin actividades registradas y libera el lote. |
| `POST` | `/api/cultivos/{cultivo}/finalizar` | `Api\CultivoController@finalizar` | Registra cosecha final y libera el lote (`disponible` o `en_descanso`). |
| `GET` | `/api/actividades` | `Api\ActividadController@index` | Listado paginado con filtros (`estado`, `id_cultivo`, `id_tipo_actividad`, `buscar`) y conteos. |
| `POST` | `/api/actividades` | `Api\ActividadController@store` | Programa nueva actividad agrícola y dispara recordatorios. |
| `POST` | `/api/actividades/realizada` | `Api\ActividadController@registrarRealizada` | Registra directamente una labor ya ejecutada en campo (HU DP-13/14). |
| `GET` | `/api/actividades/{actividade}` | `Api\ActividadController@show` | Detalle de la actividad. |
| `PUT/PATCH` | `/api/actividades/{actividade}` | `Api\ActividadController@update` | Actualiza actividad (soporta `alcance_recurrencia` en series recurrentes). |
| `POST` | `/api/actividades/{actividad}/completar` | `Api\ActividadController@marcarCompletada` | Marca actividad como completada con soporte de evidencia fotográfica. |
| `POST` | `/api/actividades/{actividad}/cancelar` | `Api\ActividadController@cancelar` | Cancela actividad programada y limpia sus recordatorios. |
| `DELETE` | `/api/actividades/{actividade}` | `Api\ActividadController@destroy` | Elimina actividad y sus recordatorios (Solo Admin). |
| `GET` | `/api/calendario/eventos` | `Api\ActividadController@calendarioEventos` | Eventos unificados de actividades y cosechas estimadas por rango (`start`, `end`). |
| `GET` | `/api/cosechas` | `Api\CosechaController@index` | Resumen en Kg, cultivos listos para cosechar e historial de cosechas. |
| `POST` | `/api/cosechas` | `Api\CosechaController@store` | Registra una cosecha y actualiza el estado del lote. |

---

## 6. Fotografías, Notificaciones, Usuarios, Reportes, Búsqueda y Perfil

| Método | Ruta | Controlador | Descripción |
| :--- | :--- | :--- | :--- |
| `GET` | `/api/fotografias` | `Api\FotoCultivoController@index` | Galería paginada de evidencias (filtrable por `id_cultivo`). |
| `POST` | `/api/cultivos/{cultivo}/fotos` | `Api\FotoCultivoController@store` | Subida `multipart/form-data` (`foto`, `descripcion`). |
| `DELETE` | `/api/fotos/{foto}` | `Api\FotoCultivoController@destroy` | Elimina archivo físico y registro de fotografía. |
| `GET` | `/api/notificaciones` | `Api\NotificacionController@index` | Listado de notificaciones y contador `no_leidas`. |
| `POST` | `/api/notificaciones/{id}/leida` | `Api\NotificacionController@marcarLeida` | Marca una notificación como leída. |
| `POST` | `/api/notificaciones/marcar-todas` | `Api\NotificacionController@marcarTodasLeidas` | Marca todas las notificaciones del usuario como leídas. |
| `GET` | `/api/roles` | `Api\UsuarioController@roles` | Catálogo de roles activos. |
| `GET/POST/PUT/DELETE` | `/api/usuarios/*` | `Api\UsuarioController` | CRUD completo de usuarios con desactivación inteligente si posee historial. |
| `GET` | `/api/reportes` | `Api\ReporteController@index` | KPIs ejecutivos, rendimiento por variedad, productividad por lote (`Kg/Ha`) y próximas cosechas. |
| `GET` | `/api/reportes/exportar` | `Api\ReporteController@exportar` | Exporta reporte de productividad en Excel (`?export=xlsx`) o CSV (`?export=csv`). |
| `GET` | `/api/busqueda` | `Api\BusquedaController@index` | Búsqueda global avanzada con filtros (`q`, `id_lote`, `estado`, `fecha_desde`, `fecha_hasta`, `tipo`). |
| `GET` | `/api/busqueda/rapida` | `Api\BusquedaController@rapida` | Omnibox en vivo para autocompletado rápido. |
| `GET/PUT/POST` | `/api/perfil/*` | `Api\ProfileController` | Consulta de perfil, actualización de datos, cambio de contraseña y subida de avatar (`/api/perfil/avatar`). |
