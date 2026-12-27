package com.example.examplemod;

import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class TemplateTest {
    @Test
    void metadataMatchesEntryPoint() throws Exception {
        assertEquals(17, Runtime.version().feature());
        try (var stream = getClass().getResourceAsStream("/META-INF/mods.toml")) {
            assertNotNull(stream);
            String metadata = new String(stream.readAllBytes(), StandardCharsets.UTF_8);
            assertTrue(metadata.contains("modId=\"" + ExampleMod.MODID + "\""));
            assertFalse(metadata.contains("${"));
        }
    }

    @Test
    void negativeControl() {
        assertFalse(Boolean.getBoolean("fixture.fail"), "Intentional validation failure");
    }
}
