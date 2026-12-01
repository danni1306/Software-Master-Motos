/*
 * Click nbfs://nbhost/SystemFileSystem/Templates/Licenses/license-default.txt to change this license
 * Click nbfs://nbhost/SystemFileSystem/Templates/Classes/Class.java to edit this template
 */


package modelo;

import java.sql.Connection;
import java.sql.SQLException;

public class TestConexion {

    public static void main(String[] args) {

        try {
            conexion conectar = new conexion();

            Connection con = conectar.getConnection();

            if (con != null) {
                System.out.println("Conectado correctamente");
                con.close();
            } else {
                System.out.println("No se pudo conectar");
            }

        } catch (SQLException e) {
            System.out.println("Error de conexión: " + e.getMessage());
        }

    }
}