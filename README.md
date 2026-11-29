# MK BUSINESS OS

Aplicación empresarial Android de MK Design Studio, desarrollada con Flutter y SQLite local.

## Módulos implementados en la rama de renovación

- Panel: indicadores calculados desde la base de datos local.
- Ventas: registro de ventas con validación de existencias y descuento automático de inventario.
- Inventario: alta, edición, búsqueda y eliminación de productos; precio, costo, stock y mínimo.
- Clientes: alta, edición, búsqueda y eliminación de clientes.
- Finanzas: registro de gastos.
- Reportes: resumen de ingresos, gastos, balance simple y ventas recientes.
- Interfaz adaptable: navegación inferior en móvil y lateral en pantallas anchas.
- Persistencia local SQLite: los datos permanecen en el dispositivo.

## Plataforma y compilación

- Flutter / Dart.
- SQLite mediante `sqflite`.
- Android APK release generado con GitHub Actions.
- Workflow: `.github/workflows/android-apk.yml`.
- El APK se publica como artifact de la ejecución de GitHub Actions, con retención de 14 días.

## Compilar localmente

Requiere Flutter y Android SDK instalados:

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## Límites conocidos — no presentar como funciones terminadas

- Los datos se guardan localmente; no existe sincronización en la nube ni multiusuario.
- No se implementaron cuentas, roles, PIN, pagos integrados, facturación fiscal ni impresión.
- El módulo de finanzas permite registrar gastos; todavía no incluye edición, eliminación ni categorías.
- Los reportes son resúmenes simples de los datos locales, no contabilidad formal.
- No hay todavía una suite automatizada de pruebas comprometida en el repositorio.
- La compatibilidad y el proceso de actualización sobre una instalación anterior deben probarse en dispositivos Android reales.
- Para actualizar una instalación existente sin perder datos, la firma de publicación debe ser la misma que la versión ya instalada. Si la clave original no está disponible, Android puede exigir desinstalar la app anterior, lo que puede borrar sus datos locales.

## Marca

MK DESIGN STUDIO — Tu Idea, Nuestro Diseño.

## Privacidad y seguridad web

La interfaz web incluye una sección de Privacidad y seguridad con:
- Explicación del almacenamiento local y de sus límites.
- Declaración transparente sobre cookies publicitarias y analítica: no están incorporadas actualmente en el código principal.
- Exportación manual de respaldo JSON.
- Eliminación confirmada de los registros locales de la aplicación.

El respaldo JSON no está cifrado y puede contener datos personales/comerciales. Debe guardarse en un lugar privado. Los datos web se almacenan en el navegador y no deben considerarse cifrados ni protegidos frente a otras personas que accedan al mismo perfil del dispositivo.

El archivo `web/_headers` contiene cabeceras de seguridad recomendadas para hosting compatible con el formato de Netlify. Si se publica en otro proveedor, hay que configurar allí las cabeceras equivalentes. Las cabeceras no sustituyen una auditoría ni garantizan por sí solas la seguridad del sitio.

## Pendiente antes de distribución pública

- Cifrado de datos en reposo y gestión segura de claves, especialmente para la versión web.
- Evaluar cifrado SQLite en Android si el modelo de amenazas lo requiere.
- Definir autenticación, roles y bloqueo de sesión si se habilita uso compartido.
- Política de privacidad revisada para el país/mercado y el tratamiento real de datos.
- Configurar firma Android de lanzamiento con una clave privada custodiada fuera del repositorio (GitHub Actions Secrets o almacén seguro). No publicar ni compartir el archivo de clave ni sus contraseñas.
- Verificar el APK firmado, permisos del APK final y comportamiento con Play Protect antes de distribuirlo.
- Pruebas de seguridad y recuperación de respaldos en dispositivos reales.
