package conexion;

import java.sql.Connection;
import java.sql.DriverManager;

public class Conexion {
    Connection con;

    public Connection conectar() {
        try {

            Class.forName("org.postgresql.Driver");

            String url = "jdbc:postgresql://aws-1-us-east-1.pooler.supabase.com:5432/postgres"
                    + "?sslmode=require";

            String usuario = "postgres.ibiwfngyimomdhknzgny";

            String password = "hIROfOSOcBiMrsYR";

            System.out.println("Conectando via Session Pooler...");

            con = DriverManager.getConnection(
                    url,
                    usuario,
                    password);

            System.out.println("Conexion exitosa");

        } catch (Exception e) {

            System.out.println("Error conexion:");
            e.printStackTrace();

        }
        return con;
    }
}