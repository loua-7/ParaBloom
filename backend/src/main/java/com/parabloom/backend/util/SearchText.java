package com.parabloom.backend.util;

import java.text.Normalizer;
import java.util.Locale;

/**
 * Accent- and case-insensitive folding used by catalogue search and
 * autocomplete. "Sérum", "SERUM" and "serum" all fold to {@code serum}.
 */
public final class SearchText {

    private SearchText() {
    }

    public static String fold(String value) {
        if (value == null || value.isBlank()) {
            return "";
        }
        String decomposed = Normalizer.normalize(value, Normalizer.Form.NFD);
        StringBuilder folded = new StringBuilder(decomposed.length());
        decomposed.codePoints().forEach(codePoint -> {
            int type = Character.getType(codePoint);
            if (type != Character.NON_SPACING_MARK
                    && type != Character.COMBINING_SPACING_MARK
                    && type != Character.ENCLOSING_MARK) {
                folded.appendCodePoint(codePoint);
            }
        });
        return folded.toString()
                .toLowerCase(Locale.ROOT)
                .replace("œ", "oe")
                .replace("æ", "ae")
                .replace("ß", "ss")
                .replaceAll("\\s+", " ")
                .trim();
    }
}
