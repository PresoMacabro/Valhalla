package com.example.examplemod;

import net.minecraftforge.fml.common.Mod;
import net.minecraftforge.fml.javafmlmod.FMLJavaModLoadingContext;

/** Isolated Forge discovery fixture. Registers no gameplay content. */
@Mod(ExampleMod.MODID)
public final class ExampleMod {
    public static final String MODID = Config.MOD_ID;

    public ExampleMod(FMLJavaModLoadingContext context) {
        // The loader supplies context. Add listeners only in a new module.
    }
}
