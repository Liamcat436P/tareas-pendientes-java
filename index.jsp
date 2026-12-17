<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.time.format.DateTimeFormatter" %>
<%@ page import="modelo.Tarea" %>
<%
    // Si alguien abre index.jsp directo sin pasar por TareaServlet, redirige al Servlet para cargar la lista
    List<Tarea> listaTareas = (List<Tarea>) request.getAttribute("listaTareas");
    if (listaTareas == null) {
        response.sendRedirect(request.getContextPath() + "/TareaServlet?accion=listar");
        return;
    }
    DateTimeFormatter formatoVisual = DateTimeFormatter.ofPattern("dd/MM/yyyy HH:mm");
    DateTimeFormatter formatoIso = DateTimeFormatter.ofPattern("yyyy-MM-dd'T'HH:mm");
%>
<!DOCTYPE html>
<html lang="es">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Mis Pendientes | Gestor Exigente</title>
    <style>
        * { box-sizing: border-box; font-family: 'Segoe UI', Tahoma, sans-serif; }
        body {
            background-color: #f4f6f9;
            color: #1f2937;
            margin: 0;
            padding: 24px;
            display: flex;
            justify-content: center;
        }
        .contenedor {
            width: 100%;
            max-width: 780px;
            background: #ffffff;
            padding: 24px;
            border-radius: 12px;
            box-shadow: 0 4px 16px rgba(0, 0, 0, 0.08);
        }
        .encabezado {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 20px;
        }
        h1 { margin: 0; font-size: 1.5rem; color: #111827; }
        .btn-permiso {
            background: #eef2ff;
            color: #3730a3;
            border: 1px solid #c7d2fe;
            padding: 8px 12px;
            border-radius: 8px;
            cursor: pointer;
            font-size: 0.85rem;
            font-weight: 600;
        }
        .btn-permiso:hover { background: #e0e7ff; }
        form.formulario-tarea {
            display: grid;
            grid-template-columns: 1fr auto auto;
            gap: 10px;
            margin-bottom: 24px;
        }
        input[type="text"], input[type="datetime-local"] {
            padding: 10px 12px;
            border: 1px solid #d1d5db;
            border-radius: 8px;
            font-size: 0.95rem;
        }
        button.btn-agregar {
            background: #2563eb;
            color: #fff;
            border: none;
            padding: 10px 18px;
            border-radius: 8px;
            font-weight: 600;
            cursor: pointer;
        }
        button.btn-agregar:hover { background: #1d4ed8; }
        .tarea {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 14px 16px;
            border-radius: 10px;
            margin-bottom: 10px;
            border-left: 5px solid #3b82f6;
            background: #f9fafb;
            gap: 12px;
        }
        .tarea.vencida {
            border-left-color: #dc2626;
            background: #fef2f2;
        }
        .tarea.completada {
            border-left-color: #16a34a;
            background: #f0fdf4;
            opacity: 0.8;
        }
        .info-tarea { display: flex; flex-direction: column; gap: 4px; }
        .titulo-tarea { font-weight: 600; font-size: 1rem; }
        .tarea.completada .titulo-tarea { text-decoration: line-through; color: #4b5563; }
        .meta { font-size: 0.82rem; color: #6b7280; display: flex; gap: 10px; flex-wrap: wrap; }
        .badge {
            padding: 2px 8px;
            border-radius: 999px;
            font-weight: 700;
            font-size: 0.75rem;
        }
        .badge.pendiente { background: #dbeafe; color: #1e40af; }
        .badge.vencida { background: #fee2e2; color: #991b1b; }
        .badge.completada { background: #dcfce7; color: #166534; }
        .acciones { display: flex; gap: 8px; }
        .acciones a {
            text-decoration: none;
            padding: 6px 10px;
            border-radius: 6px;
            font-size: 0.85rem;
            font-weight: 600;
        }
        .btn-completar { background: #16a34a; color: #fff; }
        .btn-eliminar { background: #ef4444; color: #fff; }
        .vacio { text-align: center; color: #6b7280; padding: 24px 0; }
        @media (max-width: 640px) {
            form.formulario-tarea { grid-template-columns: 1fr; }
        }
    </style>
</head>
<body>
<div class="contenedor">
    <div class="encabezado">
        <h1>Mis Pendientes</h1>
        <button type="button" class="btn-permiso" onclick="activarNotificaciones()">
            Activar alertas de Windows
        </button>
    </div>

    <form class="formulario-tarea" action="<%= request.getContextPath() %>/TareaServlet" method="post">
        <input type="hidden" name="accion" value="crear">
        <input type="text" name="titulo" placeholder="¿Qué pendiente vas a cumplir?" required>
        <input type="datetime-local" name="fechaLimite" title="Fecha y hora límite (opcional)">
        <button type="submit" class="btn-agregar">Agregar</button>
    </form>

    <% if (listaTareas.isEmpty()) { %>
        <div class="vacio">No tienes tareas registradas aún. Agrega tu primer pendiente arriba.</div>
    <% } else {
        for (Tarea t : listaTareas) {
            String estado = t.getEstado() != null ? t.getEstado().toUpperCase() : "PENDIENTE";
            String claseFila = "tarea";
            String claseBadge = "badge pendiente";

            if ("VENCIDA".equals(estado)) {
                claseFila += " vencida";
                claseBadge = "badge vencida";
            } else if ("COMPLETADA".equals(estado)) {
                claseFila += " completada";
                claseBadge = "badge completada";
            }

            String fechaTexto = (t.getFechaLimite() != null)
                    ? t.getFechaLimite().format(formatoVisual)
                    : "Sin límite";
            String fechaIso = (t.getFechaLimite() != null)
                    ? t.getFechaLimite().format(formatoIso)
                    : "";
    %>
        <div class="<%= claseFila %>"
             data-id="<%= t.getId() %>"
             data-titulo="<%= t.getTitulo() %>"
             data-estado="<%= estado %>"
             data-limite="<%= fechaIso %>">

            <div class="info-tarea">
                <span class="titulo-tarea"><%= t.getTitulo() %></span>
                <div class="meta">
                    <span class="<%= claseBadge %>"><%= estado %></span>
                    <span>Límite: <strong><%= fechaTexto %></strong></span>
                    <span class="cuenta-regresiva"></span>
                </div>
            </div>

            <div class="acciones">
                <% if (!"COMPLETADA".equals(estado)) { %>
                    <a class="btn-completar"
                       href="<%= request.getContextPath() %>/TareaServlet?accion=completar&id=<%= t.getId() %>">
                        Cumplida
                    </a>
                <% } %>
                <a class="btn-eliminar"
                   href="<%= request.getContextPath() %>/TareaServlet?accion=eliminar&id=<%= t.getId() %>"
                   onclick="return confirm('¿Eliminar esta tarea?');">
                    Eliminar
                </a>
            </div>
        </div>
    <%  }
       } %>
</div>

<script>
    const alertadas = new Set();

    function activarNotificaciones() {
        if (!("Notification" in window)) {
            alert("Tu navegador no soporta notificaciones de escritorio.");
            return;
        }
        Notification.requestPermission().then(permiso => {
            if (permiso === "granted") {
                sonarAlarma();
                new Notification("Alertas activadas", {
                    body: "Te avisaré con sonido y notificación apenas venza una tarea."
                });
            }
        });
    }

    function sonarAlarma() {
        try {
            const ctx = new (window.AudioContext || window.webkitAudioContext)();
            const osc = ctx.createOscillator();
            const gain = ctx.createGain();
            osc.type = "sawtooth";
            osc.frequency.setValueAtTime(720, ctx.currentTime);
            gain.gain.setValueAtTime(0.15, ctx.currentTime);
            osc.connect(gain);
            gain.connect(ctx.destination);
            osc.start();
            osc.stop(ctx.currentTime + 0.45);
        } catch (e) {
            console.warn("No se pudo reproducir el sonido hasta interactuar con la página.", e);
        }
    }

    function vigilarTareas() {
        const ahora = new Date();
        document.querySelectorAll(".tarea").forEach(fila => {
            const id = fila.dataset.id;
            const titulo = fila.dataset.titulo;
            const estado = fila.dataset.estado;
            const limiteStr = fila.dataset.limite;
            const spanCuenta = fila.querySelector(".cuenta-regresiva");

            if (!limiteStr || estado === "COMPLETADA") {
                spanCuenta.textContent = "";
                return;
            }

            const fechaLimite = new Date(limiteStr);
            const diffMs = fechaLimite - ahora;

            if (diffMs <= 0) {
                spanCuenta.textContent = "¡Tiempo agotado!";
                fila.classList.add("vencida");

                if (estado === "PENDIENTE" && !alertadas.has(id)) {
                    alertadas.add(id);
                    sonarAlarma();
                    if ("Notification" in window && Notification.permission === "granted") {
                        new Notification("¡Tarea vencida!", {
                            body: "No cumpliste a tiempo: " + titulo
                        });
                    }
                    // Recarga para que TareaServlet actualice el estado a VENCIDA en MySQL
                    setTimeout(() => {
                        window.location.href = "<%= request.getContextPath() %>/TareaServlet?accion=listar";
                    }, 1500);
                }
            } else {
                const minutosTotales = Math.floor(diffMs / 60000);
                const horas = Math.floor(minutosTotales / 60);
                const mins = minutosTotales % 60;
                const segs = Math.floor((diffMs % 60000) / 1000);
                spanCuenta.textContent = "Quedan: " + horas + "h " + mins + "m " + segs + "s";
            }
        });
    }

    setInterval(vigilarTareas, 1000);
    vigilarTareas();
</script>
</body>
</html>