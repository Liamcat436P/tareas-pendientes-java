package dao;

import conexion.Conexion;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import modelo.Tarea;

public class TareaDAO {

    public List<Tarea> listarTareas() throws SQLException {
        List<Tarea> lista = new ArrayList<>();
        String sql = "SELECT id, titulo, estado, fecha_limite FROM tareas " +
                     "ORDER BY (fecha_limite IS NULL), fecha_limite ASC, id DESC";

        try (Connection conn = Conexion.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                int id = rs.getInt("id");
                String titulo = rs.getString("titulo");
                String estado = rs.getString("estado");

                Timestamp ts = rs.getTimestamp("fecha_limite");
                LocalDateTime fechaLimite = (ts != null) ? ts.toLocalDateTime() : null;

                Tarea tarea = new Tarea(id, titulo, estado, fechaLimite);
                lista.add(tarea);
            }
        }
        return lista;
    }

    public boolean insertarTarea(Tarea tarea) throws SQLException {
        String sql = "INSERT INTO tareas (titulo, estado, fecha_limite) VALUES (?, ?, ?)";

        try (Connection conn = Conexion.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, tarea.getTitulo());
            ps.setString(2, tarea.getEstado());

            if (tarea.getFechaLimite() != null) {
                ps.setTimestamp(3, Timestamp.valueOf(tarea.getFechaLimite()));
            } else {
                ps.setNull(3, java.sql.Types.TIMESTAMP);
            }

            return ps.executeUpdate() > 0;
        }
    }

    public boolean actualizarEstado(int id, String nuevoEstado) throws SQLException {
        String sql = "UPDATE tareas SET estado = ? WHERE id = ?";

        try (Connection conn = Conexion.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setString(1, nuevoEstado);
            ps.setInt(2, id);

            return ps.executeUpdate() > 0;
        }
    }

    public boolean eliminarTarea(int id) throws SQLException {
        String sql = "DELETE FROM tareas WHERE id = ?";

        try (Connection conn = Conexion.obtenerConexion();
             PreparedStatement ps = conn.prepareStatement(sql)) {

            ps.setInt(1, id);
            return ps.executeUpdate() > 0;
        }
    }
}