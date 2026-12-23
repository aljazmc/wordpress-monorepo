<?php

final class ThemeTest extends PHPUnit\Framework\TestCase
{
    /** A block theme: theme.json, and the templates every page falls back to. */
    public function testBlockTheme(): void
    {
        $folder = dirname(__DIR__);
        $json = json_decode(file_get_contents("$folder/theme.json"), true, flags: JSON_THROW_ON_ERROR);
        $this->assertArrayHasKey('version', $json);
        $this->assertFileExists("$folder/templates/index.html");
    }
}
