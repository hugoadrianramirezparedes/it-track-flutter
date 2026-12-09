# 📱 IT-Track | Gestión Móvil de Soporte Técnico TI

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=flat&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-Material%203-0175C2?style=flat&logo=dart&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Cloud%20Firestore-FFCA28?style=flat&logo=firebase&logoColor=black)
![Platform](https://img.shields.io/badge/Platform-Android%20APK-3DDC84?style=flat&logo=android&logoColor=white)

**IT-Track** es una aplicación móvil multiplataforma diseñada para optimizar la recepción, asignación y seguimiento en tiempo real de incidencias de soporte técnico. Incorpora una interfaz visual inspirada en plataformas de rastreo (*delivery tracking*) que permite a usuarios y técnicos visualizar el progreso exacto de cada ticket desde su apertura hasta su cierre.

---

## 🚀 Funcionalidades Principales (CRUD en Tiempo Real)

* **Creación de Reportes (*Create*):** Formulario modal con captura de falla, descripción/ubicación y clasificación por nivel de prioridad SLA (`Baja`, `Media`, `Alta`, `Crítica`).
* **Sincronización en Vivo (*Read*):** Escucha reactiva mediante `StreamBuilder` conectado a **Cloud Firestore**, reflejando cambios al instante sin recargar la pantalla.
* **Rastreo Progresivo por Etapas (*Update*):** Barra de progreso dinámica dividida en 5 estados operativos:
  1. *Ticket recibido*
  2. *Técnico asignado*
  3. *En diagnóstico*
  4. *En reparación*
  5. *Incidencia resuelta*
* **Depuración de Registros (*Delete*):** Eliminación directa de tickets cerrados o cancelados sincronizada con la base de datos en la nube.

---

## 🛠️ Stack Tecnológico

* **Frontend:** Flutter SDK & Dart (Diseño responsivo con Material Design 3).
* **Backend / BaaS:** Firebase Core & Cloud Firestore (Base de datos NoSQL orientada a documentos).
* **Compilación:** Android Gradle Plugin / NDK para generación de binario instalable (`app-release.apk`).

---

## 🔒 Validación de Calidad y Seguridad

* **Análisis Estático (SAST):** Verificación de integridad de código y tipos con `flutter analyze`, además de inspección de estructura y permisos mínimos en `AndroidManifest.xml` mediante Android Studio APK Analyzer.
* **Análisis Dinámico (DAST):** Inspección de tráfico de red en tiempo real con **Android Studio Network Inspector**, confirmando comunicación cifrada mediante **TLS/HTTPS (puerto 443)** hacia `firestore.googleapis.com`.

---

## 📦 Descarga e Instalación (Android)

1. Dirígete a la sección **[Releases](../../releases)** de este repositorio.
2. Descarga el archivo instalador **`app-release.apk`** (`v1.0.0`).
3. Habilita la instalación desde orígenes desconocidos en tu dispositivo Android e instala la aplicación.

---

## ⚙️ Ejecución en Entorno Local

```bash
# Clonar el repositorio
git clone [https://github.com/hugoadrianramirezparedes/it-track-flutter.git](https://github.com/hugoadrianramirezparedes/it-track-flutter.git)
cd it-track-flutter

# Instalar dependencias
flutter pub get

# Ejecutar en dispositivo o emulador conectado
flutter run
