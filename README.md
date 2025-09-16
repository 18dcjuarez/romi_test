# 📱 Vital Signs Tracker App
Aplicación móvil para el registro y seguimiento de signos vitales, desarrollada con Flutter 3.27.3 siguiendo los principios de Clean Architecture.
### 🚀 Características
* Registro de múltiples signos vitales: 
    * Temperatura 
    * Frecuencia cardíaca
    * Presión arterial
    * Saturación de oxígeno
    * Glucosa 
    * Peso
* Almacenamiento local con SQLite
* Arquitectura limpia con separación de capas
* Gestión de estado con BLoC pattern
* Interfaz moderna con Material Design 3
* Loaders tipo Shimmer para mejor UX
* Navegación fluida con go_router
* Validación automática de valores normales/anormales
### 🛠️ Instalación
1. Clonar el proyecto
2. Instalar dependencias
```
flutter pub get
```
### 🏃‍♂️ Ejecutar la aplicación
1. Para iOS (solo en Mac)
    * Verificar simuladores disponibles
        ```
        flutter devices
        ```
    * Ejecutar en simulador iOS
        ```
        flutter run -d iPhone
        ```
    * O abrir simulador primero
        ```
        open -a Simulator
        flutter run
        ```
2. Para Android
    * Verificar emuladores disponibles
        ```
        flutter devices
        ```
    * Ejecutar en emulador Android
        ```
        flutter run -d emulator-5554
        ```
    * O en dispositivo físico conectado
        ```
        flutter run
        ```
📝 Estructura del proyecto
lib/
├── main.dart                 # Punto de entrada
├── injection.dart           # Inyección de dependencias
├── core/                    # Núcleo de la aplicación
│   ├── theme/              # Tema y estilos
│   ├── router/             # Configuración de rutas
│   ├── errors/             # Manejo de errores
│   └── widgets/            # Widgets reutilizables
└── features/               # Características
    └── vital_signs/        # Feature de signos vitales
        ├── domain/         # Lógica de negocio
        ├── data/           # Implementación de datos
        └── presentation/   # UI y estado

