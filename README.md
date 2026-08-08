<h1 align="center">
  <br>
    Multithreading en Flutter con Isolates y Workers
  <br>
</h1>

<p align="center">
   <a href="https://flutter.dev">
    <img src="https://img.shields.io/badge/Flutter-3.29-blue.svg" alt="Flutter">
  </a>
</p>

Este proyecto demuestra cómo implementar ejecución multihilo en Flutter utilizando Isolates en plataformas móviles y Web Workers en Flutter Web. Es una guía práctica para aprender a delegar tareas intensivas fuera del hilo principal, mejorando el rendimiento y manteniendo una interfaz de usuario fluida en todas las plataformas compatibles con Flutter.

<p align="center">
  <a href="#topicos">Tópicos</a> •
  <a href="#tecnologias">Tecnologias</a> •
  <a href="#consideraciones">Consideraciones</a> •
  <a href="#descarga">Descarga</a> •
  <a href="#instalación-y-ejecución">Instalación y ejecución</a>
</p>

## Tópicos

* Flutter
* Multithreading
* Isolates
* Web Workers

## Tecnologias
### Este proyecto requiere:
- [Flutter] version 3.29+

**Nota:** 
*   Para la implementación de Web Workers en Flutter es necesario el paquete [web](https://pub.dev/packages/web). Este paquete nos brinda acceso a las APIs del navegador.
*   Para evitar inconsistencias en los datos, se usó el paquete [uuid](https://pub.dev/packages/uuid). Esto nos permite agregar un identificador a cada tarea y garantizar la integridad de las respuestas desde el hilo.

## Consideraciones
Cuando construimos una aplicación en Flutter, por defecto, su ejecución se realiza por completo en el hilo principal. En la mayoría de los casos, este enfoque es lo suficientemente rápido y eficiente para que nuestra app funcione correctamente sin ningún tipo de lag o pérdida de frames (también llamado jank).

Sin embargo, en ocasiones nuestras aplicaciones pueden necesitar realizar cálculos o procesos excesivamente costosos a nivel de recursos. Esto puede generar un impacto en el rendimiento y la fluidez con la que se ejecuta nuestra app, proporcionando una mala experiencia a nuestros usuarios. Para estos casos, lo recomendable es trasladar estas tareas a un hilo de ejecución secundario, aliviando la carga del hilo principal y manteniendo un alto rendimiento en la aplicación.

En plataformas móviles, Flutter nos provee [Isolates](https://docs.flutter.dev/perf/isolates) para implementar hilos secundarios. Sin embargo, los Isolates no son compatibles con la Web, y es necesario hacer uso de [Web Workers](https://developer.mozilla.org/es/docs/Web/API/Web_Workers_API/Using_web_workers) nativos de la plataforma para lograr un resultado similar.

### Casos de uso
A continuación se mencionan algunos casos de uso comunes, en los cuales, el uso de ejecución multihilos puede proporcionar una solucion al bajo rendimiento debido al alto consumo de recursos:

- **Encriptación y desencriptación:** Cuando necesitamos proteger información sensible del usuario, usualmente recurrimos a algoritmos criptográficos como AES o RSA, que nos permiten resguardar los datos ante posibles ataques. Sin embargo, el uso recurrente de dichos algoritmos puede añadir una carga al rendimiento de nuestras aplicaciones. En este caso, realizar la encriptación y desencriptación en un isolate asegura que el rendimiento de la UI no se vea afectado.

- **Lectura y escritura de archivos grandes:** Leer o escribir archivos de gran tamaño (como logs, bases de datos locales, CSV, PDF) puede tardar bastante. Por ejemplo, si tuviéramos una app financiera que exporta reportes mensuales como archivos CSV de miles de líneas, mover la lógica de exportación a un isolate permitiría al usuario seguir navegando por la app mientras se genera el archivo.

- **Machine Learning o análisis local:** Los modelos de Machine Learning livianos (por ejemplo, usando [google_ml_kit](https://pub.dev/packages/google_ml_kit)) pueden ejecutarse directamente en el dispositivo. Supongamos que necesitamos que nuestra app pueda reconocer el texto en una fotografía que sube el usuario. La inferencia puede tardar algunos segundos. Al ejecutarla en un isolate, la app no se congela mientras se obtiene el resultado.

## Descarga
Clona esta aplicación desde la línea de comando:

```bash
git clone https://github.com/chrisr04/flutter-multithreading.git
cd flutter-multithreading
```

## Instalación y ejecución

Para ejecutar está aplicación, puedes ejecutar los siguientes comandos desde la terminal:

``` bash
flutter pub get
flutter run
```

### Creación de hilos

Para crear hilos a partir de la implementación proporcionada podemos usar la clase `Thread`

```dart
final fibonacciThread = Thread(
  FibonacciThreadHandler.handler,
  workerPath: './workers/fibonacci.js',
  debug: true,
  debugName: 'FibonacciThread',
);
```

Esta clase recibe 4 parámetros:

- `handler` es un parámetro posicional que corresponde a la funcion que queremos ejecutar en el hilo, esta funcion debe ser asincrona y recibe un valor por argumento.
- `workerPath` corresponde a la ruta donde se encuentra nuestro worker, si no se provee un archivo válido el hilo no se creara cuando ejecutemos la app en la web.
- `debug` es un parámetro opcional que habilita la impresión de logs para monitorear la ejecución del hilo. Por defecto esta en `false`.
- `debugName` permite asignarle un nombre a un hilo específico. Es ideal cuando tenemos varios hilos ejecutandose y queremos diferenciar cada uno en las herramientas para desarrollador que proporciona cada plataforma. Si `debug` es `false` no surte ningún efecto.

### Definición del handler

Para que nuestro hilo se ejecute correctamente debemos definir el manejador que procesará las solicitudes que le hagamos

```dart
abstract class FibonacciThreadHandler {
  static Future<int> handler(int n) async {
    return _fibonacci(n);
  }

  static int _fibonacci(int n) {
    if (n <= 1) return n;
    return _fibonacci(n - 1) + _fibonacci(n - 2);
  }
}
```

Nótese que el tipo de dato que retorna es igual al que recibe por parámetro, pero esto puede cambiar dependiendo de la tarea que se quiera realizar, para este caso en particular tanto el mensaje recibido del hilo principal, como la respuesta dada por parte del hilo secundario son de tipo entero.

**Nota:** Utilice siempre tipos de datos primitivos para definir el mensaje y la respuesta, esto evitará errores de validación de tipos cuando la respuesta provenga del Web Worker.

Si necesita usar colecciones defina los subtipos como `dynamic`, por ejemplo usando `Map` o `List` sin definir ningún subtipo específico.

### Compilación de código Dart a Javascript

Para que nuestro hilo funcione en la Web debemos crear el Worker que se ejecutará cuando necesitemos procesar alguna tarea, para eso debemos convertir nuesto handler a código Javascript que el navegador pueda interpretar. Lo primero es crear un archivo similar a este:

**fibonacci_thread_handler_web.dart**

```dart
@JS('self')
external DedicatedWorkerGlobalScope get self;

void main() {
  final worker = WebWorker(self, handler: FibonacciThreadHandler.handler);
  worker.run();
}
```

Aquí, definimos un programa en Dart que crea una instancia de la clase `WebWorker` y ejecuta su método `run`. Esta clase, se encargará de gestionar los mensajes recibidos del hilo principal y procesarlos mediante el handler proporcionado, para luego devolver el resultado como respuesta.

Por último, debemos compilar el archivo a Javascript para poder utilizarlo luego en la ejecución de nuestra aplicación.

```bash
dart compile js ./lib/examples/fibonacci/handlers/fibonacci_thread_handler_web.dart -o ./web/workers/fibonacci.js -O4 --no-source-maps
```

Este comando compilará nuestro archivo `fibonacci_thread_handler_web.dart` a código Javascript ofuscado y creará el resultado dentro de la ruta que hayamos especificado. Es importante que la ruta que le demos al archivo resultante esté dentro de la carpeta `web` del proyecto.

**Nota:** El argumento `-O4` controla la optimización del .js resultante. [Vea la documentación oficial.](https://dart.dev/tools/dart-compile#js)

### Envío de mensajes

Para enviar mensajes a nuestro hilo podemos hacerlo a través del método `compute`

```dart
final result = await fibonacciThread.compute(50);
```

### Detener ejecución del hilo
Para detener la ejecución del hilo creado previamente podemos hacerlo con el método `stop`.

```dart
fibonacciThread.stop();
```

Esto detendrá la ejecución y liberará los recursos ocupados por el hilo.