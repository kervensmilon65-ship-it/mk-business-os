# MK BUSINESS OS

Sistema empresarial de MK Design Studio, construido con Flutter.

## Objetivo

Aplicación adaptable para Android, tablets y escritorio con módulos de:

- Panel de control
- Ventas
- Inventario
- Clientes
- Finanzas
- Reportes
- Configuración

## Arquitectura prevista

- Flutter / Dart
- Base de datos local para operación sin conexión
- Sincronización en la nube mediante Supabase
- Cola de sincronización y resolución de conflictos
- Compilación Android APK mediante GitHub Actions

## Estado actual

**Fase 1 — Base visual:** dashboard inicial, navegación adaptable y estructura visual de los módulos.

Los módulos secundarios son actualmente marcadores de posición. Todavía no se han implementado persistencia, operaciones CRUD, cámara/galería, ventas reales ni sincronización. Esas funciones se incorporarán y probarán en fases posteriores.

## Ejecutar localmente

Requiere Flutter instalado:

```bash
flutter pub get
flutter run
```

## Marca

MK DESIGN STUDIO — Tu Idea, Nuestro Diseño.


## PWA instalable (web)

La versión web instalable está en `web/` e incluye:
- Diseño adaptable oscuro con acentos azul eléctrico.
- Manifiesto e icono personalizado MK.
- Service worker para caché y apertura posterior sin conexión de la interfaz.
- Panel, inventario, clientes, ventas, finanzas y reportes básicos.
- Datos locales en el navegador mediante localStorage.
- Exportación de respaldo JSON.

### Publicación

El workflow `.github/workflows/pages.yml` publica el contenido de `web/` en GitHub Pages. La primera publicación requiere que GitHub Pages esté habilitado para el repositorio con fuente **GitHub Actions**. Cuando termine el despliegue, la URL aparece en Actions > Deploy MK BUSINESS OS PWA.

### Limitaciones actuales

Esta PWA es una versión web inicial separada de la app Flutter/SQLite. Los datos de esta versión se guardan en el navegador del dispositivo y no se sincronizan automáticamente con la base SQLite de Android ni con la nube. No incluye todavía cuentas, sincronización multiusuario, recibos fiscales ni pagos integrados. El soporte de instalación y caché debe verificarse en dispositivos/navegadores reales.
