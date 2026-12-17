# Gestor de Tareas Pendientes (Java MVC)

Aplicación web local desarrollada en **Java (Servlets, JSP, JDBC)** y **MySQL** para gestionar tareas personales con control de tiempo límite y alertas de vencimiento.

## Características principales

* **Gestión completa de tareas (CRUD):** crear, listar, marcar como completadas y eliminar pendientes.
* **Control de fecha y hora límite:** permite asignar un plazo (`DATETIME`) a cada tarea.
* **Modo exigente automático:** si una tarea pendiente supera su fecha límite, el servidor actualiza su estado a **`VENCIDA`** en la base de datos y la interfaz la resalta en rojo.
* **Alertas en tiempo real:** cuenta regresiva en vivo en el navegador, sonido de alarma y soporte para notificaciones emergentes de escritorio (opcional).

## Tecnologías utilizadas

* **Backend:** Java, Servlets (`HttpServlet`), JDBC.
* **Frontend:** JSP, HTML5, CSS3, JavaScript (Web Audio API y Notifications API).
* **Base de datos:** MySQL (`tareas_db` en el puerto `3307`).
* **Servidor:** Apache Tomcat 9.

## Estructura del proyecto (MVC)

```text
WebContent/
├── src/
│   ├── modelo/
│   │   └── Tarea.java            # Entidad Tarea y lógica de estaVencida()
│   ├── conexion/
│   │   └── Conexion.java         # Conexión JDBC a MySQL (puerto 3307)
│   ├── dao/
│   │   └── TareaDAO.java         # Consultas SQL (listar, insertar, actualizar, eliminar)
│   └── controlador/
│       └── TareaServlet.java     # Controlador de peticiones GET/POST
├── WEB-INF/
│   ├── classes/                  # Archivos .class compilados
│   └── lib/
│       └── mysql-connector-j-9.7.0.jar
├── index.jsp                     # Vista principal, cuenta regresiva y alertas
├── tareas_db.sql                 # Respaldo de la base de datos
└── README.md