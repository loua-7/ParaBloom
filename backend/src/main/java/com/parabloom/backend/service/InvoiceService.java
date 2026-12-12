package com.parabloom.backend.service;

import com.lowagie.text.Document;
import com.lowagie.text.DocumentException;
import com.lowagie.text.Element;
import com.lowagie.text.Font;
import com.lowagie.text.FontFactory;
import com.lowagie.text.Paragraph;
import com.lowagie.text.Phrase;
import com.lowagie.text.pdf.PdfPCell;
import com.lowagie.text.pdf.PdfPTable;
import com.lowagie.text.pdf.PdfWriter;
import com.parabloom.backend.model.Order;
import com.parabloom.backend.model.OrderItem;
import java.io.ByteArrayOutputStream;
import java.awt.Color;
import java.math.BigDecimal;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.Locale;
import org.springframework.stereotype.Service;

/** Generates the PDF invoice for one order. */
@Service
public class InvoiceService {

    private static final DateTimeFormatter DATE = DateTimeFormatter
            .ofPattern("dd/MM/yyyy HH:mm", Locale.FRANCE)
            .withZone(ZoneOffset.UTC);
    private static final Color PURPLE = new Color(0x3B, 0x1C, 0x4A);
    private static final Color VIOLET = new Color(0x7B, 0x3F, 0xA0);
    private static final Color LIGHT = new Color(0x7A, 0x6A, 0x85);

    public byte[] invoice(Order order) {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        Document document = new Document();
        try {
            PdfWriter.getInstance(document, out);
            document.open();

            Font title = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 22, PURPLE);
            Font heading = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 11, PURPLE);
            Font body = FontFactory.getFont(FontFactory.HELVETICA, 10, PURPLE);
            Font muted = FontFactory.getFont(FontFactory.HELVETICA, 9, LIGHT);

            document.add(new Paragraph("ParaBloom", title));
            document.add(new Paragraph("Parapharmacie en ligne", muted));
            document.add(new Paragraph("18 boulevard de la République, 75011 Paris", muted));
            document.add(new Paragraph(" "));

            document.add(new Paragraph("Facture " + order.getReference(), heading));
            document.add(new Paragraph("Commande du " + DATE.format(order.getCreatedAt()), body));
            document.add(new Paragraph("Client : " + order.getCustomerName(), body));
            document.add(new Paragraph("E-mail : " + order.getCustomerEmail(), body));
            document.add(new Paragraph(" "));

            PdfPTable table = new PdfPTable(new float[] {4, 1, 2});
            table.setWidthPercentage(100);
            header(table, "Article", heading);
            header(table, "Qté", heading);
            header(table, "Total", heading);
            for (OrderItem item : order.getItems()) {
                cell(table, item.getProductName() + " · " + item.getProductSize(), body, Element.ALIGN_LEFT);
                cell(table, String.valueOf(item.getQuantity()), body, Element.ALIGN_CENTER);
                cell(table, money(item.getUnitPrice().multiply(BigDecimal.valueOf(item.getQuantity()))), body, Element.ALIGN_RIGHT);
            }
            document.add(table);
            document.add(new Paragraph(" "));

            PdfPTable totals = new PdfPTable(new float[] {3, 1});
            totals.setWidthPercentage(60);
            totals.setHorizontalAlignment(Element.ALIGN_RIGHT);
            totalRow(totals, "Sous-total", money(order.getSubtotal()), body);
            if (order.getDiscount().signum() > 0) {
                totalRow(totals, "Remise" + (order.getPromoCode() == null ? "" : " (" + order.getPromoCode() + ")"),
                        "-" + money(order.getDiscount()), body);
            }
            totalRow(totals, "Livraison", order.getDelivery().signum() == 0 ? "Offerte" : money(order.getDelivery()), body);
            totalRow(totals, "TVA " + order.getVatRate().stripTrailingZeros().toPlainString() + "%", money(order.getVatAmount()), muted);
            totalRow(totals, "Total TTC", money(order.getTotal()), heading);
            document.add(totals);

            document.add(new Paragraph(" "));
            document.add(new Paragraph("Paiement simulé — aucune donnée bancaire n'est conservée.", muted));
            document.add(new Paragraph("Merci de votre confiance.", muted));
            document.close();
            return out.toByteArray();
        } catch (DocumentException ex) {
            throw new IllegalStateException("Impossible de générer la facture", ex);
        }
    }

    private static void header(PdfPTable table, String text, Font font) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBackgroundColor(new Color(0xF4, 0xED, 0xF9));
        cell.setBorderColor(new Color(0xE4, 0xD8, 0xEC));
        cell.setPadding(6);
        table.addCell(cell);
    }

    private static void cell(PdfPTable table, String text, Font font, int align) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBorderColor(new Color(0xE4, 0xD8, 0xEC));
        cell.setPadding(6);
        cell.setHorizontalAlignment(align);
        table.addCell(cell);
    }

    private static void totalRow(PdfPTable table, String label, String value, Font font) {
        PdfPCell left = new PdfPCell(new Phrase(label, font));
        left.setBorder(0);
        left.setPadding(3);
        PdfPCell right = new PdfPCell(new Phrase(value, font));
        right.setBorder(0);
        right.setPadding(3);
        right.setHorizontalAlignment(Element.ALIGN_RIGHT);
        table.addCell(left);
        table.addCell(right);
    }

    private static String money(BigDecimal value) {
        return String.format(Locale.FRANCE, "%.2f €", value);
    }
}
