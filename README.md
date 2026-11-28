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
