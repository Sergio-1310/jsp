package modelo;

import com.itextpdf.io.image.ImageDataFactory;
import com.itextpdf.kernel.colors.ColorConstants;
import com.itextpdf.kernel.geom.PageSize;
import com.itextpdf.kernel.pdf.PdfDocument;
import com.itextpdf.kernel.pdf.PdfWriter;
import com.itextpdf.layout.Document;
import com.itextpdf.layout.element.Image;
import com.itextpdf.layout.element.Paragraph;
import com.itextpdf.layout.element.Text;
import com.itextpdf.layout.properties.TextAlignment;
import com.itextpdf.layout.properties.UnitValue;
import org.knowm.xchart.BitmapEncoder;
import org.knowm.xchart.CategoryChart;
import org.knowm.xchart.CategoryChartBuilder;
import org.knowm.xchart.style.Styler;

import java.io.ByteArrayOutputStream;
import java.io.OutputStream;
import java.text.SimpleDateFormat;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

public class ReporteGraficoGenerador {

    public static void generarPdf(
            OutputStream outputStream,
            List<Map<String, Object>> ventasReporte,
            List<Map<String, Object>> topProductos,
            String fechaInicio, String fechaFin) {

        try (PdfWriter writer = new PdfWriter(outputStream);
             PdfDocument pdf = new PdfDocument(writer);
             Document document = new Document(pdf, PageSize.A4)) {

            document.setMargins(36, 36, 36, 36);

            // Título del Reporte
            Text titleText = new Text("Reporte de Ventas e Inventario").simulateBold().setFontSize(20).setFontColor(ColorConstants.DARK_GRAY);
            Paragraph title = new Paragraph(titleText).setTextAlignment(TextAlignment.CENTER).setMarginBottom(20);
            document.add(title);

            // Periodo del reporte
            String periodo = String.format("Periodo: %s - %s",
                    (fechaInicio != null && !fechaInicio.isEmpty() ? fechaInicio : "Inicio"),
                    (fechaFin != null && !fechaFin.isEmpty() ? fechaFin : "Fin"));
            document.add(new Paragraph(periodo).setTextAlignment(TextAlignment.CENTER).setMarginBottom(30));

            // 1. Gráfico de Ventas por Periodo
            if (ventasReporte != null && !ventasReporte.isEmpty()) {
                document.add(new Paragraph("Ventas por Periodo").simulateBold().setFontSize(14).setMarginBottom(10));
                byte[] chartVentasBytes = crearGraficoVentas(ventasReporte);
                Image chartVentasImg = new Image(ImageDataFactory.create(chartVentasBytes));
                chartVentasImg.setWidth(UnitValue.createPercentValue(100));
                document.add(chartVentasImg);
            }

            // 2. Gráfico de Productos más Vendidos
            if (topProductos != null && !topProductos.isEmpty()) {
                document.add(new Paragraph("Top 5 Productos Más Vendidos").simulateBold().setFontSize(14).setMarginTop(20).setMarginBottom(10));
                byte[] chartTopProductosBytes = crearGraficoTopProductos(topProductos);
                Image chartTopProductosImg = new Image(ImageDataFactory.create(chartTopProductosBytes));
                chartTopProductosImg.setWidth(UnitValue.createPercentValue(100));
                document.add(chartTopProductosImg);
            }

        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private static byte[] crearGraficoVentas(List<Map<String, Object>> ventasData) throws Exception {
        CategoryChart chart = new CategoryChartBuilder()
                .width(800).height(400)
                .title("Evolución de Ventas")
                .xAxisTitle("Periodo")
                .yAxisTitle("Monto (S/)")
                .build();

        chart.getStyler().setLegendPosition(Styler.LegendPosition.InsideNW);
        chart.getStyler().setLabelsVisible(true);

        SimpleDateFormat sdf = new SimpleDateFormat("dd/MM");
        List<String> periodos = ventasData.stream()
                .map(row -> sdf.format(row.get("periodo")))
                .collect(Collectors.toList());

        List<Number> totales = ventasData.stream()
                .map(row -> (Number) row.get("total"))
                .collect(Collectors.toList());

        chart.addSeries("Ventas", periodos, totales);

        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        BitmapEncoder.saveBitmap(chart, baos, BitmapEncoder.BitmapFormat.PNG);
        return baos.toByteArray();
    }

    private static byte[] crearGraficoTopProductos(List<Map<String, Object>> topData) throws Exception {
        // Limitar a los 5 productos principales para que el gráfico sea legible
        List<Map<String, Object>> top5 = topData.stream().limit(5).collect(Collectors.toList());

        CategoryChart chart = new CategoryChartBuilder()
                .width(800).height(400)
                .title("Productos Más Vendidos")
                .xAxisTitle("Producto")
                .yAxisTitle("Monto Total Vendido (S/)")
                .build();

        chart.getStyler().setLegendVisible(false);
        chart.getStyler().setLabelsVisible(true);

        List<String> nombres = top5.stream()
                .map(row -> (String) row.get("nombre"))
                .collect(Collectors.toList());

        List<Number> ventas = top5.stream()
                .map(row -> (Number) row.get("ventas"))
                .collect(Collectors.toList());

        chart.addSeries("Ventas por producto", nombres, ventas);

        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        BitmapEncoder.saveBitmap(chart, baos, BitmapEncoder.BitmapFormat.PNG);
        return baos.toByteArray();
    }
}