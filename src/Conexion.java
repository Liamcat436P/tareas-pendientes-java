package conexion;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;

public class Conexion {
    private static final String HOST = "127.0.0.1";
    private static final String PUERTO = "3307";
    private static final String BASE_DATOS = "tareas_db";
    private static final String PARAMETROS = "?useSSL=false&serverTimezone=America/Bogota&allowPublicKeyRetrieval=true";

    private static final String URL = "jdbc:mysql://" + HOST + ":" + PUERTO + "/" + BASE_DATOS + PARAMETROS;
    private static final String USUARIO = "root";
    private static final String CONTRASENA = "";

    static {
        try {
            Class.forName("com.mysql.cj.jdbc.Driver");
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("No se encontró el driver JDBC de MySQL", e);
        }
    }

    public static Connection obtenerConexion() throws SQLException {
        return DriverManager.getConnection(URL, USUARIO, CONTRASENA);
    }
}