package modelo;

import java.time.LocalDateTime;

public class Tarea {
    private int id;
    private String titulo;
    private String estado;
    private LocalDateTime fechaLimite;
     //Construir un vacío (útil para instanciar y asignar valores con setters)
     public Tarea() {
     }
     //Construir sin id (útil al crear una tarea nueva antes de que MySQL genere el id)
     public Tarea(String titulo, String estado, LocalDateTime fechaLimite) {
        this.titulo = titulo;
        this.estado = estado;
        this.fechaLimite = fechaLimite;
     }
     //Constructor completo (útil al leer registros ya guardados en la base de datos)
     public Tarea(int id, String titulo, String estado, LocalDateTime fechaLimite){
        this.id = id;
        this.titulo = titulo;
        this.estado = estado;
        this.fechaLimite = fechaLimite;
     }
     public int getId() {
        return id;
     }
     public void setId(int id) {
        this.id = id;
     }
     public String getTitulo() {
        return titulo;
     }
     public void setTitulo(String titulo) {
        this.titulo = titulo;
     }
     public String getEstado() {
        return estado;
     }
     public void setEstado(String estado) {
        this.estado = estado;
     }
     public LocalDateTime getFechaLimite() {
      return fechaLimite;
     }
     public void setFechaLimite(LocalDateTime fechaLimite) {
      this.fechaLimite = fechaLimite;
     }
     //Método auxiliar para saber si la tarea ya pasó su fecha limite y no está completada
     public boolean estaVencida() {
      if (fechaLimite == null) {
         return false;
      }
      boolean noCompletada = !"COMPLETADA".equalsIgnoreCase(estado);
      return noCompletada && LocalDateTime.now().isAfter(fechaLimite);
     }
     @Override 
     public String toString() {
      return "Tarea{id=" + id + ", titulo='" + titulo + "', estado='" + estado + "', fechaLimite=" + fechaLimite + "}";
    }
}