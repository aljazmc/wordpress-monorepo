<?php

// The functions of WordPress the plugin calls, without WordPress.
define('ABSPATH', __DIR__);
$shortcodes = [];
function add_shortcode(string $tag, callable $callback): void
{
    $GLOBALS['shortcodes'][$tag] = $callback;
}
function esc_html__(string $text, string $domain): string
{
    return htmlspecialchars($text);
}

require __DIR__ . '/../hello-monorepo.php';

final class ShortcodeTest extends PHPUnit\Framework\TestCase
{
    public function testHello(): void
    {
        $this->assertSame('hello_monorepo_shortcode', $GLOBALS['shortcodes']['hello']);
        $this->assertSame('<p class="hello">Hello from wordpress-monorepo!</p>', hello_monorepo_shortcode());
    }
}
