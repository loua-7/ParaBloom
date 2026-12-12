package com.parabloom.backend.util;

import static org.junit.jupiter.api.Assertions.assertEquals;

import org.junit.jupiter.api.Test;

class SearchTextTest {

    @Test
    void foldsAccentsAndCase() {
        assertEquals("serum eclat", SearchText.fold("Sérum éclat"));
        assertEquals("creme hydratante", SearchText.fold("CRÈME HYDRATANTE"));
        assertEquals("aureliane", SearchText.fold("Auréliane"));
    }

    @Test
    void expandsLigatures() {
        assertEquals("coeur", SearchText.fold("Cœur"));
        assertEquals("aes", SearchText.fold("Æs"));
        assertEquals("strasse", SearchText.fold("Straße"));
    }

    @Test
    void collapsesWhitespaceAndHandlesNulls() {
        assertEquals("visage 24h", SearchText.fold("  Visage   24h  "));
        assertEquals("", SearchText.fold(null));
        assertEquals("", SearchText.fold("   "));
    }
}
