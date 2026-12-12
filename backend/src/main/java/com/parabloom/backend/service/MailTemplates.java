package com.parabloom.backend.service;

import com.parabloom.backend.model.Order;
import com.parabloom.backend.model.OrderItem;
import com.parabloom.backend.model.OrderStatus;
import java.math.BigDecimal;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

/** Small, dependency-free HTML mail templates in the app's French copy. */
public final class MailTemplates {

    private static final DateTimeFormatter DATE = DateTimeFormatter
            .ofPattern("dd/MM/yyyy HH:mm", Locale.FRANCE)
            .withZone(ZoneOffset.UTC);

    private MailTemplates() {
    }

    public static String orderConfirmation(Order order) {
        StringBuilder rows = new StringBuilder();
        for (OrderItem item : order.getItems()) {
            rows.append("<tr><td style=\"padding:6px 0\">")
                    .append(escape(item.getProductName()))
                    .append(" <span style=\"color:#7A6A85\">· ")
                    .append(escape(item.getProductSize()))
                    .append("</span></td><td align=\"center\">")
                    .append(item.getQuantity())
                    .append("</td><td align=\"right\">")
                    .append(money(item.getUnitPrice().multiply(BigDecimal.valueOf(item.getQuantity()))))
                    .append("</td></tr>");
        }
        return layout(
                "Commande confirmée",
                "<p>Bonjour " + escape(order.getCustomerName()) + ",</p>"
                        + "<p>Merci pour votre commande <strong>" + escape(order.getReference()) + "</strong>. "
                        + "Nous préparons vos produits avec soin.</p>"
                        + summaryTable(order, rows.toString())
                        + "<p style=\"color:#7A6A85\">Une question ? Répondez simplement à cet e-mail.</p>");
    }

    public static String statusChanged(Order order, OrderStatus status) {
        String label = switch (status) {
            case RECEIVED -> "reçue";
            case PREPARING -> "en préparation";
            case IN_DELIVERY -> "en livraison";
            case DELIVERED -> "livrée";
            case CANCELLED -> "annulée";
        };
        String body = switch (status) {
            case PREPARING -> "Votre commande est en cours de préparation par notre équipe.";
            case IN_DELIVERY -> "Votre commande est en route. Vous pouvez suivre son avancement depuis l'application.";
            case DELIVERED -> "Votre commande a été livrée. Merci de votre confiance !";
            case CANCELLED -> "Votre commande a été annulée et les produits ont été remis en stock.";
            case RECEIVED -> "Nous avons bien reçu votre commande.";
        };
        return layout(
                "Commande " + label,
                "<p>Bonjour " + escape(order.getCustomerName()) + ",</p>"
                        + "<p>Votre commande <strong>" + escape(order.getReference()) + "</strong> est désormais "
                        + label + ".</p><p>" + body + "</p>"
                        + "<p style=\"color:#7A6A85\">Suivez votre commande depuis votre compte ParaBloom.</p>");
    }

    public static String passwordReset(String name, String link) {
        return layout(
                "Réinitialiser votre mot de passe",
                "<p>Bonjour " + escape(name) + ",</p>"
                        + "<p>Vous avez demandé à réinitialiser votre mot de passe ParaBloom.</p>"
                        + "<p><a href=\"" + link + "\" style=\"display:inline-block;padding:12px 20px;"
                        + "background:#7B3FA0;color:#ffffff;border-radius:8px;text-decoration:none\">"
                        + "Choisir un nouveau mot de passe</a></p>"
                        + "<p>Ce lien expire dans 30 minutes. Si vous n'êtes pas à l'origine de cette demande, "
                        + "ignorez cet e-mail.</p>");
    }

    private static String summaryTable(Order order, String rows) {
        return "<table width=\"100%\" cellpadding=\"0\" cellspacing=\"0\" style=\"margin:16px 0\">"
                + rows
                + "<tr><td colspan=\"3\" style=\"border-top:1px solid #E4D8EC;padding-top:8px\"></td></tr>"
                + row("Sous-total", money(order.getSubtotal()))
                + row("Livraison", order.getDelivery().signum() == 0 ? "Offerte" : money(order.getDelivery()))
                + (order.getDiscount().signum() > 0 ? row("Remise", "-" + money(order.getDiscount())) : "")
                + row("<strong>Total TTC</strong>", "<strong>" + money(order.getTotal()) + "</strong>")
                + "</table>";
    }

    private static String row(String label, String value) {
        return "<tr><td>" + label + "</td><td></td><td align=\"right\">" + value + "</td></tr>";
    }

    private static String layout(String title, String content) {
        return "<!doctype html><html lang=\"fr\"><body style=\"margin:0;background:#F4EDF9;font-family:Arial,sans-serif;color:#2A1633\">"
                + "<div style=\"max-width:560px;margin:0 auto;padding:24px\">"
                + "<div style=\"background:#3B1C4A;color:#ffffff;padding:20px;border-radius:12px 12px 0 0\">"
                + "<strong style=\"font-size:20px\">ParaBloom</strong><div style=\"color:#D9C7E6\">Parapharmacie en ligne</div>"
                + "</div><div style=\"background:#ffffff;padding:24px;border-radius:0 0 12px 12px\">"
                + "<h1 style=\"font-size:20px;margin-top:0\">" + title + "</h1>" + content
                + "<p style=\"margin-top:24px;font-size:12px;color:#7A6A85\">ParaBloom · 18 boulevard de la République, 75011 Paris</p>"
                + "</div></div></body></html>";
    }

    private static String money(BigDecimal value) {
        return String.format(Locale.FRANCE, "%.2f €", value);
    }

    public static String date(Order order) {
        return DATE.format(order.getCreatedAt());
    }

    private static String escape(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
}
