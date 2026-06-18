# trabajo_en_clase

Aplicación Flutter offline-first con consumo de API externa y base de datos local SQLite.

## Qué hace esta app

- Consume datos de una API REST externa.
- Limpia y resume el JSON en una capa de Smart Data Parsing.
- Guarda resultados en SQLite para uso sin conexión.
- Permite escribir y guardar informes manuales sin internet.
- Sincroniza los datos pendientes cuando recupera conexión.

## Pasos para ejecutar

1. Abre el proyecto en Visual Studio Code.
2. Abre una terminal integrada y navega al proyecto:
   ```powershell
   cd "c:\Users\angel\OneDrive\Documentos\deberes5to\Trabajo en clase"
   ```
3. Instala las dependencias:
   ```powershell
   flutter pub get
   ```
4. Corre la app:
   ```powershell
   flutter run
   ```
5. En la pantalla de la app:
   - Usa el campo `Título` y `Resumen / contenido` para guardar datos localmente.
   - Si estás sin internet, los datos quedan guardados en SQLite.
   - Cuando tengas internet, pulsa `Sincronizar` para que se marquen como sincronizados.
   - Si estás online, pulsa `Traer noticias` para descargar noticias de ejemplo desde la API externa.

## Procesamiento libre y sin pago

Esta app utiliza solo APIs libres y procesamiento local para obtener noticias y resumirlas. No necesitas claves ni servicios de pago para que la app funcione.

- La API externa usada para noticias es `https://api.spaceflightnewsapi.net/v3/articles`, que es gratuita.
- El resumen y limpieza de contenido se realiza localmente con un método simple dentro de la app.

## Sincronización con Firebase Firestore

La app puede sincronizar los informes pendientes en la nube usando Firebase Firestore.

### Qué verás en la nube

- Los registros sincronizados se escriben en la colección `reports` dentro de Firestore.
- Puedes verlos en la consola de Firebase en `Firestore Database`.
- Cada documento contendrá:
  - `title`
  - `summary`
  - `source`
  - `createdAt`
  - `synced`

### Cómo configurar Firebase paso a paso

1. Abre https://console.firebase.google.com/ y crea un proyecto nuevo.
   - Dale un nombre como `trabajo-en-clase`.
   - Acepta los términos y crea el proyecto.
2. En el panel del proyecto, haz clic en el icono de Android para añadir una app Android.
3. En el formulario Android:
   - `Android package name`: usa `com.example.trabajo_en_clase`
   - `App nickname`: puedes escribir `Trabajo en clase`
   - `Debug signing certificate SHA-1`: puedes dejarlo vacío por ahora.
4. Descarga el archivo `google-services.json` que Firebase te entregará.
5. Copia `google-services.json` a la carpeta:
   - `android/app/`
6. En `android/app/build.gradle.kts`, asegúrate de tener el plugin de Firebase aplicado si Firebase lo requiere.
   - En este proyecto con Flutter y `firebase_core`, normalmente no es necesario agregar más cambios manuales excepto tener el archivo `google-services.json`.
7. Abre `lib/firebase_options.dart`.
8. Rellena estos valores con los datos de tu proyecto Firebase:
   ```dart
   static const String apiKey = 'TU_API_KEY';
   static const String appId = 'TU_APP_ID';
   static const String messagingSenderId = 'TU_MESSAGING_SENDER_ID';
   static const String projectId = 'TU_PROJECT_ID';
   static const String storageBucket = 'TU_STORAGE_BUCKET';
   ```
   - Estos datos los encontrarás en la configuración de la app Android dentro de Firebase, bajo `Project settings` > `Your apps`.
9. Guarda los cambios.
10. En la terminal del proyecto, ejecuta:
    ```powershell
    flutter pub get
    flutter run
    ```

### Dónde poner cada cosa

- `google-services.json`: en `android/app/`
- Firebase SDK en `pubspec.yaml`: ya está agregado con `firebase_core` y `cloud_firestore`.
- Configuración de Firebase en el código: `lib/firebase_options.dart`.
- El código que sube datos a la nube está en `lib/services/firestore_service.dart` y `lib/services/sync_service.dart`.

### Qué pasa si no configuras Firebase

- La app seguirá funcionando localmente con SQLite.
- Los datos se guardan en el dispositivo.
- La sincronización en la nube se desactiva hasta que se configure Firebase.

## Recomendaciones

- Si quieres usar otro backend en lugar de Firebase, cambia `lib/services/sync_service.dart`.
- El proyecto guarda datos localmente con SQLite por defecto.
- La app funciona sin internet para guardar datos y con internet para sincronizar los pendientes a Firestore si está configurado.

## Nota adicional

- Si deseas usar otra base de datos en escritorio, PostgreSQL puede ser una buena opción, pero el código actual usa SQLite local para que funcione sin internet.
- Para usar PostgreSQL necesitarías un backend adicional y cambiar la lógica de sincronización remota.
