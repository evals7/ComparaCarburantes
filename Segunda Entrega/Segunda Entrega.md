## 3. OBJETIVOS Y RETOS A CONSEGUIR

### 3.1. Objetivo general

Diseñar y desarrollar ComparaCarburantes, una aplicación Android basada en una arquitectura cliente-servidor que permita consultar y comparar los precios de los carburantes de las estaciones de servicio de España a partir de los datos abiertos del MITECO, mostrar las estaciones más baratas por zona o por cercanía y recoger la valoración de los usuarios sobre los servicios de cada estación.

### 3.2. Objetivos específicos

**OE1. Ingesta automática de datos.** Se desarrollará un servicio en el servidor que descargue periódicamente el catálogo JSON del MITECO, lo transforme y actualice la base de datos sin intervención manual.

**OE2. Modelo de datos relacional.** Se implementará en MySQL el modelo de la versión 3 del diagrama, que separa estaciones, ubicaciones, combustibles y precios, y que se ampliará con las tablas necesarias para las valoraciones.

**OE3. API REST propia.** Se construirá con Spring Boot una API que devuelva los resultados ya filtrados por provincia, municipio y tipo de combustible, ordenados por precio ascendente, y que permita buscar estaciones cercanas a unas coordenadas dentro de un radio.

**OE4. Aplicación Android.** Se desarrollará en Kotlin, con Retrofit como cliente de la API, una app con filtros, listado de resultados, ficha de estación y mapa interactivo con búsqueda por cercanía a partir de la ubicación del usuario.

**OE5. Valoración de estaciones.** El usuario podrá marcar, mediante una lista de botones, los servicios extra de la estación (duchas, baños, limpieza, tienda, cafetería, etc.) y puntuar su experiencia global. La app mostrará la nota media y los servicios más confirmados de cada estación.

**OE6. Usabilidad y accesibilidad.** La interfaz se diseñará para que una consulta habitual requiera pocos pasos y cumpla criterios básicos de accesibilidad móvil (contraste, tamaño de los elementos táctiles y compatibilidad con lectores de pantalla).

**OE7. Despliegue (objetivo deseable).** Si el calendario lo permite, el servidor y la base de datos se desplegarán en un entorno en la nube (por ejemplo, una instancia EC2 de AWS) para que la app funcione fuera de la red local de desarrollo.

### 3.3. Retos

**Calidad y formato de los datos de origen.** El JSON del MITECO entrega todos los valores como texto, con coma decimal (por ejemplo, `"1,150"` o `"39,005083"`) y con muchos campos vacíos cuando una estación no vende un combustible. Habrá que convertir y validar cada campo para que la base de datos almacene números y no guarde precios inexistentes.

**Dependencia de una fuente externa.** Si el servicio del MITECO cambia de estructura o no responde, la actualización fallará. El servidor deberá conservar los últimos datos válidos, registrar el error y reintentar en la siguiente ejecución, de modo que la app siga funcionando con datos algo antiguos en lugar de dejar de funcionar.

**Actualización de precios sin interrumpir las consultas.** Cada ejecución del proceso modificará miles de registros mientras los usuarios consultan. Se actualizarán las filas existentes en lugar de borrar y recargar, y se usarán transacciones para evitar resultados incompletos.

**Búsqueda por cercanía eficiente.** Calcular la distancia a todas las estaciones del país en cada consulta sería costoso. Se acotará primero la zona de búsqueda con un rectángulo de coordenadas, apoyado en índices sobre latitud y longitud, y solo después se calculará la distancia exacta.

**Valoraciones sin registro de usuarios.** El proyecto parte de una consulta anónima, pero las valoraciones pueden saturarse de datos falsos o repetidos. Se tendrá que decidir cómo limitar el abuso sin pedir cuentas, por ejemplo con un identificador anónimo de instalación y una valoración por estación y dispositivo.

**Permisos y experiencia en el móvil.** La ubicación exige permiso explícito. La app deberá funcionar de forma razonable si el usuario lo deniega (permitiendo la búsqueda por provincia y municipio) y mostrar mensajes claros cuando no haya conexión o el servidor no responda.

---

## 4. METODOLOGÍA A EMPLEAR

### 4.1. Enfoque de trabajo

El proyecto seguirá un desarrollo iterativo e incremental, inspirado en Scrum pero adaptado a un equipo de tres personas. El trabajo se dividirá en iteraciones cortas (sprints) al final de las cuales debe existir una parte funcionante y comprobable. El estado de las tareas se llevará en un tablero de GitHub Projects con las columnas pendiente, en curso, en revisión y hecho, y cada tarea quedará vinculada a una incidencia (issue) del repositorio.

Para poder trabajar en paralelo, lo primero que se fijará será el contrato de la API: qué endpoints existen y qué datos devuelve cada uno. Con ese acuerdo, quien desarrolle la app podrá avanzar con datos de ejemplo mientras se completa el servidor.

### 4.2. Fases del proyecto

**Fase 1. Análisis y diseño.** Se cerrarán los requisitos funcionales, se estudiará con detalle la estructura del JSON del MITECO, se completará el modelo de datos (versión 3 más las tablas de valoraciones) y se definirá el contrato de la API. Se elaborarán también los bocetos de las pantallas de la app.

**Fase 2. Base de datos y servicio de ingesta.** Se creará el esquema en MySQL y se implementará en Spring Boot la tarea programada que descarga, transforma y almacena los datos. Esta fase termina cuando la base de datos se rellena y actualiza de forma automática.

**Fase 3. API REST.** Se implementarán los endpoints de consulta (filtros por zona y combustible, ficha de estación y búsqueda por cercanía) y se documentarán con OpenAPI/Swagger. Cada endpoint se comprobará con Postman y con pruebas automáticas.

**Fase 4. Aplicación Android.** Se desarrollará la app con arquitectura MVVM, consumiendo la API con Retrofit y corrutinas de Kotlin. Se construirán por orden de prioridad: filtros y listado, ficha de estación, mapa y cercanía.

**Fase 5. Valoraciones.** Se añadirán a la vez en el servidor (tablas y endpoints) y en la app (pantalla de valoración con botones de servicios y nota global, y visualización de la media en la ficha).

**Fase 6. Pruebas, documentación y despliegue.** Se revisarán los casos de uso completos en emulador y en un dispositivo real, se corregirán errores, se redactará la documentación y, si hay tiempo, se desplegará el servidor en la nube.

Las fases 3, 4 y 5 se solaparán en el tiempo, ya que cada integrante trabajará en una parte distinta del sistema.

### 4.3. Herramientas y tecnologías

| Ámbito | Herramientas |
|---|---|
| Servidor | Java, Spring Boot (Spring Web, Spring Data JPA), Maven |
| Base de datos | MySQL, con DBeaver o MySQL Workbench para diseño y administración |
| Aplicación | Kotlin, Android Studio, Retrofit, corrutinas, Material Design, SDK de mapas de Android y servicios de ubicación |
| Pruebas | JUnit y Mockito, pruebas de endpoints con MockMvc, Postman, emulador y dispositivo físico |
| Documentación de la API | OpenAPI/Swagger |
| Colaboración | Git, GitHub (ramas, pull requests, issues y Projects) |
| Despliegue (si hay tiempo) | AWS EC2 y MySQL, con variables de entorno para las credenciales |

### 4.4. Criterios de finalización

Cada objetivo específico se considerará cumplido cuando se pueda demostrar con un caso de uso real: por ejemplo, que tras una ejecución del proceso de ingesta la API devuelva las estaciones de un municipio ordenadas por precio, o que una valoración enviada desde la app aparezca reflejada en la ficha de la estación.

---

## 5. DESARROLLO DEL PROYECTO

### 5.1. Arquitectura general

#### 5.1.1. Decisión arquitectónica

ComparaCarburantes seguirá una arquitectura cliente-servidor de tres capas: la aplicación Android como cliente, un servidor Spring Boot que expone una API REST propia y una base de datos MySQL. Se descarta la alternativa de una app que consulte directamente al MITECO y guarde los datos en SQLite por los siguientes motivos:

| Aspecto | App que consulta al MITECO | Cliente-servidor (elegida) |
|---|---|---|
| Datos descargados por el móvil | Todo el catálogo nacional | Solo los resultados ya filtrados |
| Ordenación y filtrado | En el dispositivo | En el servidor, con consultas SQL e índices |
| Cambios en el formato del MITECO | Afectan a todas las apps instaladas | Se corrige solo en el servidor |
| Valoraciones de usuarios | Imposible compartirlas entre dispositivos | Se almacenan en una base de datos común |
| Búsqueda por cercanía | Costosa en el móvil | Resuelta en el servidor con índices |

La razón decisiva es la función de valoraciones: para que las opiniones de unos usuarios sean visibles para otros hace falta un servidor propio.

#### 5.1.2. Componentes y flujo de datos

```
  MITECO (JSON)            Servidor Spring Boot              Cliente
 ┌─────────────┐   cada    ┌──────────────────────┐        ┌────────────────┐
 │ Catálogo    │ ───────►  │ Tarea @Scheduled     │        │ App Android    │
 │ de precios  │  hora     │   (ingesta)          │        │ (Kotlin)       │
 └─────────────┘           │         │            │        │                │
                           │         ▼            │  HTTP  │ Retrofit       │
                           │  MySQL (estaciones,  │ ◄────► │ (JSON)         │
                           │  precios, valoraciones)       │ Filtros, mapa, │
                           │         ▲            │        │ valoraciones   │
                           │   API REST propia    │        └────────────────┘
                           └──────────────────────┘
```

*Figura 2. Arquitectura de ComparaCarburantes (pendiente de elaborar como diagrama definitivo).*

Existen dos flujos independientes. En el primero, el servidor descarga el catálogo del MITECO a intervalos regulares y actualiza la base de datos. En el segundo, la app solicita datos a la API cuando el usuario realiza una búsqueda y recibe únicamente lo necesario para pintar la pantalla. El usuario nunca se comunica con el MITECO.

### 5.2. Modelo de datos

Se partirá de la versión 3 del diagrama, que el tutor recomendó porque separa con claridad las entidades principales. Se guardará únicamente el precio vigente de cada combustible, sin histórico, que queda como línea de ampliación futura.

| Entidad | Contenido |
|---|---|
| Estación | Identificador de la estación en el MITECO, rótulo y horario |
| Ubicación | Dirección, código postal, municipio, provincia, latitud y longitud |
| Combustible | Catálogo de tipos de carburante (Gasolina 95 E5, Gasóleo A, etc.) |
| Precio | Precio vigente de un combustible en una estación y fecha de actualización |
| Servicio | Catálogo de servicios extra (ducha, baños, limpieza, tienda, cafetería...) |
| Valoración | Nota global de 1 a 5 que un usuario da a una estación, con fecha e identificador anónimo |
| Valoración-Servicio | Servicios que el usuario ha marcado en esa valoración |

Las relaciones principales serán: una estación tiene una ubicación y varios precios, uno por combustible; una estación recibe muchas valoraciones; y una valoración puede marcar varios servicios, lo que se resolverá con una tabla intermedia. Los nombres de tablas y columnas se escribirán en español. La latitud y la longitud se almacenarán como valores numéricos desde el inicio, con un índice para las búsquedas por cercanía. La nota media y el recuento de servicios confirmados se calcularán mediante consultas agregadas, sin duplicar esos datos en tablas propias.

### 5.3. Servidor y servicio de ingesta

El servidor se organizará en capas: controladores (reciben las peticiones), servicios (lógica de negocio), repositorios (acceso a datos con Spring Data JPA) y entidades. Las respuestas de la API usarán objetos de transferencia (DTO) para no exponer directamente las entidades de la base de datos.

La ingesta se implementará con una tarea programada (`@Scheduled`) cuyo intervalo se podrá configurar. Cada ejecución seguirá estos pasos:

1. Descargar el JSON del MITECO.
2. Convertir los valores de texto en números (coma decimal incluida) y tratar las cadenas vacías como ausencia de dato.
3. Insertar las estaciones nuevas y actualizar las existentes, con sus ubicaciones.
4. Actualizar los precios dentro de una transacción.
5. Registrar en el log el resultado y, si algo falla, conservar los datos anteriores y reintentar en la siguiente ejecución.

Además, la ingesta se lanzará una vez al arrancar el servidor si la base de datos está vacía, de modo que el sistema sea utilizable desde el primer momento. La configuración (conexión a la base de datos, intervalo de actualización) irá en variables de entorno o en ficheros de configuración excluidos del repositorio.

### 5.4. API REST

La API devolverá JSON, usará los códigos de estado HTTP habituales (200, 201, 400, 404, 500) y paginará los listados largos. Los endpoints previstos son:

| Método | Ruta | Función |
|---|---|---|
| GET | `/provincias` | Lista de provincias |
| GET | `/municipios?provincia=X` | Municipios de una provincia |
| GET | `/combustibles` | Tipos de combustible disponibles |
| GET | `/estaciones?municipio=X&combustible=Y` | Estaciones del municipio con el combustible indicado, ordenadas por precio ascendente |
| GET | `/estaciones/cercanas?lat=..&lon=..&radio=..&combustible=Y` | Estaciones dentro de un radio, ordenadas por precio |
| GET | `/estaciones/{id}` | Ficha completa: ubicación, horario, precios y resumen de valoraciones |
| GET | `/servicios` | Catálogo de servicios extra |
| POST | `/estaciones/{id}/valoraciones` | Envía una valoración (servicios marcados y nota global) |

Las búsquedas por cercanía acotarán primero un rectángulo de coordenadas alrededor del punto indicado y calcularán después la distancia exacta, para aprovechar los índices. El envío de valoraciones validará que la nota esté en el rango permitido, que los servicios existan y que el mismo identificador anónimo no valore dos veces la misma estación. La API quedará documentada con OpenAPI/Swagger, lo que servirá de referencia común para el servidor y la app.

### 5.5. Aplicación Android

La app se programará en Kotlin con arquitectura MVVM: las pantallas muestran el estado y los ViewModel obtienen los datos de la API a través de Retrofit, con corrutinas para las llamadas de red. Las pantallas previstas son:

- **Búsqueda.** Selección de provincia, municipio y tipo de combustible, o botón para buscar cerca de la ubicación actual.
- **Resultados.** Lista de estaciones ordenada por precio, con rótulo, precio, distancia (si procede) y nota media.
- **Mapa.** Marcadores de las estaciones cercanas, con el precio visible y acceso a la ficha al pulsar sobre cada una.
- **Ficha de estación.** Dirección, horario, precios por combustible, servicios más confirmados y valoración media.
- **Valoración.** Lista de botones seleccionables con los servicios extra y selector de nota global para enviar la opinión.

En todas las pantallas se contemplarán los estados de carga, error y ausencia de conexión. En cuanto a accesibilidad, se cuidarán el contraste de colores, el tamaño mínimo de los elementos táctiles, las descripciones de contenido para lectores de pantalla y el funcionamiento en distintos tamaños de pantalla.

### 5.6. Pruebas y calidad

En el servidor se escribirán pruebas unitarias de la lógica de transformación de datos (conversión de decimales, valores vacíos) y pruebas de los endpoints con MockMvc. La colección de peticiones de Postman servirá como prueba de regresión manual y como ejemplo de uso para el resto del equipo. En la app se realizarán pruebas manuales de los casos de uso completos en el emulador y en al menos un dispositivo físico, incluyendo los casos de permiso de ubicación denegado y falta de conexión. Los criterios de la sección 4.5 servirán como lista de comprobación final.

### 5.7. Despliegue

Durante el desarrollo, el servidor y la base de datos se ejecutarán en local, y el emulador de Android accederá al servidor a través de la dirección especial que apunta al equipo anfitrión. Si el calendario lo permite, se desplegarán en una instancia EC2 de AWS con MySQL y el servidor empaquetado como JAR, usando variables de entorno para las credenciales y acceso mediante HTTPS. La URL base de la API será un parámetro configurable de la app, de modo que cambiar de entorno no requiera modificar el código. Si el despliegue no llega a realizarse, el proyecto se demostrará en local, y el despliegue quedará documentado como paso siguiente.
