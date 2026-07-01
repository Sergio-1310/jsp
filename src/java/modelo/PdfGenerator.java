package modelo;

import java.io.OutputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.text.Normalizer;
import java.util.List;

public class PdfGenerator {
    public static void generarPdf(OutputStream output, List<String> lines) throws IOException {
        try (ByteArrayOutputStream buffer = new ByteArrayOutputStream()) {
            byte[] header = "%PDF-1.4\n%\u00E2\u00E3\u00CF\u00D3\n".getBytes(StandardCharsets.ISO_8859_1);
            buffer.write(header);

            ByteArrayOutputStream objects = new ByteArrayOutputStream();
            int offset = buffer.size();
            int[] positions = new int[6];

            // Object 1: Catalog
            positions[1] = offset;
            writeObject(objects, "1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n");
            offset += objects.size();
            buffer.write(objects.toByteArray());
            objects.reset();

            // Object 2: Pages
            positions[2] = offset;
            writeObject(objects, "2 0 obj\n<< /Type /Pages /Kids [4 0 R] /Count 1 >>\nendobj\n");
            offset += objects.size();
            buffer.write(objects.toByteArray());
            objects.reset();

            // Content stream
            StringBuilder content = new StringBuilder();
            content.append("BT /F1 12 Tf 50 760 Td\n");
            int y = 760;
            for (String line : lines) {
                String text = escapePdfString(line);
                content.append('(').append(text).append(") Tj\n");
                y -= 16;
                content.append("0 -16 Td\n");
            }
            content.append("ET\n");
            byte[] contentBytes = content.toString().getBytes(StandardCharsets.UTF_8);

            // Object 3: Font
            positions[3] = offset;
            writeObject(objects, "3 0 obj\n<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica >>\nendobj\n");
            offset += objects.size();
            buffer.write(objects.toByteArray());
            objects.reset();

            // Object 4: Page
            positions[4] = offset;
            String page = "4 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 612 792] " +
                          "/Resources << /Font << /F1 3 0 R >> >> /Contents 5 0 R >>\nendobj\n";
            writeObject(objects, page);
            offset += objects.size();
            buffer.write(objects.toByteArray());
            objects.reset();

            // Object 5: Contents
            positions[5] = offset;
            String stream = "5 0 obj\n<< /Length " + contentBytes.length + " >>\nstream\n";
            writeObject(objects, stream.getBytes(StandardCharsets.US_ASCII));
            objects.write(contentBytes);
            objects.write("\nendstream\nendobj\n".getBytes(StandardCharsets.US_ASCII));
            offset += objects.size();
            buffer.write(objects.toByteArray());
            objects.reset();

            int xrefPosition = buffer.size();
            buffer.write("xref\n0 6\n0000000000 65535 f \n".getBytes(StandardCharsets.US_ASCII));
            for (int i = 1; i <= 5; i++) {
                buffer.write(String.format("%010d 00000 n \n", positions[i]).getBytes(StandardCharsets.US_ASCII));
            }
            String trailer = "trailer\n<< /Size 6 /Root 1 0 R >>\nstartxref\n" + xrefPosition + "\n%%EOF\n";
            buffer.write(trailer.getBytes(StandardCharsets.US_ASCII));

            output.write(buffer.toByteArray());
        }
    }

    private static void writeObject(ByteArrayOutputStream out, String text) throws IOException {
        out.write(text.getBytes(StandardCharsets.US_ASCII));
    }

    private static void writeObject(ByteArrayOutputStream out, byte[] bytes) throws IOException {
        out.write(bytes);
    }

    private static String escapePdfString(String text) {
        if (text == null) {
            return "";
        }
        String ascii = normalizeToAscii(text);
        return ascii.replace("\\", "\\\\").replace("(", "\\(").replace(")", "\\)");
    }

    private static String normalizeToAscii(String text) {
        String normalized = Normalizer.normalize(text, Normalizer.Form.NFD);
        return normalized.replaceAll("\\p{M}", "");
    }
}
