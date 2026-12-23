<?php

/**
 * A universal test, for every plugin and theme: the one in the folder $PACKAGE.
 */
final class HeaderTest extends PHPUnit\Framework\TestCase
{
    public function testHeader(): void
    {
        $folder = getenv('PACKAGE');
        $this->assertNotFalse($folder, 'PACKAGE names no plugin or theme');
        $slug = basename($folder);
        $file = str_starts_with($folder, 'plugins/') ? "$folder/$slug.php" : "$folder/style.css";
        $header = file_get_contents($file);

        $this->assertMatchesRegularExpression('/^[ *]*Text Domain: ' . preg_quote($slug, '/') . '$/m', $header);
        $this->assertMatchesRegularExpression('/^[ *]*License: \S/m', $header);
        $this->assertMatchesRegularExpression('/^[ *]*Requires at least: \d/m', $header);
    }
}
