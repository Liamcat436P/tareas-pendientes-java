package controlador;

import dao.TareaDAO;
import java.io.IOException;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import modelo.Tarea;

@WebServlet("/TareaServlet")
public class TareaServlet extends HttpServlet {

    private TareaDAO tareaDAO;

    @Override
    public void init() throws ServletException {
        this.tareaDAO = new TareaDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");
        if (accion == null || accion.isBlank()) {
            accion = "listar";
        }

        try {
            switch (accion) {
                case "completar":
                    marcarCompletada(request, response);
                    break;
                case "eliminar":
                    eliminarTarea(request, response);
                    break;
                case "listar":
                default:
                    listarTareas(request, response);
                    break;
            }
        } catch (SQLException e) {
            throw new ServletException("Error en la base de datos al gestionar tareas", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String accion = request.getParameter("accion");

        try {
            if ("crear".equals(accion)) {
                crearTarea(request, response);
            } else {
                listarTareas(request, response);
            }
        } catch (SQLException e) {
            throw new ServletException("Error en la base de datos al guardar la tarea", e);
        }
    }

    private void crearTarea(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String titulo = request.getParameter("titulo");
        String fechaLimiteStr = request.getParameter("fechaLimite");

        if (titulo != null && !titulo.isBlank()) {
            LocalDateTime fechaLimite = null;
            if (fechaLimiteStr != null && !fechaLimiteStr.isBlank()) {
                // datetime-local envía formato "YYYY-MM-DDTHH:mm", compatible con LocalDateTime.parse
                fechaLimite = LocalDateTime.parse(fechaLimiteStr);
            }

            Tarea nuevaTarea = new Tarea(titulo.trim(), "PENDIENTE", fechaLimite);
            tareaDAO.insertarTarea(nuevaTarea);
        }

        response.sendRedirect(request.getContextPath() + "/TareaServlet?accion=listar");
    }

    private void marcarCompletada(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isBlank()) {
            int id = Integer.parseInt(idStr);
            tareaDAO.actualizarEstado(id, "COMPLETADA");
        }
        response.sendRedirect(request.getContextPath() + "/TareaServlet?accion=listar");
    }

    private void eliminarTarea(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, IOException {
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isBlank()) {
            int id = Integer.parseInt(idStr);
            tareaDAO.eliminarTarea(id);
        }
        response.sendRedirect(request.getContextPath() + "/TareaServlet?accion=listar");
    }

    private void listarTareas(HttpServletRequest request, HttpServletResponse response)
            throws SQLException, ServletException, IOException {
        List<Tarea> listaTareas = tareaDAO.listarTareas();

        // Modo exigente: si una tarea pendiente ya superó su fechaLimite, pasa a VENCIDA
        for (Tarea t : listaTareas) {
            if ("PENDIENTE".equalsIgnoreCase(t.getEstado()) && t.estaVencida()) {
                tareaDAO.actualizarEstado(t.getId(), "VENCIDA");
                t.setEstado("VENCIDA");
            }
        }

        request.setAttribute("listaTareas", listaTareas);
        request.getRequestDispatcher("/index.jsp").forward(request, response);
    }
}